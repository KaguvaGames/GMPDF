// GMPDF: makes PDF files in pure GML. Public functions; every other script of this folder is behind them.
// Places are in points (1/72 inch) from the top left corner of the page, as on a screen. Pages count from 1.

#macro PDF_VERSION "1.0.0"
#macro PDF_JUSTIFY 3            // for pdf_align: both edges straight

// ------------------------------------------------------------------ errors

/// @func pdf_error()
/// @desc Why the last call didn't work, or "" when nothing went wrong yet. Calling it clears it.
/// @returns {String}
function pdf_error() {
	var _t = __pdf_note();
	__pdf_note("");
	return _t;
}

function __pdf_note(_text = undefined) {
	static _last = "";
	if (_text != undefined) _last = _text;
	return _last;
}

/// Says what is wrong and gives _result, so that a check is one line
function __pdf_no(_text, _result = false) {
	__pdf_note(_text);
	return _result;
}

/// The same with the answer undefined (an argument that is undefined would become its default)
function __pdf_none(_text) {
	__pdf_note(_text);
	return undefined;
}

/// Is it a document that is being made, with a page to draw on?
function __pdf_is(_doc, _who, _page = true) {
	if (!is_struct(_doc) || !is_instanceof(_doc, __PdfDocument)) return __pdf_no(_who + ": this isn't a document of pdf_create");
	if (_page && _doc.now == undefined) return __pdf_no(_who + ": call pdf_page first");
	return true;
}

/// Are they all numbers that a PDF can hold?
function __pdf_numbers(_who) {
	for (var i = 1; i < argument_count; i++) if (!is_numeric(argument[i]) || is_nan(argument[i]) || abs(argument[i]) > 1000000) return __pdf_no(_who + ": argument " + string(i) + " isn't a number that fits on a page");
	return true;
}

// ------------------------------------------------------------------ the document

/// @func pdf_create([info])
/// @desc Starts a new document. Add a page with pdf_page, draw on it, and write it with pdf_save or pdf_to_buffer.
/// @param {Struct} [info] What PDF readers show about it: { title, author, subject, keywords, creator, date }, all texts but date, which is a GameMaker date-time. All can be left out.
/// @returns {Struct} the document
function pdf_create(_info = {}) {
	return new __PdfDocument(is_struct(_info) ? _info : {});
}

/// @func pdf_page(doc, [size], [landscape])
/// @desc Adds a page and draws on it from now on. Colours, font and all other settings start afresh.
/// @param {Struct} doc The document.
/// @param {String,Array<Real>} [size] "A3", "A4", "A5", "A6", "Letter", "Legal", "Tabloid", or your own [width, height] in points. "A4" when left out.
/// @param {Bool} [landscape] Lay it on its side?
/// @returns {Real} the number of the page, from 1, or 0
function pdf_page(_doc, _size = "A4", _landscape = false) {
	if (!__pdf_is(_doc, "pdf_page", false)) return 0;
	static _sizes = { a3: [841.89, 1190.55], a4: [595.28, 841.89], a5: [419.53, 595.28], a6: [297.64, 419.53], letter: [612, 792], legal: [612, 1008], tabloid: [792, 1224] };
	var _s = is_string(_size) ? _sizes[$ string_lower(_size)] : _size;
	if (!is_array(_s) || array_length(_s) != 2 || !__pdf_numbers("pdf_page", _s[0], _s[1]) || _s[0] < 3 || _s[1] < 3 || _s[0] > 14400 || _s[1] > 14400) return __pdf_no("pdf_page: the size must be a name such as \"A4\", or [width, height] between 3 and 14400", 0);
	array_push(_doc.pages, new __PdfPage(_landscape ? _s[1] : _s[0], _landscape ? _s[0] : _s[1]));
	_doc.now = array_last(_doc.pages);
	return array_length(_doc.pages);
}

/// @func pdf_page_select(doc, page)
/// @desc Goes back to a page that is there already, for example to write "page 1 of 5" once you know how many there are.
/// @param {Struct} doc The document.
/// @param {Real} page Its number, from 1.
/// @returns {Bool} is there such a page?
function pdf_page_select(_doc, _page) {
	if (!__pdf_is(_doc, "pdf_page_select")) return false;
	if (!is_numeric(_page) || _page < 1 || _page > array_length(_doc.pages) || _page != floor(_page)) return __pdf_no("pdf_page_select: there is no page " + string(_page));
	_doc.now = _doc.pages[_page - 1];
	return true;
}

/// @func pdf_pages(doc)
/// @desc How many pages the document has so far.
/// @param {Struct} doc The document.
/// @returns {Real}
function pdf_pages(_doc) { return __pdf_is(_doc, "pdf_pages", false) ? array_length(_doc.pages) : 0; }

/// @func pdf_page_width(doc)
/// @desc The width of the page that is drawn on, in points.
/// @param {Struct} doc The document.
/// @returns {Real}
function pdf_page_width(_doc) { return __pdf_is(_doc, "pdf_page_width") ? _doc.now.width : 0; }

/// @func pdf_page_height(doc)
/// @desc The height of the page that is drawn on, in points.
/// @param {Struct} doc The document.
/// @returns {Real}
function pdf_page_height(_doc) { return __pdf_is(_doc, "pdf_page_height") ? _doc.now.height : 0; }

/// @func pdf_save(doc, file)
/// @desc Writes the document into a file. You can go on with it afterwards and save it again.
/// @param {Struct} doc The document.
/// @param {String} file The name of the file, such as "sheet.pdf". In browsers it goes into the storage of the game; use pdf_to_buffer to send it elsewhere.
/// @returns {Bool} did it work?
function pdf_save(_doc, _file) {
	if (!is_string(_file) || _file == "") return __pdf_no("pdf_save: the name of the file is missing");
	var _b = pdf_to_buffer(_doc);
	if (_b < 0) return false;
	buffer_save(_b, _file);
	buffer_delete(_b);
	return file_exists(_file) ? true : __pdf_no("pdf_save: can't write " + _file);
}

/// @func pdf_to_buffer(doc)
/// @desc Writes the document into a new buffer, which is yours: delete it with buffer_delete.
/// @param {Struct} doc The document.
/// @returns {Id.Buffer} the buffer, exactly as long as the file, or -1
function pdf_to_buffer(_doc) {
	if (!__pdf_is(_doc, "pdf_to_buffer", false)) return -1;
	if (array_length(_doc.pages) == 0) return __pdf_no("pdf_to_buffer: the document has no page", -1);
	return __pdf_write(_doc);
}

/// @func pdf_free(doc)
/// @desc Gives back the memory of a document: its pages, pictures and fonts. Don't use it afterwards.
/// @param {Struct} doc The document.
/// @returns {Bool} was it a document?
function pdf_free(_doc) {
	if (!__pdf_is(_doc, "pdf_free", false)) return false;
	var i;
	for (i = 0; i < array_length(_doc.pages); i++) buffer_delete(_doc.pages[i].content);
	for (i = 0; i < array_length(_doc.images); i++) {
		buffer_delete(_doc.images[i].data);
		if (_doc.images[i].mask >= 0) buffer_delete(_doc.images[i].mask);
	}
	for (i = 0; i < array_length(_doc.fonts); i++) if (_doc.fonts[i].file >= 0) buffer_delete(_doc.fonts[i].file);
	_doc.pages = [];
	_doc.images = [];
	_doc.fonts = [];
	_doc.marks = [];
	_doc.now = undefined;
	return true;
}

// ------------------------------------------------------------------ colours and lines

/// @func pdf_fill(doc, colour, [alpha])
/// @desc The colour of everything that is filled from now on: shapes and letters. It is black at the start of a page.
/// @param {Struct} doc The document.
/// @param {Constant.Color} colour A colour of GameMaker, or -1: shapes aren't filled, only their outline is drawn.
/// @param {Real} [alpha] From 0, invisible, to 1.
/// @returns {Bool}
function pdf_fill(_doc, _colour, _alpha = 1) {
	if (!__pdf_is(_doc, "pdf_fill") || !__pdf_numbers("pdf_fill", _alpha) || !is_numeric(_colour)) return __pdf_no("pdf_fill: a colour and an alpha are needed");
	var _s = _doc.now.state;
	_s.fill = _colour < 0 ? "" : __pdf_colour(_colour) + " rg";
	_s.fill_alpha = clamp(_alpha, 0, 1);
	return true;
}

/// @func pdf_gradient(doc, x1, y1, x2, y2, colours, [round])
/// @desc Fills with a gradient from now on, shapes and letters, until pdf_fill.
/// @param {Struct} doc The document.
/// @param {Real} x1 Where the first colour is.
/// @param {Real} y1 Where the first colour is.
/// @param {Real} x2 Where the last colour is.
/// @param {Real} y2 Where the last colour is.
/// @param {Array<Constant.Color>} colours Two or more colours, spread evenly.
/// @param {Bool} [round] Circles around the first place instead of straight stripes?
/// @returns {Bool}
function pdf_gradient(_doc, _x1, _y1, _x2, _y2, _colours, _round = false) {
	if (!__pdf_is(_doc, "pdf_gradient") || !__pdf_numbers("pdf_gradient", _x1, _y1, _x2, _y2)) return false;
	if (!is_array(_colours) || array_length(_colours) < 2 || !array_all(_colours, function(_c) { return is_numeric(_c); })) return __pdf_no("pdf_gradient: two or more colours are needed");
	var _p = _doc.now;
	array_push(_doc.gradients, { x1: _x1, y1: _y1, x2: _x2, y2: _y2, round: _round, colours: _colours, matrix: __pdf_times(_p.state.matrix, [1, 0, 0, -1, 0, _p.height]) });
	_p.state.fill = "/Pattern cs /P" + string(array_length(_doc.gradients) - 1) + " scn";
	_p.state.fill_alpha = 1;
	return true;
}

/// @func pdf_stroke(doc, colour, [width], [alpha], [dash])
/// @desc The line around shapes from now on. There is none at the start of a page.
/// @param {Struct} doc The document.
/// @param {Constant.Color} colour A colour of GameMaker, or -1 for no line.
/// @param {Real} [width] How thick it is, in points.
/// @param {Real} [alpha] From 0, invisible, to 1.
/// @param {Array<Real>} [dash] Lengths of strokes and gaps, such as [6, 3]. Leave it out for a whole line.
/// @returns {Bool}
function pdf_stroke(_doc, _colour, _width = 1, _alpha = 1, _dash = []) {
	if (!__pdf_is(_doc, "pdf_stroke") || !__pdf_numbers("pdf_stroke", _width, _alpha) || !is_numeric(_colour)) return __pdf_no("pdf_stroke: a colour, a width and an alpha are needed");
	if (!is_array(_dash) || !array_all(_dash, function(_v) { return is_numeric(_v) && _v >= 0; }) || (array_length(_dash) > 0 && array_reduce(_dash, function(_a, _b) { return _a + _b; }) <= 0)) return __pdf_no("pdf_stroke: the dash must be a list of lengths");
	var _s = _doc.now.state, _d = "[", i;
	for (i = 0; i < array_length(_dash); i++) _d += (i > 0 ? " " : "") + __pdf_n(_dash[i]);
	_s.line = _colour < 0 ? "" : __pdf_colour(_colour) + " RG " + __pdf_n(max(0, _width)) + " w " + _d + "] 0 d";
	_s.line_alpha = clamp(_alpha, 0, 1);
	return true;
}

// ------------------------------------------------------------------ shapes

/// @func pdf_line(doc, x1, y1, x2, y2)
/// @desc Draws a line with the colour of pdf_stroke, or with the one of pdf_fill when there is no stroke.
/// @param {Struct} doc The document.
/// @param {Real} x1 The start.
/// @param {Real} y1 The start.
/// @param {Real} x2 The end.
/// @param {Real} y2 The end.
/// @returns {Bool}
function pdf_line(_doc, _x1, _y1, _x2, _y2) {
	if (!__pdf_is(_doc, "pdf_line") || !__pdf_numbers("pdf_line", _x1, _y1, _x2, _y2)) return false;
	return __pdf_paint(_doc, __pdf_n(_x1) + " " + __pdf_n(_y1) + " m " + __pdf_n(_x2) + " " + __pdf_n(_y2) + " l", true);
}

/// @func pdf_rectangle(doc, x, y, width, height, [radius])
/// @desc Draws a rectangle, with round corners if you like.
/// @param {Struct} doc The document.
/// @param {Real} x Its left edge.
/// @param {Real} y Its upper edge.
/// @param {Real} width Its width.
/// @param {Real} height Its height.
/// @param {Real} [radius] How round the corners are.
/// @returns {Bool}
function pdf_rectangle(_doc, _x, _y, _width, _height, _radius = 0) {
	if (!__pdf_is(_doc, "pdf_rectangle") || !__pdf_numbers("pdf_rectangle", _x, _y, _width, _height, _radius)) return false;
	return __pdf_paint(_doc, __pdf_box(_x, _y, _width, _height, _radius));
}

/// @func pdf_circle(doc, x, y, radius)
/// @desc Draws a circle.
/// @param {Struct} doc The document.
/// @param {Real} x Its middle.
/// @param {Real} y Its middle.
/// @param {Real} radius Its radius.
/// @returns {Bool}
function pdf_circle(_doc, _x, _y, _radius) { return pdf_ellipse(_doc, _x, _y, _radius, _radius); }

/// @func pdf_ellipse(doc, x, y, radius_x, radius_y)
/// @desc Draws an ellipse.
/// @param {Struct} doc The document.
/// @param {Real} x Its middle.
/// @param {Real} y Its middle.
/// @param {Real} radius_x Half its width.
/// @param {Real} radius_y Half its height.
/// @returns {Bool}
function pdf_ellipse(_doc, _x, _y, _rx, _ry) {
	if (!__pdf_is(_doc, "pdf_ellipse") || !__pdf_numbers("pdf_ellipse", _x, _y, _rx, _ry)) return false;
	return __pdf_paint(_doc, __pdf_oval(_x, _y, abs(_rx), abs(_ry)));
}

/// @func pdf_polygon(doc, points, [open])
/// @desc Draws a shape with corners.
/// @param {Struct} doc The document.
/// @param {Array<Real>} points The corners, [x1, y1, x2, y2, ...].
/// @param {Bool} [open] Leave the way back from the last corner to the first open? For lines with bends.
/// @returns {Bool}
function pdf_polygon(_doc, _points, _open = false) {
	if (!__pdf_is(_doc, "pdf_polygon")) return false;
	if (!is_array(_points) || array_length(_points) < 4 || array_length(_points) mod 2 == 1) return __pdf_no("pdf_polygon: the points must be [x1, y1, x2, y2, ...]");
	var _p = [], i;
	for (i = 0; i < array_length(_points); i += 2) {
		if (!__pdf_numbers("pdf_polygon", _points[i], _points[i + 1])) return false;
		array_push(_p, __pdf_n(_points[i]), __pdf_n(_points[i + 1]), i == 0 ? "m" : "l");
	}
	if (!_open) array_push(_p, "h");
	return __pdf_paint(_doc, string_join_ext(" ", _p), _open);
}

/// @func pdf_path(doc, path, [x], [y], [scale])
/// @desc Draws any shape with curves, written as in SVG files: "M 0 0 C 10 0 20 10 20 20 Z". All commands of SVG work, so you can copy a drawing out of an SVG file.
/// @param {Struct} doc The document.
/// @param {String} path The path.
/// @param {Real} [x] Where its point 0, 0 goes.
/// @param {Real} [y] Where its point 0, 0 goes.
/// @param {Real} [scale] How many times larger.
/// @returns {Bool}
function pdf_path(_doc, _path, _x = 0, _y = 0, _scale = 1) {
	if (!__pdf_is(_doc, "pdf_path") || !__pdf_numbers("pdf_path", _x, _y, _scale)) return false;
	var _ops = __pdf_svg(_path, _x, _y, _scale);
	return _ops == "" ? false : __pdf_paint(_doc, _ops);
}

// ------------------------------------------------------------------ moving, turning, cutting

/// @func pdf_push(doc)
/// @desc Remembers the colours, the font, the place, the turn and the cut, until pdf_pop. As many times inside each other as you like.
/// @param {Struct} doc The document.
/// @returns {Bool}
function pdf_push(_doc) {
	if (!__pdf_is(_doc, "pdf_push")) return false;
	var _p = _doc.now;
	array_push(_p.stack, _p.state);
	_p.state = variable_clone(_p.state);
	__pdf_add(_p, "q");
	return true;
}

/// @func pdf_pop(doc)
/// @desc Goes back to what the last pdf_push remembered.
/// @param {Struct} doc The document.
/// @returns {Bool} was there one?
function pdf_pop(_doc) {
	if (!__pdf_is(_doc, "pdf_pop")) return false;
	var _p = _doc.now;
	if (array_length(_p.stack) == 0) return __pdf_no("pdf_pop: there was no pdf_push");
	_p.state = array_pop(_p.stack);
	__pdf_add(_p, "Q");
	return true;
}

/// @func pdf_move(doc, x, y)
/// @desc Moves the point 0, 0: everything afterwards is drawn from there. Undo it with pdf_push and pdf_pop.
/// @param {Struct} doc The document.
/// @param {Real} x How far to the right.
/// @param {Real} y How far down.
/// @returns {Bool}
function pdf_move(_doc, _x, _y) {
	return __pdf_is(_doc, "pdf_move") && __pdf_numbers("pdf_move", _x, _y) && __pdf_matrix(_doc.now, [1, 0, 0, 1, _x, _y]);
}

/// @func pdf_turn(doc, angle)
/// @desc Turns everything that is drawn afterwards around the point 0, 0, against the clock, as GameMaker's angles.
/// @param {Struct} doc The document.
/// @param {Real} angle In degrees.
/// @returns {Bool}
function pdf_turn(_doc, _angle) {
	if (!__pdf_is(_doc, "pdf_turn") || !__pdf_numbers("pdf_turn", _angle)) return false;
	return __pdf_matrix(_doc.now, [__pdf_cos(_angle), -__pdf_sin(_angle), __pdf_sin(_angle), __pdf_cos(_angle), 0, 0]);
}

/// @func pdf_scale(doc, x, [y])
/// @desc Makes everything that is drawn afterwards larger or smaller, seen from the point 0, 0.
/// @param {Struct} doc The document.
/// @param {Real} x How many times wider.
/// @param {Real} [y] How many times higher. The same as x when left out.
/// @returns {Bool}
function pdf_scale(_doc, _x, _y = _x) {
	if (!__pdf_is(_doc, "pdf_scale") || !__pdf_numbers("pdf_scale", _x, _y)) return false;
	if (_x == 0 || _y == 0) return __pdf_no("pdf_scale: 0 would make everything vanish");
	return __pdf_matrix(_doc.now, [_x, 0, 0, _y, 0, 0]);
}

/// @func pdf_clip(doc, x, y, width, height, [radius])
/// @desc Shows only what is inside this rectangle, from now on. Undo it with pdf_push and pdf_pop. For a circle give half the width as radius.
/// @param {Struct} doc The document.
/// @param {Real} x Its left edge.
/// @param {Real} y Its upper edge.
/// @param {Real} width Its width.
/// @param {Real} height Its height.
/// @param {Real} [radius] How round its corners are.
/// @returns {Bool}
function pdf_clip(_doc, _x, _y, _width, _height, _radius = 0) {
	if (!__pdf_is(_doc, "pdf_clip") || !__pdf_numbers("pdf_clip", _x, _y, _width, _height, _radius)) return false;
	__pdf_add(_doc.now, __pdf_box(_x, _y, _width, _height, _radius) + " W n");
	return true;
}

/// @func pdf_clip_path(doc, path, [x], [y], [scale])
/// @desc Like pdf_clip, for any shape that pdf_path can draw.
/// @param {Struct} doc The document.
/// @param {String} path The path, as in SVG files.
/// @param {Real} [x] Where its point 0, 0 goes.
/// @param {Real} [y] Where its point 0, 0 goes.
/// @param {Real} [scale] How many times larger.
/// @returns {Bool}
function pdf_clip_path(_doc, _path, _x = 0, _y = 0, _scale = 1) {
	if (!__pdf_is(_doc, "pdf_clip_path") || !__pdf_numbers("pdf_clip_path", _x, _y, _scale)) return false;
	var _ops = __pdf_svg(_path, _x, _y, _scale);
	if (_ops == "") return false;
	__pdf_add(_doc.now, _ops + " W n");
	return true;
}

// ------------------------------------------------------------------ texts

/// @func pdf_font_add(doc, font)
/// @desc Makes a font ready for pdf_font. Letters of a font file are put into the PDF, only the ones you use, so it looks the same everywhere.
/// @param {Struct} doc The document.
/// @param {String,Id.Buffer} font A .ttf or .otf file, a buffer with one, or one of the 14 fonts that every PDF reader has: "Helvetica", "Times-Roman", "Courier" (each also with "-Bold" and so on), "Symbol", "ZapfDingbats". Those need no file, but only know Western European letters.
/// @returns {Real} the number of the font, or -1
function pdf_font_add(_doc, _font) { return __pdf_is(_doc, "pdf_font_add", false) ? __pdf_font_new(_doc, _font) : -1; }

/// @func pdf_font(doc, font, size)
/// @desc The font and the size of the texts from now on. It is Helvetica in size 12 at the start of a page.
/// @param {Struct} doc The document.
/// @param {Real,String} font A number of pdf_font_add, or directly the name of one of the 14 fonts, such as "Times-Bold".
/// @param {Real} size The size in points.
/// @returns {Bool}
function pdf_font(_doc, _font, _size) {
	if (!__pdf_is(_doc, "pdf_font") || !__pdf_numbers("pdf_font", _size)) return false;
	if (is_string(_font)) {
		_font = __pdf_font_new(_doc, _font);
		if (_font < 0) return false;
	}
	if (!is_numeric(_font) || _font < 0 || _font >= array_length(_doc.fonts) || _font != floor(_font)) return __pdf_no("pdf_font: there is no such font");
	if (_size <= 0) return __pdf_no("pdf_font: the size must be more than 0");
	_doc.now.state.font = _font;
	_doc.now.state.size = _size;
	return true;
}

/// @func pdf_align(doc, align, [line], [spacing])
/// @desc How texts stand from now on.
/// @param {Struct} doc The document.
/// @param {Real} align fa_left, fa_center, fa_right, or PDF_JUSTIFY for texts in a box with both edges straight.
/// @param {Real} [line] The distance of the lines, as a multiple of the size of the font. 1.25 when left out.
/// @param {Real} [spacing] More room between the letters, in points.
/// @returns {Bool}
function pdf_align(_doc, _align, _line = 1.25, _spacing = 0) {
	if (!__pdf_is(_doc, "pdf_align") || !__pdf_numbers("pdf_align", _align, _line, _spacing)) return false;
	var _s = _doc.now.state;
	_s.align = _align;
	_s.leading = _line;
	_s.spacing = _spacing;
	return true;
}

/// @func pdf_text(doc, x, y, text, [angle])
/// @desc Writes a text. A new line starts at every "\n".
/// @param {Struct} doc The document.
/// @param {Real} x The left edge of the text, its middle or its right edge, as pdf_align says.
/// @param {Real} y The upper edge of the first line.
/// @param {String} text The text.
/// @param {Real} [angle] Turned around x, y by this many degrees, against the clock.
/// @returns {Bool}
function pdf_text(_doc, _x, _y, _text, _angle = 0) {
	if (!__pdf_is(_doc, "pdf_text") || !__pdf_numbers("pdf_text", _x, _y, _angle)) return false;
	var _s = _doc.now.state, _font = __pdf_font_now(_doc), _lines = string_split(string_replace_all(string(_text), "\r", ""), "\n"), i, _codes, _w, _top = _font.up * _s.size, _dx, _dy;
	for (i = 0; i < array_length(_lines); i++) {
		_codes = __pdf_glyphs(_font, _lines[i]);
		_w = _s.align == fa_left || _s.align == PDF_JUSTIFY ? 0 : __pdf_width(_font, _codes, _s.size, _s.spacing) * (_s.align == fa_center ? 0.5 : 1);
		_dx = -_w;
		_dy = _top + i * _s.leading * _s.size;
		__pdf_letters(_doc, _font, _codes, _x + _dx * __pdf_cos(_angle) + _dy * __pdf_sin(_angle), _y - _dx * __pdf_sin(_angle) + _dy * __pdf_cos(_angle), _angle, 0);
	}
	return true;
}

/// @func pdf_text_box(doc, x, y, width, text, [height])
/// @desc Writes a text into a column: lines are broken between words.
/// @param {Struct} doc The document.
/// @param {Real} x The left edge of the column.
/// @param {Real} y Its upper edge.
/// @param {Real} width Its width.
/// @param {String} text The text. "\n" starts a new paragraph.
/// @param {Real} [height] How high it may get. What doesn't fit comes back as "rest", for the next column or page.
/// @returns {Struct} { height, lines, rest }: the height that was used, how many lines, and the text that is left, or undefined
function pdf_text_box(_doc, _x, _y, _width, _text, _height = infinity) {
	if (!__pdf_is(_doc, "pdf_text_box") || !__pdf_numbers("pdf_text_box", _x, _y, _width) || !is_numeric(_height)) return undefined;
	return __pdf_column(_doc, _x, _y, _width, string(_text), _height, true);
}

/// @func pdf_text_width(doc, text)
/// @desc How wide a text is in the font of now. Of several lines the widest counts.
/// @param {Struct} doc The document.
/// @param {String} text The text.
/// @returns {Real} in points
function pdf_text_width(_doc, _text) {
	if (!__pdf_is(_doc, "pdf_text_width")) return 0;
	var _s = _doc.now.state, _font = __pdf_font_now(_doc), _lines = string_split(string_replace_all(string(_text), "\r", ""), "\n"), i, _r = 0;
	for (i = 0; i < array_length(_lines); i++) _r = max(_r, __pdf_width(_font, __pdf_glyphs(_font, _lines[i]), _s.size, _s.spacing));
	return _r;
}

/// @func pdf_text_height(doc, width, text)
/// @desc How high pdf_text_box would be, without writing anything.
/// @param {Struct} doc The document.
/// @param {Real} width The width of the column.
/// @param {String} text The text.
/// @returns {Real} in points
function pdf_text_height(_doc, _width, _text) {
	if (!__pdf_is(_doc, "pdf_text_height") || !__pdf_numbers("pdf_text_height", _width)) return 0;
	return __pdf_column(_doc, 0, 0, _width, string(_text), infinity, false).height;
}

// ------------------------------------------------------------------ pictures

/// @func pdf_image(doc, file)
/// @desc Makes a picture ready for pdf_image_draw. JPEG files go into the PDF as they are, without any loss.
/// @param {Struct} doc The document.
/// @param {String,Id.Buffer} file A .jpg or .png file, or a buffer with one.
/// @returns {Real} the number of the picture, or -1
function pdf_image(_doc, _file) { return __pdf_is(_doc, "pdf_image", false) ? __pdf_image_file(_doc, _file) : -1; }

/// @func pdf_image_sprite(doc, sprite, [subimage])
/// @desc Makes a picture of a sprite, with its transparency. Call it where drawing is allowed, such as the Draw event or Create.
/// @param {Struct} doc The document.
/// @param {Asset.GMSprite} sprite The sprite.
/// @param {Real} [subimage] Which picture of it.
/// @returns {Real} the number of the picture, or -1
function pdf_image_sprite(_doc, _sprite, _subimage = 0) {
	if (!__pdf_is(_doc, "pdf_image_sprite", false)) return -1;
	if (!is_numeric(_subimage) && !is_handle(_sprite)) return __pdf_no("pdf_image_sprite: a sprite is needed", -1);
	if (!sprite_exists(_sprite)) return __pdf_no("pdf_image_sprite: there is no such sprite", -1);
	return __pdf_image_drawn(_doc, sprite_get_width(_sprite), sprite_get_height(_sprite), _sprite, _subimage);
}

/// @func pdf_image_surface(doc, surface, [opaque])
/// @desc Makes a picture of a surface, with its transparency: a drawn map, a portrait, or application_surface for a screenshot.
/// @param {Struct} doc The document.
/// @param {Id.Surface} surface The surface.
/// @param {Bool} [opaque] Leave the transparency out? Good for application_surface.
/// @returns {Real} the number of the picture, or -1
function pdf_image_surface(_doc, _surface, _opaque = false) {
	if (!__pdf_is(_doc, "pdf_image_surface", false)) return -1;
	if (!surface_exists(_surface)) return __pdf_no("pdf_image_surface: there is no such surface", -1);
	return __pdf_image_drawn(_doc, surface_get_width(_surface), surface_get_height(_surface), _surface, -1, _opaque);
}

/// @func pdf_image_draw(doc, image, x, y, [width], [height], [angle], [alpha])
/// @desc Draws a picture. The same picture can be drawn many times and is in the file only once.
/// @param {Struct} doc The document.
/// @param {Real} image A number of pdf_image, pdf_image_sprite or pdf_image_surface.
/// @param {Real} x Its left edge.
/// @param {Real} y Its upper edge.
/// @param {Real} [width] Its width in points. Left out or 0: as the height asks for, or one point for each pixel.
/// @param {Real} [height] Its height in points. Left out or 0: as the width asks for.
/// @param {Real} [angle] Turned around its middle, in degrees, against the clock.
/// @param {Real} [alpha] From 0, invisible, to 1.
/// @returns {Bool}
function pdf_image_draw(_doc, _image, _x, _y, _width = 0, _height = 0, _angle = 0, _alpha = 1) {
	if (!__pdf_is(_doc, "pdf_image_draw") || !__pdf_numbers("pdf_image_draw", _image, _x, _y, _width, _height, _angle, _alpha)) return false;
	if (_image < 0 || _image >= array_length(_doc.images) || _image != floor(_image)) return __pdf_no("pdf_image_draw: there is no such picture");
	var _i = _doc.images[_image], _p = _doc.now, _c = __pdf_cos(_angle), _s = __pdf_sin(_angle), _mx, _my;
	if (_width == 0) _width = _height == 0 ? _i.width : _height * _i.width / _i.height;
	if (_height == 0) _height = _width * _i.height / _i.width;
	_mx = _x + _width / 2;
	_my = _y + _height / 2;
	// a picture is one unit wide and high in a PDF, and stands on its feet
	__pdf_add(_p, "q " + __pdf_alpha(_doc, clamp(_alpha, 0, 1), 1) + " gs " + string_join(" ", __pdf_n(_width * _c), __pdf_n(-_width * _s), __pdf_n(-_height * _s), __pdf_n(-_height * _c), __pdf_n(_mx - _width / 2 * _c + _height / 2 * _s), __pdf_n(_my + _width / 2 * _s + _height / 2 * _c)) + " cm /I" + string(_image) + " Do Q");
	return true;
}

/// @func pdf_image_width(doc, image)
/// @desc The width of a picture in pixels.
/// @param {Struct} doc The document.
/// @param {Real} image Its number.
/// @returns {Real}
function pdf_image_width(_doc, _image) { return __pdf_is(_doc, "pdf_image_width", false) && is_numeric(_image) && _image >= 0 && _image < array_length(_doc.images) ? _doc.images[_image].width : 0; }

/// @func pdf_image_height(doc, image)
/// @desc The height of a picture in pixels.
/// @param {Struct} doc The document.
/// @param {Real} image Its number.
/// @returns {Real}
function pdf_image_height(_doc, _image) { return __pdf_is(_doc, "pdf_image_height", false) && is_numeric(_image) && _image >= 0 && _image < array_length(_doc.images) ? _doc.images[_image].height : 0; }

// ------------------------------------------------------------------ links and bookmarks

/// @func pdf_link(doc, x, y, width, height, target)
/// @desc Makes a place of the page clickable. It draws nothing.
/// @param {Struct} doc The document.
/// @param {Real} x Its left edge.
/// @param {Real} y Its upper edge.
/// @param {Real} width Its width.
/// @param {Real} height Its height.
/// @param {String,Real} target A web address, such as "https://...", or the number of a page of this document, also of one that comes later.
/// @returns {Bool}
function pdf_link(_doc, _x, _y, _width, _height, _target) {
	if (!__pdf_is(_doc, "pdf_link") || !__pdf_numbers("pdf_link", _x, _y, _width, _height)) return false;
	if (!is_string(_target) && !(is_numeric(_target) && _target >= 1 && _target == floor(_target))) return __pdf_no("pdf_link: the target must be a web address or the number of a page");
	var _p = _doc.now, _m = __pdf_times(_p.state.matrix, [1, 0, 0, -1, 0, _p.height]), _px = [_x, _x + _width, _x, _x + _width], _py = [_y, _y, _y + _height, _y + _height], i, _ax = [], _ay = [];
	for (i = 0; i < 4; i++) {
		_ax[i] = _px[i] * _m[0] + _py[i] * _m[2] + _m[4];
		_ay[i] = _px[i] * _m[1] + _py[i] * _m[3] + _m[5];
	}
	array_push(_p.links, { place: string_join(" ", __pdf_n(min(_ax[0], _ax[1], _ax[2], _ax[3])), __pdf_n(min(_ay[0], _ay[1], _ay[2], _ay[3])), __pdf_n(max(_ax[0], _ax[1], _ax[2], _ax[3])), __pdf_n(max(_ay[0], _ay[1], _ay[2], _ay[3]))), target: _target });
	return true;
}

/// @func pdf_bookmark(doc, title, [level], [y])
/// @desc Adds a line to the table of contents that PDF readers show at the side. It leads to the page of now.
/// @param {Struct} doc The document.
/// @param {String} title The words.
/// @param {Real} [level] 0 for a chapter, 1 for a part of the chapter before, and so on.
/// @param {Real} [y] How far down the page.
/// @returns {Bool}
function pdf_bookmark(_doc, _title, _level = 0, _y = 0) {
	if (!__pdf_is(_doc, "pdf_bookmark") || !__pdf_numbers("pdf_bookmark", _level, _y)) return false;
	var _last = array_length(_doc.marks) > 0 ? array_last(_doc.marks).level : -1;
	array_push(_doc.marks, { title: string(_title), level: clamp(floor(_level), 0, _last + 1), page: array_get_index(_doc.pages, _doc.now), y: _y });
	return true;
}
