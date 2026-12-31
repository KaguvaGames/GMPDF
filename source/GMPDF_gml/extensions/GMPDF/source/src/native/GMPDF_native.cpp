// GMPDF's reader: the GML functions (declared from spec.gmidl in code_gen/native). The work is in src/core/reader.cpp.
#include "GMPDF_native.h"

#include "pdfium_table.h"
#include "reader.h"

#include <algorithm>
#include <cstdint>

using gm::wire::GMBuffer;

namespace
{
// Nothing may leave an extension as an exception: the game would close
template <class R, class F>
R safe(R otherwise, F work)
{
    try
    {
        return work();
    }
    catch (...)
    {
        return otherwise;
    }
}

std::size_t inside(const GMBuffer& b, double bytes)
{
    return bytes > 0 ? static_cast<std::size_t>(std::min(bytes, static_cast<double>(b.length()))) : 0;
}
}

std::string __pdf_native_version() { return __pdf_native_state() > 0 ? "8244" : ""; }

double __pdf_native_start(std::string_view) { return __pdf_native_state(); }

double __pdf_native_state()
{
    return safe(-1.0, [] { return gmpdf::available() ? 2.0 : -1.0; });
}

double __pdf_native_open(GMBuffer file, double bytes, std::string_view password)
{
    return safe(-5.0, [&] { return gmpdf::open(reinterpret_cast<const std::uint8_t*>(file.data()), inside(file, bytes), std::string(password)); });
}

double __pdf_native_close(double document)
{
    return safe(0.0, [&] { return gmpdf::close(document) ? 1.0 : 0.0; });
}

double __pdf_native_pages(double document)
{
    return safe(0.0, [&] { return gmpdf::pages(document); });
}

std::string __pdf_native_size(double document, double page)
{
    return safe(std::string(), [&] { return gmpdf::size(document, page); });
}

double __pdf_native_render(double document, double page, double width, double height, double paper, GMBuffer pixels, double bytes)
{
    return safe(0.0, [&] { return gmpdf::render(document, page, width, height, paper, reinterpret_cast<std::uint8_t*>(pixels.data()), inside(pixels, bytes)) ? 1.0 : 0.0; });
}

std::string __pdf_native_text(double document, double page)
{
    return safe(std::string(), [&] { return gmpdf::text(document, page); });
}

std::string __pdf_native_search(double document, double page, std::string_view words, double flags)
{
    return safe(std::string("[]"), [&] { return gmpdf::search(document, page, std::string(words), flags >= 0 && flags < 4 ? static_cast<int>(flags) : 0); });
}

std::string __pdf_native_links(double document, double page)
{
    return safe(std::string("[]"), [&] { return gmpdf::links(document, page); });
}

std::string __pdf_native_marks(double document)
{
    return safe(std::string("[]"), [&] { return gmpdf::marks(document); });
}

std::string __pdf_native_info(double document)
{
    return safe(std::string("{}"), [&] { return gmpdf::info(document); });
}

void __pdf_native_end() { gmpdf::end(); }
