// Pictures. Private: the game uses the functions of the script GMPDF.
// A picture is { width, height, data: a buffer with the packed bytes, dict: what PDF needs to know, mask: a buffer or -1, mask_dict }

function __pdf_image_add(_doc, _w, _h, _data, _dict, _mask = -1, _mask_dict = "") {
	array_push(_doc.images, { width: _w, height: _h, data: _data, dict: _dict, mask: _mask, mask_dict: _mask_dict });
	return array_length(_doc.images) - 1;
}

/// Packs a buffer and deletes it
function __pdf_pack(_b, _bytes = buffer_get_size(_b)) {
	var _r = buffer_compress(_b, 0, _bytes);
	buffer_delete(_b);
	return _r;
}

// ------------------------------------------------------------------ sprites and surfaces

/// _what is a surface, or a sprite when _sub is 0 or more
function __pdf_image_drawn(_doc, _w, _h, _what, _sub, _opaque = false) {
	var _from = surface_create(_w, _h), _to = surface_create(_w, _h), _data, _mask = -1, _size = "/Width " + string(_w) + " /Height " + string(_h) + " /BitsPerComponent 8 ", _blend = gpu_get_blendenable(), _filter = gpu_get_texfilter(), _test = gpu_get_alphatestenable(), _cull = gpu_get_cullmode(), _depth = gpu_get_ztestenable();
	if (!surface_exists(_from) || !surface_exists(_to)) return __pdf_no("the picture is too large for the graphics card", -1);
	static _u = shader_get_uniform(sh_pdf_picture, "u_way");
	gpu_set_blendenable(false);
	gpu_set_alphatestenable(false);
	gpu_set_texfilter(false);
	gpu_set_ztestenable(false);
	gpu_set_cullmode(cull_noculling);
	// as it is, without mixing anything. In browsers a change of the target forgets the shader, so it comes after it
	surface_set_target(_from);
	draw_clear_alpha(c_black, 0);
	shader_set(sh_pdf_picture);
	shader_set_uniform_f(_u, 0, 1 / _w, 0, 0);
	if (_sub >= 0) draw_sprite_ext(_what, _sub, sprite_get_xoffset(_what), sprite_get_yoffset(_what), 1, 1, 0, c_white, 1);
	else draw_surface(_what, 0, 0);
	shader_reset();
	surface_reset_target();
	_data = __pdf_image_part(_from, _to, _w, _h, _u, 1);
	if (!_opaque) {
		_mask = __pdf_image_part(_from, _to, _w, _h, _u, 2);
		// a picture without any transparency needs no mask
		var _plain = buffer_create(_w * _h, buffer_fixed, 1), i, _same;
		buffer_fill(_plain, 0, buffer_u8, 0, _w * _h);
		for (i = 0; i < _h; i++) buffer_poke(_plain, i * _w, buffer_u8, 255);
		_same = buffer_md5(_plain, 0, _w * _h) == buffer_md5(_mask, 0, _w * _h);
		buffer_delete(_plain);
		if (_same) {
			buffer_delete(_mask);
			_mask = -1;
		}
	}
	gpu_set_blendenable(_blend);
	gpu_set_alphatestenable(_test);
	gpu_set_texfilter(_filter);
	gpu_set_ztestenable(_depth);
	gpu_set_cullmode(_cull);
	surface_free(_from);
	surface_free(_to);
	_size += "/Filter /FlateDecode /DecodeParms << /Predictor 2 /Columns " + string(_w) + " /BitsPerComponent 8 /Colors ";
	return __pdf_image_add(_doc, _w, _h, __pdf_pack(_data), _size + "3 >> /ColorSpace /DeviceRGB", _mask < 0 ? -1 : __pdf_pack(_mask), _size + "1 >> /ColorSpace /DeviceGray");
}

/// The colours (3 bytes for each texel) or the transparency (1 byte) of a surface
function __pdf_image_part(_from, _to, _w, _h, _u, _way) {
	var _all = buffer_create(_w * _h * 4, buffer_fixed, 1), _k = _way == 1 ? 3 : 1, _r = buffer_create(_w * _h * _k, buffer_fixed, 1), _swapped = __pdf_image_swapped(), i;
	surface_set_target(_to);
	draw_clear_alpha(c_black, 1);
	shader_set(sh_pdf_picture);
	shader_set_uniform_f(_u, _way, 1 / _w, _swapped, 0);
	draw_surface(_from, 0, 0);
	shader_reset();
	surface_reset_target();
	buffer_get_surface(_all, _to, 0);
	for (i = 0; i < _k; i++) buffer_copy_stride(_all, i, 1, 4, _w * _h, _r, i, _k);
	buffer_delete(_all);
	return _r;
}

/// Does buffer_get_surface give blue first on this platform? Found out once
function __pdf_image_swapped() {
	static _swapped = -1;
	if (_swapped >= 0) return _swapped;
	var _s = surface_create(1, 1), _b = buffer_create(4, buffer_fixed, 1);
	surface_set_target(_s);
	draw_clear_alpha(c_red, 1);
	surface_reset_target();
	buffer_get_surface(_b, _s, 0);
	_swapped = buffer_peek(_b, 0, buffer_u8) < 128 ? 1 : 0;
	buffer_delete(_b);
	surface_free(_s);
	return _swapped;
}

// ------------------------------------------------------------------ files

function __pdf_image_file(_doc, _file) {
	var _b = __pdf_bytes(_file, "pdf_image"), _n, _r;
	if (_b < 0) return -1;
	_n = buffer_get_size(_b);
	if (_n > 20 && buffer_peek(_b, 0, buffer_u8) == 0xFF && buffer_peek(_b, 1, buffer_u8) == 0xD8) _r = __pdf_image_jpeg(_doc, _b, _n);
	else if (_n > 40 && __pdf_u16(_b, 0) == 0x8950 && __pdf_u16(_b, 2) == 0x4E47 && __pdf_u32(_b, 4) == 0x0D0A1A0A) {
		_r = __pdf_image_png(_doc, _b, _n);
		buffer_delete(_b);
	}
	else {
		buffer_delete(_b);
		_r = __pdf_no("pdf_image: only .jpg and .png files can be read; for others use pdf_image_sprite", -1);
	}
	return _r;
}

/// A JPEG file is put into the PDF as it is
function __pdf_image_jpeg(_doc, _b, _n) {
	var _at = 2, _m, _l, _adobe = false, _w, _h, _c;
	while (_at + 9 < _n) {
		if (buffer_peek(_b, _at, buffer_u8) != 0xFF) break;
		_m = buffer_peek(_b, _at + 1, buffer_u8);
		if (_m == 0xFF) {
			_at++;
			continue;
		}
		_l = __pdf_u16(_b, _at + 2);
		if (_m == 0xEE && _l >= 14 && __pdf_tag(_b, _at + 4) == "Adob") _adobe = true;
		if (_m >= 0xC0 && _m <= 0xCF && _m != 0xC4 && _m != 0xC8 && _m != 0xCC) {
			_h = __pdf_u16(_b, _at + 5);
			_w = __pdf_u16(_b, _at + 7);
			_c = buffer_peek(_b, min(_at + 9, _n - 1), buffer_u8);
			if (_w == 0 || _h == 0 || (_c != 1 && _c != 3 && _c != 4)) break;
			return __pdf_image_add(_doc, _w, _h, _b, "/Width " + string(_w) + " /Height " + string(_h) + " /BitsPerComponent " + string(buffer_peek(_b, _at + 4, buffer_u8)) + " /Filter /DCTDecode /ColorSpace /" + (_c == 1 ? "DeviceGray" : (_c == 3 ? "DeviceRGB" : "DeviceCMYK")) + (_c == 4 && _adobe ? " /Decode [1 0 1 0 1 0 1 0]" : ""));
		}
		if (_m == 0xDA || _l < 2) break;
		_at += 2 + _l;
	}
	buffer_delete(_b);
	return __pdf_no("pdf_image: the .jpg file is damaged", -1);
}

function __pdf_image_png(_doc, _b, _n) {
	var _at = 8, _l, _tag, _w = 0, _h = 0, _bits = 8, _kind = 0, _data = buffer_create(1024, buffer_grow, 1), _used = 0, _palette = "", _count = 0, _clear = -1, _clear_n = 0, _broken = false, _dict, _all, i;
	while (_at + 12 <= _n) {
		_l = __pdf_u32(_b, _at);
		_tag = __pdf_tag(_b, _at + 4);
		if (_at + 12 + _l > _n) {
			_broken = true;
			break;
		}
		if (_tag == "IHDR" && _l >= 13) {
			_w = __pdf_u32(_b, _at + 8);
			_h = __pdf_u32(_b, _at + 12);
			_bits = buffer_peek(_b, _at + 16, buffer_u8);
			_kind = buffer_peek(_b, _at + 17, buffer_u8);
			if (buffer_peek(_b, _at + 20, buffer_u8) != 0) {
				buffer_delete(_data);
				return __pdf_no("pdf_image: interlaced .png files can't be read; save it without, or use pdf_image_sprite", -1);
			}
		}
		else if (_tag == "PLTE") {
			_count = _l div 3;
			for (i = 0; i < _count * 3; i++) _palette += __pdf_byte(buffer_peek(_b, _at + 8 + i, buffer_u8));
		}
		else if (_tag == "tRNS") {
			_clear = _at + 8;
			_clear_n = _l;
		}
		else if (_tag == "IDAT" && _l > 0) {
			if (_used + _l > buffer_get_size(_data)) buffer_resize(_data, (_used + _l) * 2);
			buffer_copy(_b, _at + 8, _l, _data, _used);
			_used += _l;
		}
		else if (_tag == "IEND") break;
		_at += 12 + _l;
	}
	static _parts = [1, 0, 3, 1, 2, 0, 4];
	if (_broken || _w == 0 || _h == 0 || _w > 20000 || _h > 20000 || _used == 0 || _kind > 6 || _parts[_kind] == 0 || (_kind == 3 && _count == 0) || (_bits != 8 && _bits != 16 && (_kind == 2 || _kind > 3 || (_bits != 1 && _bits != 2 && _bits != 4)))) {
		buffer_delete(_data);
		return __pdf_no("pdf_image: the .png file is damaged", -1);
	}
	buffer_resize(_data, _used);
	_dict = "/Width " + string(_w) + " /Height " + string(_h) + " /Filter /FlateDecode ";
	var _size = "/DecodeParms << /Predictor 15 /Columns " + string(_w) + " /BitsPerComponent " + string(_bits) + " /Colors ";
	if (_kind < 4 && (_kind != 3 || _clear < 0)) {
		// PDF packs pictures just as PNG does: the bytes go in as they are
		_dict += "/BitsPerComponent " + string(_bits) + " " + _size + string(_parts[_kind]) + " >> /ColorSpace " + (_kind == 3 ? "[/Indexed /DeviceRGB " + string(_count - 1) + " <" + _palette + ">]" : (_kind == 0 ? "/DeviceGray" : "/DeviceRGB"));
		if (_clear >= 0 && _clear_n >= _parts[_kind] * 2) {
			_dict += " /Mask [";
			for (i = 0; i < _parts[_kind]; i++) _dict += string(__pdf_u16(_b, _clear + i * 2)) + " " + string(__pdf_u16(_b, _clear + i * 2)) + " ";
			_dict += "]";
		}
		return __pdf_image_add(_doc, _w, _h, _data, _dict);
	}
	// with transparency: colours and transparency must be taken apart
	_all = __pdf_png_open(_data, _w, _h, _bits, _parts[_kind]);
	buffer_delete(_data);
	if (_all < 0) return __pdf_no("pdf_image: the .png file is damaged", -1);
	var _colours = _kind == 4 ? 1 : 3, _c = buffer_create(_w * _h * _colours, buffer_fixed, 1), _a = buffer_create(_w * _h, buffer_fixed, 1), _wide = _bits == 16 ? 2 : 1, _step, _row, _x, _y, _v, _o = 0;
	if (_kind == 3) {
		_row = ceil(_w * _bits / 8);
		for (_y = 0; _y < _h; _y++) for (_x = 0; _x < _w; _x++) {
			_v = min((buffer_peek(_all, _y * _row + (_x * _bits) div 8, buffer_u8) >> (8 - _bits - (_x * _bits) mod 8)) & ((1 << _bits) - 1), _count - 1);
			for (i = 0; i < 3; i++) buffer_poke(_c, _o * 3 + i, buffer_u8, __pdf_hex(string_lower(string_copy(_palette, _v * 6 + i * 2 + 1, 2))));
			buffer_poke(_a, _o, buffer_u8, _v < _clear_n ? buffer_peek(_b, _clear + _v, buffer_u8) : 255);
			_o++;
		}
	}
	else {
		_step = (_colours + 1) * _wide;
		for (i = 0; i < _colours; i++) buffer_copy_stride(_all, i * _wide, 1, _step, _w * _h, _c, i, _colours);
		buffer_copy_stride(_all, _colours * _wide, 1, _step, _w * _h, _a, 0, 1);
	}
	buffer_delete(_all);
	_dict += "/BitsPerComponent 8 /ColorSpace /";
	return __pdf_image_add(_doc, _w, _h, __pdf_pack(_c), _dict + (_colours == 1 ? "DeviceGray" : "DeviceRGB"), __pdf_pack(_a), _dict + "DeviceGray");
}

function __pdf_byte(_v) { return string_char_at("0123456789ABCDEF", _v div 16 + 1) + string_char_at("0123456789ABCDEF", _v mod 16 + 1); }

/// Undoes what PNG does to the rows. Gives a buffer with the plain bytes, or -1
function __pdf_png_open(_data, _w, _h, _bits, _parts) {
	var _in = buffer_decompress(_data), _row = ceil(_w * _bits * _parts / 8), _bpp = max(1, _bits * _parts div 8), _out, _y, _x, _f, _i, _o, _a, _b, _c, _v, _p, _pa, _pb, _pc;
	if (_in < 0) return -1;
	if (buffer_get_size(_in) < (_row + 1) * _h) {
		buffer_delete(_in);
		return -1;
	}
	_out = buffer_create(_row * _h, buffer_fixed, 1);
	for (_y = 0; _y < _h; _y++) {
		_i = _y * (_row + 1);
		_o = _y * _row;
		_f = buffer_peek(_in, _i, buffer_u8);
		_i++;
		if (_f == 0) {
			buffer_copy(_in, _i, _row, _out, _o);
			continue;
		}
		for (_x = 0; _x < _row; _x++) {
			_v = buffer_peek(_in, _i + _x, buffer_u8);
			_a = _x >= _bpp ? buffer_peek(_out, _o + _x - _bpp, buffer_u8) : 0;
			_b = _y > 0 && _f != 1 ? buffer_peek(_out, _o + _x - _row, buffer_u8) : 0;
			switch (_f) {
				case 1: _v += _a; break;
				case 2: _v += _b; break;
				case 3: _v += (_a + _b) div 2; break;
				case 4:
					_c = _y > 0 && _x >= _bpp ? buffer_peek(_out, _o + _x - _row - _bpp, buffer_u8) : 0;
					_p = _a + _b - _c;
					_pa = abs(_p - _a);
					_pb = abs(_p - _b);
					_pc = abs(_p - _c);
					_v += _pa <= _pb && _pa <= _pc ? _a : (_pb <= _pc ? _b : _c);
				break;
			}
			buffer_poke(_out, _o + _x, buffer_u8, _v & 255);
		}
	}
	buffer_delete(_in);
	return _out;
}
