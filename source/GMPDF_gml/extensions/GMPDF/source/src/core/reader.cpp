#include "reader.h"
#include "pdfium_table.h"
#include <cmath>
#include <cstdio>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <vector>

namespace gmpdf
{
namespace
{
using Wide = std::vector<unsigned short>;

struct Document
{
    std::vector<std::uint8_t> data;      // PDFium reads from it as long as the document is open
    FPDF_DOCUMENT doc = nullptr;
    int number = -1;                     // the page that was used last stays open
    FPDF_PAGE page = nullptr;
    FPDF_TEXTPAGE text = nullptr;

    void leave()
    {
        if (text)
            pdfium().FPDFText_ClosePage(text);
        if (page)
            pdfium().FPDF_ClosePage(page);
        text = nullptr;
        page = nullptr;
        number = -1;
    }
    ~Document()
    {
        leave();
        if (doc)
            pdfium().FPDF_CloseDocument(doc);
    }
};
std::map<int, std::unique_ptr<Document>> documents;
int last = 0;

Document* find(double handle)
{
    if (!(handle >= 1 && handle < 2e9))
        return nullptr;
    const auto it = documents.find(static_cast<int>(handle));
    return it == documents.end() ? nullptr : it->second.get();
}

Document* find_page(double handle, double page)
{
    Document* d = find(handle);
    if (!d || !(page >= 0 && page < pdfium().FPDF_GetPageCount(d->doc)))
        return nullptr;
    const int n = static_cast<int>(page);
    if (d->number == n)
        return d;
    d->leave();
    d->page = pdfium().FPDF_LoadPage(d->doc, n);
    if (!d->page)
        return nullptr;
    d->number = n;
    return d;
}

bool with_text(Document* d)
{
    if (!d->text)
        d->text = pdfium().FPDFText_LoadPage(d->page);
    return d->text != nullptr;
}

void put(std::string& s, unsigned c)
{
    if (c < 0x80)
        s += static_cast<char>(c);
    else if (c < 0x800)
    {
        s += static_cast<char>(0xC0 | c >> 6);
        s += static_cast<char>(0x80 | (c & 63));
    }
    else if (c < 0x10000)
    {
        s += static_cast<char>(0xE0 | c >> 12);
        s += static_cast<char>(0x80 | (c >> 6 & 63));
        s += static_cast<char>(0x80 | (c & 63));
    }
    else
    {
        s += static_cast<char>(0xF0 | c >> 18);
        s += static_cast<char>(0x80 | (c >> 12 & 63));
        s += static_cast<char>(0x80 | (c >> 6 & 63));
        s += static_cast<char>(0x80 | (c & 63));
    }
}

// UTF-16 to UTF-8, up to the first 0. Lonely halves and signs that no text should have are left out
std::string narrow(const Wide& w)
{
    std::string s;
    for (std::size_t i = 0; i < w.size() && w[i]; i++)
    {
        unsigned c = w[i];
        if (c >= 0xD800 && c < 0xDC00 && i + 1 < w.size() && w[i + 1] >= 0xDC00 && w[i + 1] < 0xE000)
            c = 0x10000 + ((c - 0xD800) << 10) + (w[++i] - 0xDC00);
        else if (c >= 0xD800 && c < 0xE000)
            continue;
        if (c == '\r' || c == 0xFFFE || c == 0xFFFF || c == 2 || (c < 32 && c != '\n' && c != '\t'))
            continue;
        put(s, c);
    }
    return s;
}

Wide widen(const std::string& s)
{
    Wide w;
    for (std::size_t i = 0; i < s.size();)
    {
        const unsigned char a = static_cast<unsigned char>(s[i]);
        const int more = a >= 0xF0 ? 3 : a >= 0xE0 ? 2 : a >= 0xC0 ? 1 : 0;
        unsigned c = more == 3 ? a & 7u : more == 2 ? a & 15u : more == 1 ? a & 31u : a;
        i++;
        for (int k = 0; k < more && i < s.size(); k++, i++)
            c = c << 6 | (static_cast<unsigned char>(s[i]) & 63u);
        if (c > 0xFFFF)
        {
            c -= 0x10000;
            w.push_back(static_cast<unsigned short>(0xD800 + (c >> 10 & 1023)));
            w.push_back(static_cast<unsigned short>(0xDC00 + (c & 1023)));
        }
        else
            w.push_back(static_cast<unsigned short>(c));
    }
    w.push_back(0);
    return w;
}

std::string quoted(const std::string& s)
{
    std::string r = "\"";
    for (const char c : s)
    {
        if (c == '"' || c == '\\')
            r += '\\';
        if (c == '\n')
            r += "\\n";
        else if (static_cast<unsigned char>(c) < 32)
            r += ' ';
        else
            r += c;
    }
    return r + "\"";
}

std::string number(double v)
{
    char b[40];
    std::snprintf(b, sizeof b, "%.2f", std::isfinite(v) ? v : 0.0);
    // a comma instead of a point, when somebody has changed the language of the program
    for (char* p = b; *p; p++)
        if (*p == ',')
            *p = '.';
    return b;
}

// A rectangle of the page's own space as it is seen: "x, y, width, height" from the top left corner
std::string place(FPDF_PAGE page, double left, double top, double right, double bottom)
{
    const auto& f = pdfium();
    const double w = f.FPDF_GetPageWidthF(page), h = f.FPDF_GetPageHeightF(page);
    // the function has whole numbers only, so the page is made 100 times larger
    const int bw = static_cast<int>(std::lround(w * 100)), bh = static_cast<int>(std::lround(h * 100));
    int x1 = 0, y1 = 0, x2 = 0, y2 = 0;
    f.FPDF_PageToDevice(page, 0, 0, bw, bh, 0, left, top, &x1, &y1);
    f.FPDF_PageToDevice(page, 0, 0, bw, bh, 0, right, bottom, &x2, &y2);
    if (x1 > x2)
        std::swap(x1, x2);
    if (y1 > y2)
        std::swap(y1, y2);
    return number(x1 / 100.0) + "," + number(y1 / 100.0) + "," + number((x2 - x1) / 100.0) + "," + number((y2 - y1) / 100.0);
}

template <class F>
std::string wide_text(F get)      // get(buffer, bytes) -> bytes needed, with the 0 at the end
{
    const unsigned long n = get(nullptr, 0);
    if (n < 2 || n > 20000000)
        return {};
    Wide w(n / 2 + 1, 0);
    get(w.data(), n);
    return narrow(w);
}

std::string address(FPDF_DOCUMENT doc, FPDF_ACTION action)
{
    const auto& f = pdfium();
    const unsigned long n = f.FPDFAction_GetURIPath(doc, action, nullptr, 0);
    if (n < 2 || n > 1000000)
        return {};
    std::string s(n, '\0');
    f.FPDFAction_GetURIPath(doc, action, &s[0], n);
    s.resize(s.find('\0') == std::string::npos ? s.size() : s.find('\0'));
    // only letters that are sure to be good UTF-8
    std::string r;
    for (const char c : s)
        if (static_cast<unsigned char>(c) >= 32 && static_cast<unsigned char>(c) < 127)
            r += c;
    return r;
}

// Where a dest or an action leads: a page from 0, or -1
int target(FPDF_DOCUMENT doc, FPDF_DEST dest, FPDF_ACTION action)
{
    const auto& f = pdfium();
    if (!dest && action && f.FPDFAction_GetType(action) == PDFACTION_GOTO)
        dest = f.FPDFAction_GetDest(doc, action);
    return dest ? f.FPDFDest_GetDestPageIndex(doc, dest) : -1;
}
}

bool available() { return pdfium().ready; }

double open(const std::uint8_t* data, std::size_t bytes, const std::string& password)
{
    const auto& f = pdfium();
    if (!f.ready)
        return -1;
    if (!data || bytes < 8)
        return -2;
    auto d = std::make_unique<Document>();
    d->data.assign(data, data + bytes);
    d->doc = f.FPDF_LoadMemDocument64(d->data.data(), d->data.size(), password.empty() ? nullptr : password.c_str());
    if (!d->doc)
    {
        const unsigned long e = f.FPDF_GetLastError();
        return e == FPDF_ERR_PASSWORD ? -3 : e == FPDF_ERR_SECURITY ? -4 : e == FPDF_ERR_FORMAT || e == FPDF_ERR_FILE ? -2 : -5;
    }
    documents[++last] = std::move(d);
    return last;
}

bool close(double document)
{
    if (!find(document))
        return false;
    documents.erase(static_cast<int>(document));
    return true;
}

double pages(double document)
{
    const Document* d = find(document);
    return d ? pdfium().FPDF_GetPageCount(d->doc) : 0;
}

std::string size(double document, double page)
{
    const Document* d = find(document);
    FS_SIZEF s{};
    if (!d || !(page >= 0 && page < 2e9) || !pdfium().FPDF_GetPageSizeByIndexF(d->doc, static_cast<int>(page), &s))
        return {};
    return "[" + number(s.width) + "," + number(s.height) + "]";
}

bool render(double document, double page, double width, double height, double paper, std::uint8_t* out, std::size_t bytes)
{
    const auto& f = pdfium();
    if (!(width >= 1 && height >= 1 && width <= 16384 && height <= 16384) || !out)
        return false;
    const int w = static_cast<int>(width), h = static_cast<int>(height);
    if (bytes < static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4)
        return false;
    Document* d = find_page(document, page);
    if (!d)
        return false;
    FPDF_BITMAP b = f.FPDFBitmap_CreateEx(w, h, FPDFBitmap_BGRx, out, w * 4);
    if (!b)
        return false;
    // PDFium writes red first with FPDF_REVERSE_BYTE_ORDER, but fills in its own order: the paper is given the other way round
    const auto c = static_cast<unsigned>(paper) & 0xFFFFFFu;
    f.FPDFBitmap_FillRect(b, 0, 0, w, h, 0xFF000000u | c);
    f.FPDF_RenderPageBitmap(b, d->page, 0, 0, w, h, 0, FPDF_ANNOT | FPDF_REVERSE_BYTE_ORDER);
    f.FPDFBitmap_Destroy(b);
    for (std::size_t i = 3, n = static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4; i < n; i += 4)
        out[i] = 255;
    return true;
}

std::string text(double document, double page)
{
    Document* d = find_page(document, page);
    if (!d || !with_text(d))
        return {};
    const int n = pdfium().FPDFText_CountChars(d->text);
    if (n <= 0)
        return {};
    Wide w(static_cast<std::size_t>(n) * 2 + 2, 0);
    pdfium().FPDFText_GetText(d->text, 0, n, w.data());
    return narrow(w);
}

std::string search(double document, double page, const std::string& words, int flags)
{
    const auto& f = pdfium();
    Document* d = find_page(document, page);
    if (!d || words.empty() || !with_text(d))
        return "[]";
    const Wide w = widen(words);
    FPDF_SCHHANDLE s = f.FPDFText_FindStart(d->text, w.data(), static_cast<unsigned long>(flags & 3), 0);
    if (!s)
        return "[]";
    std::string r = "[";
    for (int hits = 0; hits < 100000 && f.FPDFText_FindNext(s); hits++)
    {
        const int n = f.FPDFText_CountRects(d->text, f.FPDFText_GetSchResultIndex(s), f.FPDFText_GetSchCount(s));
        r += hits ? ",[" : "[";
        for (int i = 0; i < n; i++)
        {
            double x1 = 0, y1 = 0, x2 = 0, y2 = 0;
            f.FPDFText_GetRect(d->text, i, &x1, &y1, &x2, &y2);
            r += (i ? "," : "") + place(d->page, x1, y1, x2, y2);
        }
        r += "]";
    }
    f.FPDFText_FindClose(s);
    return r + "]";
}

std::string links(double document, double page)
{
    const auto& f = pdfium();
    Document* d = find_page(document, page);
    if (!d)
        return "[]";
    std::string r = "[";
    int at = 0;
    FPDF_LINK link = nullptr;
    for (int i = 0; i < 100000 && f.FPDFLink_Enumerate(d->page, &at, &link); i++)
    {
        FS_RECTF b{};
        if (!link || !f.FPDFLink_GetAnnotRect(link, &b))
            continue;
        const FPDF_ACTION action = f.FPDFLink_GetAction(link);
        const int to = target(d->doc, f.FPDFLink_GetDest(d->doc, link), action);
        const std::string web = to < 0 && action ? address(d->doc, action) : std::string();
        if (to < 0 && web.empty())
            continue;
        r += (r.size() > 1 ? ",[" : "[") + place(d->page, b.left, b.top, b.right, b.bottom) + "," + (to >= 0 ? std::to_string(to) : quoted(web)) + "]";
    }
    return r + "]";
}

std::string marks(double document)
{
    const auto& f = pdfium();
    Document* d = find(document);
    if (!d)
        return "[]";
    std::string r = "[";
    std::set<FPDF_BOOKMARK> seen;                    // damaged files can go in circles
    const std::function<void(FPDF_BOOKMARK, int)> walk = [&](FPDF_BOOKMARK m, int level) {
        for (; m && seen.size() < 20000 && seen.insert(m).second; m = f.FPDFBookmark_GetNextSibling(d->doc, m))
        {
            const std::string title = wide_text([&](void* p, unsigned long n) { return f.FPDFBookmark_GetTitle(m, p, n); });
            const int to = target(d->doc, f.FPDFBookmark_GetDest(d->doc, m), f.FPDFBookmark_GetAction(m));
            r += (r.size() > 1 ? ",[" : "[") + std::to_string(level) + "," + quoted(title) + "," + std::to_string(to) + "]";
            if (level < 31)
                walk(f.FPDFBookmark_GetFirstChild(d->doc, m), level + 1);
        }
    };
    walk(f.FPDFBookmark_GetFirstChild(d->doc, nullptr), 0);
    return r + "]";
}

std::string info(double document)
{
    Document* d = find(document);
    if (!d)
        return "{}";
    static const char* const names[][2] = {{"title", "Title"}, {"author", "Author"}, {"subject", "Subject"}, {"keywords", "Keywords"}, {"creator", "Creator"}, {"producer", "Producer"}};
    std::string r = "{";
    for (const auto& n : names)
        r += (r.size() > 1 ? ",\"" : "\"") + std::string(n[0]) + "\":" + quoted(wide_text([&](void* p, unsigned long k) { return pdfium().FPDF_GetMetaText(d->doc, n[1], p, k); }));
    return r + "}";
}

void end()
{
    documents.clear();
    pdfium_end();
}
}
