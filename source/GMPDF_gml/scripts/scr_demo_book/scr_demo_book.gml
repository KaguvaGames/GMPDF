// The showcase: a wizard's press prints the pages of his book. The book is a real PDF: demo_book_make writes it with GMPDF, with a photo of the
// wizard in it, then the scene opens the file again and shows its pages. The scene is the shader sh_book.

// ------------------------------------------------------------------ the PDF

/// Paper, a frame and four corners with leaves
function demo_book_page(_d, _dark = #6b3a1c) {
	pdf_page(_d, [420, 594]);
	pdf_gradient(_d, 210, 280, 210, 700, [ #fbf2dc, #f7ebcd, #e9d3a4], true);
	pdf_rectangle(_d, 0, 0, 420, 594);
	pdf_fill(_d, -1);
	pdf_stroke(_d, _dark, 1.6);
	pdf_rectangle(_d, 22, 22, 376, 550, 4);
	pdf_stroke(_d, _dark, 0.6);
	pdf_rectangle(_d, 27, 27, 366, 540, 3);
	pdf_stroke(_d, -1);
	for (var i = 0; i < 4; i++) {
		pdf_push(_d);
		pdf_move(_d, i mod 2 == 0 ? 16 : 404, i < 2 ? 16 : 578);
		pdf_scale(_d, i mod 2 == 0 ? 1 : -1, i < 2 ? 1 : -1);
		pdf_fill(_d, #f7ebcd);
		pdf_rectangle(_d, 0, 0, 34, 34);
		pdf_fill(_d, _dark);
		pdf_path(_d, "M4 50C2 22 22 2 50 4C38 8 30 12 26 18C34 16 40 20 42 28C34 30 27 28 23 23C28 27 30 34 28 42C20 40 16 34 18 26C12 30 8 38 4 50Z");
		pdf_circle(_d, 9, 9, 3.2);
		pdf_pop(_d);
	}
}

/// A star with _n points
function demo_book_star(_d, _x, _y, _r, _n = 5, _in = 0.42) {
	var _p = [], i;
	for (i = 0; i < _n * 2; i++) array_push(_p, _x + lengthdir_x(i mod 2 == 0 ? _r : _r * _in, 90 + i * 180 / _n), _y + lengthdir_y(i mod 2 == 0 ? _r : _r * _in, 90 + i * 180 / _n));
	pdf_polygon(_d, _p);
}

/// A line with a jewel in the middle
function demo_book_line(_d, _y, _w = 110, _colour = #a8782c) {
	pdf_fill(_d, _colour);
	pdf_path(_d, $"M{-_w} 0Q{-_w / 2} -1.6 -9 -0.5L-9 0.5Q{-_w / 2} 1.6 {-_w} 0ZM{_w} 0Q{_w / 2} -1.6 9 -0.5L9 0.5Q{_w / 2} 1.6 {_w} 0ZM0 -5L5 0L0 5L-5 0Z", 210, _y);
}

/// The whole book. _photo: a surface with the wizard's portrait, _name: whose book it is
function demo_book_make(_photo, _name = "Fennel") {
	var _d = pdf_create({ title: "The Book of " + _name, author: _name, subject: "Made in a game with GMPDF", keywords: "wizard, dragon, courage" });
	var _f = pdf_font_add(_d, "fonts/lora.ttf"), _ink = #3a2113, _red = #9c2f1f, _gold = #b98a34, i, _x, _y, _r;
	if (_f < 0) _f = "Times-Roman";

	// ------------------------------ 1: the title
	demo_book_page(_d);
	pdf_bookmark(_d, "The Book of " + _name);
	pdf_align(_d, fa_center, 1.2, 4);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 17);
	pdf_text(_d, 212, 84, "THE BOOK OF");
	pdf_align(_d, fa_center);
	pdf_fill(_d, _red);
	pdf_font(_d, _f, min(76, 76 * 5.2 / max(5.2, string_length(_name))));
	pdf_text(_d, 210, 104, _name);
	demo_book_line(_d, 214);
	// a tower at night in a round window
	pdf_push(_d);
	pdf_clip(_d, 90, 242, 240, 240, 120);
	pdf_gradient(_d, 210, 242, 210, 482, [ #12204a, #2c4a86, #e08a52]);
	pdf_rectangle(_d, 90, 242, 240, 240);
	pdf_fill(_d, #fdf0c0, 0.18);
	pdf_circle(_d, 268, 302, 44);
	pdf_fill(_d, #fdf0c0);
	pdf_circle(_d, 268, 302, 27);
	random_set_seed(4);
	for (i = 0; i < 26; i++) demo_book_star(_d, 95 + random(230), 246 + random(130), 1.2 + random(2.2), 4, 0.3);
	pdf_fill(_d, #1c2b52);
	pdf_path(_d, "M0 90L46 30L74 66L120 8L172 78L206 40L240 92V160H0Z", 90, 350);
	pdf_fill(_d, #0e1733);
	pdf_path(_d, "M0 60Q60 20 118 44Q180 16 240 58V120H0Z", 90, 390);
	pdf_path(_d, "M-17 0L-13 -96H-19V-112H-12V-106H-5V-112H5V-106H12V-112H19V-96H13L17 0ZM-23 -112L0 -166L23 -112Z", 178, 440);
	pdf_fill(_d, #ffcf5e);
	pdf_path(_d, "M-4 0V-9A4 4 0 0 1 4 -9V0Z", 178, 372);
	pdf_path(_d, "M-3 0V-7A3 3 0 0 1 3 -7V0Z", 178, 404);
	pdf_pop(_d);
	pdf_fill(_d, -1);
	pdf_stroke(_d, _gold, 4);
	pdf_circle(_d, 210, 362, 120);
	pdf_stroke(_d, _ink, 0.8);
	pdf_circle(_d, 210, 362, 125);
	pdf_stroke(_d, -1);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 15);
	pdf_text(_d, 210, 502, "Wizard of the Ninth Tower");
	pdf_font(_d, _f, 9.5);
	pdf_text(_d, 210, 530, "printed by the game itself");

	// ------------------------------ 2: the character sheet
	demo_book_page(_d);
	pdf_bookmark(_d, "The wizard");
	pdf_fill(_d, _red);
	pdf_font(_d, _f, 32);
	pdf_text(_d, 48, 42, _name);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 12.5);
	pdf_align(_d, fa_right);
	pdf_text(_d, 372, 62, "Wizard, level 12");
	pdf_align(_d, fa_left);
	// the photo of the game
	pdf_push(_d);
	pdf_clip(_d, 48, 92, 176, 220, 14);
	if (_photo >= 0 && surface_exists(_photo)) pdf_image_draw(_d, pdf_image_surface(_d, _photo, true), 48, 92, 176, 220);
	pdf_pop(_d);
	pdf_fill(_d, -1);
	pdf_stroke(_d, _gold, 4);
	pdf_rectangle(_d, 48, 92, 176, 220, 14);
	pdf_stroke(_d, _ink, 0.7);
	pdf_rectangle(_d, 44.5, 88.5, 183, 227, 17);
	pdf_stroke(_d, -1);
	var _what = ["Magic", "Wisdom", "Courage", "Luck", "Strength", "Patience"], _much = [18, 17, 14, 12, 6, 3], _c = [ #5b3fa8, #2f6fb0, #b8402c, #3f8f4c, #a8782c, #6b6b6b];
	for (i = 0; i < 6; i++) {
		_y = 94 + i * 37;
		pdf_font(_d, _f, 13);
		pdf_fill(_d, _ink);
		pdf_text(_d, 244, _y, _what[i]);
		pdf_align(_d, fa_right);
		pdf_text(_d, 372, _y, string(_much[i]));
		pdf_align(_d, fa_left);
		pdf_fill(_d, #dcc391);
		pdf_rectangle(_d, 244, _y + 19, 128, 7, 3.5);
		pdf_gradient(_d, 244, 0, 372, 0, [_c[i], merge_colour(_c[i], c_white, 0.35)]);
		pdf_rectangle(_d, 244, _y + 19, 128 * _much[i] / 20, 7, 3.5);
	}
	demo_book_line(_d, 340);
	pdf_fill(_d, _red);
	pdf_font(_d, _f, 16);
	pdf_text(_d, 48, 356, "In the bag");
	// four things, drawn with paths as in SVG files
	var _things = ["Elixir", "Tower key", "Old scroll", "Moon stone"];
	for (i = 0; i < 4; i++) {
		_x = 48 + i * 83;
		pdf_fill(_d, #fdf6e4);
		pdf_stroke(_d, _gold, 1);
		pdf_rectangle(_d, _x, 384, 75, 75, 9);
		pdf_stroke(_d, -1);
		_x += 37.5;
		switch (i) {
			case 0:
				pdf_fill(_d, #cfe3ea);
				pdf_path(_d, "M-7 -24H7V-8C20 -2 22 24 0 24C-22 24 -20 -2 -7 -8Z", _x, 421);
				pdf_gradient(_d, 0, 415, 0, 446, [ #ff7aa8, #a8194f]);
				pdf_path(_d, "M-14 2Q-7 -2 0 2T14 2C17 16 10 22 0 22C-10 22 -17 16 -14 2Z", _x, 421);
				pdf_fill(_d, #8a5a30);
				pdf_rectangle(_d, _x - 5.5, 391, 11, 9, 2);
				pdf_fill(_d, c_white, 0.7);
				pdf_circle(_d, _x - 6, 432, 2.6);
				pdf_circle(_d, _x + 4, 437, 1.6);
				break;
			case 1:
				pdf_gradient(_d, _x - 20, 400, _x + 20, 440, [ #ffe08a, #b07a1e]);
				pdf_push(_d);
				pdf_move(_d, _x, 421);
				pdf_turn(_d, 45);
				pdf_path(_d, "M-28 0A11 11 0 1 1 -28 0.01ZM-22.5 0A5.5 5.5 0 1 0 -22.5 0.01ZM-7 -3H26V9H20V3H15V7H9V3H-7Z");
				pdf_pop(_d);
				break;
			case 2:
				pdf_fill(_d, #e8cf98);
				pdf_rectangle(_d, _x - 17, 400, 34, 42);
				pdf_fill(_d, #c9a566);
				pdf_rectangle(_d, _x - 23, 395, 46, 8, 4);
				pdf_rectangle(_d, _x - 23, 439, 46, 8, 4);
				pdf_stroke(_d, #8a6a3a, 1.2);
				for (_y = 0; _y < 5; _y++) pdf_line(_d, _x - 11, 410 + _y * 6, _x + (_y == 4 ? 2 : 11), 410 + _y * 6);
				pdf_stroke(_d, -1);
				break;
			case 3:
				pdf_fill(_d, #8fe4f4);
				pdf_polygon(_d, [_x, 394, _x + 17, 412, _x, 448, _x - 17, 412]);
				pdf_fill(_d, #4fb4d6);
				pdf_polygon(_d, [_x, 394, _x + 17, 412, _x, 448]);
				pdf_fill(_d, #d8f8ff);
				pdf_polygon(_d, [_x, 394, _x + 6, 412, _x, 418, _x - 6, 412]);
				break;
		}
		pdf_fill(_d, _ink);
		pdf_font(_d, _f, 10.5);
		pdf_align(_d, fa_center);
		pdf_text(_d, _x, 464, _things[i]);
		pdf_align(_d, fa_left);
	}
	pdf_font(_d, _f, 12);
	pdf_align(_d, PDF_JUSTIFY, 1.35);
	pdf_text_box(_d, 48, 494, 324, "Lives in a tower without stairs, drinks nettle tea and never answers letters. Once argued with the moon, and won.");

	// ------------------------------ 3: the map
	demo_book_page(_d);
	pdf_bookmark(_d, "The map");
	pdf_align(_d, fa_center);
	pdf_fill(_d, _red);
	pdf_font(_d, _f, 25);
	pdf_text(_d, 210, 40, "The Ninth Valley");
	pdf_push(_d);
	pdf_clip(_d, 40, 82, 340, 448, 8);
	pdf_gradient(_d, 40, 82, 40, 530, [ #a9cfd0, #7fb2bd]);
	pdf_rectangle(_d, 40, 82, 340, 448);
	pdf_stroke(_d, #5f97a6, 1);
	random_set_seed(9);
	for (i = 0; i < 40; i++) {
		_x = 40 + random(330);
		_y = 90 + random(430);
		pdf_fill(_d, -1);
		pdf_path(_d, "M0 0Q4 -4 8 0T16 0", _x, _y);
	}
	pdf_stroke(_d, -1);
	var _land = "M60 60C100 10 180 20 220 42C280 30 310 80 300 130C330 190 300 240 316 300C320 370 250 410 190 396C130 420 60 400 44 340C10 300 40 240 28 190C10 140 30 90 60 60Z";
	pdf_fill(_d, #4f8592, 0.35);
	pdf_path(_d, _land, 46, 94);
	pdf_gradient(_d, 100, 120, 320, 500, [ #e9dba0, #cfd18a, #b9c47a]);
	pdf_stroke(_d, #6b5a2c, 1.6);
	pdf_path(_d, _land, 42, 88);
	pdf_fill(_d, -1);
	pdf_stroke(_d, #6aa3b8, 5);
	pdf_path(_d, "M205 60C190 110 240 130 215 175C190 215 120 200 118 250C116 300 170 310 160 392", 42, 88);
	pdf_stroke(_d, -1);
	// mountains, a wood and a village
	for (i = 0; i < 9; i++) {
		_x = 232 + (i mod 3) * 34 - (i div 3) * 14;
		_y = 176 + (i div 3) * 26;
		pdf_fill(_d, #8d7a62);
		pdf_path(_d, "M-22 0L0 -36L22 0Z", _x, _y);
		pdf_fill(_d, #6d5c48);
		pdf_path(_d, "M0 -36L22 0H4L-3 -14L3 -22Z", _x, _y);
		pdf_fill(_d, #fffaf0);
		pdf_path(_d, "M0 -36L7.5 -23.5L3 -26L0 -21L-4 -26L-7.5 -23.5Z", _x, _y);
	}
	for (i = 0; i < 24; i++) {
		_x = 76 + (i mod 6) * 15 + (i div 6 mod 2) * 7;
		_y = 316 + (i div 6) * 15;
		pdf_fill(_d, #3f6b3a);
		pdf_path(_d, "M-8 0L0 -22L8 0Z", _x, _y);
		pdf_fill(_d, #548a49);
		pdf_path(_d, "M-8 0L0 -22L-1 0Z", _x, _y);
	}
	for (i = 0; i < 5; i++) {
		_x = 238 + i * 17;
		_y = 432 + (i mod 2) * 13;
		pdf_fill(_d, #f4e4c0);
		pdf_rectangle(_d, _x - 6, _y - 7, 12, 9);
		pdf_fill(_d, #a8402c);
		pdf_path(_d, "M-8.5 0L0 -8L8.5 0Z", _x, _y - 7);
	}
	pdf_fill(_d, #3b3452);
	pdf_path(_d, "M-8 0L-6 -34H-9V-42H9V-34H6L8 0ZM-11 -42L0 -66L11 -42Z", 128, 226);
	// the way to the dragon
	pdf_fill(_d, -1);
	pdf_stroke(_d, _red, 2.4, 1, [7, 5]);
	pdf_path(_d, "M130 232C150 300 230 300 210 360C200 410 250 420 268 400C320 360 330 290 300 250");
	pdf_stroke(_d, _red, 4);
	pdf_path(_d, "M-9 -9L9 9M9 -9L-9 9", 298, 244);
	pdf_stroke(_d, -1);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 11);
	pdf_text(_d, 128, 236, "Ninth Tower");
	pdf_text(_d, 290, 456, "Nettlewick");
	pdf_text(_d, 122, 378, "Whispering Wood");
	pdf_text(_d, 318, 262, "Dragon!");
	// the compass
	pdf_push(_d);
	pdf_move(_d, 340, 488);
	for (i = 0; i < 4; i++) {
		pdf_fill(_d, _ink);
		pdf_path(_d, "M0 0L5 -5L0 -28Z");
		pdf_fill(_d, #fdf6e4);
		pdf_path(_d, "M0 0L-5 -5L0 -28Z");
		pdf_turn(_d, 90);
	}
	pdf_fill(_d, _red);
	pdf_text(_d, 0, -43, "N");
	pdf_pop(_d);
	pdf_pop(_d);
	pdf_fill(_d, -1);
	pdf_stroke(_d, _gold, 2.5);
	pdf_rectangle(_d, 40, 82, 340, 448, 8);
	pdf_stroke(_d, -1);

	// ------------------------------ 4: the story
	demo_book_page(_d);
	pdf_bookmark(_d, "The dragon's letter");
	pdf_align(_d, fa_center);
	pdf_fill(_d, _red);
	pdf_font(_d, _f, 25);
	pdf_text(_d, 210, 44, "The Dragon's Letter");
	demo_book_line(_d, 92);
	// a large first letter on a coloured ground
	pdf_gradient(_d, 48, 112, 48, 166, [ #35508f, #1b2a55]);
	pdf_rectangle(_d, 48, 114, 52, 54, 5);
	pdf_fill(_d, #f2c14e);
	pdf_font(_d, _f, 44);
	pdf_text(_d, 74, 111, "O");
	pdf_font(_d, _f, 13);
	pdf_fill(_d, _ink);
	pdf_align(_d, PDF_JUSTIFY, 1.4);
	var _story = $"ne morning a dragon left a letter on the window sill of the Ninth Tower. {_name} read it twice, because the paper was still warm. ";
	_story += "\"Dear wizard,\" it said, \"nobody in the valley talks to me. They only shout. Would you come for tea? I can make the fire myself.\"";
	_r = pdf_text_box(_d, 110, 113, 262, _story, 60);
	_r = pdf_text_box(_d, 48, 113 + _r.height, 324, _r.rest);
	_y = 113 + 18.2 * 3 + _r.height + 8;
	_r = pdf_text_box(_d, 48, _y, 324, $"So the wizard packed the elixir, the key and the scroll, and walked for three days: past Nettlewick, where people hid behind their doors, and up to the cave. The dragon was smaller than its shadow. It had put on a tie.\nThey drank eleven cups of nettle tea. The dragon told him about the stars that can only be seen from above the clouds, and {_name} told the dragon how to argue with the moon.");
	_y += _r.height + 8;
	pdf_text_box(_d, 48, _y, 324, "Since then nobody shouts in the valley. And on cold evenings there is a light in the tower that no candle could make: it is the dragon, who has come to read.");
	demo_book_line(_d, 536, 70);

	// ------------------------------ 5: the certificate
	demo_book_page(_d);
	pdf_bookmark(_d, "The certificate");
	pdf_align(_d, fa_center, 1.3, 3);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 14);
	pdf_text(_d, 211, 66, "CERTIFICATE OF");
	pdf_align(_d, fa_center, 1.3);
	pdf_fill(_d, _red);
	pdf_font(_d, _f, 50);
	pdf_text(_d, 210, 82, "Courage");
	demo_book_line(_d, 164);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 14);
	pdf_text(_d, 210, 184, "The people of the valley declare that");
	pdf_font(_d, _f, 34);
	pdf_gradient(_d, 130, 0, 290, 0, [ #35508f, #7a3fa0]);
	pdf_text(_d, 210, 206, _name);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 14);
	pdf_text(_d, 210, 266, "looked a dragon in the eye\nand asked it for more sugar.");
	// the seal with its ribbons
	pdf_push(_d);
	pdf_move(_d, 210, 410);
	pdf_fill(_d, #7d1f18);
	pdf_path(_d, "M-14 20L-44 96L-24 88L-14 106L8 34Z");
	pdf_fill(_d, #a52c22);
	pdf_path(_d, "M14 20L44 96L24 88L14 106L-8 34Z");
	pdf_gradient(_d, -18, -22, 40, 40, [ #ffe9a0, #d9a23a, #8a5a14], true);
	demo_book_star(_d, 0, 0, 60, 24, 0.88);
	pdf_gradient(_d, -12, -16, 34, 36, [ #e05544, #a82a20, #6d130e], true);
	pdf_circle(_d, 0, 0, 43);
	pdf_fill(_d, -1);
	pdf_stroke(_d, #f2c14e, 1.4);
	pdf_circle(_d, 0, 0, 37);
	pdf_stroke(_d, -1);
	pdf_fill(_d, #f8d777);
	demo_book_star(_d, 0, 1, 27);
	pdf_pop(_d);
	pdf_fill(_d, -1);
	pdf_stroke(_d, #22335f, 1.5);
	pdf_path(_d, "M0 0C10 -26 18 -22 12 -4C8 8 18 2 24 -8C22 4 30 2 36 -8C36 2 44 0 50 -10C48 6 62 -4 78 -6", 54, 520);
	pdf_path(_d, "M0 0C-2 -22 14 -30 14 -14C14 0 -4 4 4 -6C14 -16 22 -10 20 -2C28 -14 36 -12 34 -2C44 -14 50 -8 60 -4C70 -2 74 -10 84 -8", 280, 520);
	pdf_stroke(_d, _ink, 0.6);
	pdf_line(_d, 50, 526, 150, 526);
	pdf_line(_d, 270, 526, 370, 526);
	pdf_stroke(_d, -1);
	pdf_fill(_d, _ink);
	pdf_font(_d, _f, 10);
	pdf_text(_d, 100, 530, "the mayor");
	pdf_text(_d, 320, 530, "the dragon");

	// ------------------------------ 6: the end, with links back
	demo_book_page(_d);
	pdf_align(_d, fa_center, 1.5);
	pdf_fill(_d, _red);
	pdf_font(_d, _f, 30);
	pdf_text(_d, 210, 200, "The End");
	demo_book_line(_d, 262);
	pdf_font(_d, _f, 13);
	var _to = ["The wizard", "The map", "The dragon's letter", "The certificate"];
	for (i = 0; i < 4; i++) {
		pdf_fill(_d, #35508f);
		pdf_text(_d, 210, 290 + i * 24, _to[i]);
		pdf_link(_d, 130, 288 + i * 24, 160, 22, i + 2);
	}
	return _d;
}

// ------------------------------------------------------------------ the scene

function DemoBook() constructor {
	picture = -1;
	atlas = -1;
	sheets = [];            // the pages as sprites, to fill the atlas again when it is lost
	book = undefined;
	hits = [];
	lit = 0;                // how many places of the search are marked
	lit_drawn = -1;
	clock = 0;
	at = 0;
	total = 24;
	spread = 0;             // 0, 1 or 2: which two pages lie open
	turning = 0;            // of the page that turns now, 0 to 1
	way = 0;                // 1 forward, -1 back
	own = false;            // has somebody taken over?
	shown = -1;
	sharp = obj_demo.film >= 0 ? 1.5 : 0;
	scale = os_type == os_android || os_type == os_ios || os_browser != browser_not_a_browser ? 0.5 : 0.7;
	slow = 0;
	from = [0, 0, 0];
	to = [0, 0, 0];
	zoom = 2;
	uniforms = {};
	paper = shader_get_sampler_index(sh_book, "u_paper");
	var _names = ["u_size", "u_clock", "u_from", "u_at", "u_zoom", "u_sheet", "u_book", "u_pages"], i;
	for (i = 0; i < array_length(_names); i++) uniforms[$ _names[i]] = shader_get_uniform(sh_book, _names[i]);

	static finish = function() {
		if (surface_exists(picture)) surface_free(picture);
		if (surface_exists(atlas)) surface_free(atlas);
		for (var i = 0; i < array_length(sheets); i++) sprite_delete(sheets[i]);
		if (book != undefined) pdf_close(book);
	};

	/// Takes the wizard's photo, writes the PDF and opens it again
	static make = function() {
		var _s = surface_create(528, 660), i, _d;
		surface_set_target(_s);
		scene(528, 660, [0.12, 0.76, 1.25], [0.15, 0.665, -0.42], 3.1, [0, 0.6, 1, 0], [0, 0, 0, 0], [-1, -1, -1, -1], -1, 1);
		surface_reset_target();
		_d = demo_book_make(_s);
		surface_free(_s);
		pdf_save(_d, "gmpdf_fennel.pdf");
		pdf_free(_d);
		book = pdf_open("gmpdf_fennel.pdf");
		if (book == undefined) {
			show_debug_message(pdf_error());
			return;
		}
		for (i = 1; i <= 6; i++) array_push(sheets, pdf_book_sprite(book, i, 680, 961));
		hits = pdf_book_search(book, "dragon", 4, 4);
		lit_drawn = -1;         // the pages are new: fill the atlas again
	};

	/// The six pages in one picture
	static fill = function() {
		if (surface_exists(atlas) && lit_drawn == lit) return;
		if (!surface_exists(atlas)) atlas = surface_create(2048, 2048);
		var i, _x, _y, _h, k, _k = 680 / 420;
		surface_set_target(atlas);
		draw_clear(#f3e6c8);
		gpu_set_blendenable(false);
		for (i = 0; i < array_length(sheets); i++) draw_sprite(sheets[i], 0, (i mod 3) * 2048 / 3 + 1, (i div 3) * 1024 + 1);
		gpu_set_blendenable(true);
		// a marker pen: it makes the paper darker, never the letters lighter
		gpu_set_blendmode_ext(bm_dest_colour, bm_zero);
		for (i = 0; i < min(lit, array_length(hits)); i++) for (k = 0; k < array_length(hits[i].boxes); k++) {
			_h = hits[i].boxes[k];
			_x = 1 + (_h[0] - 2) * _k;
			_y = 1024 + 1 + (_h[1] - 1.5) * _k;
			draw_set_colour(#ffd84a);
			draw_roundrect_ext(_x, _y, _x + (_h[2] + 4) * _k, _y + (_h[3] + 3) * _k, 8, 8, false);
		}
		gpu_set_blendmode(bm_normal);
		draw_set_colour(c_white);
		surface_reset_target();
		lit_drawn = lit;
	};

	static ease = function(_v) {
		_v = clamp(_v, 0, 1);
		return _v * _v * (3 - 2 * _v);
	};

	static step = function(_dt) {
		clock += _dt;
		if (book == undefined) {
			at = 0;
			return;
		}
		at += _dt;
		if (!own) {
			// the programme of the film
			if (at > total) at = 0;
			spread = at < 9.9 ? 0 : (at < 15.0 ? 1 : 2);
			turning = ease((at - 8.5) / 1.4) + ease((at - 13.6) / 1.4);
			turning = at < 9.9 ? turning : (at < 15.0 ? turning - 1 : 0);
			way = 1;
			lit = at < 16.0 ? 0 : floor((at - 16.0) / 0.22) + 1;
		} else {
			lit = 100;
			if (way != 0) {
				turning += _dt / 1.1;
				if (turning >= 1) {
					spread += way;
					way = 0;
					turning = 0;
				}
			}
		}
		lit = min(lit, array_length(hits));
	};

	/// Somebody turns the pages: 1 forward, -1 back
	static leaf = function(_way) {
		own = true;
		if (at < 7) at = 7;
		if (way != 0 && turning > 0) return;
		if (spread + _way < 0 || spread + _way > 2) {
			way = 0;
			return;
		}
		way = _way;
		turning = 0;
	};

	static camera = function() {
		var _tall = display_get_gui_height() > display_get_gui_width(), _k, i;
		//            from                  at                    zoom
		static _shots = [
			[0,    0.30, 1.00, 2.45,   -0.40, 0.44, -0.35,  2.25],   // the press starts
			[4.0, -0.18, 1.05, 2.05,   -0.52, 0.36, -0.20,  2.55],
			[4.01, -0.70, 1.62, 1.45,  -0.90, 0.10, 0.02,   2.30],   // the finished sheet
			[6.6, -0.80, 1.56, 1.30,   -0.91, 0.12, 0.00,   2.45],
			[6.61, 1.45, 1.55, 3.10,    1.72, 0.18, 0.05,   2.30],   // the book
			[10.0, 1.86, 2.25, 2.25,    1.95, 0.05, 0.22,   2.75],
			[13.4, 1.92, 2.38, 1.90,    1.95, 0.05, 0.24,   2.95],
			[15.6, 1.86, 2.20, 1.95,    1.90, 0.05, 0.22,   2.95],
			[18.6, 1.62, 1.95, 1.70,    1.60, 0.05, 0.16,   3.25],   // the marked words
			[20.2, 2.30, 1.90, 1.75,    2.38, 0.05, 0.28,   3.05],   // the seal
			[24.0, 1.10, 1.60, 3.60,    0.75, 0.30, -0.10,  2.00]
		];
		var _t = own ? 13.4 : at, _a = _shots[0], _b = _a;
		for (i = 0; i < array_length(_shots) - 1; i++) if (_t >= _shots[i][0]) {
			_a = _shots[i];
			_b = _shots[i + 1];
		}
		_k = _b[0] > _a[0] ? clamp((_t - _a[0]) / (_b[0] - _a[0]), 0, 1) : 0;
		if (_t > 6.7) _k = ease(_k);
		for (i = 0; i < 3; i++) {
			from[i] = lerp(_a[1 + i], _b[1 + i], _k);
			to[i] = lerp(_a[4 + i], _b[4 + i], _k);
		}
		zoom = lerp(_a[7], _b[7], _k) * (_tall ? (_t > 6.6 ? 0.47 : 0.60) : 1);
	};

	/// Draws the shader onto the target of now
	static scene = function(_w, _h, _from, _to, _zoom, _sheet, _book, _pages, _paper, _parts) {
		shader_set(sh_book);
		if (_paper >= 0) {
			texture_set_stage(paper, surface_get_texture(_paper));
			gpu_set_tex_filter_ext(paper, true);
		}
		shader_set_uniform_f(uniforms.u_size, _w, _h);
		shader_set_uniform_f(uniforms.u_clock, clock, 0.92 + 0.08 * sin(clock * 11) * sin(clock * 7.3), 0.85 + 0.15 * sin(clock * 2.1), 0.5 + 0.5 * sin(clock * 1.7));
		shader_set_uniform_f(uniforms.u_from, _from[0], _from[1], _from[2]);
		shader_set_uniform_f(uniforms.u_at, _to[0], _to[1], _to[2]);
		shader_set_uniform_f(uniforms.u_zoom, _zoom);
		shader_set_uniform_f(uniforms.u_sheet, _sheet[0], _sheet[1], _sheet[2], _sheet[3]);
		shader_set_uniform_f(uniforms.u_book, _book[0], _book[1], _book[2], _book[3]);
		shader_set_uniform_f(uniforms.u_pages, _pages[0], _pages[1], _pages[2], _pages[3]);
		// a large picture is drawn in strips: one draw that takes seconds would make the system reset the graphics card
		for (var i = 0; i < _parts; i++) {
			draw_primitive_begin_texture(pr_trianglestrip, -1);
			draw_vertex_texture(0, _h * i / _parts, 0, i / _parts);
			draw_vertex_texture(_w, _h * i / _parts, 1, i / _parts);
			draw_vertex_texture(0, _h * (i + 1) / _parts, 0, (i + 1) / _parts);
			draw_vertex_texture(_w, _h * (i + 1) / _parts, 1, (i + 1) / _parts);
			draw_primitive_end();
			if (_parts > 1) draw_flush();
		}
		shader_reset();
	};

	static paint = function(_w, _h) {
		if (surface_exists(picture) && (surface_get_width(picture) != _w || surface_get_height(picture) != _h)) surface_free(picture);
		if (!surface_exists(picture)) picture = surface_create(_w, _h);
		var _out = own ? 1 : ease((at - 0.15) / 3.75) * 0.5 + clamp((at - 0.15) / 3.75, 0, 1) * 0.5, _p = way < 0 ? spread - 1 : spread, _t = way < 0 ? 1 - turning : turning, _on = turning > 0.001 && turning < 0.999 && _p >= 0 && _p < 2;
		var _left = [-1, 1, 3], _right = [0, 2, 4], _bend = 1.5 * sin(_t * pi) * (way < 0 ? -1 : 1) * (1 - 0.3 * _t);
		surface_set_target(picture);
		// a page that lies nearly flat sinks a little into the one below, so that one shows the same picture then
		scene(_w, _h, from, to, zoom, [book == undefined ? 0 : _out, _out * 1.416 / 0.108 + (book == undefined ? clock : 0), 1, 0.30 - 0.12 * sin(clock * 0.8) - 0.25 * clamp(at - 6, 0, 1)], [_t, _bend, _on ? 1 : 0, 0],
			_on ? [_left[_t > 0.88 ? _p + 1 : _p], _right[_p], _left[_p + 1], _right[_t < 0.12 ? _p : _p + 1]] : [_left[spread], -1, -1, _right[spread]], atlas, sharp > 1 ? 24 : 1);
		surface_reset_target();
	};

	static draw = function(_x, _y, _w, _h, _size) {
		var _gw = display_get_gui_width(), _gh = display_get_gui_height(), _k = sharp > 0 ? sharp : scale, _words = "", _state = pdf_reader_state(), _bw, _tw;
		if (book == undefined) {
			if (_state == "off") pdf_reader_start();
			if (_state == "ready" && clock > 0.05) make();
		}
		// not as sharp when the machine is slow
		if (sharp == 0 && clock > 1) {
			slow = lerp(slow, delta_time / 1000, 0.05);
			if (slow > 24 && scale > 0.25) {
				scale *= 0.85;
				slow = 12;
			}
		}
		fill();
		camera();
		paint(max(16, round(_gw * _k)), max(16, round(_gh * _k)));
		gpu_set_texfilter(true);
		gpu_set_blendenable(false);
		draw_surface_stretched(picture, 0, 0, _gw, _gh);
		gpu_set_blendenable(true);
		if (book == undefined) _words = _state == "missing" ? "This game has no PDF reader" : "The reader is coming...";
		else if (own) _words = "";
		else if (at < 4) _words = "sheet = pdf_image_surface(doc, photo);";
		else if (at < 6.6) _words = "pdf_save(doc, \"fennel.pdf\");";
		else if (at < 10.6) _words = "book = pdf_open(\"fennel.pdf\");";
		else if (at < 15.6) _words = "page = pdf_book_sprite(book, 3, 680);";
		else if (at < 19.4) _words = "pdf_book_search(book, \"dragon\");";
		if (_words != "") {
			_tw = string_width(_words) * _size * 1.15 / 44;
			if (_gh > _gw && obj_demo.film < 0) _gh -= _size * 2.6;        // on an upright phone: above the buttons
			demo_plate((_gw - _tw) / 2 - _size, _gh - _size * 3.6, _tw + _size * 2, _size * 2.4, #140c0a, 0.74);
			demo_text((_gw - _tw) / 2, _gh - _size * 3.15, _words, _tw * 1.2, _size * 1.15, #ffe6b0);
		}
		_gh = display_get_gui_height();
		if (obj_demo.film >= 0 || book == undefined) return;
		_bw = _size * 6.4;
		if (demo_button(_gw - _bw - _size * 0.8, _gh - _size * 3, _bw, _size * 2.1, "Next page", _size)) leaf(1);
		if (demo_button(_size * 0.8, _gh - _size * 3, _bw, _size * 2.1, "Page back", _size)) leaf(-1);
		if (own && demo_button(_gw - _bw - _size * 0.8, _size * 0.6, _bw, _size * 2.1, "Print again", _size)) {
			own = false;
			at = 0;
		}
		if (keyboard_check_pressed(vk_right)) leaf(1);
		if (keyboard_check_pressed(vk_left)) leaf(-1);
	};
}
