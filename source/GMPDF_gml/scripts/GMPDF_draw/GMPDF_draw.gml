// Pages and what is drawn on them, as the drawing language of PDF. Private: the game uses the functions of the script GMPDF.

function __PdfDocument(_info) constructor {
	info = _info;
	pages = [];
	now = undefined;       // the page that is drawn on
	fonts = [];
	names = {};            // the numbers of the fonts by their files
	images = [];
	alphas = [];
	gradients = [];
	marks = [];
}

function __PdfPage(_width, _height) constructor {
	width = _width;
	height = _height;
	content = buffer_create(1024, buffer_grow, 1);
	stack = [];
	links = [];
	state = { fill: "0 0 0 rg", fill_alpha: 1, line: "", line_alpha: 1, font: -1, size: 12, align: fa_left, leading: 1.25, spacing: 0, matrix: [1, 0, 0, 1, 0, 0],
		is_fill: "", is_line: "", is_alpha: "" };      // is_: what the page was told last
	// from here on y goes down
	__pdf_add(self, "1 0 0 -1 0 " + __pdf_n(_height) + " cm");
}

function __pdf_add(_page, _ops) { buffer_write(_page.content, buffer_text, _ops + "\n"); }

/// A number as short as it gets, the same on every platform
function __pdf_n(_v) {
	if (!is_numeric(_v) || is_nan(_v) || is_infinity(_v)) return "0";
	// not round(): a half goes another way in browsers. A little more than a half: processors differ in the last digit
	var _k = floor(abs(_v) * 1000 + 0.500001), _sign = _v < 0 ? "-" : "", _i, _f, _t;
	if (_k == 0) return "0";
	_i = floor(_k / 1000);
	_f = _k - _i * 1000;
	_t = _sign + string_format(_i, 0, 0);
	if (_f == 0) return _t;
	_t += "." + (_f < 10 ? "00" : (_f < 100 ? "0" : "")) + string_format(_f, 0, 0);
	while (string_ends_with(_t, "0")) _t = string_delete(_t, string_length(_t), 1);
	return _t;
}

function __pdf_sin(_degrees) { return sin(_degrees * 0.017453292519943295); }    // dsin() and dcos() are less exact in browsers
function __pdf_cos(_degrees) { return cos(_degrees * 0.017453292519943295); }

function __pdf_colour(_c) { return __pdf_n(colour_get_red(_c) / 255) + " " + __pdf_n(colour_get_green(_c) / 255) + " " + __pdf_n(colour_get_blue(_c) / 255); }

/// First _a, then _b
function __pdf_times(_a, _b) {
	return [_a[0] * _b[0] + _a[1] * _b[2], _a[0] * _b[1] + _a[1] * _b[3], _a[2] * _b[0] + _a[3] * _b[2], _a[2] * _b[1] + _a[3] * _b[3], _a[4] * _b[0] + _a[5] * _b[2] + _b[4], _a[4] * _b[1] + _a[5] * _b[3] + _b[5]];
}

function __pdf_matrix(_page, _m) {
	_page.state.matrix = __pdf_times(_m, _page.state.matrix);
	// turns need more digits than places
	var _t = "", i;
	for (i = 0; i < 6; i++) _t += (i < 4 ? __pdf_fine(_m[i]) : __pdf_n(_m[i])) + " ";
	__pdf_add(_page, _t + "cm");
	return true;
}

/// A number with 6 digits behind the point
function __pdf_fine(_v) {
	var _k = floor(abs(_v) * 1000000 + 0.500001), _i = floor(_k / 1000000), _f = string_format(_k - _i * 1000000, 0, 0);
	if (_k == 0) return "0";
	return (_v < 0 ? "-" : "") + string_format(_i, 0, 0) + "." + string_repeat("0", 6 - string_length(_f)) + _f;
}

/// The name of a pair of alphas
function __pdf_alpha(_doc, _fill, _line) {
	var _key = "/ca " + __pdf_n(_fill) + " /CA " + __pdf_n(_line), i = array_get_index(_doc.alphas, _key);
	if (i < 0) {
		i = array_length(_doc.alphas);
		array_push(_doc.alphas, _key);
	}
	return "/G" + string(i);
}

/// Tells the page the colours and alphas of now, where they have changed
function __pdf_ink(_doc, _fill, _line) {
	var _s = _doc.now.state, _t = "", _a = __pdf_alpha(_doc, _s.fill_alpha, _s.line_alpha);
	if (_a != _s.is_alpha) _t += _a + " gs ";
	_s.is_alpha = _a;
	if (_fill && _s.fill != _s.is_fill) {
		_t += _s.fill + " ";
		_s.is_fill = _s.fill;
	}
	if (_line && _s.line != _s.is_line) {
		_t += _s.line + " ";
		_s.is_line = _s.line;
	}
	return _t;
}

/// Draws a path with the fill and the line of now. A line alone (_thin) that has no stroke takes the colour of the fill
function __pdf_paint(_doc, _path, _thin = false) {
	var _p = _doc.now, _s = _p.state, _fill = _s.fill != "" && !_thin, _line = _s.line != "", _ink;
	if (_thin && !_line) {
		if (_s.fill == "") return true;
		_ink = string_replace(string_replace(string_replace(_s.fill, " rg", " RG"), " cs ", " CS "), " scn", " SCN");
		__pdf_add(_p, "q " + __pdf_alpha(_doc, _s.fill_alpha, _s.fill_alpha) + " gs " + _ink + " 1 w [] 0 d " + _path + " S Q");
		return true;
	}
	if (!_fill && !_line) return true;
	_ink = __pdf_ink(_doc, _fill, _line);
	__pdf_add(_p, _ink + _path + (_fill && _line ? " B" : (_fill ? " f" : " S")));
	return true;
}

#macro __PDF_ROUND 0.5522847      // how far the handles of a Bezier curve are for a quarter of a circle

function __pdf_curve(_x1, _y1, _x2, _y2, _x3, _y3) { return " " + __pdf_n(_x1) + " " + __pdf_n(_y1) + " " + __pdf_n(_x2) + " " + __pdf_n(_y2) + " " + __pdf_n(_x3) + " " + __pdf_n(_y3) + " c"; }

function __pdf_oval(_x, _y, _a, _b) {
	var _h = _a * __PDF_ROUND, _v = _b * __PDF_ROUND;
	return __pdf_n(_x + _a) + " " + __pdf_n(_y) + " m" + __pdf_curve(_x + _a, _y + _v, _x + _h, _y + _b, _x, _y + _b) + __pdf_curve(_x - _h, _y + _b, _x - _a, _y + _v, _x - _a, _y)
		+ __pdf_curve(_x - _a, _y - _v, _x - _h, _y - _b, _x, _y - _b) + __pdf_curve(_x + _h, _y - _b, _x + _a, _y - _v, _x + _a, _y) + " h";
}

function __pdf_box(_x, _y, _w, _h, _r) {
	if (_w < 0) {
		_x += _w;
		_w = -_w;
	}
	if (_h < 0) {
		_y += _h;
		_h = -_h;
	}
	_r = clamp(_r, 0, min(_w, _h) / 2);
	if (_r == 0) return __pdf_n(_x) + " " + __pdf_n(_y) + " " + __pdf_n(_w) + " " + __pdf_n(_h) + " re";
	var _q = _r * (1 - __PDF_ROUND), _x2 = _x + _w, _y2 = _y + _h;
	return __pdf_n(_x + _r) + " " + __pdf_n(_y) + " m " + __pdf_n(_x2 - _r) + " " + __pdf_n(_y) + " l" + __pdf_curve(_x2 - _q, _y, _x2, _y + _q, _x2, _y + _r)
		+ " " + __pdf_n(_x2) + " " + __pdf_n(_y2 - _r) + " l" + __pdf_curve(_x2, _y2 - _q, _x2 - _q, _y2, _x2 - _r, _y2)
		+ " " + __pdf_n(_x + _r) + " " + __pdf_n(_y2) + " l" + __pdf_curve(_x + _q, _y2, _x, _y2 - _q, _x, _y2 - _r)
		+ " " + __pdf_n(_x) + " " + __pdf_n(_y + _r) + " l" + __pdf_curve(_x, _y + _q, _x + _q, _y, _x + _r, _y) + " h";
}

// ------------------------------------------------------------------ paths of SVG

/// The operators for a path of an SVG file, or "" when it is broken
function __pdf_svg(_path, _ox, _oy, _k) {
	if (!is_string(_path)) return __pdf_no("the path must be a text such as \"M 0 0 L 10 10\"", "");
	static _needs = { m: 2, l: 2, h: 1, v: 1, c: 6, s: 4, q: 4, t: 2, a: 7, z: 0 };
	var _n = string_byte_length(_path), i = 1, _c, _cmd = "", _low = "", _out = [], _v = [], _rel, _x = 0, _y = 0, _sx = 0, _sy = 0, _hx = 0, _hy = 0, _last = "", _need = 0, _start, _more, _p = function(_x, _y, _t) { return __pdf_n(_t.x + _x * _t.k) + " " + __pdf_n(_t.y + _y * _t.k); }, _t = { x: _ox, y: _oy, k: _k }, _x1, _y1, _x2, _y2, _ex, _ey, _limit = _n * 2 + 4;
	while (_limit > 0) {
		_limit--;
		// blanks and commas
		while (i <= _n) {
			_c = string_byte_at(_path, i);
			if (_c > 32 && _c != 44) break;
			i++;
		}
		_c = i <= _n ? string_byte_at(_path, i) : 0;
		if (_c == 0 && array_length(_v) == 0) break;
		if (array_length(_v) == 0 && ((_c >= 65 && _c <= 90) || (_c >= 97 && _c <= 122))) {
			_cmd = chr(_c);
			_low = string_lower(_cmd);
			if (_needs[$ _low] == undefined || (_last == "" && _low != "m")) return __pdf_no("the path has \"" + _cmd + "\" at place " + string(i), "");
			_need = _needs[$ _low];
			i++;
			if (_need > 0) continue;
			array_push(_out, "h");
			_x = _sx;
			_y = _sy;
			_last = "z";
			_cmd = "";
			continue;
		}
		if (_cmd == "") return __pdf_no("the path has numbers without a command at place " + string(i), "");
		// a number. The two switches of an arc may stick to what follows
		_start = i;
		if (_low == "a" && (array_length(_v) == 3 || array_length(_v) == 4)) {
			if (_c != 48 && _c != 49) return __pdf_no("the path has a wrong arc at place " + string(i), "");
			i++;
		}
		else {
			var _dot = false, _digits = 0;
			if (_c == 43 || _c == 45) i++;
			while (i <= _n) {
				_c = string_byte_at(_path, i);
				if (_c >= 48 && _c <= 57) _digits++;
				else if (_c == 46 && !_dot) _dot = true;
				else break;
				i++;
			}
			if (_digits == 0) return __pdf_no("the path ends too early or has a wrong letter at place " + string(_start), "");
			if (i < _n && (_c == 101 || _c == 69)) {
				_more = i + 1;
				_c = string_byte_at(_path, _more);
				if (_c == 43 || _c == 45) _more++;
				if (_more <= _n && string_byte_at(_path, _more) >= 48 && string_byte_at(_path, _more) <= 57) {
					i = _more;
					while (i <= _n && string_byte_at(_path, i) >= 48 && string_byte_at(_path, i) <= 57) i++;
				}
			}
		}
		array_push(_v, __pdf_real(string_copy(_path, _start, i - _start)));
		if (array_length(_v) < _need) continue;
		_rel = _cmd == _low;
		var _bx = _rel ? _x : 0, _by = _rel ? _y : 0;
		switch (_low) {
			case "m":
				_x = _bx + _v[0];
				_y = _by + _v[1];
				_sx = _x;
				_sy = _y;
				array_push(_out, _p(_x, _y, _t) + " m");
				_low = "l";                       // more numbers are lines
				_cmd = _rel ? "l" : "L";
				_last = "m";
				_v = [];
				continue;
			case "l": case "h": case "v":
				if (_low == "v") _y = _by + _v[0];
				else _x = _bx + _v[0];
				if (_low == "l") _y = _by + _v[1];
				array_push(_out, _p(_x, _y, _t) + " l");
			break;
			case "c": case "s":
				if (_low == "c") {
					_x1 = _bx + _v[0];
					_y1 = _by + _v[1];
				}
				else {
					_x1 = _last == "c" || _last == "s" ? 2 * _x - _hx : _x;
					_y1 = _last == "c" || _last == "s" ? 2 * _y - _hy : _y;
				}
				_hx = _bx + _v[_need - 4];
				_hy = _by + _v[_need - 3];
				_x = _bx + _v[_need - 2];
				_y = _by + _v[_need - 1];
				array_push(_out, _p(_x1, _y1, _t) + " " + _p(_hx, _hy, _t) + " " + _p(_x, _y, _t) + " c");
			break;
			case "q": case "t":
				if (_low == "q") {
					_hx = _bx + _v[0];
					_hy = _by + _v[1];
				}
				else {
					_hx = _last == "q" || _last == "t" ? 2 * _x - _hx : _x;
					_hy = _last == "q" || _last == "t" ? 2 * _y - _hy : _y;
				}
				_ex = _bx + _v[_need - 2];
				_ey = _by + _v[_need - 1];
				_x1 = _x + (_hx - _x) * 2 / 3;
				_y1 = _y + (_hy - _y) * 2 / 3;
				_x2 = _ex + (_hx - _ex) * 2 / 3;
				_y2 = _ey + (_hy - _ey) * 2 / 3;
				_x = _ex;
				_y = _ey;
				array_push(_out, _p(_x1, _y1, _t) + " " + _p(_x2, _y2, _t) + " " + _p(_x, _y, _t) + " c");
			break;
			case "a":
				_ex = _bx + _v[5];
				_ey = _by + _v[6];
				__pdf_arc(_out, _x, _y, abs(_v[0]), abs(_v[1]), _v[2], _v[3] > 0.5, _v[4] > 0.5, _ex, _ey, _p, _t);
				_x = _ex;
				_y = _ey;
			break;
		}
		_last = _low;
		_v = [];
	}
	return array_length(_out) == 0 ? __pdf_no("the path is empty", "") : string_join_ext(" ", _out);
}

/// The number in a text such as "-.5e-3"
function __pdf_real(_t) {
	var _e = string_pos("e", string_lower(_t)), _p = _e > 0 ? real(string_delete(_t, 1, _e)) : 0;
	if (_e > 0) _t = string_copy(_t, 1, _e - 1);
	if (string_char_at(_t, 1) == "+") _t = string_delete(_t, 1, 1);
	if (string_char_at(_t, 1) == ".") _t = "0" + _t;
	if (string_copy(_t, 1, 2) == "-.") _t = "-0" + string_delete(_t, 1, 1);
	if (string_ends_with(_t, ".")) _t += "0";
	return real(_t) * power(10, clamp(_p, -30, 30));
}

/// An arc of an ellipse as curves of at most a quarter each
function __pdf_arc(_out, _x1, _y1, _rx, _ry, _turn, _large, _sweep, _x2, _y2, _p, _t) {
	if (_rx == 0 || _ry == 0 || (_x1 == _x2 && _y1 == _y2)) {
		array_push(_out, _p(_x2, _y2, _t) + " l");
		return;
	}
	var _c = __pdf_cos(_turn), _s = __pdf_sin(_turn), _dx = (_x1 - _x2) / 2, _dy = (_y1 - _y2) / 2, _a = _c * _dx + _s * _dy, _b = -_s * _dx + _c * _dy, _l = sqr(_a / _rx) + sqr(_b / _ry), _f, _cx, _cy, _from, _by, _n, i, _k, _u, _w;
	if (_l > 1) {
		_rx *= sqrt(_l);
		_ry *= sqrt(_l);
	}
	_f = sqrt(max(0, (sqr(_rx * _ry) - sqr(_rx * _b) - sqr(_ry * _a)) / (sqr(_rx * _b) + sqr(_ry * _a)))) * (_large == _sweep ? -1 : 1);
	_cx = _f * _rx * _b / _ry;
	_cy = -_f * _ry * _a / _rx;
	_from = arctan2((_b - _cy) / _ry, (_a - _cx) / _rx);
	_by = arctan2((-_b - _cy) / _ry, (-_a - _cx) / _rx) - _from;
	if (_sweep && _by < 0) _by += 2 * pi;
	if (!_sweep && _by > 0) _by -= 2 * pi;
	_n = max(1, ceil(abs(_by) / (pi / 2) - 0.0001));
	_k = 4 / 3 * tan(_by / _n / 4);
	var _mx = (_x1 + _x2) / 2 + _c * _cx - _s * _cy, _my = (_y1 + _y2) / 2 + _s * _cx + _c * _cy, _g = { c: _c, s: _s, x: _mx, y: _my, a: _rx, b: _ry };
	var _at = function(_g, _u, _v) { return [_g.x + _g.c * _g.a * _u - _g.s * _g.b * _v, _g.y + _g.s * _g.a * _u + _g.c * _g.b * _v]; }, _q1, _q2, _q3;
	for (i = 0; i < _n; i++) {
		_u = _from + _by * i / _n;
		_w = _from + _by * (i + 1) / _n;
		_q1 = _at(_g, cos(_u) - _k * sin(_u), sin(_u) + _k * cos(_u));
		_q2 = _at(_g, cos(_w) + _k * sin(_w), sin(_w) - _k * cos(_w));
		_q3 = i == _n - 1 ? [_x2, _y2] : _at(_g, cos(_w), sin(_w));
		array_push(_out, _p(_q1[0], _q1[1], _t) + " " + _p(_q2[0], _q2[1], _t) + " " + _p(_q3[0], _q3[1], _t) + " c");
	}
}
