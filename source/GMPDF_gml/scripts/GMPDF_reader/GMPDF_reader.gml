// GMPDF: shows PDF files that are there already, with PDFium, the reader of Chrome. Only these functions need the extension;
// making PDF files is pure GML. Pages count from 1 and places are in points from the top left corner, as in the rest of GMPDF.

// ------------------------------------------------------------------ opening

/// @func pdf_reader_start([folder])
/// @desc Gets the reader ready. Only browsers need a moment for it: they fetch PDFium (2.7 MB packed), so call this when a book may soon be opened. Everywhere else it is ready at once.
/// @param {String} [folder] The folder of the included files with pdfium.js and pdfium.wasm, or its address on the web. "pdfium" when left out.
/// @returns {String} what pdf_reader_state gives
function pdf_reader_start(_folder = "pdfium") {
	if (!extension_exists("GMPDF")) return pdf_reader_state();
	// where a browser finds included files: beside the game's script
	if (os_browser != browser_not_a_browser && string_pos("://", string(_folder)) == 0) _folder = "html5game/" + string(_folder);
	__pdf_native_start(string(_folder));
	return pdf_reader_state();
}

/// @func pdf_reader_state()
/// @desc Can PDF files be opened now? "ready": yes. "off": call pdf_reader_start first (browsers only). "loading": wait. "missing": this game has no reader, for example because its library was left out.
/// @returns {String}
function pdf_reader_state() {
	if (!extension_exists("GMPDF")) return "missing";
	switch (__pdf_native_state()) {
		case 2: return "ready";
		case 1: return "loading";
		case 0: return "off";
	}
	return "missing";
}

/// @func pdf_open(file, [password])
/// @desc Opens a PDF file to show it. Close it with pdf_close when you are done.
/// @param {String,Id.Buffer} file The name of the file, or a buffer with it.
/// @param {String} [password] For files that need one.
/// @returns {Struct} the book, or undefined: see pdf_error
function pdf_open(_file, _password = "") {
	var _state = pdf_reader_state();
	if (_state != "ready") return __pdf_none("pdf_open: the reader is " + _state + (_state == "missing" ? "" : ", call pdf_reader_start and wait for \"ready\""));
	var _own = is_string(_file), _b = _file;
	if (_own) {
		if (_file == "" || !file_exists(_file)) return __pdf_none("pdf_open: there is no file " + _file);
		_b = buffer_load(_file);
	}
	if ((!is_numeric(_b) && !is_handle(_b)) || !buffer_exists(_b)) return __pdf_none("pdf_open: give the name of a file or a buffer");
	var _h = __pdf_native_open(_b, buffer_get_size(_b), string(_password));
	if (_own) buffer_delete(_b);
	if (_h > 0) return new __PdfBook(_h);
	switch (_h) {
		case -2: return __pdf_none("pdf_open: this isn't a PDF file, or it is damaged");
		case -3: return __pdf_none("pdf_open: the file needs a password" + (string(_password) == "" ? "" : ", and this isn't it"));
		case -4: return __pdf_none("pdf_open: the file has a protection that PDFium doesn't know");
	}
	return __pdf_none("pdf_open: PDFium can't open the file");
}

/// An open file
function __PdfBook(_handle) constructor {
	handle = _handle;
	count = __pdf_native_pages(_handle);
	sizes = {};
	static toString = function() { return handle > 0 ? "a PDF of " + string(count) + " pages" : "a closed PDF"; };
}

/// Is it an open book, and is there such a page? _page undefined: any
function __pdf_book(_book, _who, _page = undefined) {
	if (!is_struct(_book) || !is_instanceof(_book, __PdfBook)) return __pdf_no(_who + ": this isn't a book of pdf_open");
	if (_book.handle <= 0) return __pdf_no(_who + ": this book is closed");
	if (_page != undefined && (!is_numeric(_page) || is_nan(_page) || _page < 1 || _page > _book.count || _page != floor(_page))) return __pdf_no(_who + ": there is no page " + string(_page));
	return true;
}

/// JSON of the reader, which is ours: only a missing answer has to be caught
function __pdf_json(_text, _otherwise) {
	if (!is_string(_text) || _text == "") return _otherwise;
	return json_parse(_text);
}

function __pdf_book_size(_book, _page) {
	var _k = string(_page), _s = _book.sizes[$ _k];
	if (_s == undefined) {
		_s = __pdf_json(__pdf_native_size(_book.handle, _page - 1), [0, 0]);
		_book.sizes[$ _k] = _s;
	}
	return _s;
}

/// @func pdf_close(book)
/// @desc Closes a file that pdf_open opened, and frees its memory. Sprites made from it stay.
/// @param {Struct} book The book.
/// @returns {Bool} was it open?
function pdf_close(_book) {
	if (!__pdf_book(_book, "pdf_close")) return false;
	__pdf_native_close(_book.handle);
	_book.handle = 0;
	_book.count = 0;
	return true;
}

/// @func pdf_book_pages(book)
/// @desc How many pages the book has.
/// @param {Struct} book The book.
/// @returns {Real}
function pdf_book_pages(_book) { return __pdf_book(_book, "pdf_book_pages") ? _book.count : 0; }

/// @func pdf_book_width(book, page)
/// @desc The width of a page in points, as it is seen (pages can be turned).
/// @param {Struct} book The book.
/// @param {Real} page Its number, from 1.
/// @returns {Real}
function pdf_book_width(_book, _page) { return __pdf_book(_book, "pdf_book_width", _page) ? __pdf_book_size(_book, _page)[0] : 0; }

/// @func pdf_book_height(book, page)
/// @desc The height of a page in points, as it is seen.
/// @param {Struct} book The book.
/// @param {Real} page Its number, from 1.
/// @returns {Real}
function pdf_book_height(_book, _page) { return __pdf_book(_book, "pdf_book_height", _page) ? __pdf_book_size(_book, _page)[1] : 0; }

/// @func pdf_book_info(book)
/// @desc What the file says about itself.
/// @param {Struct} book The book.
/// @returns {Struct} { title, author, subject, keywords, creator, producer }, all texts; "" for what isn't there
function pdf_book_info(_book) {
	var _none = { title: "", author: "", subject: "", keywords: "", creator: "", producer: "" };
	return __pdf_book(_book, "pdf_book_info") ? __pdf_json(__pdf_native_info(_book.handle), _none) : _none;
}

/// The size of a picture in pixels, [width, height], or undefined
function __pdf_book_fit(_book, _page, _width, _height, _who) {
	if (!is_numeric(_width) || !is_numeric(_height) || is_nan(_width) || is_nan(_height)) {
		__pdf_no(_who + ": width and height must be numbers");
		return undefined;
	}
	var _s = __pdf_book_size(_book, _page), _w = round(_width), _h = round(_height);
	if (_s[0] <= 0 || _s[1] <= 0) {
		__pdf_no(_who + ": the page can't be read");
		return undefined;
	}
	if (_w <= 0 && _h <= 0) _w = round(_s[0]);
	if (_h <= 0) _h = max(1, round(_w * _s[1] / _s[0]));
	if (_w <= 0) _w = max(1, round(_h * _s[0] / _s[1]));
	if (_w > 8192 || _h > 8192) {
		__pdf_no(_who + ": a picture can have 8192 pixels each way at most");
		return undefined;
	}
	return [_w, _h];
}

// ------------------------------------------------------------------ pages as pictures

/// @func pdf_book_buffer(book, page, width, [height], [paper])
/// @desc Draws a page into a new buffer: 4 bytes for each pixel (red, green, blue, 255), row by row. For work without a screen; pdf_book_sprite and pdf_book_surface are easier.
/// @param {Struct} book The book.
/// @param {Real} page Its number, from 1.
/// @param {Real} width The width in pixels. 0: from the height.
/// @param {Real} [height] The height in pixels. 0 or left out: from the width, so that nothing is stretched.
/// @param {Constant.Color} [paper] The colour behind the page, white when left out.
/// @returns {Id.Buffer} a buffer that you delete, or -1
function pdf_book_buffer(_book, _page, _width, _height = 0, _paper = c_white) {
	if (!__pdf_book(_book, "pdf_book_buffer", _page)) return -1;
	var _s = __pdf_book_fit(_book, _page, _width, _height, "pdf_book_buffer");
	return _s == undefined ? -1 : __pdf_book_paint(_book, _page, _s, _paper);
}

function __pdf_book_paint(_book, _page, _s, _paper) {
	var _n = _s[0] * _s[1] * 4, _b = buffer_create(_n, buffer_fixed, 1);
	// the last byte is written from here, so that the buffer counts as full on every platform
	buffer_poke(_b, _n - 1, buffer_u8, 255);
	if (__pdf_native_render(_book.handle, _page - 1, _s[0], _s[1], is_numeric(_paper) ? _paper & 0xFFFFFF : c_white, _b, _n) == 1) return _b;
	buffer_delete(_b);
	return __pdf_no("the page can't be drawn", -1);
}

/// @func pdf_book_surface(book, page, width, [height], [paper], [surface])
/// @desc Draws a page onto a surface. As sharp as you ask for: a page 2000 pixels wide shows letters that a page 600 pixels wide can't.
/// @param {Struct} book The book.
/// @param {Real} page Its number, from 1.
/// @param {Real} width The width in pixels. 0: from the height.
/// @param {Real} [height] The height in pixels. 0 or left out: from the width.
/// @param {Constant.Color} [paper] The colour behind the page, white when left out.
/// @param {Id.Surface} [surface] A surface to use again. It is made new when it is gone or has another size.
/// @returns {Id.Surface} a surface that you free, or -1
function pdf_book_surface(_book, _page, _width, _height = 0, _paper = c_white, _surface = -1) {
	if (!__pdf_book(_book, "pdf_book_surface", _page)) return -1;
	var _s = __pdf_book_fit(_book, _page, _width, _height, "pdf_book_surface");
	if (_s == undefined) return -1;
	var _b = __pdf_book_paint(_book, _page, _s, _paper);
	if (_b < 0) return -1;
	if (surface_exists(_surface) && (surface_get_width(_surface) != _s[0] || surface_get_height(_surface) != _s[1])) surface_free(_surface);
	if (!surface_exists(_surface)) _surface = surface_create(_s[0], _s[1]);
	buffer_set_surface(_b, _surface, 0);
	buffer_delete(_b);
	return _surface;
}

/// @func pdf_book_sprite(book, page, width, [height], [paper], [xorigin], [yorigin])
/// @desc Draws a page into a new sprite, which stays when a surface would be lost.
/// @param {Struct} book The book.
/// @param {Real} page Its number, from 1.
/// @param {Real} width The width in pixels. 0: from the height.
/// @param {Real} [height] The height in pixels. 0 or left out: from the width.
/// @param {Constant.Color} [paper] The colour behind the page, white when left out.
/// @param {Real} [xorigin] The origin of the sprite.
/// @param {Real} [yorigin] The origin of the sprite.
/// @returns {Asset.GMSprite} a sprite that you delete, or -1
function pdf_book_sprite(_book, _page, _width, _height = 0, _paper = c_white, _xorigin = 0, _yorigin = 0) {
	var _s = pdf_book_surface(_book, _page, _width, _height, _paper);
	if (_s == -1) return -1;
	var _r = sprite_create_from_surface(_s, 0, 0, surface_get_width(_s), surface_get_height(_s), false, false, _xorigin, _yorigin);
	surface_free(_s);
	return _r;
}

// ------------------------------------------------------------------ texts, search, links

/// @func pdf_book_text(book, page)
/// @desc The text of a page, with line breaks, in the order of the file. "" for pages that are only a picture.
/// @param {Struct} book The book.
/// @param {Real} page Its number, from 1.
/// @returns {String}
function pdf_book_text(_book, _page) { return __pdf_book(_book, "pdf_book_text", _page) ? __pdf_native_text(_book.handle, _page - 1) : ""; }

/// @func pdf_book_search(book, words, [from], [to], [exact], [whole])
/// @desc Finds words. Search page by page in a long book, so that the game doesn't stop.
/// @param {Struct} book The book.
/// @param {String} words What to look for.
/// @param {Real} [from] The first page, 1 when left out.
/// @param {Real} [to] The last page, the last one of the book when left out.
/// @param {Bool} [exact] Do capital letters count?
/// @param {Bool} [whole] Whole words only?
/// @returns {Array<Struct>} for each hit { page, x, y, width, height, boxes }: the place of its first box in points, and all boxes as [x, y, width, height] (more than one when it goes over a line's end)
function pdf_book_search(_book, _words, _from = 1, _to = undefined, _exact = false, _whole = false) {
	if (!__pdf_book(_book, "pdf_book_search", _from)) return [];
	if (_to == undefined) _to = _book.count;
	if (!is_numeric(_to) || !is_string(_words) || _words == "") return __pdf_no("pdf_book_search: give words to look for, and pages as numbers", []);
	var _r = [], _flags = (_exact ? 1 : 0) + (_whole ? 2 : 0);
	for (var _p = _from; _p <= min(_to, _book.count); _p++) {
		var _hits = __pdf_json(__pdf_native_search(_book.handle, _p - 1, _words, _flags), []);
		for (var i = 0; i < array_length(_hits); i++) {
			var _h = _hits[i], _boxes = [];
			for (var k = 0; k + 3 < array_length(_h); k += 4) array_push(_boxes, [_h[k], _h[k + 1], _h[k + 2], _h[k + 3]]);
			if (array_length(_boxes) == 0) continue;
			array_push(_r, { page: _p, x: _h[0], y: _h[1], width: _h[2], height: _h[3], boxes: _boxes });
		}
	}
	return _r;
}

/// @func pdf_book_links(book, page)
/// @desc The places of a page that lead somewhere.
/// @param {Struct} book The book.
/// @param {Real} page Its number, from 1.
/// @returns {Array<Struct>} { x, y, width, height, page, url }: page is 0 for a link to the web, url is "" for a link inside the book
function pdf_book_links(_book, _page) {
	if (!__pdf_book(_book, "pdf_book_links", _page)) return [];
	var _l = __pdf_json(__pdf_native_links(_book.handle, _page - 1), []), _r = [];
	for (var i = 0; i < array_length(_l); i++) {
		var _a = _l[i], _web = is_string(_a[4]);
		array_push(_r, { x: _a[0], y: _a[1], width: _a[2], height: _a[3], page: _web ? 0 : _a[4] + 1, url: _web ? _a[4] : "" });
	}
	return _r;
}

/// @func pdf_book_bookmarks(book)
/// @desc The table of contents that readers show beside the pages.
/// @param {Struct} book The book.
/// @returns {Array<Struct>} { title, page, level } in order; level 0 is a chapter, 1 a part of it, and so on; page is 0 when it leads nowhere
function pdf_book_bookmarks(_book) {
	if (!__pdf_book(_book, "pdf_book_bookmarks")) return [];
	var _l = __pdf_json(__pdf_native_marks(_book.handle), []), _r = [];
	for (var i = 0; i < array_length(_l); i++) array_push(_r, { title: _l[i][1], page: _l[i][2] + 1, level: _l[i][0] });
	return _r;
}
