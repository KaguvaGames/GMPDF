// The self-test. What the writer makes is opened again by the reader (PDFium), which knows nothing of the writer: colours, places and texts have to be right.

function t_ok(_ok, _text) {
	with (obj_demo_test) {
		if (_ok) passed++;
		else {
			failed++;
			t_log("FAIL " + stage_name + ": " + _text);
		}
	}
	return _ok;
}

function t_is(_got, _want, _text) {
	return t_ok(typeof(_got) == typeof(_want) || (is_numeric(_got) && is_numeric(_want)) ? (is_array(_want) ? array_equals(_got, _want) : _got == _want) : false, $"{_text}: {_got} instead of {_want}");
}

function t_near(_got, _want, _by, _text) { return t_ok(is_numeric(_got) && abs(_got - _want) <= _by, $"{_text}: {_got} instead of {_want}"); }

function t_log(_text) {
	show_debug_message("[GMPDF autotest] " + _text);
	with (obj_demo_test) lines += _text + "\n";
}

function t_post(_name, _body) {
	var _m = ds_map_create();
	_m[? "Content-Type"] = "text/plain";
	http_request("save?name=" + _name, "POST", _m, _body);
	ds_map_destroy(_m);
}

/// Opens what the writer made
function t_view(_doc) {
	var _b = pdf_to_buffer(_doc), _book;
	t_ok(_b >= 0, "pdf_to_buffer: " + pdf_error());
	if (_b < 0) return undefined;
	_book = pdf_open(_b);
	t_ok(_book != undefined, "pdf_open: " + pdf_error());
	buffer_delete(_b);
	return _book;
}

/// A page as pixels, one for each point
function t_pixels(_book, _page = 1, _scale = 1) {
	if (_book == undefined) return undefined;
	var _w = round(pdf_book_width(_book, _page) * _scale);
	return { data: pdf_book_buffer(_book, _page, _w), width: _w, scale: _scale };
}

function t_colour(_p, _x, _y, _want, _text, _by = 6) {
	if (_p == undefined || _p.data < 0) return t_ok(false, _text + ": no picture");
	var _at = (floor(_y * _p.scale) * _p.width + floor(_x * _p.scale)) * 4, _r = buffer_peek(_p.data, _at, buffer_u8), _g = buffer_peek(_p.data, _at + 1, buffer_u8), _b = buffer_peek(_p.data, _at + 2, buffer_u8);
	return t_ok(abs(_r - colour_get_red(_want)) <= _by && abs(_g - colour_get_green(_want)) <= _by && abs(_b - colour_get_blue(_want)) <= _by, $"{_text}: {_r}, {_g}, {_b} instead of {colour_get_red(_want)}, {colour_get_green(_want)}, {colour_get_blue(_want)}");
}

/// Is anything darker than the paper inside this place?
function t_inked(_p, _x1, _y1, _x2, _y2) {
	if (_p == undefined || _p.data < 0) return 0;
	var _n = 0, _x, _y;
	for (_y = floor(_y1 * _p.scale); _y < _y2 * _p.scale; _y++) for (_x = floor(_x1 * _p.scale); _x < _x2 * _p.scale; _x++) if (buffer_peek(_p.data, (_y * _p.width + _x) * 4 + 1, buffer_u8) < 128) _n++;
	return _n;
}

function t_done(_doc, _book, _p = undefined) {
	if (_p != undefined && _p.data >= 0) buffer_delete(_p.data);
	if (_book != undefined) pdf_close(_book);
	pdf_free(_doc);
}

// ------------------------------------------------------------------ the reader starts

function t_start() {
	// a web page needs a moment to fetch it
	static _since = undefined;
	if (_since == undefined) {
		_since = get_timer();
		if (os_browser != browser_not_a_browser) t_is(pdf_reader_state(), "off", "before the start");
		pdf_reader_start();
	}
	if (pdf_reader_state() == "loading" && get_timer() - _since < 60000000) return true;
	t_is(pdf_reader_state(), "ready", "the reader");
	t_log($"reader ready after {round((get_timer() - _since) / 1000)} ms");
	return false;
}

// ------------------------------------------------------------------ files of other programs

function t_reads() {
	var _b = pdf_open("test/small.pdf"), _l, _p;
	if (!t_ok(_b != undefined, "small.pdf: " + pdf_error())) return;
	t_is(pdf_book_pages(_b), 2, "pages");
	t_near(pdf_book_width(_b, 1), 300, 0.01, "width");
	t_near(pdf_book_height(_b, 1), 400, 0.01, "height");
	t_near(pdf_book_width(_b, 2), 400, 0.01, "width of a page on its side");
	t_is(pdf_book_info(_b).title, "Zwölf \"Boats\" 😀", "title");
	t_is(pdf_book_info(_b).author, "A\\B", "author");
	t_is(pdf_book_text(_b, 1), "the boat and the lighthouse é", "text");
	_l = pdf_book_search(_b, "THE");
	t_is(array_length(_l), 2, "two hits");
	t_is(array_length(pdf_book_search(_b, "THE", 1, 2, true)), 0, "no hit with capitals");
	t_is(array_length(pdf_book_search(_b, "light", 1, 2, false, true)), 0, "no whole word");
	t_is(array_length(pdf_book_search(_b, "t", 1, 1)), 4, "letters");
	if (array_length(_l) == 2) {
		t_near(_l[0].x, 50.2, 0.3, "x of the hit");
		t_near(_l[0].y, 190, 1, "y of the hit");
		t_is(_l[1].page, 1, "page of the hit");
		t_is(array_length(_l[0].boxes), 1, "boxes");
	}
	_l = pdf_book_links(_b, 1);
	t_is(array_length(_l), 2, "links");
	if (array_length(_l) == 2) {
		t_is(_l[0].url, "https://example.com/x?a=1", "address");
		t_is([_l[0].x, _l[0].y, _l[0].width, _l[0].height], [50, 185, 70, 20], "place of the link");
		t_is(_l[1].page, 2, "page of the link");
		t_is(_l[1].url, "", "no address");
	}
	_l = pdf_book_bookmarks(_b);
	t_is(array_length(_l), 3, "bookmarks");
	if (array_length(_l) == 3) {
		t_is(_l[0].title, "First Ä", "bookmark");
		t_is(_l[1].level, 1, "level");
		t_is(_l[2].page, 2, "page of the bookmark");
	}
	_p = t_pixels(_b, 1, 2);
	t_colour(_p, 45, 75, c_red, "red square");
	t_colour(_p, 5, 5, c_white, "paper");
	t_ok(t_inked(_p, 50, 185, 220, 205) > 300, "letters are drawn");
	buffer_delete(_p.data);
	_p = { data: pdf_book_buffer(_b, 1, 30, 0, #204060), width: 30, scale: 0.1 };
	t_colour(_p, 5, 5, #204060, "own paper");
	t_is(buffer_get_size(_p.data), 30 * 40 * 4, "size of the picture");
	buffer_delete(_p.data);
	// surfaces and sprites
	var _s = pdf_book_surface(_b, 1, 150), _again = pdf_book_surface(_b, 1, 150, 0, c_white, _s), _spr = pdf_book_sprite(_b, 1, 0, 100, c_white, 7, 9);
	t_ok(surface_exists(_s) && surface_get_width(_s) == 150 && surface_get_height(_s) == 200, "surface");
	t_is(real(_again), real(_s), "the same surface again");
	if (surface_exists(_s)) t_is(surface_getpixel(_s, 22, 37), c_red, "colour on the surface");
	if (surface_exists(_s)) surface_free(_s);
	t_ok(sprite_exists(_spr) && sprite_get_width(_spr) == 75 && sprite_get_height(_spr) == 100 && sprite_get_xoffset(_spr) == 7, "sprite");
	if (sprite_exists(_spr)) sprite_delete(_spr);
	t_ok(pdf_close(_b), "close");
	t_ok(!pdf_close(_b), "close twice");
	t_is(pdf_book_pages(_b), 0, "a closed book");
	// passwords
	t_ok(pdf_open("test/locked.pdf") == undefined && string_pos("password", pdf_error()) > 0, "needs a password");
	t_ok(pdf_open("test/locked.pdf", "wrong") == undefined && string_pos("this isn't it", pdf_error()) > 0, "a wrong password");
	_b = pdf_open("test/locked.pdf", "secret");
	if (t_ok(_b != undefined, "the right password")) {
		t_is(pdf_book_text(_b, 1), "the boat and the lighthouse é", "text of the locked file");
		pdf_close(_b);
	}
}

// ------------------------------------------------------------------ shapes

function t_shapes() {
	var _d = pdf_create({ title: "Shapes", author: "Ünï (test) \\ 日本 😀", keywords: "a, b", date: date_create_datetime(2026, 12, 30, 10, 20, 30) }), _b, _p, i;
	t_is(pdf_page(_d, [200, 300]), 1, "first page");
	t_is(pdf_page_width(_d), 200, "width");
	pdf_fill(_d, c_red);
	pdf_rectangle(_d, 10, 20, 30, 40);
	pdf_fill(_d, c_lime);
	pdf_circle(_d, 100, 50, 20);
	pdf_fill(_d, -1);
	pdf_stroke(_d, c_blue, 6);
	pdf_rectangle(_d, 150, 20, 30, 40);
	pdf_stroke(_d, c_black, 4, 1, [10, 10]);
	pdf_line(_d, 0, 100, 200, 100);
	pdf_stroke(_d, -1);
	pdf_fill(_d, c_blue, 0.5);
	pdf_rectangle(_d, 20, 30, 40, 10);
	pdf_fill(_d, #806040);
	pdf_polygon(_d, [10, 120, 60, 120, 10, 170]);
	pdf_path(_d, "M0 0h20v20h-20zm5,5v10h10v-10z", 80, 120, 2);      // a frame: the inner square turns the other way
	pdf_path(_d, "M 150 120 a 20 20 0 1 1 0 40 a 20 20 0 1 1 0 -40");
	pdf_push(_d);
	pdf_move(_d, 50, 220);
	pdf_turn(_d, 90);
	pdf_fill(_d, #ff8000);
	pdf_rectangle(_d, 0, 0, 40, 10);                                 // goes upwards
	pdf_pop(_d);
	pdf_push(_d);
	pdf_move(_d, 100, 200);
	pdf_scale(_d, 2);
	pdf_clip(_d, 0, 0, 10, 10);
	pdf_fill(_d, #008080);
	pdf_rectangle(_d, 0, 0, 100, 100);
	pdf_pop(_d);
	pdf_gradient(_d, 0, 0, 200, 0, [c_red, c_blue]);
	pdf_rectangle(_d, 0, 260, 200, 20);
	pdf_gradient(_d, 170, 220, 190, 220, [c_yellow, c_black], true);
	pdf_rectangle(_d, 150, 200, 40, 40);
	t_ok(pdf_pop(_d) == false, "one pop too many");
	_b = t_view(_d);
	_p = t_pixels(_b, 1, 2);
	t_colour(_p, 15, 25, c_red, "rectangle");
	t_colour(_p, 8, 25, c_white, "left of it");
	t_colour(_p, 38, 58, c_red, "its corner");
	t_colour(_p, 38, 62, c_white, "below it");
	t_colour(_p, 100, 50, c_lime, "circle");
	t_colour(_p, 117, 50, c_lime, "circle, right");
	t_colour(_p, 116, 34, c_white, "outside the circle");
	t_colour(_p, 150, 40, c_blue, "outline");
	t_colour(_p, 165, 40, c_white, "not filled");
	t_colour(_p, 5, 100, c_black, "dash");
	t_colour(_p, 15, 100, c_white, "gap");
	t_colour(_p, 30, 35, #800080, "half see-through on red");
	t_colour(_p, 50, 35, #8080ff, "half see-through on white");
	t_colour(_p, 15, 130, #806040, "polygon");
	t_colour(_p, 55, 160, c_white, "outside the polygon");
	t_colour(_p, 84, 140, #806040, "frame");
	t_colour(_p, 100, 140, c_white, "inside the frame");
	t_colour(_p, 150, 140, #806040, "arcs");
	t_colour(_p, 133, 140, #806040, "arcs, left");
	t_colour(_p, 166, 125, c_white, "outside the arcs");
	t_colour(_p, 55, 190, #ff8000, "turned");
	t_colour(_p, 55, 225, c_white, "not turned down");
	t_colour(_p, 45, 190, c_white, "beside the turned one");
	t_colour(_p, 118, 218, #008080, "cut and scaled");
	t_colour(_p, 122, 210, c_white, "cut off");
	t_colour(_p, 2, 270, c_red, "gradient, start", 12);
	t_colour(_p, 100, 270, #800080, "gradient, middle", 12);
	t_colour(_p, 198, 270, c_blue, "gradient, end", 12);
	t_colour(_p, 170, 220, c_yellow, "round gradient, middle", 14);
	t_colour(_p, 180, 220, #808000, "round gradient, half way", 14);
	t_colour(_p, 170, 230, #808000, "round gradient, down", 14);
	if (_b != undefined) {
		t_is(pdf_book_info(_b).author, "Ünï (test) \\ 日本 😀", "author");
		t_is(pdf_book_info(_b).keywords, "a, b", "keywords");
	}
	t_done(_d, _b, _p);
	// paper sizes
	_d = pdf_create();
	var _sizes = [["A4", 595.28, 841.89], ["letter", 612, 792], ["A5", 419.53, 595.28], ["a3", 841.89, 1190.55], ["A6", 297.64, 419.53], ["Legal", 612, 1008], ["TABLOID", 792, 1224]];
	for (i = 0; i < array_length(_sizes); i++) pdf_page(_d, _sizes[i][0], i == 1);
	t_is(pdf_pages(_d), 7, "seven pages");
	_b = t_view(_d);
	if (_b != undefined) for (i = 0; i < 7; i++) t_near(pdf_book_width(_b, i + 1), _sizes[i][i == 1 ? 2 : 1], 0.02, "width of " + _sizes[i][0]);
	t_done(_d, _b);
}

// ------------------------------------------------------------------ texts

function t_texts() {
	var _d = pdf_create(), _b, _f, _p, _h, _x, _r, _long = "The lighthouse keeper wrote a letter every evening. ", _t;
	pdf_page(_d, [400, 500]);
	t_near(pdf_text_width(_d, "Hello"), 27.34, 0.02, "width in Helvetica 12");
	pdf_font(_d, "Courier", 10);
	t_near(pdf_text_width(_d, "Hello"), 30, 0.001, "width in Courier 10");
	t_near(pdf_text_width(_d, "Hello\nmoon"), 30, 0.001, "the widest line counts");
	pdf_font(_d, "Times-Bold", 20);
	pdf_text(_d, 20, 20, "Café “quotes” – 5 € (brackets) \\");
	_f = pdf_font_add(_d, "fonts/lora.ttf");
	t_ok(_f >= 0, "lora.ttf: " + pdf_error());
	t_is(pdf_font_add(_d, "fonts/lora.ttf"), _f, "the same font again");
	pdf_font(_d, _f, 24);
	pdf_text(_d, 20, 60, "Привет, Żółw & Đặng!");
	pdf_align(_d, fa_center);
	pdf_text(_d, 200, 100, "middle");
	pdf_align(_d, fa_right);
	pdf_text(_d, 380, 140, "right");
	pdf_align(_d, fa_left);
	pdf_text(_d, 100, 300, "turned", 90);
	_b = t_view(_d);
	if (_b != undefined) {
		_t = pdf_book_text(_b, 1);
		t_ok(string_pos("Café “quotes” – 5 € (brackets) \\", _t) > 0, "western letters: " + _t);
		t_ok(string_pos("Привет, Żółw & Đặng!", _t) > 0, "a font file: " + _t);
		_h = pdf_book_search(_b, "middle");
		if (t_ok(array_length(_h) == 1, "find middle")) t_near(_h[0].x + _h[0].width / 2, 200, 1.5, "it stands in the middle");
		_h = pdf_book_search(_b, "right");
		if (t_ok(array_length(_h) == 1, "find right")) t_near(_h[0].x + _h[0].width, 380, 1.5, "it ends at the right");
		if (array_length(_h) == 1) t_ok(_h[0].y > 138 && _h[0].y + _h[0].height < 175, $"it hangs from its upper edge: {_h[0].y}, {_h[0].height}");
		_h = pdf_book_search(_b, "turned");
		if (t_ok(array_length(_h) == 1, "find turned")) t_ok(_h[0].height > _h[0].width * 2 && _h[0].y + _h[0].height < 302 && _h[0].x >= 99, $"it goes upwards: {_h[0].x}, {_h[0].y}, {_h[0].width}, {_h[0].height}");
		_p = t_pixels(_b, 1, 2);
		t_ok(t_inked(_p, 20, 60, 300, 90) > 1500, "letters of the font file are drawn");
		buffer_delete(_p.data);
	}
	t_done(_d, _b);
	// columns
	_d = pdf_create();
	pdf_page(_d, [300, 400]);
	pdf_font(_d, "Helvetica", 12);
	_t = string_repeat(_long, 12);
	_r = pdf_text_box(_d, 50, 40, 200, _t, 100);
	t_ok(_r != undefined && _r.lines == 6 && _r.rest != "" && _r.height <= 100, $"six lines fit: {_r}");
	t_near(pdf_text_height(_d, 200, "one line"), 15, 0.01, "height of a line");
	pdf_align(_d, PDF_JUSTIFY);
	_h = pdf_text_box(_d, 50, 160, 200, _r.rest);
	t_is(_h.rest, "", "the rest fits");
	_b = t_view(_d);
	if (_b != undefined) {
		_x = string_replace_all(pdf_book_text(_b, 1), "\n", " ");
		while (string_pos("  ", _x) > 0) _x = string_replace_all(_x, "  ", " ");
		t_is(string_count("lighthouse keeper", _x), 12, "every word is there");
		_p = t_pixels(_b, 1, 2);
		t_is(t_inked(_p, 251, 0, 300, 400), 0, "nothing goes over the edge");
		t_ok(t_inked(_p, 246, 160, 251, 172) > 0, "justified lines reach the edge");
		buffer_delete(_p.data);
	}
	t_done(_d, _b);
	// a language without spaces, and a word that is too long
	_d = pdf_create();
	pdf_page(_d);
	_r = pdf_text_box(_d, 0, 0, 60, "Donaudampfschifffahrtsgesellschaft");
	t_ok(_r.lines >= 3, "a long word is broken");
	t_is(pdf_text_box(_d, 0, 0, 100, "").lines <= 1, true, "no text");
	pdf_free(_d);
}

// ------------------------------------------------------------------ pictures

function t_pictures() {
	var _d = pdf_create(), _names = ["p.jpg", "prog.jpg", "rgb.png", "pal.png", "rgba.png", "pal_t.png", "grey.png", "bits.png", "cmyk.jpg"], i, _i = [], _b, _p, _c, _x, _y, _n = array_length(_names);
	var _want = [ #285ac8, #fac81e, #14a046, #c82828], _s, _spr;
	pdf_page(_d, [500, 400]);
	pdf_fill(_d, #ffffff);
	for (i = 0; i < _n; i++) {
		_i[i] = pdf_image(_d, "test/" + _names[i]);
		t_ok(_i[i] >= 0, _names[i] + ": " + pdf_error());
		t_is(pdf_image_width(_d, _i[i]), 64, "width of " + _names[i]);
		t_is(pdf_image_height(_d, _i[i]), 48, "height of " + _names[i]);
		pdf_image_draw(_d, _i[i], 10 + (i mod 5) * 80, 10 + (i div 5) * 60);
	}
	pdf_image_draw(_d, _i[2], 10, 150, 128);
	pdf_image_draw(_d, _i[2], 200, 150, 64, 48, 90);
	pdf_image_draw(_d, _i[2], 300, 150, 64, 48, 0, 0.5);
	_s = surface_create(32, 32);
	surface_set_target(_s);
	draw_clear_alpha(c_black, 0);
	draw_set_colour(#40c080);
	draw_rectangle(0, 0, 15, 31, false);
	draw_set_colour(c_white);
	surface_reset_target();
	_spr = sprite_create_from_surface(_s, 0, 0, 32, 32, false, false, 0, 0);
	_x = pdf_image_surface(_d, _s);
	_y = pdf_image_sprite(_d, _spr);
	_c = pdf_image_surface(_d, _s, true);
	t_ok(_x >= 0 && _y >= 0 && _c >= 0, "surface and sprite: " + pdf_error());
	pdf_fill(_d, #ff00ff);
	pdf_rectangle(_d, 10, 300, 200, 60);
	pdf_image_draw(_d, _x, 20, 310);
	pdf_image_draw(_d, _y, 70, 310);
	pdf_image_draw(_d, _c, 120, 310);
	surface_free(_s);
	sprite_delete(_spr);
	_b = t_view(_d);
	_p = t_pixels(_b, 1, 1);
	for (i = 0; i < _n; i++) {
		_x = 10 + (i mod 5) * 80;
		_y = 10 + (i div 5) * 60;
		_c = i == 6 || i == 7 ? [] : _want;
		for (var k = 0; k < array_length(_c); k++) {
			if (k == 0 && (i == 4 || i == 5)) t_colour(_p, _x + 16, _y + 12, c_white, _names[i] + ", see-through");
			else t_colour(_p, _x + 16 + (k mod 2) * 32, _y + 12 + (k div 2) * 24, _c[k], _names[i] + " part " + string(k), i == 8 ? 60 : (i < 2 ? 8 : 3));
		}
	}
	t_colour(_p, 10 + 80 + 16, 70 + 12, #5b5b5b, "grey.png", 4);
	t_colour(_p, 10 + 160 + 16, 70 + 12, c_black, "bits.png, dark");
	t_colour(_p, 10 + 160 + 48, 70 + 12, c_white, "bits.png, light");
	t_colour(_p, 110, 170, _want[1], "twice as large");
	// turned a quarter against the clock: what was right above is left above
	t_colour(_p, 220, 158, _want[1], "turned, left above");
	t_colour(_p, 244, 158, _want[3], "turned, right above");
	t_colour(_p, 220, 190, _want[0], "turned, left below");
	t_colour(_p, 348, 162, #fce38e, "half see-through");
	t_colour(_p, 25, 325, #40c080, "surface");
	t_colour(_p, 45, 325, #ff00ff, "surface, see-through");
	t_colour(_p, 75, 325, #40c080, "sprite");
	t_colour(_p, 95, 325, #ff00ff, "sprite, see-through");
	t_colour(_p, 125, 325, #40c080, "opaque surface");
	t_colour(_p, 145, 325, c_black, "opaque surface, no hole");
	t_done(_d, _b, _p);
}

// ------------------------------------------------------------------ links, bookmarks, several pages

function t_links() {
	var _d = pdf_create(), _b, _l, i, _file = "gmpdf_test.pdf";
	pdf_page(_d, [200, 200]);
	pdf_link(_d, 10, 20, 30, 40, "https://example.com/a(b)?ü=1");
	pdf_link(_d, 60, 20, 30, 40, 3);
	pdf_bookmark(_d, "One – Ä");
	pdf_page(_d, [200, 200]);
	pdf_bookmark(_d, "Two", 5);          // not deeper than one step
	pdf_bookmark(_d, "Two again", 1, 100);
	pdf_page(_d, [200, 200]);
	pdf_bookmark(_d, "Three (3)");
	for (i = 1; i <= 3; i++) {
		pdf_page_select(_d, i);
		pdf_text(_d, 10, 180, $"page {i} of {pdf_pages(_d)}");
	}
	t_ok(pdf_save(_d, _file), "pdf_save: " + pdf_error());
	_b = pdf_open(_file);
	if (t_ok(_b != undefined, "open the saved file: " + pdf_error())) {
		_l = pdf_book_links(_b, 1);
		t_is(array_length(_l), 2, "links");
		if (array_length(_l) == 2) {
			t_ok(string_pos("https://example.com/a(b)?", _l[0].url) == 1 && string_length(_l[0].url) > 27, "address: " + _l[0].url);
			t_is([_l[0].x, _l[0].y, _l[0].width, _l[0].height], [10, 20, 30, 40], "place");
			t_is(_l[1].page, 3, "to page 3");
		}
		_l = pdf_book_bookmarks(_b);
		t_is(array_length(_l), 4, "bookmarks");
		if (array_length(_l) == 4) {
			t_is([_l[0].title, _l[1].title, _l[2].title, _l[3].title], ["One – Ä", "Two", "Two again", "Three (3)"], "titles");
			t_is([_l[0].level, _l[1].level, _l[2].level, _l[3].level], [0, 1, 1, 0], "levels");
			t_is([_l[0].page, _l[1].page, _l[2].page, _l[3].page], [1, 2, 2, 3], "pages");
		}
		t_is(string_trim(pdf_book_text(_b, 2)), "page 2 of 3", "went back to page 2");
		_l = pdf_book_search(_b, "of 3");
		t_is(array_length(_l), 3, "found on every page");
		if (array_length(_l) == 3) t_is(_l[2].page, 3, "the last hit");
		pdf_close(_b);
	}
	// writing again gives the same
	var _x = pdf_to_buffer(_d), _y = pdf_to_buffer(_d);
	t_is(buffer_md5(_x, 0, buffer_get_size(_x)), buffer_md5(_y, 0, buffer_get_size(_y)), "the same twice");
	buffer_delete(_x);
	buffer_delete(_y);
	pdf_free(_d);
}

// ------------------------------------------------------------------ the same everywhere

function t_same() {
	// what is drawn, before it is packed: it has to be the same letters on every platform
	var _d = pdf_create(), _f = pdf_font_add(_d, "fonts/lora.ttf"), i, _c;
	pdf_page(_d);
	random_set_seed(5);
	for (i = 0; i < 200; i++) {
		_c = i / 7;
		pdf_fill(_d, make_colour_rgb(i, 255 - i, i * 7 mod 256), (i mod 10) / 10 + 0.05);
		pdf_push(_d);
		pdf_move(_d, 300 + _c * 5.123, 400 - _c * 3.7);
		pdf_turn(_d, i * 13.7);
		pdf_scale(_d, 0.5 + _c / 20, 1);
		pdf_rectangle(_d, _c, -_c, 20.0625, 10.3, i mod 4);
		pdf_path(_d, "M10 10 A 30 50 -45 0 1 62.55 110.45 S 20 20 5 5 T 40 50 Q1 2 3.5-4.5z", i, i, 0.1);
		pdf_font(_d, _f, 5 + i / 10);
		pdf_text(_d, 0, 0, "Größe " + string(i), i * 2);
		pdf_pop(_d);
	}
	_c = buffer_md5(_d.now.content, 0, buffer_tell(_d.now.content));
	t_log($"content {_c}, {buffer_tell(_d.now.content)} bytes");
	t_is(_c, "1195b75350404d2f64a9107be861f7c9", "the page is the same on every platform");
	pdf_free(_d);
}

// ------------------------------------------------------------------ mistakes

function t_wrong() {
	var _d = pdf_create(), _b = buffer_create(100, buffer_fixed, 1), i, _bad = [undefined, "x", -1, {}, [], pointer_null, 7], _n, _book;
	t_ok(!pdf_text(_d, 0, 0, "no page yet") && string_pos("pdf_page", pdf_error()) > 0, "no page yet");
	t_is(pdf_error(), "", "the error is cleared");
	t_is(pdf_to_buffer(_d), -1, "no page to write");
	t_is(pdf_page(_d, "B7"), 0, "no such size");
	t_is(pdf_page(_d, [1, 1]), 0, "too small");
	t_is(pdf_page(_d, [infinity, 10]), 0, "too large");
	t_is(pdf_page(_d, [200, 200]), 1, "a good one");
	t_ok(!pdf_page_select(_d, 2), "no second page");
	t_ok(!pdf_rectangle(_d, NaN, 0, 1, 1), "NaN");
	t_ok(!pdf_rectangle(_d, "a", 0, 1, 1), "a text as a place");
	t_ok(!pdf_polygon(_d, [1, 2, 3]), "half a point");
	t_ok(!pdf_path(_d, "M 1 X 2"), "a wrong path");
	t_ok(!pdf_path(_d, 12), "no path");
	t_ok(!pdf_scale(_d, 0), "scale 0");
	t_ok(!pdf_font(_d, "Comic Sans", 12), "no such font");
	t_ok(!pdf_font(_d, 99, 12), "no such font number");
	t_ok(!pdf_font(_d, "Helvetica", 0), "size 0");
	t_ok(!pdf_link(_d, 0, 0, 1, 1, 0), "page 0");
	t_is(pdf_image(_d, "nothing.png"), -1, "no such picture");
	t_is(pdf_image(_d, _b), -1, "no picture at all");
	t_is(pdf_font_add(_d, _b), -1, "no font at all");
	t_ok(!pdf_image_draw(_d, 5, 0, 0), "no such picture number");
	t_ok(!pdf_stroke(_d, c_red, 1, 1, [0, 0]), "a dash of nothing");
	for (i = 0; i < array_length(_bad); i++) {
		_n = _bad[i];
		t_ok(!pdf_text(_n, 0, 0, "x") && !pdf_save(_n, "x.pdf") && !pdf_free(_n) && pdf_page(_n) == 0, $"no document: {_n}");
		t_ok(pdf_book_pages(_n) == 0 && pdf_book_text(_n, 1) == "" && !pdf_close(_n) && pdf_book_buffer(_n, 1, 10) == -1, $"no book: {_n}");
		t_ok(pdf_open(_n) == undefined, $"no file: {_n}");
	}
	t_ok(pdf_open(_b) == undefined && string_pos("isn't a PDF", pdf_error()) > 0, "a buffer of zeros");
	t_ok(pdf_open("test/p.jpg") == undefined, "a picture is no PDF");
	_book = t_view(_d);
	if (_book != undefined) {
		t_is(pdf_book_text(_book, 0), "", "page 0");
		t_is(pdf_book_text(_book, 2), "", "page 2 of 1");
		t_is(pdf_book_text(_book, 1.5), "", "page one and a half");
		t_is(pdf_book_buffer(_book, 1, 100000), -1, "a picture too large");
		t_is(array_length(pdf_book_search(_book, "")), 0, "no words");
		pdf_close(_book);
	}
	pdf_free(_d);
	t_ok(!pdf_text(_d, 0, 0, "x"), "a freed document");
	buffer_delete(_b);
	// damaged files: any answer is good, but nothing may crash
	var _file = buffer_load("gmpdf_test.pdf"), _size = buffer_get_size(_file), _c, k, _opened = 0;
	random_set_seed(11);
	for (i = 0; i < 300; i++) {
		_c = buffer_create(_size, buffer_fixed, 1);
		buffer_copy(_file, 0, _size, _c, 0);
		repeat (1 + irandom(12)) buffer_poke(_c, irandom(_size - 1), buffer_u8, irandom(255));
		if (i mod 5 == 0) buffer_resize(_c, 20 + irandom(_size - 21));
		_book = pdf_open(_c);
		if (_book != undefined) {
			_opened++;
			for (k = 1; k <= min(4, pdf_book_pages(_book)); k++) {
				pdf_book_text(_book, k);
				pdf_book_search(_book, "page", k, k);
				pdf_book_links(_book, k);
				_n = pdf_book_buffer(_book, k, 40);
				if (_n >= 0) buffer_delete(_n);
			}
			pdf_book_bookmarks(_book);
			pdf_book_info(_book);
			pdf_close(_book);
		}
		buffer_delete(_c);
	}
	buffer_delete(_file);
	t_ok(_opened > 0 && _opened < 300, $"{_opened} of 300 damaged files could be opened, none crashed");
}

// ------------------------------------------------------------------ how fast

function t_speed() {
	var _t = get_timer(), _d = pdf_create(), _f = pdf_font_add(_d, "fonts/lora.ttf"), i, _b, _size, _book, _text = string_repeat("The lighthouse keeper wrote a letter every evening, and every morning the sea took it away. ", 40), _r, _p;
	t_log($"open a font {(get_timer() - _t) / 1000} ms");
	_t = get_timer();
	for (i = 0; i < 20; i++) {
		pdf_page(_d);
		pdf_font(_d, _f, 12);
		pdf_align(_d, PDF_JUSTIFY);
		_r = pdf_text_box(_d, 50, 50, 495, _text, 740);
	}
	_t = get_timer() - _t;
	t_log($"write 20 full pages {_t / 1000} ms, {_t / 20000} ms a page");
	_t = get_timer();
	_b = pdf_to_buffer(_d);
	_size = buffer_get_size(_b);
	t_log($"make the file {(get_timer() - _t) / 1000} ms, {_size} bytes");
	t_ok(_size < 120000, "only the letters that are used are in the file");
	_t = get_timer();
	_book = pdf_open(_b);
	t_log($"open it {(get_timer() - _t) / 1000} ms");
	buffer_delete(_b);
	if (_book != undefined) {
		_t = get_timer();
		for (i = 1; i <= 10; i++) buffer_delete(pdf_book_buffer(_book, i, 1000));
		t_log($"draw a page 1000 pixels wide {(get_timer() - _t) / 10000} ms");
		_t = get_timer();
		_r = array_length(pdf_book_search(_book, "lighthouse"));
		t_log($"search 20 pages {(get_timer() - _t) / 1000} ms, {_r} hits");
		t_is(_r, 800, "hits");
		pdf_close(_book);
	}
	pdf_free(_d);
}
