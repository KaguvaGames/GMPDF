// GMPDF's reader in the browser: the same functions as src/core/reader.cpp, through PDFium's own WebAssembly build.
// pdfium.js and pdfium.wasm are included files of the game (folder "pdfium"). They are fetched when the game first asks for the
// reader (pdf_reader_start, or the first pdf_open), never before: a game that only makes PDF files doesn't download them.
(function () {
    'use strict';
    var state = 0;            // 0 nothing yet, 1 on its way, 2 ready, -1 failed
    var P = null;             // PDFium's module
    var docs = {}, last = 0;
    var enc = new TextEncoder(), dec = new TextDecoder(), wide = new TextDecoder('utf-16le');
    var api = {};

    function bytes_of(b) {    // a GameMaker buffer's memory, given by buffer_get_address
        return b instanceof ArrayBuffer ? new Uint8Array(b) : b && b.buffer instanceof ArrayBuffer ? new Uint8Array(b.buffer, b.byteOffset || 0, b.byteLength) : null;
    }
    function with_memory(n, work) {
        var p = P._malloc(Math.max(8, n));
        if (!p) return undefined;
        try { return work(p); } finally { P._free(p); }
    }
    function find(h) { return state === 2 && docs[h] || null; }
    function leave(d) {
        if (d.text) P._FPDFText_ClosePage(d.text);
        if (d.page) P._FPDF_ClosePage(d.page);
        d.text = d.page = 0; d.number = -1;
    }
    function find_page(h, n) {
        var d = find(h);
        n = Math.floor(n);
        if (!d || !(n >= 0 && n < P._FPDF_GetPageCount(d.doc))) return null;
        if (d.number === n) return d;
        leave(d);
        d.page = P._FPDF_LoadPage(d.doc, n);
        if (!d.page) return null;
        d.number = n;
        return d;
    }
    function with_text(d) { return d.text || (d.text = P._FPDFText_LoadPage(d.page)); }
    function clean(s) {       // the same letters as the native reader
        var z = s.indexOf('\0');
        if (z >= 0) s = s.slice(0, z);
        return s.replace(/[\uD800-\uDBFF](?![\uDC00-\uDFFF])/g, '').replace(/(^|[^\uD800-\uDBFF])[\uDC00-\uDFFF]/g, '$1').replace(/[\x00-\x08\x0B-\x1F\uFFFE\uFFFF]/g, '');
    }
    function number(v) { return isFinite(v) ? Math.round(v * 100) / 100 : 0; }
    function place(page, l, t, r, b) {
        var w = Math.round(P._FPDF_GetPageWidthF(page) * 100), h = Math.round(P._FPDF_GetPageHeightF(page) * 100);
        return with_memory(16, function (p) {
            var i = p >> 2;
            P._FPDF_PageToDevice(page, 0, 0, w, h, 0, l, t, p, p + 4);
            P._FPDF_PageToDevice(page, 0, 0, w, h, 0, r, b, p + 8, p + 12);
            var a = [P.HEAP32[i], P.HEAP32[i + 1], P.HEAP32[i + 2], P.HEAP32[i + 3]];
            var x = Math.min(a[0], a[2]), y = Math.min(a[1], a[3]);
            return [number(x / 100), number(y / 100), number(Math.abs(a[2] - a[0]) / 100), number(Math.abs(a[3] - a[1]) / 100)];
        });
    }
    function wide_text(get) {
        var n = get(0, 0);
        if (n < 2 || n > 20000000) return '';
        return with_memory(n + 2, function (p) { get(p, n); return clean(wide.decode(P.HEAPU8.slice(p, p + (n & ~1)))); });
    }
    function target(doc, dest, action) {
        if (!dest && action && P._FPDFAction_GetType(action) === 1) dest = P._FPDFAction_GetDest(doc, action);
        return dest ? P._FPDFDest_GetDestPageIndex(doc, dest) : -1;
    }

    // starts the download; the folder is where the included files are
    api.__pdf_native_start = function (folder) {
        if (state > 0) return state;
        if (typeof WebAssembly === 'undefined') { state = -1; return state; }
        state = 1;
        var at = new URL(String(folder).replace(/\/?$/, '/'), document.baseURI).href;
        var own = { locateFile: function (f) { return at + f; } };
        var broken = function (e) {
            if (state !== 1) return;
            state = -1;
            console.error('GMPDF: the PDF reader did not start: ' + (e && e.message || e));
        };
        own.onAbort = broken;
        own.onRuntimeInitialized = function () {
            P = own;
            P._FPDF_InitLibrary();
            state = 2;
        };
        // a script element and not eval: some sites forbid code made from text
        var tag = document.createElement('script');
        tag.src = at + 'pdfium.js';
        tag.onload = function () { try { window.GMPDF_pdfium(own); } catch (e) { broken(e); } };
        tag.onerror = function () { broken('no ' + tag.src); };
        document.head.appendChild(tag);
        return state;
    };
    api.__pdf_native_state = function () { return state; };

    api.__pdf_native_version = function () { return state === 2 ? '8244' : ''; };
    api.__pdf_native_open = function (b, n, password) {
        if (state !== 2) return -1;
        var u = bytes_of(b);
        n = Math.min(Math.floor(n), u ? u.length : 0);
        if (!(n >= 8)) return -2;
        var p = P._malloc(n);
        if (!p) return -5;
        P.HEAPU8.set(u.subarray(0, n), p);
        var word = enc.encode(String(password));
        var doc = with_memory(word.length + 1, function (q) {
            P.HEAPU8.set(word, q);
            P.HEAPU8[q + word.length] = 0;
            return P._FPDF_LoadMemDocument(p, n, word.length ? q : 0);
        });
        if (!doc) {
            var e = P._FPDF_GetLastError();
            P._free(p);
            return e === 4 ? -3 : e === 5 ? -4 : e === 3 || e === 2 ? -2 : -5;
        }
        docs[++last] = { doc: doc, data: p, number: -1, page: 0, text: 0 };
        return last;
    };
    api.__pdf_native_close = function (h) {
        var d = find(h);
        if (!d) return 0;
        leave(d);
        P._FPDF_CloseDocument(d.doc);
        P._free(d.data);
        delete docs[h];
        return 1;
    };
    api.__pdf_native_pages = function (h) { var d = find(h); return d ? P._FPDF_GetPageCount(d.doc) : 0; };
    api.__pdf_native_size = function (h, n) {
        var d = find(h);
        if (!d || !(n >= 0 && n < 2e9)) return '';
        return with_memory(8, function (p) {
            return P._FPDF_GetPageSizeByIndexF(d.doc, Math.floor(n), p) ? JSON.stringify([number(P.HEAPF32[p >> 2]), number(P.HEAPF32[(p >> 2) + 1])]) : '';
        });
    };
    api.__pdf_native_render = function (h, n, w, t, paper, b, have) {
        w = Math.floor(w); t = Math.floor(t);
        var out = bytes_of(b), size = w * t * 4;
        if (!(w >= 1 && t >= 1 && w <= 16384 && t <= 16384) || !out || Math.min(have, out.length) < size) return 0;
        var d = find_page(h, n);
        if (!d) return 0;
        return with_memory(size, function (p) {
            var m = P._FPDFBitmap_CreateEx(w, t, 3, p, w * 4);
            if (!m) return 0;
            P._FPDFBitmap_FillRect(m, 0, 0, w, t, (0xFF000000 | (paper & 0xFFFFFF)) >>> 0);
            P._FPDF_RenderPageBitmap(m, d.page, 0, 0, w, t, 0, 0x11);
            P._FPDFBitmap_Destroy(m);
            for (var i = p + 3, z = p + size, heap = P.HEAPU8; i < z; i += 4) heap[i] = 255;
            out.set(P.HEAPU8.subarray(p, p + size));
            return 1;
        }) || 0;
    };
    api.__pdf_native_text = function (h, n) {
        var d = find_page(h, n);
        if (!d || !with_text(d)) return '';
        var c = P._FPDFText_CountChars(d.text);
        if (c <= 0) return '';
        return with_memory(c * 4 + 4, function (p) {
            P.HEAPU8.fill(0, p, p + c * 4 + 4);
            P._FPDFText_GetText(d.text, 0, c, p);
            return clean(wide.decode(P.HEAPU8.slice(p, p + c * 4 + 4)));
        });
    };
    api.__pdf_native_search = function (h, n, words, flags) {
        var d = find_page(h, n);
        words = String(words);
        if (!d || !words || !with_text(d)) return '[]';
        var found = [];
        with_memory(words.length * 2 + 2, function (p) {
            for (var i = 0; i < words.length; i++) P.HEAPU16[(p >> 1) + i] = words.charCodeAt(i);
            P.HEAPU16[(p >> 1) + words.length] = 0;
            var s = P._FPDFText_FindStart(d.text, p, flags >= 0 && flags < 4 ? flags & 3 : 0, 0);
            if (!s) return;
            for (var k = 0; k < 100000 && P._FPDFText_FindNext(s); k++) {
                var rects = P._FPDFText_CountRects(d.text, P._FPDFText_GetSchResultIndex(s), P._FPDFText_GetSchCount(s)), hit = [];
                for (var r = 0; r < rects; r++) hit = hit.concat(with_memory(32, function (q) {
                    P._FPDFText_GetRect(d.text, r, q, q + 8, q + 16, q + 24);
                    var f = P.HEAPF64, o = q >> 3;
                    return place(d.page, f[o], f[o + 1], f[o + 2], f[o + 3]);
                }));
                found.push(hit);
            }
            P._FPDFText_FindClose(s);
        });
        return JSON.stringify(found);
    };
    api.__pdf_native_links = function (h, n) {
        var d = find_page(h, n), list = [];
        if (!d) return '[]';
        with_memory(32, function (p) {
            P.HEAP32[p >> 2] = 0;
            for (var i = 0; i < 100000 && P._FPDFLink_Enumerate(d.page, p, p + 4); i++) {
                var link = P.HEAP32[(p >> 2) + 1];
                if (!link || !P._FPDFLink_GetAnnotRect(link, p + 8)) continue;
                var f = P.HEAPF32, o = (p + 8) >> 2, box = [f[o], f[o + 1], f[o + 2], f[o + 3]];
                var action = P._FPDFLink_GetAction(link), to = target(d.doc, P._FPDFLink_GetDest(d.doc, link), action), web = '';
                if (to < 0 && action) {
                    var c = P._FPDFAction_GetURIPath(d.doc, action, 0, 0);
                    if (c >= 2 && c <= 1000000) web = with_memory(c, function (q) {
                        P._FPDFAction_GetURIPath(d.doc, action, q, c);
                        return dec.decode(P.HEAPU8.slice(q, q + c)).split('\0')[0].replace(/[^\x20-\x7E]/g, '');
                    });
                }
                if (to < 0 && !web) continue;
                list.push(place(d.page, box[0], box[1], box[2], box[3]).concat([to >= 0 ? to : web]));
            }
        });
        return JSON.stringify(list);
    };
    api.__pdf_native_marks = function (h) {
        var d = find(h), list = [], seen = {}, count = 0;
        if (!d) return '[]';
        (function walk(m, level) {
            for (; m && !seen[m] && count < 20000; m = P._FPDFBookmark_GetNextSibling(d.doc, m)) {
                seen[m] = 1; count++;
                list.push([level, wide_text(function (p, n) { return P._FPDFBookmark_GetTitle(m, p, n); }), target(d.doc, P._FPDFBookmark_GetDest(d.doc, m), P._FPDFBookmark_GetAction(m))]);
                if (level < 31) walk(P._FPDFBookmark_GetFirstChild(d.doc, m), level + 1);
            }
        })(P._FPDFBookmark_GetFirstChild(d.doc, 0), 0);
        return JSON.stringify(list);
    };
    api.__pdf_native_info = function (h) {
        var d = find(h), r = {};
        if (!d) return '{}';
        ['Title', 'Author', 'Subject', 'Keywords', 'Creator', 'Producer'].forEach(function (k) {
            r[k.toLowerCase()] = with_memory(16, function (q) {
                for (var i = 0; i <= k.length; i++) P.HEAPU8[q + i] = i < k.length ? k.charCodeAt(i) : 0;
                return wide_text(function (p, n) { return P._FPDF_GetMetaText(d.doc, q, p, n); });
            });
        });
        return JSON.stringify(r);
    };
    api.__pdf_native_end = function () { for (var h in docs) api.__pdf_native_close(+h); return 1; };

    // ----- extgen's plumbing: buffers wait in a line, all else comes in one block of bytes
    var queued = [];
    api.GMPDF_queue_buffer = function (b) { queued.push(b); return 1; };
    function packed(work, numbers) {
        return function (args) {
            var u = bytes_of(args), v = new DataView(u.buffer, u.byteOffset, u.byteLength), list = [], at = 0;
            for (; list.length < numbers; at += 8) list.push(v.getFloat64(at, true));
            var b = queued.shift();
            queued = [];
            return work(b, list, function () { var n = v.getUint32(at, true); return dec.decode(u.slice(at + 4, at + 4 + n)); });
        };
    }
    var open = api.__pdf_native_open, render = api.__pdf_native_render;
    api.__pdf_native_open = packed(function (b, l, text) { return open(b, l[0], text()); }, 1);
    api.__pdf_native_render = packed(function (b, l) { return render(l[0], l[1], l[2], l[3], l[4], b, l[5]); }, 6);

    // No JavaScript error may stop the game
    window.GMPDF_web = function (name, args) {
        try { return api[name].apply(api, args); }
        catch (e) {
            console.error('GMPDF: ' + name + ': ' + (e && e.message || e));
            return /version|size|text$/.test(name) ? '' : /search|links|marks/.test(name) ? '[]' : /info/.test(name) ? '{}' : 0;
        }
    };
})();

function __EXT_NATIVE____pdf_native_version() { return GMPDF_web('__pdf_native_version', arguments); }
function __EXT_NATIVE____pdf_native_start() { return GMPDF_web('__pdf_native_start', arguments); }
function __EXT_NATIVE____pdf_native_state() { return GMPDF_web('__pdf_native_state', arguments); }
function __EXT_NATIVE____pdf_native_open() { return GMPDF_web('__pdf_native_open', arguments); }
function __EXT_NATIVE____pdf_native_close() { return GMPDF_web('__pdf_native_close', arguments); }
function __EXT_NATIVE____pdf_native_pages() { return GMPDF_web('__pdf_native_pages', arguments); }
function __EXT_NATIVE____pdf_native_size() { return GMPDF_web('__pdf_native_size', arguments); }
function __EXT_NATIVE____pdf_native_render() { return GMPDF_web('__pdf_native_render', arguments); }
function __EXT_NATIVE____pdf_native_text() { return GMPDF_web('__pdf_native_text', arguments); }
function __EXT_NATIVE____pdf_native_search() { return GMPDF_web('__pdf_native_search', arguments); }
function __EXT_NATIVE____pdf_native_links() { return GMPDF_web('__pdf_native_links', arguments); }
function __EXT_NATIVE____pdf_native_marks() { return GMPDF_web('__pdf_native_marks', arguments); }
function __EXT_NATIVE____pdf_native_info() { return GMPDF_web('__pdf_native_info', arguments); }
function __EXT_NATIVE____pdf_native_end() { return GMPDF_web('__pdf_native_end', arguments); }
function __EXT_NATIVE__GMPDF_queue_buffer() { return GMPDF_web('GMPDF_queue_buffer', arguments); }
