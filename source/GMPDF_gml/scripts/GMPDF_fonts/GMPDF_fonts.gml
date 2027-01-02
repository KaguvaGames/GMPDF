// Fonts and texts. Private: the game uses the functions of the script GMPDF.

/// The letters of a text as numbers, and where each one starts in the scratch buffer: { codes, places, buffer }
function __pdf_codes(_text) {
	static _b = buffer_create(256, buffer_grow, 1);
	var _codes = [], _places = [], _n, i = 0, _c, _at, _more;
	buffer_seek(_b, buffer_seek_start, 0);
	buffer_write(_b, buffer_text, _text);
	_n = buffer_tell(_b);
	buffer_write(_b, buffer_u32, 0);
	while (i < _n) {
		_at = i;
		_c = buffer_peek(_b, i, buffer_u8);
		_more = _c >= 240 ? 3 : (_c >= 224 ? 2 : (_c >= 192 ? 1 : 0));
		if (_more > 0) _c = _c & (63 >> _more);
		i++;
		repeat (_more) {
			_c = _c * 64 + (buffer_peek(_b, i, buffer_u8) & 63);
			i++;
		}
		// browsers write a letter above U+FFFF as two halves
		if (_c >= 0xD800 && _c < 0xDC00 && buffer_peek(_b, i, buffer_u8) == 0xED) {
			_c = 0x10000 + (_c - 0xD800) * 1024 + ((buffer_peek(_b, i + 1, buffer_u8) & 63) * 64 + (buffer_peek(_b, i + 2, buffer_u8) & 63) + 0xD000 - 0xDC00);
			i += 3;
		}
		array_push(_codes, _c);
		array_push(_places, _at);
	}
	array_push(_places, _n);
	return { codes: _codes, places: _places, buffer: _b };
}

// real(): bytes are whole numbers, and outside of browsers GameMaker divides two of them without the fraction (1006 / 1000 gives 1)
function __pdf_u16(_b, _at) { return real(buffer_peek(_b, _at, buffer_u8) * 256 + buffer_peek(_b, _at + 1, buffer_u8)); }
function __pdf_s16(_b, _at) {
	var _v = __pdf_u16(_b, _at);
	return _v >= 32768 ? _v - 65536 : _v;
}
function __pdf_u32(_b, _at) { return __pdf_u16(_b, _at) * 65536 + __pdf_u16(_b, _at + 2); }
function __pdf_tag(_b, _at) { return chr(buffer_peek(_b, _at, buffer_u8)) + chr(buffer_peek(_b, _at + 1, buffer_u8)) + chr(buffer_peek(_b, _at + 2, buffer_u8)) + chr(buffer_peek(_b, _at + 3, buffer_u8)); }

/// A copy of a file or of a buffer of the game, as long as it is
function __pdf_bytes(_from, _who) {
	if (is_string(_from)) {
		if (!file_exists(_from)) return __pdf_no(_who + ": there is no file " + _from, -1);
		var _b = buffer_load(_from);
		return _b >= 0 && buffer_get_size(_b) > 0 ? _b : __pdf_no(_who + ": can't read " + _from, -1);
	}
	if ((!is_numeric(_from) && !is_handle(_from)) || !buffer_exists(_from)) return __pdf_no(_who + ": a file or a buffer is needed", -1);
	var _n = buffer_get_size(_from), _c = buffer_create(_n, buffer_fixed, 1);
	buffer_copy(_from, 0, _n, _c, 0);
	return _c;
}

function __pdf_font_new(_doc, _font) {
	static _standard = { helvetica: "Helvetica", helvetica_bold: "Helvetica-Bold", helvetica_oblique: "Helvetica-Oblique", helvetica_boldoblique: "Helvetica-BoldOblique", times_roman: "Times-Roman", times_bold: "Times-Bold", times_italic: "Times-Italic",
		times_bolditalic: "Times-BoldItalic", courier: "Courier", courier_bold: "Courier-Bold", courier_oblique: "Courier-Oblique", courier_boldoblique: "Courier-BoldOblique", symbol: "Symbol", zapfdingbats: "ZapfDingbats" };
	var _name = "", _f, _file;
	if (is_string(_font)) {
		if (_doc.names[$ _font] != undefined) return _doc.names[$ _font];
		_name = _standard[$ string_replace_all(string_lower(_font), "-", "_")];
		if (_name == undefined) _name = "";
	}
	if (_name != "") _f = __pdf_font_standard(_name);
	else {
		_file = __pdf_bytes(_font, "pdf_font_add");
		if (_file < 0) return -1;
		_f = __pdf_font_read(_file);
		if (_f == undefined) {
			buffer_delete(_file);
			return -1;
		}
	}
	array_push(_doc.fonts, _f);
	if (is_string(_font)) _doc.names[$ _font] = array_length(_doc.fonts) - 1;
	return array_length(_doc.fonts) - 1;
}

/// The font of now. Helvetica when the game has chosen none
function __pdf_font_now(_doc) {
	var _s = _doc.now.state;
	if (_s.font < 0) _s.font = __pdf_font_new(_doc, "Helvetica");
	return _doc.fonts[_s.font];
}

/// kind: 0 one of the 14 fonts, 1 TrueType, 2 with the curves of PostScript. up: the height of capitals with accents over the line, for a size of 1
function __pdf_font_standard(_name) {
	var _wide = _name, _own = _name == "Symbol" || _name == "ZapfDingbats";
	_wide = string_replace(string_replace(_wide, "BoldOblique", "Bold"), "-Oblique", "");
	return { kind: 0, file: -1, name: _name, own: _own, up: _own ? 0.8 : (string_pos("Courier", _name) == 1 ? 0.75 : 0.9), table: __pdf_metrics()[$ _wide], glyphs: [], rare: {}, widths: [], used: {}, missing: false };
}

/// The code of a letter in the Western European alphabet of PDF, or -1
function __pdf_western(_c) {
	static _high = [0x20AC, 0, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0, 0x017D, 0, 0, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0, 0x017E, 0x0178];
	if ((_c >= 32 && _c < 127) || (_c >= 160 && _c < 256)) return _c;
	if (_c == 0x2212) return 45;           // the real minus
	if (_c < 256) return -1;
	var i = array_get_index(_high, _c);
	return i < 0 ? -1 : 128 + i;
}

/// The glyph of a letter, and its width in _font.widths
function __pdf_glyph(_font, _c) {
	var _g = _c < 1024 ? (_c < array_length(_font.glyphs) ? _font.glyphs[_c] : undefined) : _font.rare[$ string(_c)];
	if (is_numeric(_g) && _g >= 0) return _g;
	if (_font.kind == 0) {
		_g = _font.own ? (_c >= 32 && _c < 256 ? _c : -1) : __pdf_western(_c);
		if (_g < 0) {
			_font.missing = true;
			_g = 63;             // a question mark
		}
		if (_g >= array_length(_font.widths) || _font.widths[_g] < 0) {
			while (array_length(_font.widths) <= _g) array_push(_font.widths, -1);
			_font.widths[_g] = _font.table == undefined ? 600 : __pdf_hex(string_copy(_font.table, (_g - 32) * 3 + 1, 3));
		}
	}
	else {
		_g = __pdf_find(_font, _c);
		if (_g == 0) _font.missing = true;
		_font.used[$ string(_g)] ??= _c;
		if (_g >= array_length(_font.widths) || _font.widths[_g] < 0) {
			while (array_length(_font.widths) <= _g) array_push(_font.widths, -1);
			_font.widths[_g] = __pdf_u16(_font.file, _font.hmtx + min(_g, _font.long - 1) * 4) * 1000 / _font.em;
		}
	}
	if (_c < 1024) {
		while (array_length(_font.glyphs) <= _c) array_push(_font.glyphs, -1);
		_font.glyphs[_c] = _g;
	}
	else _font.rare[$ string(_c)] = _g;
	return _g;
}

function __pdf_hex(_t) {
	var _v = 0, i;
	for (i = 1; i <= string_length(_t); i++) _v = _v * 16 + string_pos(string_char_at(_t, i), "0123456789abcdef") - 1;
	return _v;
}

function __pdf_glyphs(_font, _text) {
	var _c = __pdf_codes(_text).codes, _r = [], i;
	for (i = 0; i < array_length(_c); i++) {
		if (_c[i] == 9) array_push(_r, __pdf_glyph(_font, 32), __pdf_glyph(_font, 32), __pdf_glyph(_font, 32), __pdf_glyph(_font, 32));
		else if (_c[i] >= 32 && _c[i] != 0xAD && _c[i] != 0x200B && _c[i] != 0xFEFF) array_push(_r, __pdf_glyph(_font, _c[i]));
	}
	return _r;
}

function __pdf_width(_font, _glyphs, _size, _spacing) {
	var _w = 0, i, _n = array_length(_glyphs), _all = _font.widths;
	for (i = 0; i < _n; i++) _w += _all[_glyphs[i]];
	return _w * _size / 1000 + _spacing * max(0, _n - 1);
}

/// Writes glyphs. _y is the line they stand on, _gap more room at every space
function __pdf_letters(_doc, _font, _glyphs, _x, _y, _angle, _gap) {
	static _digits = "0123456789ABCDEF";
	var _n = array_length(_glyphs), _s = _doc.now.state, i, _t = [], _g, _space = _gap == 0 ? -1 : __pdf_glyph(_font, 32), _two = _font.kind != 0, _ops, _c, _d;
	if (_n == 0 || _s.fill == "") return;
	array_push(_t, "<");
	for (i = 0; i < _n; i++) {
		_g = _glyphs[i];
		if (_two) array_push(_t, string_char_at(_digits, ((_g >> 12) & 15) + 1), string_char_at(_digits, ((_g >> 8) & 15) + 1));
		array_push(_t, string_char_at(_digits, ((_g >> 4) & 15) + 1), string_char_at(_digits, (_g & 15) + 1));
		if (_g == _space) array_push(_t, "> " + __pdf_n(-_gap * 1000 / _s.size) + " <");
	}
	array_push(_t, ">");
	_ops = string_concat_ext(_t);
	_c = __pdf_fine(__pdf_cos(_angle));
	_d = __pdf_fine(-__pdf_sin(_angle));
	__pdf_add(_doc.now, __pdf_ink(_doc, true, false) + "BT /F" + string(_s.font) + " " + __pdf_n(_s.size) + " Tf " + (_s.spacing != 0 ? __pdf_n(_s.spacing) + " Tc " : "") + _c + " " + _d + " " + _d + " " + __pdf_fine(-__pdf_cos(_angle)) + " " + __pdf_n(_x) + " " + __pdf_n(_y) + " Tm "
		+ (_gap != 0 ? "[" + _ops + "] TJ" : _ops + " Tj") + (_s.spacing != 0 ? " 0 Tc" : "") + " ET");
}

// ------------------------------------------------------------------ columns

/// May a line end between these two letters? Chinese and Japanese are written without spaces
function __pdf_wide(_c) { return (_c >= 0x2E80 && _c < 0xA4D0) || (_c >= 0xAC00 && _c < 0xD7B0) || (_c >= 0xF900 && _c < 0xFB00) || (_c >= 0xFF00 && _c < 0xFF61) || _c >= 0x20000; }
function __pdf_stays(_c) { return _c == 0x3001 || _c == 0x3002 || _c == 0xFF0C || _c == 0xFF0E || _c == 0xFF01 || _c == 0xFF1F || _c == 0xFF09 || _c == 0x300D || _c == 0x300F || _c == 0x30FC || _c == 0x3063 || _c == 0x30C3; }

function __pdf_column(_doc, _x, _y, _width, _text, _height, _draw) {
	var _s = _doc.now.state, _font = __pdf_font_now(_doc), _k = _s.size / 1000, _step = _s.leading * _s.size, _all = __pdf_codes(_text), _c = _all.codes, _n = array_length(_c), _r = { height: 0, lines: 0, rest: "" }, i = 0, _from = 0, _w = 0, _end = -1, _end_w = 0, _next = 0, _code, _g, _wide, _line = [], _stop = false, _last, _gap, _count, j, _top = _font.up * _s.size, _left;
	while (!_stop) {
		// one line: from _from up to _end, the next starts at _next
		_w = 0;
		_end = -1;
		_last = false;
		for (i = _from; i <= _n; i++) {
			if (i == _n || _c[i] == 10) {
				_end = i;
				_next = i + 1;
				_last = true;
				break;
			}
			_code = _c[i];
			if (_code < 32 || _code == 0x200B || _code == 0xFEFF) {
				if (_code == 0x200B) {
					_end = i;
					_next = i + 1;
				}
				if (_code != 9) continue;
				_code = 32;
			}
			if (_code == 0xAD) continue;
			_g = __pdf_glyph(_font, _code);
			_wide = _font.widths[_g] * _k + (i > _from ? _s.spacing : 0);
			if (_code == 32) {
				_end = i;
				_next = i + 1;
				_w += _wide;
				continue;
			}
			if (i > _from && (__pdf_wide(_code) || __pdf_wide(_c[i - 1])) && !__pdf_stays(_code) && _c[i - 1] != 32 && _w + _wide <= _width + 0.01) {
				_end = i;
				_next = i;
			}
			if (_w + _wide > _width + 0.01 && i > _from) {
				if (__pdf_wide(_code) && !__pdf_stays(_code)) {
					_end = i;
					_next = i;
				}
				if (_end <= _from) {        // one word is wider than the column
					_end = i;
					_next = i;
				}
				break;
			}
			_w += _wide;
			if (_code == 45 || _code == 0x2010 || _code == 0x2013 || _code == 0x2014) {
				_end = i + 1;
				_next = i + 1;
			}
		}
		// is there room for it?
		if ((_r.lines + 1) * _step > _height + 0.01) {
			buffer_seek(_all.buffer, buffer_seek_start, _all.places[_from]);
			_r.rest = buffer_read(_all.buffer, buffer_string);
			break;
		}
		if (_draw) {
			_line = [];
			_count = 0;
			for (j = _from; j < _end; j++) {
				_code = _c[j] == 9 ? 32 : _c[j];
				if (_code >= 32 && _code != 0xAD && _code != 0x200B && _code != 0xFEFF) {
					array_push(_line, __pdf_glyph(_font, _code));
					if (_code == 32) _count++;
				}
			}
			// spaces at the end don't count
			_g = __pdf_glyph(_font, 32);
			while (array_length(_line) > 0 && array_last(_line) == _g) {
				array_pop(_line);
				_count--;
			}
			_w = __pdf_width(_font, _line, _s.size, _s.spacing);
			_gap = _s.align == PDF_JUSTIFY && !_last && _count > 0 ? max(0, _width - _w) / _count : 0;
			_left = _s.align == fa_center ? (_width - _w) / 2 : (_s.align == fa_right ? _width - _w : 0);
			__pdf_letters(_doc, _font, _line, _x + _left, _y + _top + _r.lines * _step, 0, _gap);
		}
		_r.lines++;
		_from = _next;
		if (_from > _n || (_from == _n && !_last)) _stop = true;
		// the spaces where a line was broken are gone
		if (!_last) while (_from < _n && _c[_from] == 32) _from++;
		if (!_last && _from >= _n) _stop = true;
	}
	_r.height = _r.lines * _step;
	return _r;
}

// ------------------------------------------------------------------ font files

/// Reads what is needed of a TrueType or OpenType file. The buffer belongs to the font afterwards
function __pdf_font_read(_b) {
	var _size = buffer_get_size(_b), _at = 0, _n, i, _t = {}, _e, _o, _l, _f;
	if (_size < 100) return __pdf_none("pdf_font_add: this isn't a font file");
	if (__pdf_tag(_b, 0) == "ttcf") _at = __pdf_u32(_b, 12);          // several fonts in one file: the first
	if (_at + 12 > _size) return __pdf_none("pdf_font_add: this isn't a font file");
	var _kind = __pdf_u32(_b, _at);
	if (_kind != 0x00010000 && _kind != 0x74727565 && _kind != 0x4F54544F) return __pdf_none(__pdf_tag(_b, 0) == "wOFF" || __pdf_tag(_b, 0) == "wOF2" ? "pdf_font_add: this is a font for web pages; the .ttf or .otf file is needed" : "pdf_font_add: this isn't a font file");
	_n = __pdf_u16(_b, _at + 4);
	if (_at + 12 + _n * 16 > _size) return __pdf_none("pdf_font_add: the font file is damaged");
	for (i = 0; i < _n; i++) {
		_e = _at + 12 + i * 16;
		_o = __pdf_u32(_b, _e + 8);
		_l = __pdf_u32(_b, _e + 12);
		if (_o + _l > _size) return __pdf_none("pdf_font_add: the font file is cut short");
		_t[$ __pdf_tag(_b, _e)] = { at: _o, size: _l };
	}
	static _must = ["head", "hhea", "hmtx", "maxp", "cmap"];
	static _least = [54, 36, 4, 6, 4];
	for (i = 0; i < 5; i++) if (_t[$ _must[i]] == undefined || _t[$ _must[i]].size < _least[i]) return __pdf_none("pdf_font_add: the font file has no table " + _must[i]);
	var _cff = _t[$ "CFF "], _glyf = _t[$ "glyf"], _loca = _t[$ "loca"], _head = _t.head.at, _os = _t[$ "OS/2"], _post = _t[$ "post"], _hhea = _t.hhea.at;
	if (_cff == undefined && (_glyf == undefined || _loca == undefined)) return __pdf_none("pdf_font_add: the font has no outlines that a PDF can hold");
	if (_os != undefined && _os.size > 10 && (__pdf_u16(_b, _os.at + 8) & 15) == 2) return __pdf_none("pdf_font_add: whoever made this font doesn't allow it to be put into documents");
	_f = { kind: _cff == undefined ? 1 : 2, file: _b, name: "Font", own: false, em: max(1, __pdf_u16(_b, _head + 18)), up: 0, tables: _t, glyphs: [], rare: {}, widths: [], used: {}, missing: false, count: __pdf_u16(_b, _t.maxp.at + 4), long: __pdf_u16(_b, _hhea + 34), hmtx: _t.hmtx.at,
		wide_loca: __pdf_u16(_b, _head + 50) != 0, box: [__pdf_s16(_b, _head + 36), __pdf_s16(_b, _head + 38), __pdf_s16(_b, _head + 40), __pdf_s16(_b, _head + 42)], ascent: __pdf_s16(_b, _hhea + 4), descent: __pdf_s16(_b, _hhea + 6), slant: 0, capital: 0, map: -1, map_kind: 0, fixed: false };
	if (_f.count == 0 || _f.long == 0 || _f.long > _f.count || _t.hmtx.size < _f.long * 4 || (_cff == undefined && _loca.size < (_f.count + 1) * (_f.wide_loca ? 4 : 2))) return __pdf_none("pdf_font_add: the font file is damaged");
	if (_post != undefined && _post.size >= 16) {
		_f.slant = __pdf_s16(_b, _post.at + 4);
		_f.fixed = __pdf_u32(_b, _post.at + 12) != 0;
	}
	_f.capital = _os != undefined && _os.size >= 90 ? __pdf_s16(_b, _os.at + 88) : _f.ascent * 0.7;
	if (_f.capital <= 0) _f.capital = _f.em * 0.7;
	_f.up = clamp(_f.ascent / _f.em, 0.7, 1.2);
	_f.name = __pdf_font_name(_b, _t[$ "name"]);
	if (!__pdf_font_map(_f)) return __pdf_none("pdf_font_add: the font has no table of letters that GMPDF knows");
	return _f;
}

/// The PostScript name of a font, only with letters that a PDF name may have
function __pdf_font_name(_b, _t) {
	var _r = "", _n, i, _e, _o, _l, j, _c, _wide;
	if (_t != undefined && _t.size > 6) {
		_n = __pdf_u16(_b, _t.at + 2);
		for (i = 0; i < _n && _r == ""; i++) {
			_e = _t.at + 6 + i * 12;
			if (_e + 12 > _t.at + _t.size) break;
			if (__pdf_u16(_b, _e + 6) != 6) continue;
			_wide = __pdf_u16(_b, _e) != 1;
			_l = __pdf_u16(_b, _e + 8);
			_o = _t.at + __pdf_u16(_b, _t.at + 4) + __pdf_u16(_b, _e + 10);
			if (_o + _l > _t.at + _t.size) continue;
			for (j = _wide ? 1 : 0; j < min(_l, 120); j += _wide ? 2 : 1) {
				_c = buffer_peek(_b, _o + j, buffer_u8);
				if ((_c >= 48 && _c <= 57) || (_c >= 65 && _c <= 90) || (_c >= 97 && _c <= 122) || _c == 45 || _c == 95) _r += chr(_c);
			}
		}
	}
	return _r == "" ? "Font" : _r;
}

/// Chooses the table of letters: with all of Unicode if there is one, else its first 65536
function __pdf_font_map(_f) {
	var _b = _f.file, _t = _f.tables.cmap, _n = __pdf_u16(_b, _t.at + 2), i, _e, _p, _q, _o, _k, _best = 0, _v;
	for (i = 0; i < _n; i++) {
		_e = _t.at + 4 + i * 8;
		if (_e + 8 > _t.at + _t.size) break;
		_p = __pdf_u16(_b, _e);
		_q = __pdf_u16(_b, _e + 2);
		_o = __pdf_u32(_b, _e + 4);
		if (_o + 16 > _t.size) continue;
		_k = __pdf_u16(_b, _t.at + _o);
		_v = 0;
		if (_k == 12 && (_p == 0 || (_p == 3 && _q == 10))) _v = 3;
		if (_k == 4 && (_p == 0 || (_p == 3 && _q == 1))) _v = 2;
		if (_k == 4 && _p == 3 && _q == 0) _v = 1;          // fonts with pictures: their letters start at U+F000
		if (_v > _best) {
			_best = _v;
			_f.map = _t.at + _o;
			_f.map_kind = _v;
		}
	}
	return _best > 0;
}

/// The glyph of a letter in the font file, or 0
function __pdf_find(_f, _c) {
	var _b = _f.file, _m = _f.map, _end = _f.tables.cmap.at + _f.tables.cmap.size, _low, _high, _mid, _e, _g = 0, _n, _o, _s;
	if (_f.map_kind == 3) {
		_low = 0;
		_high = min(__pdf_u32(_b, _m + 12), (_end - _m - 16) div 12) - 1;
		while (_low <= _high) {
			_mid = (_low + _high) div 2;
			_e = _m + 16 + _mid * 12;
			if (_c < __pdf_u32(_b, _e)) _high = _mid - 1;
			else if (_c > __pdf_u32(_b, _e + 4)) _low = _mid + 1;
			else {
				_g = __pdf_u32(_b, _e + 8) + _c - __pdf_u32(_b, _e);
				break;
			}
		}
	}
	else {
		if (_f.map_kind == 1 && _c < 256) _c += 0xF000;
		if (_c > 0xFFFF) return 0;
		_n = __pdf_u16(_b, _m + 6) div 2;
		if (_m + 16 + _n * 8 > _end) return 0;
		_low = 0;
		_high = _n - 1;
		while (_low < _high) {
			_mid = (_low + _high) div 2;
			if (__pdf_u16(_b, _m + 14 + _mid * 2) < _c) _low = _mid + 1;
			else _high = _mid;
		}
		_s = __pdf_u16(_b, _m + 16 + _n * 2 + _low * 2);
		if (_c >= _s && _c <= __pdf_u16(_b, _m + 14 + _low * 2)) {
			_e = _m + 16 + _n * 6 + _low * 2;
			_o = __pdf_u16(_b, _e);
			_mid = __pdf_u16(_b, _m + 16 + _n * 4 + _low * 2);
			if (_o == 0) _g = (_c + _mid) & 0xFFFF;
			else if (_e + _o + (_c - _s) * 2 + 2 <= _end) {
				_g = __pdf_u16(_b, _e + _o + (_c - _s) * 2);
				if (_g != 0) _g = (_g + _mid) & 0xFFFF;
			}
		}
	}
	return _g < _f.count ? _g : 0;
}

/// A font file with only the glyphs that were used. The others keep their numbers but have no outline
function __pdf_font_part(_f) {
	var _b = _f.file, _t = _f.tables, _n = _f.count, _loca = _t[$ "loca"].at, _glyf = _t[$ "glyf"], _keep = array_create(_n, false), _todo = [0], _names = struct_get_names(_f.used), i, _g, _at, _to, _p, _flags, _new, _place, _index, _tables, _o, _out, _sum, _k, _d;
	for (i = 0; i < array_length(_names); i++) array_push(_todo, real(_names[i]));
	// letters such as "é" are made of other glyphs
	while (array_length(_todo) > 0) {
		_g = array_pop(_todo);
		if (_g < 0 || _g >= _n || _keep[_g]) continue;
		_keep[_g] = true;
		_at = _f.wide_loca ? __pdf_u32(_b, _loca + _g * 4) : __pdf_u16(_b, _loca + _g * 2) * 2;
		_to = _f.wide_loca ? __pdf_u32(_b, _loca + _g * 4 + 4) : __pdf_u16(_b, _loca + _g * 2 + 2) * 2;
		if (_to - _at < 12 || _to > _glyf.size || __pdf_s16(_b, _glyf.at + _at) >= 0) continue;
		_p = _glyf.at + _at + 10;
		_flags = 32;
		while ((_flags & 32) != 0 && _p + 4 <= _glyf.at + _to) {
			_flags = __pdf_u16(_b, _p);
			array_push(_todo, __pdf_u16(_b, _p + 2));
			_p += 4 + ((_flags & 1) != 0 ? 4 : 2) + ((_flags & 8) != 0 ? 2 : ((_flags & 64) != 0 ? 4 : ((_flags & 128) != 0 ? 8 : 0)));
		}
	}
	_new = buffer_create(1024, buffer_grow, 1);
	_index = buffer_create(_n * 4 + 4, buffer_fixed, 1);
	_place = 0;
	for (_g = 0; _g < _n; _g++) {
		__pdf_put32(_index, _g * 4, _place);
		if (!_keep[_g]) continue;
		_at = _f.wide_loca ? __pdf_u32(_b, _loca + _g * 4) : __pdf_u16(_b, _loca + _g * 2) * 2;
		_to = _f.wide_loca ? __pdf_u32(_b, _loca + _g * 4 + 4) : __pdf_u16(_b, _loca + _g * 2 + 2) * 2;
		_k = min(_to, _glyf.size) - _at;
		if (_k <= 0) continue;
		if (_place + _k + 4 > buffer_get_size(_new)) buffer_resize(_new, (_place + _k + 4) * 2);
		__pdf_copy(_b, _glyf.at + _at, _k, _new, _place);
		_place += _k;
		while (_place mod 4 != 0) {
			buffer_poke(_new, _place, buffer_u8, 0);
			_place++;
		}
	}
	__pdf_put32(_index, _n * 4, _place);
	// the tables that a PDF needs, one after the other
	_names = ["cvt ", "fpgm", "glyf", "head", "hhea", "hmtx", "loca", "maxp", "prep"];
	_tables = [];
	_o = 0;
	for (i = 0; i < 9; i++) {
		_d = _names[i] == "glyf" ? { from: _new, at: 0, size: _place } : (_names[i] == "loca" ? { from: _index, at: 0, size: _n * 4 + 4 } : (_t[$ _names[i]] == undefined ? undefined : { from: _b, at: _t[$ _names[i]].at, size: _t[$ _names[i]].size }));
		if (_d == undefined || _d.size == 0) continue;
		_d.tag = _names[i];
		_d.to = _o;
		_o += ceil(_d.size / 4) * 4;
		array_push(_tables, _d);
	}
	_k = array_length(_tables);
	_at = 12 + _k * 16;
	_out = buffer_create(_at + _o, buffer_fixed, 1);
	buffer_fill(_out, 0, buffer_u8, 0, _at + _o);
	__pdf_put32(_out, 0, 0x00010000);
	__pdf_put16(_out, 4, _k);
	_p = power(2, floor(log2(_k) + 0.0001));
	__pdf_put16(_out, 6, _p * 16);
	__pdf_put16(_out, 8, floor(log2(_k) + 0.0001));
	__pdf_put16(_out, 10, (_k - _p) * 16);
	for (i = 0; i < _k; i++) {
		_d = _tables[i];
		__pdf_copy(_d.from, _d.at, _d.size, _out, _at + _d.to);
		if (_d.tag == "head") {
			__pdf_put32(_out, _at + _d.to + 8, 0);
			__pdf_put16(_out, _at + _d.to + 50, 1);         // loca has 4 bytes for each glyph now
		}
		for (_g = 0; _g < 4; _g++) buffer_poke(_out, 12 + i * 16 + _g, buffer_u8, string_byte_at(_d.tag, _g + 1));
		// sums are checked by few readers, and the ones of large tables cost time
		_sum = 0;
		if (_d.size < 4096) for (_g = 0; _g < _d.size; _g += 4) _sum = (_sum + __pdf_u32(_out, _at + _d.to + _g)) mod 4294967296;
		__pdf_put32(_out, 16 + i * 16, _sum);
		__pdf_put32(_out, 20 + i * 16, _at + _d.to);
		__pdf_put32(_out, 24 + i * 16, _d.size);
	}
	buffer_delete(_new);
	buffer_delete(_index);
	return _out;
}

/// buffer_copy for a small part of a large buffer. In a browser buffer_copy goes on to the end of the source, whatever size it is given: that is
/// slow, and it writes over what is behind the copied part
function __pdf_copy(_from, _at, _size, _to, _where) {
	if (os_browser == browser_not_a_browser) {
		buffer_copy(_from, _at, _size, _to, _where);
		return;
	}
	_size = min(_size, buffer_get_size(_from) - _at, buffer_get_size(_to) - _where);
	var i, _fours = _size - _size mod 4;
	for (i = 0; i < _fours; i += 4) buffer_poke(_to, _where + i, buffer_u32, buffer_peek(_from, _at + i, buffer_u32));
	for (; i < _size; i++) buffer_poke(_to, _where + i, buffer_u8, buffer_peek(_from, _at + i, buffer_u8));
}

function __pdf_put16(_b, _at, _v) {
	buffer_poke(_b, _at, buffer_u8, _v div 256);
	buffer_poke(_b, _at + 1, buffer_u8, _v mod 256);
}
function __pdf_put32(_b, _at, _v) {
	__pdf_put16(_b, _at, _v div 65536);
	__pdf_put16(_b, _at + 2, _v mod 65536);
}
