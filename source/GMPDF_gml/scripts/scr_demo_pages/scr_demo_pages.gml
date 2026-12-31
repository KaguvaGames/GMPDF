// The small examples: one for each thing GMPDF can do. Each one makes a real PDF and shows it with the reader.

function demo_pages() {
	return [
		{ name: "The wizard's press", about: "A game prints a book about its hero, with his photo, and opens it.", make: function() { return new DemoBook(); } },
		{ name: "A certificate", about: "Made again at every tap: name, colour, format. Save it as a file.", make: function() { return new DemoCertificate(); } },
		{ name: "Read a PDF", about: "Turn pages, make them larger, search, follow links and bookmarks.", make: function() { return new DemoReader(); } },
		{ name: "Texts", about: "Fonts, columns, straight edges, and a text that goes on in the next column.", make: function() { return new DemoTexts(); } },
		{ name: "Drawings", about: "Shapes, gradients, dashes, cut-outs, and paths from SVG files.", make: function() { return new DemoDrawings(); } },
		{ name: "Pictures", about: "Sprites, surfaces and screenshots in a PDF, with see-through parts.", make: function() { return new DemoPictures(); } }
	];
}

/// One page of a PDF on the screen. Give it a document and it shows it: written, opened and drawn as sharp as the screen
function DemoView() constructor {
	book = undefined;
	image = -1;
	image_page = 0;
	image_width = 0;
	bytes = 0;
	took = 0;

	static finish = function() {
		if (surface_exists(image)) surface_free(image);
		if (book != undefined) pdf_close(book);
		book = undefined;
	};

	/// True when the reader can work. In a browser it starts it and waits
	static ready = function() {
		if (pdf_reader_state() == "off") pdf_reader_start();
		return pdf_reader_state() == "ready";
	};

	static show = function(_doc) {
		var _t = get_timer(), _b = pdf_to_buffer(_doc);
		if (_b < 0) return false;
		bytes = buffer_get_size(_b);
		took = (get_timer() - _t) / 1000;
		if (book != undefined) pdf_close(book);
		book = pdf_open(_b);
		buffer_delete(_b);
		image_page = 0;
		return book != undefined;
	};

	/// Draws a page into this place. Returns where it is, [x, y, how many pixels a point has], or undefined
	static draw = function(_page, _x, _y, _w, _h) {
		if (book == undefined) {
			demo_text(_x, _y, pdf_reader_state() == "missing" ? "This game has no PDF reader." : "The reader is coming...", _w, _h / 24, #a9bccb);
			return undefined;
		}
		var _pw = pdf_book_width(book, _page), _ph = pdf_book_height(book, _page), _k = min(_w / _pw, _h / _ph), _wide = max(8, round(_pw * _k));
		if (image_page != _page || image_width != _wide || !surface_exists(image)) {
			image = pdf_book_surface(book, _page, _wide, 0, c_white, image);
			image_page = _page;
			image_width = _wide;
		}
		_x = round(_x + (_w - _pw * _k) / 2);
		_y = round(_y + (_h - _ph * _k) / 2);
		demo_plate(_x + 5, _y + 7, _pw * _k, _ph * _k, c_black, 0.35, 6);
		if (surface_exists(image)) draw_surface(image, _x, _y);
		return [_x, _y, _k];
	};
}

/// Buttons under each other. Returns the one that was tapped, or -1
function demo_list(_x, _y, _w, _size, _names, _chosen = -1) {
	var _r = -1;
	for (var i = 0; i < array_length(_names); i++) if (demo_button(_x, _y + i * _size * 2.5, _w, _size * 2.1, _names[i], _size, i == _chosen ? true : undefined)) _r = i;
	return _r;
}

// ------------------------------------------------------------------ a certificate

function DemoCertificate() constructor {
	view = new DemoView();
	who = 0;
	tint = 0;
	form = 0;
	fresh = true;
	said = "";
	static names = ["Mila", "Zoë Müller", "Łukasz", "Дмитрий", "Captain Biscuit"];
	static tints = [ #1f4e8c, #8c2f39, #2f6b3f, #6b3fa0];
	static forms = ["A4", "Letter", "A6"];
	static finish = function() { view.finish(); };
	static step = function(_dt) {};

	static make = function() {
		var _d = pdf_create({ title: "Certificate", author: "Your game", subject: "For " + names[who] }), _c = tints[tint], _f, _w, _h, i;
		pdf_page(_d, forms[form], true);
		// drawn for A4, and scaled to the paper that was chosen
		_w = pdf_page_width(_d);
		_h = pdf_page_height(_d);
		pdf_scale(_d, _w / 842, _h / 595);
		_f = pdf_font_add(_d, "fonts/lora.ttf");
		pdf_gradient(_d, 421, 280, 421, 900, [c_white, merge_colour(_c, c_white, 0.75)], true);
		pdf_rectangle(_d, 0, 0, 842, 595);
		// waves, as on bank notes
		pdf_fill(_d, -1);
		for (i = 0; i < 26; i++) {
			pdf_stroke(_d, _c, 0.6, 0.30);
			pdf_path(_d, $"M30 {40 + i * 3}C200 {-40 + i * 9} 420 {150 - i * 5} 812 {30 + i * 4}", 0, 0);
			pdf_path(_d, $"M30 {480 + i * 3}C300 {560 - i * 8} 560 {420 + i * 8} 812 {490 + i * 2}", 0, 0);
		}
		pdf_stroke(_d, _c, 5);
		pdf_rectangle(_d, 26, 26, 790, 543, 10);
		pdf_stroke(_d, #c9a24a, 1.5);
		pdf_rectangle(_d, 36, 36, 770, 523, 6);
		pdf_stroke(_d, -1);
		pdf_align(_d, fa_center, 1.3, 8);
		pdf_fill(_d, #333333);
		pdf_font(_d, _f, 20);
		pdf_text(_d, 425, 120, "HIGH SCORE");
		pdf_align(_d, fa_center, 1.3);
		pdf_font(_d, _f, 64);
		pdf_fill(_d, _c);
		pdf_text(_d, 421, 178, names[who]);
		pdf_font(_d, _f, 20);
		pdf_fill(_d, #333333);
		pdf_text(_d, 421, 290, "caught 128 falling stars\nand let only one of them go.");
		pdf_push(_d);
		pdf_move(_d, 421, 440);
		pdf_gradient(_d, -15, -20, 40, 40, [ #ffeeb0, #d8a23a, #916013], true);
		demo_book_star(_d, 0, 0, 58, 24, 0.88);
		pdf_fill(_d, _c);
		pdf_circle(_d, 0, 0, 40);
		pdf_fill(_d, #ffe9a8);
		demo_book_star(_d, 0, 1, 27);
		pdf_pop(_d);
		return _d;
	};

	static draw = function(_x, _y, _w, _h, _size) {
		if (view.ready() && fresh) {
			var _d = make();
			view.show(_d);
			pdf_free(_d);
			fresh = false;
		}
		var _tall = _h > _w, _cw = _tall ? _w : _size * 13, _px = _tall ? _x : _x + _cw + _size, _ph = _tall ? _h * 0.5 : _h, _by = _tall ? _y + _ph + _size : _y, _r;
		view.draw(1, _px, _y, _tall ? _w : _w - _cw - _size, _ph);
		_r = demo_list(_x, _by, _cw, _size, ["Name: " + names[who], "Colour", "Paper: " + forms[form], "Save as a file"]);
		if (_r == 0) who = (who + 1) mod array_length(names);
		if (_r == 1) tint = (tint + 1) mod array_length(tints);
		if (_r == 2) form = (form + 1) mod array_length(forms);
		if (_r >= 0 && _r < 3) {
			fresh = true;
			said = "";
		}
		if (_r == 3) {
			var _doc = make();
			said = pdf_save(_doc, "gmpdf_certificate.pdf") ? "gmpdf_certificate.pdf is in the save folder of the game" : pdf_error();
			pdf_free(_doc);
		}
		demo_text(_x, _by + _size * 10.4, said != "" ? said : $"{view.bytes} bytes, written in {string_format(view.took, 0, 1)} ms", _cw, _size * 0.85, #a9bccb);
	};
}

// ------------------------------------------------------------------ the reader

function DemoReader() constructor {
	view = new DemoView();
	now = 1;
	words = ["wizard", "dragon", "tea", "moon", ""];
	word = 4;
	hits = [];
	marks = [];
	static finish = function() { view.finish(); };
	static step = function(_dt) {
		if (view.book == undefined) return;
		if (keyboard_check_pressed(vk_right)) now = min(now + 1, pdf_book_pages(view.book));
		if (keyboard_check_pressed(vk_left)) now = max(now - 1, 1);
	};
	static draw = function(_x, _y, _w, _h, _size) {
		if (view.ready() && view.book == undefined) {
			var _d = demo_book_make(-1);
			view.show(_d);
			pdf_free(_d);
			if (view.book != undefined) marks = pdf_book_bookmarks(view.book);
		}
		var _tall = _h > _w, _cw = _tall ? _w : _size * 15, _px = _tall ? _x : _x + _cw + _size, _pw = _tall ? _w : _w - _cw - _size, _ph = _tall ? _h * 0.6 : _h, _ly = _tall ? _y + _ph + _size * 0.6 : _y, _at = view.draw(now, _px, _y, _pw, _ph), i, k, _b, _l, _names, _r, _bw;
		if (_at == undefined) return;
		// the hits of the search
		for (i = 0; i < array_length(hits); i++) if (hits[i].page == now) for (k = 0; k < array_length(hits[i].boxes); k++) {
			_b = hits[i].boxes[k];
			gpu_set_blendmode_ext(bm_dest_colour, bm_zero);
			draw_set_colour(#ffd84a);
			draw_rectangle(_at[0] + _b[0] * _at[2], _at[1] + _b[1] * _at[2], _at[0] + (_b[0] + _b[2]) * _at[2], _at[1] + (_b[1] + _b[3]) * _at[2], false);
			gpu_set_blendmode(bm_normal);
			draw_set_colour(c_white);
		}
		// links lead to other pages
		_l = pdf_book_links(view.book, now);
		for (i = 0; i < array_length(_l); i++) {
			var _lx = _at[0] + _l[i].x * _at[2], _ly2 = _at[1] + _l[i].y * _at[2], _lw = _l[i].width * _at[2], _lh = _l[i].height * _at[2], _over = point_in_rectangle(obj_demo.mouse_was_x, obj_demo.mouse_was_y, _lx, _ly2, _lx + _lw, _ly2 + _lh);
			draw_set_colour(#35508f);
			draw_set_alpha(_over ? 0.25 : 0.08);
			draw_rectangle(_lx, _ly2, _lx + _lw, _ly2 + _lh, false);
			draw_set_alpha(1);
			draw_set_colour(c_white);
			if (_over && obj_demo.clicked && _l[i].page > 0) {
				obj_demo.clicked = false;
				now = _l[i].page;
				return;
			}
		}
		// pages, search, bookmarks
		_bw = (_cw - _size * 0.6) / 2;
		if (demo_button(_x, _ly, _bw, _size * 2.1, "Page back", _size, undefined, now > 1)) now--;
		if (demo_button(_x + _bw + _size * 0.6, _ly, _bw, _size * 2.1, "Next page", _size, undefined, now < pdf_book_pages(view.book))) now++;
		if (demo_button(_x, _ly + _size * 2.5, _cw, _size * 2.1, words[word] == "" ? "Search for a word" : $"\"{words[word]}\": {array_length(hits)} places", _size)) {
			word = (word + 1) mod array_length(words);
			hits = words[word] == "" ? [] : pdf_book_search(view.book, words[word]);
			if (array_length(hits) > 0) now = hits[0].page;
		}
		_names = [];
		for (i = 0; i < array_length(marks); i++) array_push(_names, marks[i].title);
		k = -1;
		for (i = 0; i < array_length(marks); i++) if (marks[i].page == now) k = i;
		if (_tall) {
			demo_text(_x, _ly + _size * 5.2, $"Page {now} of {pdf_book_pages(view.book)}" + (k >= 0 ? ": " + _names[k] : ""), _cw, _size, #a9bccb);
			return;
		}
		demo_text(_x, _ly + _size * 5.4, $"Page {now} of {pdf_book_pages(view.book)}", _cw, _size, #a9bccb);
		_r = demo_list(_x, _ly + _size * 7.4, _cw, _size, _names, k);
		if (_r >= 0) now = marks[_r].page;
	};
}

// ------------------------------------------------------------------ texts

function DemoTexts() constructor {
	view = new DemoView();
	columns = 2;
	align = 1;
	face = 0;
	fresh = true;
	static edges = ["left", "both straight", "middle"];
	static aligns = [fa_left, PDF_JUSTIFY, fa_center];
	static faces = ["Lora (a file)", "Helvetica", "Courier"];
	static finish = function() { view.finish(); };
	static step = function(_dt) {};
	static make = function() {
		var _d = pdf_create({ title: "Texts" }), i, _r, _w, _f = face == 0 ? pdf_font_add(_d, "fonts/lora.ttf") : (face == 1 ? "Helvetica" : "Courier"), _t;
		pdf_page(_d, "A5", true);
		pdf_fill(_d, #fffdf6);
		pdf_rectangle(_d, 0, 0, pdf_page_width(_d), pdf_page_height(_d));
		pdf_fill(_d, #1f4e8c);
		pdf_font(_d, _f, 24);
		pdf_text(_d, 36, 28, "The Lighthouse Post");
		pdf_fill(_d, #c0392b);
		pdf_font(_d, _f, 10);
		pdf_align(_d, fa_right);
		pdf_text(_d, 559, 42, "No. 128 – 3 shells");
		pdf_stroke(_d, #1f4e8c, 1.5);
		pdf_line(_d, 36, 66, 559, 66);
		pdf_stroke(_d, -1);
		pdf_fill(_d, #222222);
		pdf_font(_d, _f, 10.5);
		pdf_align(_d, aligns[align], 1.35);
		_t = "The lighthouse keeper has painted the lamp room blue, because the gulls had asked for it. \"They sit there all day,\" she says, \"so they may choose the colour.\" The gulls were not available for comment.\nThe ferry was late again on Tuesday. A whale had fallen asleep in front of the harbour, and nobody wanted to wake it. The captain sang quietly until it moved. Passengers were given soup.\n";
		_t += "The baker looks for the person who eats the middle of the bread and leaves the crust. She isn't angry. She would only like to sell the crusts to the same person.\nWeather: fog in the morning, then a different kind of fog. In the evening the fog lifts a little, to see who is there.\nLost: one left boot, green. Found: one right boot, green. The owners may want to talk to each other.\n";
		_t += "In the next issue: how to fold a map, by somebody who can. And the great question of the winter: is it still an island when the sea has frozen?";
		_w = (523 - (columns - 1) * 18) / columns;
		// the largest letters that fill the columns
		for (i = 17; i > 7; i -= 0.5) {
			pdf_font(_d, _f, i);
			if (pdf_text_height(_d, _w, _t) < columns * 295) break;
		}
		for (i = 0; i < columns; i++) {
			_r = pdf_text_box(_d, 36 + i * (_w + 18), 78, _w, _t, 312);
			_t = _r.rest;            // what doesn't fit goes on in the next column
			if (_t == "") break;
		}
		return _d;
	};
	static draw = function(_x, _y, _w, _h, _size) {
		if (view.ready() && fresh) {
			var _d = make();
			view.show(_d);
			pdf_free(_d);
			fresh = false;
		}
		var _tall = _h > _w, _cw = _tall ? _w : _size * 13, _px = _tall ? _x : _x + _cw + _size, _ph = _tall ? _h * 0.5 : _h, _r;
		view.draw(1, _px, _y, _tall ? _w : _w - _cw - _size, _ph);
		_r = demo_list(_x, _tall ? _y + _ph + _size : _y, _cw, _size, [ $"Columns: {columns}", "Edges: " + edges[align], "Font: " + faces[face]]);
		if (_r == 0) columns = columns mod 4 + 1;
		if (_r == 1) align = (align + 1) mod 3;
		if (_r == 2) face = (face + 1) mod 3;
		if (_r >= 0) fresh = true;
	};
}

// ------------------------------------------------------------------ drawings

function DemoDrawings() constructor {
	view = new DemoView();
	made = false;
	static finish = function() { view.finish(); };
	static step = function(_dt) {};
	static make = function() {
		var _d = pdf_create({ title: "Drawings" }), i, k, _sea = [ #2d5a86, #1f4469, #14304f];
		pdf_page(_d, [600, 380]);
		pdf_gradient(_d, 0, 0, 0, 380, [ #13294b, #2f5d8c, #f0a868, #f7d9a8]);
		pdf_rectangle(_d, 0, 0, 600, 380);
		pdf_gradient(_d, 430, 250, 430, 380, [ #fffbe0, #ffd27a], true);
		pdf_circle(_d, 430, 250, 46);
		random_set_seed(2);
		for (i = 0; i < 60; i++) {
			pdf_fill(_d, c_white, 0.3 + random(0.6));
			demo_book_star(_d, random(600), random(140), 1 + random(2.5), 4, 0.3);
		}
		pdf_fill(_d, #35557d);
		pdf_path(_d, "M0 300L70 210L120 260L200 160L270 250L330 200L420 290L500 230L600 300V380H0Z");
		// the sea, and a way of light on it
		pdf_gradient(_d, 0, 290, 0, 380, [ #f0a868, #274c74, #12294a]);
		pdf_rectangle(_d, 0, 290, 600, 90);
		for (i = 0; i < 14; i++) {
			pdf_fill(_d, #ffe9b0, 0.75 - i * 0.04);
			pdf_rectangle(_d, 430 - 40 + (i * 37 mod 22), 293 + i * 6, 58 - (i * 23 mod 26), 2, 1);
		}
		// a ship with sails
		pdf_push(_d);
		pdf_move(_d, 180, 312);
		pdf_turn(_d, -3);
		pdf_fill(_d, #5a2d1a);
		pdf_path(_d, "M-78 0Q-70 34 -50 36H46Q70 32 84 -6Q40 8 -40 4Z");
		pdf_fill(_d, #e8b04a);
		for (i = 0; i < 5; i++) pdf_circle(_d, -40 + i * 21, 17, 3.6);
		pdf_stroke(_d, #3a1c10, 4);
		pdf_line(_d, -8, 4, -8, -120);
		pdf_line(_d, 40, 2, 40, -86);
		pdf_stroke(_d, -1);
		pdf_gradient(_d, -60, 0, 40, 0, [ #fff8e8, #e2c9a0]);
		pdf_path(_d, "M-12 -112C-48 -84 -60 -50 -58 -12C-40 -20 -26 -18 -12 -10Z");
		pdf_path(_d, "M-3 -114C26 -90 38 -56 33 -14C20 -20 8 -18 -3 -10Z");
		pdf_path(_d, "M44 -80C66 -60 76 -34 76 -10C64 -16 54 -14 44 -8Z");
		pdf_fill(_d, #c0392b);
		pdf_path(_d, "M-8 -120L-36 -128L-8 -136Z");
		pdf_pop(_d);
		// waves in front
		for (k = 0; k < 3; k++) {
			pdf_fill(_d, _sea[k], 0.92);
			var _p = $"M-20 {342 + k * 12}";
			for (i = 0; i < 17; i++) _p += $"q10 {-9 + k} 20 0t20 0";
			pdf_path(_d, _p + "V380H-20Z", -k * 9, 0);
		}
		// a round window cut out of nothing: dashes, thick lines, a clip
		pdf_push(_d);
		pdf_clip(_d, 500, 24, 76, 76, 38);
		pdf_fill(_d, #1b7a78);
		pdf_rectangle(_d, 500, 24, 76, 76);
		pdf_fill(_d, #f2c14e);
		pdf_path(_d, "M538 34c12 8 20 20 18 34c-8 4 -12 10 -12 18h-12c0 -8 -4 -14 -12 -18c-2 -14 6 -26 18 -34z");
		pdf_pop(_d);
		pdf_fill(_d, -1);
		pdf_stroke(_d, #ffe9b0, 3, 1, [9, 5]);
		pdf_circle(_d, 538, 62, 41);
		return _d;
	};
	static draw = function(_x, _y, _w, _h, _size) {
		if (view.ready() && !made) {
			var _d = make();
			view.show(_d);
			pdf_free(_d);
			made = true;
		}
		view.draw(1, _x, _y, _w, _h - _size * 3);
		demo_text(_x, _y + _h - _size * 2.2, $"All of it is lines and curves, sharp at any size, in a file of {view.bytes} bytes.", _w, _size, #a9bccb);
	};
}

// ------------------------------------------------------------------ pictures

function DemoPictures() constructor {
	view = new DemoView();
	fresh = 2;               // the second frame has a whole picture to photograph
	paint = -1;
	static finish = function() {
		view.finish();
		if (surface_exists(paint)) surface_free(paint);
	};
	static step = function(_dt) {};
	/// Something round, see-through at its edge, on a surface
	static ball = function(_c) {
		var _s = surface_create(128, 128), i;
		surface_set_target(_s);
		draw_clear_alpha(_c, 0);
		gpu_set_blendmode_ext(bm_one, bm_zero);
		for (i = 63; i > 0; i--) {
			draw_set_alpha(clamp((64 - i) / 26, 0, 1));
			draw_set_colour(merge_colour(c_white, _c, clamp(i / 46, 0, 1)));
			draw_circle(63 - (63 - i) * 0.25, 63 - (63 - i) * 0.25, i, false);
		}
		draw_set_alpha(1);
		draw_set_colour(c_white);
		gpu_set_blendmode(bm_normal);
		surface_reset_target();
		return _s;
	};
	static make = function(_shot) {
		var _d = pdf_create({ title: "Pictures" }), i, _s, _c = [ #e0503a, #3a8ee0, #45b060, #c060d0], _i;
		pdf_page(_d, "A5", true);
		pdf_fill(_d, #fffdf6);
		pdf_rectangle(_d, 0, 0, pdf_page_width(_d), pdf_page_height(_d));
		pdf_fill(_d, #1f4e8c);
		pdf_font(_d, "Times-Bold", 24);
		pdf_text(_d, 36, 26, "Pictures from the game");
		// stripes, to see what shines through
		for (i = 0; i < 13; i++) {
			pdf_fill(_d, i mod 2 == 0 ? #f0d9a0 : #dfeaf2);
			pdf_rectangle(_d, 36 + i * 17, 70, 17, 150);
		}
		for (i = 0; i < 4; i++) {
			_s = ball(_c[i]);
			_i = pdf_image_surface(_d, _s);
			surface_free(_s);
			pdf_image_draw(_d, _i, 42 + (i mod 2) * 92 + (i div 2) * 30, 76 + (i div 2) * 56, 88);
		}
		pdf_image_draw(_d, _i, 36, 240, 60, 0, 0, 0.35);
		pdf_image_draw(_d, _i, 106, 240, 60, 0, 0, 0.65);
		pdf_image_draw(_d, _i, 176, 240, 60);
		if (_shot >= 0) {
			_i = pdf_image_surface(_d, _shot, true);
			pdf_push(_d);
			pdf_clip(_d, 286, 70, 272, 170, 12);
			pdf_image_draw(_d, _i, 286, 70, 272);
			pdf_pop(_d);
			pdf_push(_d);
			pdf_fill(_d, c_white);
			pdf_stroke(_d, #bbbbbb, 0.7);
			pdf_move(_d, 420, 320);
			pdf_turn(_d, 7);
			pdf_rectangle(_d, -84, -54, 168, 116);
			pdf_image_draw(_d, _i, -76, -47, 152, 152 * pdf_image_height(_d, _i) / pdf_image_width(_d, _i));
			pdf_pop(_d);
		}
		pdf_fill(_d, #444444);
		pdf_font(_d, "Times-Italic", 11);
		pdf_text(_d, 36, 312, "Surfaces with soft edges, drawn once and\nused as often as you like.");
		pdf_text(_d, 286, 246, "A screenshot of the page before this one.");
		return _d;
	};
	static draw = function(_x, _y, _w, _h, _size) {
		if (fresh > 0 && view.ready()) {
			fresh--;
			if (fresh == 0) {
				// a screenshot: any surface will do, here a small sunset with the words of the menu
				if (!surface_exists(paint)) paint = surface_create(640, 400);
				surface_set_target(paint);
				draw_rectangle_colour(0, 0, 640, 400, #13294b, #13294b, #f0a868, #f0a868, false);
				draw_set_colour(#ffd27a);
				draw_circle(460, 270, 60, false);
				draw_set_colour(#1b3a5c);
				draw_triangle(-40, 400, 170, 150, 380, 400, false);
				draw_set_colour(#14304f);
				draw_triangle(220, 400, 400, 230, 660, 400, false);
				draw_set_colour(c_white);
				demo_text(30, 24, "Level 7", 600, 44);
				demo_text(30, 78, "Score 12 800", 600, 26, #ffe9b0);
				surface_reset_target();
				var _d = make(paint);
				view.show(_d);
				pdf_free(_d);
			}
		}
		view.draw(1, _x, _y, _w, _h - _size * 3);
		demo_text(_x, _y + _h - _size * 2.2, $"{view.bytes} bytes. JPEG files go in as they are, everything else without loss.", _w, _size, #a9bccb);
	};
}

// ------------------------------------------------------------------ the film and the pictures

function demo_film_start() {
	with (obj_demo) {
		window_set_size(1280, 720);
		display_set_gui_size(1280, 720);
		open(0);
	}
}

function demo_film_step() {
	with (obj_demo) if (film > 1 && page.at >= page.total - 0.1) game_end();
}

function demo_film_draw() {
	with (obj_demo) {
		var _a = clamp((page.at - page.total + 3) * 2, 0, 1);
		if (_a > 0) {
			draw_set_alpha(_a * 0.5);
			draw_rectangle_colour(0, 0, 1280, 720, c_black, c_black, c_black, c_black, false);
			draw_set_alpha(1);
			draw_set_halign(fa_center);
			draw_set_valign(fa_top);
			draw_text_transformed_colour(640, 250, "GMPDF", 2.6, 2.6, 0, #ffd479, #ffd479, #ffd479, #ffd479, _a);
			draw_text_transformed_colour(640, 400, "Make PDF files in your game, and show them", 0.8, 0.8, 0, c_white, c_white, c_white, c_white, _a);
			draw_set_halign(fa_left);
		}
		if (page.book != undefined) {
			screen_save("gmpdf_show/" + string_replace_all(string_format(film, 5, 0), " ", "0") + ".png");
			film++;
		}
	}
}

function demo_shots_step() {
	with (obj_demo) {
		// the first page gets pictures at several moments, all others one
		var _p = shot_at div 90, _k = shot_at mod 90, _n = array_length(pages);
		if (_p > _n * 2 + 1) {
			show_debug_message("shots done");
			game_end();
			return;
		}
		if (_p == _n + 1 && _k == 0) window_set_size(430, 860);      // as on a phone held upright
		_p = _p mod (_n + 1);
		if (_k == 1 && _p > 0) open(_p - 1);
		if (_p == 1) {
			var _times = [2.6, 5.4, 9.2, 11.5, 17.5, 19.8];
			if (_k mod 13 == 2 && _k div 13 < 6 && page.book != undefined) page.at = _times[_k div 13];
			if (_k mod 13 == 5 && _k div 13 < 6) screen_save($"gmpdf_shot_{shot_at div 90}_{_k div 13}.png");
		}
		if (_k == 20) shot_began = get_timer();
		if (_k == 80) show_debug_message($"page {shot_at div 90}: {round(60000000 / (get_timer() - shot_began))} frames a second at {window_get_width()} x {window_get_height()}");
		if (_k == 88) screen_save($"gmpdf_shot_{shot_at div 90}.png");
		if (_k == 89) close();
		shot_at++;
	}
}
