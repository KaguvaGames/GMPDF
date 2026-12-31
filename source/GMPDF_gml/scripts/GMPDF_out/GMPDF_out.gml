// Writes the file. Private: the game uses pdf_save and pdf_to_buffer.

/// The file while it is written: a buffer, and where each object starts
function __PdfFile() constructor {
	buffer = buffer_create(4096, buffer_grow, 1);
	places = [0];

	static text = function(_t) { buffer_write(buffer, buffer_text, _t); };
	/// A number for an object that comes later
	static take = function() {
		array_push(places, 0);
		return array_length(places) - 1;
	};
	static object = function(_text, _nr = take()) {
		places[_nr] = buffer_tell(buffer);
		text(string(_nr) + " 0 obj\n" + _text + "\nendobj\n");
		return _nr;
	};
	/// An object with bytes behind it. _dict is without its << >>
	static stream = function(_dict, _bytes, _nr = take()) {
		var _n = buffer_get_size(_bytes), _at;
		places[_nr] = buffer_tell(buffer);
		text(string(_nr) + " 0 obj\n<< " + _dict + " /Length " + string_format(_n, 0, 0) + " >>\nstream\n");
		_at = buffer_tell(buffer);
		if (_at + _n + 64 > buffer_get_size(buffer)) buffer_resize(buffer, (_at + _n + 64) * 2);
		buffer_copy(_bytes, 0, _n, buffer, _at);
		buffer_seek(buffer, buffer_seek_start, _at + _n);
		text("\nendstream\nendobj\n");
		return _nr;
	};
}

/// A text for titles, in any language
function __pdf_say(_text) {
	var _c = __pdf_codes(string(_text)).codes, _t = "<FEFF", i, _v;
	for (i = 0; i < array_length(_c); i++) {
		_v = _c[i];
		if (_v > 0xFFFF) {
			_v -= 0x10000;
			_t += __pdf_four(0xD800 + (_v >> 10)) + __pdf_four(0xDC00 + (_v & 1023));
		}
		else _t += __pdf_four(_v);
	}
	return _t + ">";
}

function __pdf_four(_v) { return __pdf_byte((_v >> 8) & 255) + __pdf_byte(_v & 255); }

/// A web address: only plain letters, the others as %XX
function __pdf_address(_text) {
	var _t = "(", i, _c;
	for (i = 1; i <= string_byte_length(_text); i++) {
		_c = string_byte_at(_text, i);
		if (_c == 40 || _c == 41 || _c == 92) _t += "\\" + chr(_c);
		else if (_c <= 32 || _c >= 127) _t += "%" + __pdf_byte(_c);
		else _t += chr(_c);
	}
	return _t + ")";
}

function __pdf_write(_doc) {
	var _f = new __PdfFile(), _b = _f.buffer, i, j, _t, _pages = _f.take(), _shared = _f.take(), _catalog = _f.take(), _numbers = [], _n = array_length(_doc.pages), _p, _s, _c, _links, _kids = "", _r, _k, _root, _info, _g;
	_f.text("%PDF-1.7\n%");
	repeat (4) buffer_write(_b, buffer_u8, 0xE2);
	_f.text("\n");
	for (i = 0; i < _n; i++) array_push(_numbers, _f.take());
	// what the pages share: fonts, pictures, alphas, gradients
	_r = "<< /ProcSet [/PDF /Text /ImageB /ImageC /ImageI] /Font <<";
	for (i = 0; i < array_length(_doc.fonts); i++) _r += " /F" + string(i) + " " + string(__pdf_write_font(_f, _doc.fonts[i])) + " 0 R";
	_r += " >> /XObject <<";
	for (i = 0; i < array_length(_doc.images); i++) {
		_p = _doc.images[i];
		_t = "/Type /XObject /Subtype /Image " + _p.dict;
		if (_p.mask >= 0) _t += " /SMask " + string(_f.stream("/Type /XObject /Subtype /Image " + _p.mask_dict, _p.mask)) + " 0 R";
		_r += " /I" + string(i) + " " + string(_f.stream(_t, _p.data)) + " 0 R";
	}
	_r += " >> /ExtGState <<";
	for (i = 0; i < array_length(_doc.alphas); i++) _r += " /G" + string(i) + " << " + _doc.alphas[i] + " >>";
	_r += " >> /Pattern <<";
	for (i = 0; i < array_length(_doc.gradients); i++) _r += " /P" + string(i) + " " + string(_f.object(__pdf_write_gradient(_doc.gradients[i]))) + " 0 R";
	_f.object(_r + " >> >>", _shared);
	// the pages
	for (i = 0; i < _n; i++) {
		_p = _doc.pages[i];
		_k = buffer_tell(_p.content);
		_c = buffer_create(_k + array_length(_p.stack) * 2, buffer_fixed, 1);
		buffer_copy(_p.content, 0, _k, _c, 0);
		// what was pushed and never popped is closed here
		for (j = 0; j < array_length(_p.stack); j++) {
			buffer_poke(_c, _k + j * 2, buffer_u8, 81);
			buffer_poke(_c, _k + j * 2 + 1, buffer_u8, 10);
		}
		_c = __pdf_pack(_c);
		_s = _f.stream("/Filter /FlateDecode", _c);
		buffer_delete(_c);
		_links = "";
		for (j = 0; j < array_length(_p.links); j++) {
			_g = _p.links[j].target;
			if (is_numeric(_g) && _g > _n) continue;           // a page that never came
			_links += " " + string(_f.object("<< /Type /Annot /Subtype /Link /Border [0 0 0] /Rect [" + _p.links[j].place + "] " + (is_string(_g) ? "/A << /S /URI /URI " + __pdf_address(_g) + " >>" : "/Dest [" + string(_numbers[_g - 1]) + " 0 R /XYZ null null null]") + " >>")) + " 0 R";
		}
		_f.object("<< /Type /Page /Parent " + string(_pages) + " 0 R /MediaBox [0 0 " + __pdf_n(_p.width) + " " + __pdf_n(_p.height) + "] /Resources " + string(_shared) + " 0 R /Group << /S /Transparency /CS /DeviceRGB >> /Contents " + string(_s) + " 0 R" + (_links == "" ? "" : " /Annots [" + _links + " ]") + " >>", _numbers[i]);
		_kids += " " + string(_numbers[i]) + " 0 R";
	}
	_f.object("<< /Type /Pages /Count " + string(_n) + " /Kids [" + _kids + " ] >>", _pages);
	_root = __pdf_write_marks(_f, _doc, _numbers);
	_f.object("<< /Type /Catalog /Pages " + string(_pages) + " 0 R" + (_root > 0 ? " /Outlines " + string(_root) + " 0 R /PageMode /UseOutlines" : "") + " >>", _catalog);
	_info = _f.object(__pdf_write_info(_doc.info));
	// where everything is
	_k = buffer_tell(_b);
	_t = ["xref\n0 " + string(array_length(_f.places)) + "\n0000000000 65535 f \n"];
	for (i = 1; i < array_length(_f.places); i++) {
		_c = string_format(_f.places[i], 0, 0);
		array_push(_t, string_repeat("0", 10 - string_length(_c)) + _c + " 00000 n \n");
	}
	array_push(_t, "trailer\n<< /Size " + string(array_length(_f.places)) + " /Root " + string(_catalog) + " 0 R /Info " + string(_info) + " 0 R >>\nstartxref\n" + string_format(_k, 0, 0) + "\n%%EOF\n");
	_f.text(string_concat_ext(_t));
	_k = buffer_tell(_b);
	_c = buffer_create(_k, buffer_fixed, 1);
	buffer_copy(_b, 0, _k, _c, 0);
	buffer_delete(_b);
	return _c;
}

function __pdf_write_info(_info) {
	static _names = ["title", "author", "subject", "keywords", "creator"];
	static _keys = ["Title", "Author", "Subject", "Keywords", "Creator"];
	var _t = "<< /Producer (GMPDF by Kaguva)", i, _d = _info[$ "date"], _two = function(_v) { return (_v < 10 ? "0" : "") + string(_v); };
	for (i = 0; i < 5; i++) if (_info[$ _names[i]] != undefined) _t += " /" + _keys[i] + " " + __pdf_say(_info[$ _names[i]]);
	if (is_numeric(_d)) _t += " /CreationDate (D:" + string(date_get_year(_d)) + _two(date_get_month(_d)) + _two(date_get_day(_d)) + _two(date_get_hour(_d)) + _two(date_get_minute(_d)) + _two(date_get_second(_d)) + ")";
	return _t + " >>";
}

function __pdf_write_gradient(_g) {
	var _n = array_length(_g.colours), i, _parts = "", _edges = "", _turns = "", _c = _g.colours, _fn, _m = "";
	for (i = 0; i < _n - 1; i++) {
		_parts += " << /FunctionType 2 /Domain [0 1] /N 1 /C0 [" + __pdf_colour(_c[i]) + "] /C1 [" + __pdf_colour(_c[i + 1]) + "] >>";
		if (i > 0) _edges += " " + __pdf_fine(i / (_n - 1));
		_turns += " 0 1";
	}
	_fn = _n == 2 ? _parts : "<< /FunctionType 3 /Domain [0 1] /Functions [" + _parts + " ] /Bounds [" + _edges + " ] /Encode [" + _turns + " ] >>";
	for (i = 0; i < 6; i++) _m += (i < 4 ? __pdf_fine(_g.matrix[i]) : __pdf_n(_g.matrix[i])) + " ";
	return "<< /Type /Pattern /PatternType 2 /Matrix [" + _m + "] /Shading << /ShadingType " + (_g.round ? "3" : "2") + " /ColorSpace /DeviceRGB /Extend [true true] /Coords [" + __pdf_n(_g.x1) + " " + __pdf_n(_g.y1)
		+ (_g.round ? " 0 " + __pdf_n(_g.x1) + " " + __pdf_n(_g.y1) + " " + __pdf_n(max(0.01, point_distance(_g.x1, _g.y1, _g.x2, _g.y2))) : " " + __pdf_n(_g.x2) + " " + __pdf_n(_g.y2)) + "] /Function " + _fn + " >> >>";
}

/// The bookmarks. Gives the number of their root, or 0
function __pdf_write_marks(_f, _doc, _numbers) {
	var _m = _doc.marks, _n = array_length(_m), i, j, _root, _nr = [], _up = [], _last = [], _first = [], _count = [], _before = [], _after = [], _open = [], _t;
	if (_n == 0) return 0;
	_root = _f.take();
	for (i = 0; i <= _n; i++) {
		array_push(_nr, i < _n ? _f.take() : _root);          // the root is behind the last one
		array_push(_first, -1);
		array_push(_last, -1);
		array_push(_count, 0);
		array_push(_before, -1);
		array_push(_after, -1);
		array_push(_up, _n);
	}
	for (i = 0; i < _n; i++) {
		_open[_m[i].level] = i;
		j = _m[i].level == 0 ? _n : _open[_m[i].level - 1];
		_up[i] = j;
		if (_first[j] < 0) _first[j] = i;
		else {
			_before[i] = _last[j];
			_after[_last[j]] = i;
		}
		_last[j] = i;
		while (true) {
			_count[j]++;
			if (j == _n) break;
			j = _up[j];
		}
	}
	for (i = 0; i <= _n; i++) {
		_t = i == _n ? "<< /Type /Outlines" : "<< /Title " + __pdf_say(_m[i].title) + " /Parent " + string(_nr[_up[i]]) + " 0 R /Dest [" + string(_numbers[_m[i].page]) + " 0 R /XYZ 0 " + __pdf_n(_doc.pages[_m[i].page].height - _m[i].y) + " null]";
		if (_first[i] >= 0) _t += " /First " + string(_nr[_first[i]]) + " 0 R /Last " + string(_nr[_last[i]]) + " 0 R /Count " + string(_count[i]);
		if (_before[i] >= 0) _t += " /Prev " + string(_nr[_before[i]]) + " 0 R";
		if (_after[i] >= 0) _t += " /Next " + string(_nr[_after[i]]) + " 0 R";
		_f.object(_t + " >>", _nr[i]);
	}
	return _root;
}

// ------------------------------------------------------------------ fonts

function __pdf_write_font(_f, _font) {
	if (_font.kind == 0) return _f.object("<< /Type /Font /Subtype /Type1 /BaseFont /" + _font.name + (_font.own ? "" : " /Encoding /WinAnsiEncoding") + " >>");
	var _name, _k = 1000 / _font.em, _file, _bytes, _about, _w = "[", _used = struct_get_names(_font.used), i, _g, _map, _down, _hash = 7, _t = _font.tables, _list = [], _c, _to;
	for (i = 0; i < array_length(_used); i++) array_push(_list, real(_used[i]));
	array_sort(_list, true);
	// a name of its own, because only a part of the font is inside
	for (i = 0; i < array_length(_list); i++) _hash = (_hash * 31 + _list[i]) mod 308915776;
	_name = "";
	for (i = 0; i < 6; i++) {
		_name += chr(65 + _hash mod 26);
		_hash = _hash div 26;
	}
	_name += "+" + _font.name;
	if (_font.kind == 1) _bytes = __pdf_font_part(_font);
	else {
		_bytes = buffer_create(_t[$ "CFF "].size, buffer_fixed, 1);
		buffer_copy(_font.file, _t[$ "CFF "].at, _t[$ "CFF "].size, _bytes, 0);
	}
	_c = buffer_get_size(_bytes);
	_bytes = __pdf_pack(_bytes);
	_file = _f.stream("/Filter /FlateDecode " + (_font.kind == 1 ? "/Length1 " + string_format(_c, 0, 0) : "/Subtype /CIDFontType0C"), _bytes);
	buffer_delete(_bytes);
	_about = _f.object("<< /Type /FontDescriptor /FontName /" + _name + " /Flags " + string(4 + (_font.fixed ? 1 : 0) + (_font.slant != 0 ? 64 : 0)) + " /FontBBox [" + __pdf_n(_font.box[0] * _k) + " " + __pdf_n(_font.box[1] * _k) + " " + __pdf_n(_font.box[2] * _k) + " " + __pdf_n(_font.box[3] * _k) + "] /ItalicAngle " + string(_font.slant)
		+ " /Ascent " + __pdf_n(_font.ascent * _k) + " /Descent " + __pdf_n(_font.descent * _k) + " /CapHeight " + __pdf_n(_font.capital * _k) + " /StemV 80 " + (_font.kind == 1 ? "/FontFile2 " : "/FontFile3 ") + string(_file) + " 0 R >>");
	for (i = 0; i < array_length(_list); i++) _w += " " + string(_list[i]) + " [" + __pdf_n(_font.widths[_list[i]]) + "]";
	_down = _f.object("<< /Type /Font /Subtype /CIDFontType" + (_font.kind == 1 ? "2 /CIDToGIDMap /Identity" : "0") + " /BaseFont /" + _name + " /CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >> /DW 0 /W " + _w + " ] /FontDescriptor " + string(_about) + " 0 R >>");
	// which letter each glyph is, for searching and copying
	_map = ["/CIDInit /ProcSet findresource begin\n12 dict begin\nbegincmap\n/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n/CMapName /Adobe-Identity-UCS def\n/CMapType 2 def\n1 begincodespacerange\n<0000> <FFFF>\nendcodespacerange\n"];
	for (i = 0; i < array_length(_list); i++) {
		if (i mod 100 == 0) array_push(_map, string(min(100, array_length(_list) - i)) + " beginbfchar\n");
		_c = _font.used[$ string(_list[i])];
		_to = _c > 0xFFFF ? __pdf_four(0xD800 + ((_c - 0x10000) >> 10)) + __pdf_four(0xDC00 + ((_c - 0x10000) & 1023)) : __pdf_four(_c);
		array_push(_map, "<" + __pdf_four(_list[i]) + "> <" + _to + ">\n");
		if (i mod 100 == 99 || i == array_length(_list) - 1) array_push(_map, "endbfchar\n");
	}
	array_push(_map, "endcmap\nCMapName currentdict /CMap defineresource pop\nend\nend\n");
	_c = string_concat_ext(_map);
	_bytes = buffer_create(string_byte_length(_c), buffer_fixed, 1);
	buffer_write(_bytes, buffer_text, _c);
	_bytes = __pdf_pack(_bytes);
	_g = _f.stream("/Filter /FlateDecode", _bytes);
	buffer_delete(_bytes);
	return _f.object("<< /Type /Font /Subtype /Type0 /BaseFont /" + _name + " /Encoding /Identity-H /DescendantFonts [" + string(_down) + " 0 R] /ToUnicode " + string(_g) + " 0 R >>");
}
