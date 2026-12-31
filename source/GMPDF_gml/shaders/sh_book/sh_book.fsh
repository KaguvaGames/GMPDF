// A wizard's desk at night: a press prints the pages of his book. Everything but the pages is worked out here, there are no models or pictures.
// The pages are real pages of a PDF, drawn by GMPDF: 6 of them in one picture, 3 beside each other.
varying vec2 v_uv;
uniform sampler2D u_paper;
uniform vec2 u_size;      // of the picture
uniform vec4 u_clock;     // time, candle, crystal, the wizard's nod
uniform vec3 u_from;      // camera
uniform vec3 u_at;
uniform float u_zoom;
uniform vec4 u_sheet;     // how far it is out of the press (0 to 1), turn of the roller, which page, how far the wizard turns
uniform vec4 u_book;      // the page that turns: 0 right to 1 left, how bent, is there one, how open the book is (not used)
uniform vec4 u_pages;     // which page lies left, is on the front and on the back of the turning one, lies right. -1: coloured paper

const float PI = 3.14159265;
const vec3 PRESS = vec3(-0.92, 0.0, -0.62);
const vec3 WIZ = vec3(0.14, 0.0, -0.42);
const vec3 BOOK = vec3(1.95, 0.0, 0.28);

float hash1(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), f.x), mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec2 turn(vec2 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

float melt(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0) / k;
	return min(a, b) - h * h * k * 0.25;
}

float egg(vec3 p, vec3 r) {
	float k = length(p / r);
	return k * (k - 1.0) / length(p / (r * r));
}

float stick(vec3 p, vec3 a, vec3 b, float r) {
	vec3 q = p - a;
	vec3 w = b - a;
	return length(q - w * clamp(dot(q, w) / dot(w, w), 0.0, 1.0)) - r;
}

float box3(vec3 p, vec3 b, float r) {
	vec3 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r;
}

float drum(vec2 q, float len, float h, float r) {   // a cylinder: q across, len along
	vec2 d = vec2(length(q) - r, abs(len) - h);
	return length(max(d + 0.008, 0.0)) + min(max(d.x, d.y) + 0.008, 0.0) - 0.008;
}

vec2 near2(vec2 a, vec2 b) { return a.x < b.x ? a : b; }

/// A bent piece of paper seen from its edge: starts at 0, 0 in direction a, is long and bends by k. Gives the distance and the place along it
vec2 bent(vec2 p, float a, float k, float len) {
	k = abs(k) < 0.02 ? 0.02 : k;
	vec2 c = vec2(-sin(a), cos(a)) / k;        // the middle of the circle
	vec2 q = p - c;
	float r = 1.0 / k;
	// the angle from the start, along the way
	vec2 e = turn(q, -a) * sign(k);
	float s = atan(e.x, -e.y) / k;
	s = clamp(s, 0.0, len);
	float b = a + s * k;
	vec2 at = c + vec2(sin(b), -cos(b)) * r;
	return vec2(length(p - at), s);
}

// what a thing is made of: 1 desk 2 wood 3 brass 4 dark iron 5 paper edge 6 leather 7 sheet 8 turning page 9 page left 10 page right
// 11 robe 12 skin 13 beard 14 hat 15 gold 16 staff 17 crystal 18 eye 19 stand 20 candle 21 flame 22 glass 23 feather 24 ink

vec2 wizard(vec3 p) {
	p -= WIZ;
	float far = length(p - vec3(0.0, 0.55, 0.0)) - 0.72;
	if (far > 0.25) return vec2(far, 11.0);
	p.xz = turn(p.xz, u_sheet.w);
	vec2 r = vec2(drum(p.xz, p.y - 0.03, 0.03, 0.31), 19.0);
	float a = atan(p.x, p.z);
	// the robe with its folds
	float y = clamp((p.y - 0.05) / 0.50, 0.0, 1.0);
	float wide = mix(0.265, 0.105, pow(y, 0.72)) + 0.016 * sin(a * 7.0 + 0.6) * (1.0 - y);
	float robe = max((length(p.xz) - wide) * 0.80, abs(p.y - 0.30) - 0.25);
	robe = melt(robe, egg(p - vec3(0.0, 0.52, 0.0), vec3(0.135, 0.09, 0.11)), 0.06);
	float hem = max(abs(length(p.xz) - wide - 0.006) - 0.008, abs(p.y - 0.085) - 0.022);
	r = near2(r, vec2(hem * 0.8, 15.0));
	// sleeves: the right hand has the staff, the left one points at the press
	float arm = stick(p, vec3(0.10, 0.51, 0.02), vec3(0.235, 0.40, 0.13), 0.052);
	arm = min(arm, stick(p, vec3(-0.10, 0.51, 0.02), vec3(-0.24, 0.45 + 0.03 * u_clock.w, 0.12), 0.050));
	robe = melt(robe, arm, 0.05);
	r = near2(r, vec2(robe, 11.0));
	r = near2(r, vec2(egg(p - vec3(0.268, 0.395, 0.155), vec3(0.042, 0.046, 0.042)), 12.0));
	r = near2(r, vec2(stick(p, vec3(-0.285, 0.46 + 0.04 * u_clock.w, 0.145), vec3(-0.325, 0.475 + 0.045 * u_clock.w, 0.16), 0.028), 12.0));
	// the head
	vec3 h = p - vec3(0.0, 0.645, 0.01);
	h.yz = turn(h.yz, -0.12 * u_clock.w);
	r = near2(r, vec2(egg(h, vec3(0.112, 0.118, 0.108)), 12.0));
	r = near2(r, vec2(egg(h - vec3(0.0, -0.012, 0.120), vec3(0.030, 0.027, 0.036)), 12.0));
	r = near2(r, vec2(length(vec3(abs(h.x) - 0.042, h.y - 0.022, h.z - 0.096)) - 0.0185, 18.0));
	vec3 b = h - vec3(0.0, -0.135, 0.085);
	float lock = 0.007 * sin(b.x * 85.0 + 3.0 * sin(b.y * 22.0));
	float beard = egg(b, vec3(0.102 * (1.0 + 1.6 * min(b.y + 0.05, 0.05)), 0.185, 0.058)) + lock;
	beard = melt(beard, egg(vec3(abs(h.x) - 0.040, h.y + 0.045, h.z - 0.112), vec3(0.046, 0.020, 0.022)), 0.015);
	beard = min(beard, egg(vec3(abs(h.x) - 0.044, h.y - 0.050 - 0.1 * abs(abs(h.x) - 0.044), h.z - 0.100), vec3(0.032, 0.011, 0.016)));
	r = near2(r, vec2(beard * 0.75, 13.0));
	// the hat
	vec3 c = h - vec3(0.0, 0.070, -0.005);
	c.yz = turn(c.yz, 0.16);
	float rim = 0.232 + 0.012 * sin(a * 3.0 + 1.0);
	float brim = length(vec2(max(length(c.xz) - rim, 0.0), c.y + 0.55 * dot(c.xz, c.xz) - 0.012)) - 0.012;
	float up = clamp(c.y / 0.46, 0.0, 1.0);
	vec2 bend = vec2(0.17 * up * up * up, -0.05 * up * up);
	float cone = (length(c.xz - bend) - mix(0.128, 0.010, up) - 0.006 * sin(c.y * 46.0) * up) * 0.80;
	cone = max(cone, max(c.y - 0.46, -c.y));
	r = near2(r, vec2(melt(brim * 0.85, cone, 0.03), 14.0));
	r = near2(r, vec2(max(abs(length(c.xz) - 0.130 + 0.09 * c.y) - 0.009, abs(c.y - 0.040) - 0.022) * 0.85, 15.0));
	// the staff
	float s = stick(p, vec3(0.272, 0.06, 0.165), vec3(0.285, 0.90, 0.150), 0.015 + 0.003 * sin(p.y * 40.0));
	r = near2(r, vec2(s * 0.9, 16.0));
	vec3 k = p - vec3(0.286, 1.015, 0.148);
	k.xz = turn(k.xz, u_clock.x * 0.7);
	float gem = (abs(k.x) + abs(k.z) + abs(k.y) * 0.62 - 0.058) * 0.62;
	r = near2(r, vec2(gem, 17.0));
	vec3 g = p - vec3(0.286, 0.935, 0.150);
	r = near2(r, vec2(length(vec2(length(g.xy - vec2(0.0, 0.055)) - 0.075, g.z)) - 0.010 + max(g.y - 0.085, 0.0), 15.0));
	return r;
}

vec2 press(vec3 p, inout vec2 at) {
	p -= PRESS;
	// the sheet: comes out between the rollers and bends down to the desk
	float len = 1.416 * u_sheet.x;
	vec2 r = vec2(100.0, 0.0);
	if (len > 0.01) {
		vec2 b = bent(vec2(p.z - 0.06, p.y - 0.385), -0.02, -0.34, len);
		float side = max(abs(p.x) - 0.5, 0.0);
		r = vec2(length(vec2(b.x, side)) - 0.003, 7.0);
		at = vec2(p.x + 0.5, (b.y + 1.416 - len) / 1.416);
	}
	float far = box3(p - vec3(0.05, 0.42, 0.0), vec3(0.85, 0.46, 0.42), 0.0);
	if (far > 0.25) return near2(r, vec2(far, 3.0));
	r = near2(r, vec2(box3(p - vec3(0.0, 0.075, -0.02), vec3(0.70, 0.075, 0.36), 0.025), 2.0));
	// two sides of iron, round above
	vec3 q = vec3(abs(p.x) - 0.600, p.y - 0.42, p.z - 0.04);
	float side = length(max(abs(q.yz) - vec2(0.26, 0.05), 0.0)) - 0.12;
	side = max(side, abs(q.x) - 0.035);
	side = max(side, -(length(q.yz - vec2(0.265, 0.0)) - 0.055));
	r = near2(r, vec2(side - 0.008, 4.0));
	r = near2(r, vec2(length(vec2(length(q.yz - vec2(0.265, 0.0)) - 0.060, q.x)) - 0.012, 3.0));
	r = near2(r, vec2(drum(p.yz - vec2(0.685, 0.04), p.x, 0.66, 0.022), 3.0));
	// the rollers, with grooves that show how they turn
	vec2 u = turn(p.yz - vec2(0.500, 0.04), u_sheet.y);
	float roll = drum(u, p.x, 0.555, 0.108);
	float groove = 0.006 * smoothstep(0.55, 0.9, sin(atan(u.x, u.y) * 14.0 + p.x * 9.0));
	r = near2(r, vec2((roll + groove) * 0.9, 3.0));
	r = near2(r, vec2(drum(p.yz - vec2(0.270, 0.04), p.x, 0.555, 0.105), 4.0));
	// the hand wheel
	vec3 w = p - vec3(0.760, 0.500, 0.04);
	w.yz = turn(w.yz, u_sheet.y);
	float ring = length(vec2(length(w.yz) - 0.215, w.x)) - 0.020;
	float n = atan(w.y, w.z);
	n = mod(n + PI / 5.0, PI * 0.4) - PI / 5.0;
	vec2 z = length(w.yz) * vec2(cos(n), sin(n));
	ring = min(ring, max(length(vec2(z.y, w.x)) - 0.012, z.x - 0.215));
	ring = min(ring, drum(w.yz, w.x, 0.050, 0.040));
	r = near2(r, vec2(ring, 3.0));
	r = near2(r, vec2(drum(w.yz - vec2(0.215, 0.0), w.x - 0.075, 0.060, 0.024), 2.0));
	r = near2(r, vec2(drum(p.yz - vec2(0.500, 0.04), p.x - 0.66, 0.10, 0.026), 3.0));
	return r;
}

float height(float x) { return 0.100 + 0.030 * (1.0 - exp(-x * 11.0)) + 0.010 * sin(clamp(x, 0.0, 1.0) * PI); }

vec2 book(vec3 p, inout vec2 at) {
	p -= BOOK;
	float far = box3(p - vec3(0.0, 0.06, 0.0), vec3(1.10, 0.08, 0.80), 0.0);
	vec2 r = vec2(100.0, 0.0);
	if (u_book.z > 0.5) {
		float a = u_book.x * PI;
		float k = u_book.y;
		vec2 b = bent(p.xy - vec2(0.0, 0.124), a - k * 0.5, k, 1.0);
		r = vec2(length(vec2(b.x, max(abs(p.z) - 0.708, 0.0))) - 0.0032, 8.0);
		at = vec2(b.y, p.z / 1.416 + 0.5);
	}
	if (far > 0.25) return near2(r, vec2(far, 6.0));
	r = near2(r, vec2(box3(p - vec3(0.0, 0.022, 0.0), vec3(1.055, 0.022, 0.765), 0.012), 6.0));
	float x = abs(p.x);
	float top = (p.y - height(x)) * 0.92;
	float block = max(max(top, x - 1.0 + 0.10 * (0.13 - p.y)), max(abs(p.z) - 0.708, 0.040 - p.y));
	r = near2(r, vec2(block, block < top + 0.0012 ? (p.x < 0.0 ? 9.0 : 10.0) : 5.0));
	return r;
}

vec2 things(vec3 p) {
	// the candle
	vec3 q = p - vec3(0.72, 0.0, -0.78);
	float far = length(q - vec3(0.0, 0.35, 0.0)) - 0.50;
	vec2 r = vec2(far, 20.0);
	if (far < 0.25) {
		float wax = drum(q.xz, q.y - 0.26, 0.22, 0.082) - 0.004;
		wax = melt(wax, stick(q, vec3(0.075, 0.46, 0.030), vec3(0.082, 0.33, 0.032), 0.014), 0.02);
		wax = melt(wax, stick(q, vec3(-0.050, 0.46, 0.060), vec3(-0.056, 0.25, 0.066), 0.014), 0.02);
		r = vec2(max(wax, -(length(q - vec3(0.0, 0.52, 0.0)) - 0.066)), 20.0);
		r = near2(r, vec2(drum(q.xz, q.y - 0.02, 0.018, 0.17 + 0.03 * smoothstep(0.0, 0.03, q.y)), 3.0));
		r = near2(r, vec2(stick(q, vec3(0.0, 0.45, 0.0), vec3(0.0, 0.515, 0.0), 0.006), 4.0));
		vec3 f = q - vec3(0.010 * sin(u_clock.x * 5.0) * max(q.y - 0.50, 0.0) * 8.0, 0.575, 0.0);
		r = near2(r, vec2(egg(f, vec3(0.024, 0.066, 0.024) * vec3(1.0 - 0.75 * smoothstep(-0.01, 0.066, f.y), 1.0, 1.0 - 0.75 * smoothstep(-0.01, 0.066, f.y))) * 0.5, 21.0));
	}
	// ink and a feather
	q = p - vec3(0.66, 0.0, 0.42);
	far = length(q - vec3(0.10, 0.32, 0.0)) - 0.46;
	if (far > 0.25) return near2(r, vec2(far, 22.0));
	float pot = melt(egg(q - vec3(0.0, 0.075, 0.0), vec3(0.120, 0.080, 0.120)), drum(q.xz, q.y - 0.14, 0.030, 0.050), 0.03);
	pot = max(pot, -q.y);
	r = near2(r, vec2(pot, 22.0));
	r = near2(r, vec2(length(vec2(length(q.xz) - 0.052, q.y - 0.172)) - 0.010, 3.0));
	vec3 f = q - vec3(0.0, 0.14, 0.0);
	f.xy = turn(f.xy, 0.42);
	f.x += 0.10 * f.y * f.y - 0.02;
	float along = clamp((f.y - 0.12) / 0.42, 0.0, 1.0);
	float vane = 0.062 * sqrt(max(sin(along * PI * 0.96 + 0.05), 0.0)) + 0.002;
	float leaf = max(length(max(abs(f.xz) - vec2(vane, 0.0), 0.0)) - 0.003, abs(f.y - 0.33) - 0.21);
	leaf = min(leaf, max(length(f.xz) - 0.0065, abs(f.y - 0.26) - 0.27));
	r = near2(r, vec2(leaf * 0.7, 23.0));
	return r;
}

vec2 map(vec3 p, inout vec2 at) {
	vec2 r = vec2(p.y, 1.0);
	r = near2(r, wizard(p));
	vec2 a = at;
	vec2 b = press(p, a);
	if (b.x < r.x) { r = b; at = a; }
	b = book(p, a);
	if (b.x < r.x) { r = b; at = a; }
	return near2(r, things(p));
}

/// The study behind them, out of focus
vec3 room(vec3 rd) {
	vec3 hit = u_from + rd * ((-3.4 - u_from.z) / min(rd.z, -0.04));
	vec2 p = hit.xy;
	vec3 c = vec3(0.050, 0.024, 0.016) * smoothstep(3.6, 0.0, p.y);
	// shelves of books
	float row = floor(p.y / 0.92);
	float v = fract(p.y / 0.92);
	float x = p.x * 5.2 + row * 3.7;
	float cell = floor(x);
	float tall = 0.62 + 0.24 * hash1(vec2(cell, row));
	float t = hash1(vec2(cell, row + 9.0));
	vec3 cover = t < 0.3 ? vec3(0.17, 0.040, 0.030) : (t < 0.55 ? vec3(0.035, 0.080, 0.075) : (t < 0.8 ? vec3(0.14, 0.085, 0.030) : vec3(0.050, 0.045, 0.11)));
	float bk = smoothstep(-0.02, 0.14, v - 0.05) * smoothstep(0.09, -0.09, v - tall) * smoothstep(-0.05, 0.38, fract(x)) * smoothstep(1.05, 0.62, fract(x));
	c = mix(c, cover * (0.75 + 0.5 * hash1(vec2(cell, 4.0))), bk * 0.85);
	c += vec3(0.30, 0.16, 0.05) * bk * smoothstep(0.05, 0.0, abs(v - tall * 0.75)) * 0.35;
	c = mix(c, vec3(0.075, 0.036, 0.020), smoothstep(0.07, 0.03, min(v, 1.0 - v)));
	c *= 0.35 + 1.25 * exp(-0.55 * length(p - vec2(0.7, 0.9)));
	// a tall window with the moon
	vec2 w = p - vec2(-2.35, 1.55);
	vec2 q = abs(w) - vec2(0.66, 0.90);
	float d = w.y > 0.90 ? length(w - vec2(0.0, 0.90)) - 0.66 : max(q.x, q.y);
	vec3 night = mix(vec3(0.045, 0.090, 0.190), vec3(0.012, 0.024, 0.090), clamp(w.y * 0.5 + 0.4, 0.0, 1.0));
	vec2 s = w * 8.0;
	float star = hash1(floor(s));
	night += vec3(0.7, 0.8, 1.0) * smoothstep(0.17, 0.05, length(fract(s) - 0.5)) * step(0.80, star) * 0.45;
	float moon = length(w - vec2(0.12, 0.55));
	night += vec3(1.05, 1.0, 0.82) * smoothstep(0.27, 0.22, moon) * (0.9 - 0.25 * noise(w * 9.0)) + vec3(0.28, 0.33, 0.42) * exp(-moon * 3.2);
	c = mix(c, night, smoothstep(0.03, -0.03, d));
	c = mix(c, vec3(0.085, 0.045, 0.028), max(smoothstep(0.09, 0.05, abs(d)), smoothstep(0.035, 0.012, min(abs(w.x), abs(abs(w.y) - 0.42))) * step(d, 0.0)));
	return c;
}

vec3 leafy(float cell, vec2 at) {
	at = clamp(at, 0.002, 0.998);
	if (cell < -0.5) {
		// coloured paper, as inside the covers of old books
		vec2 q = at * vec2(6.0, 8.5);
		q += 0.7 * vec2(noise(q * 1.3), noise(q * 1.3 + 9.0));
		float r = sin(9.0 * noise(q) + q.y * 2.0);
		return mix(mix(vec3(0.045, 0.075, 0.115), vec3(0.17, 0.040, 0.045), smoothstep(-0.12, 0.12, r)), vec3(0.62, 0.44, 0.17), smoothstep(0.15, 0.05, abs(r)));
	}
	vec2 c = vec2(mod(cell + 0.5, 3.0) - 0.5, floor((cell + 0.5) / 3.0));
	vec3 t = texture2D(u_paper, (c * vec2(682.6667, 1024.0) + 1.0 + at * vec2(680.0, 961.0)) / 2048.0).rgb;
	return t * t * (0.6 + 0.4 * t) * 0.92;
}

vec3 paint(float id, vec3 p, vec2 at, vec3 rd) {
	if (id < 1.5) {
		float board = floor(p.z * 2.3);
		float grain = mix(noise(vec2(p.x * 1.1 + board * 7.0, p.z * 30.0) + 1.5 * noise(p.xz * 2.0)), 0.5, smoothstep(-0.2, -1.6, p.z));
		vec3 c = vec3(0.20, 0.085, 0.040) * (0.55 + 0.6 * grain) * (0.85 + 0.3 * hash1(vec2(board, 1.0)));
		return c * mix(smoothstep(0.0, 0.03, fract(p.z * 2.3)), 1.0, smoothstep(0.2, -0.9, p.z));
	}
	if (id < 2.5) return vec3(0.26, 0.095, 0.045) * (0.6 + 0.6 * noise(vec2(p.x * 3.0, p.z * 40.0 + p.y * 30.0)));
	if (id < 3.5) return vec3(0.90, 0.60, 0.22);
	if (id < 4.5) return vec3(0.060, 0.065, 0.075);
	if (id < 5.5) return vec3(0.74, 0.64, 0.46) * (0.72 + 0.28 * sin(p.y * 900.0));
	if (id < 6.5) return vec3(0.055, 0.135, 0.095) * (0.75 + 0.5 * noise(p.xz * 60.0));
	if (id < 7.5) return leafy(u_sheet.z, at);
	if (id < 8.5) {
		// which side of the page is seen
		vec3 q = p - BOOK;
		float b = u_book.x * PI - u_book.y * 0.5 + at.x * u_book.y;
		float front = dot(vec3(-sin(b), cos(b), 0.0), rd);
		return front < 0.0 ? leafy(u_pages.y, at) : leafy(u_pages.z, vec2(1.0 - at.x, at.y));
	}
	if (id < 10.5) {
		vec3 q = p - BOOK;
		vec3 c = id < 9.5 ? leafy(u_pages.x, vec2(q.x + 1.0, q.z / 1.416 + 0.5)) : leafy(u_pages.w, vec2(q.x, q.z / 1.416 + 0.5));
		return c * (0.45 + 0.55 * smoothstep(0.0, 0.13, abs(q.x)));
	}
	vec3 q = p - WIZ;
	q.xz = turn(q.xz, u_sheet.w);
	if (id < 11.5) {
		// stars of gold on the robe
		vec2 g = vec2(atan(q.x, q.z) * 2.6, q.y * 9.0);
		g.x += 0.5 * mod(floor(g.y), 2.0);
		vec2 f = fract(g) - 0.5;
		float five = cos(atan(f.x, f.y) * 5.0) * 0.045 + 0.10;
		return mix(vec3(0.060, 0.085, 0.42), vec3(0.95, 0.62, 0.16), smoothstep(0.02, -0.01, length(f) - five) * step(q.y, 0.42));
	}
	if (id < 12.5) return mix(vec3(0.86, 0.52, 0.36), vec3(0.85, 0.26, 0.18), smoothstep(0.055, 0.02, length(q - vec3(0.0, 0.632, 0.150))) * 0.75);
	if (id < 13.5) return vec3(0.80, 0.80, 0.78);
	if (id < 14.5) return vec3(0.105, 0.075, 0.40);
	if (id < 15.5) return vec3(0.95, 0.63, 0.20);
	if (id < 16.5) return vec3(0.20, 0.10, 0.050);
	if (id < 17.5) return vec3(0.15, 0.75, 0.85);
	if (id < 18.5) return vec3(0.008);
	if (id < 19.5) return vec3(0.045, 0.040, 0.042);
	if (id < 20.5) return vec3(0.86, 0.74, 0.54);
	if (id < 21.5) return vec3(1.0);
	if (id < 22.5) return vec3(0.030, 0.050, 0.13);
	if (id < 23.5) return vec3(0.78, 0.76, 0.72);
	return vec3(0.50, 0.030, 0.035);
}

void main() {
	vec2 uv = (v_uv - 0.5) * vec2(u_size.x / u_size.y, -1.0) * 2.0;
	vec3 fw = normalize(u_at - u_from);
	vec3 rt = normalize(cross(fw, vec3(0.0, 1.0, 0.0)));
	vec3 up = cross(rt, fw);
	vec3 rd = normalize(fw * u_zoom + rt * uv.x + up * uv.y);
	vec3 key = vec3(-0.9, 2.75, 3.1) + vec3(0.8, 0.7, -0.9) * smoothstep(0.9, 1.6, u_at.x);
	vec3 flame = vec3(0.72, 0.62, -0.78);
	// one loop for all: 0 the way to the thing, 1-4 its slope, 5 the shadow of the lamp, 6 how open the place is
	float t = 0.4;
	float job = 0.0;
	float id = 0.0;
	float steps = 0.0;
	float s = 0.03;
	float sh = 1.0;
	float ao = 0.0;
	float far = 0.0;
	float glow = 9.0;
	float gem = 9.0;
	vec2 at = vec2(0.0);
	vec2 spot = vec2(0.0);
	vec3 hit = vec3(0.0);
	vec3 n = vec3(0.0);
	vec3 way = vec3(0.0);
	vec3 start = vec3(0.0);
	vec3 p = u_from + rd * t;
	for (int i = 0; i < 170; i++) {
		vec2 d = map(p, at);
		if (job < 0.5) {
			if (d.x < 0.0006 * (1.0 + t) || (steps > 110.0 && d.x < 0.012)) {
				hit = p;
				id = d.y;
				spot = at;
				job = 1.0;
				p = hit + vec3(1.0, -1.0, -1.0) * 0.0010;
			} else {
				t += d.x;
				steps += 1.0;
				if (t > 9.0 || steps > 120.0) break;
				p = u_from + rd * t;
			}
		} else if (job < 4.5) {
			vec3 e = job < 1.5 ? vec3(1.0, -1.0, -1.0) : (job < 2.5 ? vec3(-1.0, -1.0, 1.0) : (job < 3.5 ? vec3(-1.0, 1.0, -1.0) : vec3(1.0)));
			n += e * d.x;
			job += 1.0;
			e = job < 2.5 ? vec3(-1.0, -1.0, 1.0) : (job < 3.5 ? vec3(-1.0, 1.0, -1.0) : vec3(1.0));
			p = hit + e * 0.0010;
			if (job > 4.5) {
				n = normalize(n);
				start = hit + n * 0.012;
				way = key - start;
				far = length(way);
				way /= far;
				p = start + way * s;
				steps = 0.0;
			}
		} else if (job < 5.5) {
			sh = min(sh, clamp(0.5 + 0.5 * 12.0 * d.x / s, 0.0, 1.0));
			s += clamp(d.x, 0.022, 0.5);
			steps += 1.0;
			if (s > far || sh < 0.01 || steps > 30.0) {
				job = 6.0;
				steps = 0.0;
				s = 0.035;
				p = hit + n * s;
			} else p = start + way * s;
		} else {
			ao += clamp(d.x / s, 0.0, 1.0) * 0.334;
			steps += 1.0;
			if (steps > 2.5) break;
			s *= 2.6;
			p = hit + n * s;
		}
	}

	vec3 crystal = WIZ + vec3(0.286, 1.015, 0.148);
	vec2 cr = turn(vec2(0.286, 0.148), -u_sheet.w);
	crystal.xz = WIZ.xz + cr;
	vec3 col = room(rd);
	if (job > 0.5) {
		vec3 base = paint(id, hit, spot, rd);
		sh = smoothstep(0.35, 1.0, sh);
		vec3 l = normalize(key - hit);
		float sheet = (id > 6.5 && id < 10.5) || (id > 22.5 && id < 23.5) ? 1.0 : 0.0;
		vec3 warm = vec3(1.0, 0.82, 0.60) * 2.35;
		vec3 light = warm * sh * max(dot(n, l) * (1.0 - 0.12 * sheet) + 0.12 * sheet, 0.0);
		// the candle, brighter close by
		vec3 c = flame - hit;
		float near = 0.42 * u_clock.y / (0.18 + dot(c, c));
		light += vec3(1.0, 0.48, 0.16) * near * max(dot(n, normalize(c)) * 0.75 + 0.25, 0.0) * (0.35 + 0.65 * ao);
		// the crystal
		c = crystal - hit;
		light += vec3(0.12, 0.75, 0.90) * u_clock.z * 0.085 / (0.03 + dot(c, c)) * max(dot(n, normalize(c)) * 0.8 + 0.2, 0.0) * ao;
		// the moon from the window, and the room
		light += vec3(0.16, 0.27, 0.55) * 0.95 * ao * max(dot(n, normalize(vec3(-0.85, 0.45, -0.25))) * 0.75 + 0.25, 0.0);
		light += vec3(0.22, 0.15, 0.11) * ao * (0.75 + 0.25 * n.y);
		light += vec3(0.24, 0.11, 0.05) * ao * max(-n.y, 0.0);
		col = base * light;
		// light that goes through the paper as it stands up
		if (id > 7.5 && id < 8.5) col += base * warm * 0.16 * max(-dot(n, l), 0.0);
		float view = max(dot(n, -rd), 0.0);
		vec3 h = normalize(l - rd);
		float hard = 0.05;
		float tight = 18.0;
		if (id < 1.5) { hard = 0.35; tight = 50.0; }
		if (id > 1.5 && id < 2.5) { hard = 0.45; tight = 45.0; }
		if (id > 2.5 && id < 3.5) { hard = 1.8; tight = 60.0; }
		if (id > 3.5 && id < 4.5) { hard = 0.8; tight = 40.0; }
		if (id > 5.5 && id < 6.5) { hard = 0.25; tight = 25.0; }
		if (id > 6.5 && id < 10.5) { hard = 0.03; tight = 12.0; }
		if (id > 10.5 && id < 14.5) { hard = 0.42; tight = 38.0; }     // paint and varnish
		if (id > 14.5 && id < 15.5) { hard = 1.5; tight = 55.0; }
		if (id > 17.5 && id < 19.5) { hard = 1.2; tight = 90.0; }
		if (id > 21.5 && id < 22.5) { hard = 2.2; tight = 160.0; }
		col += warm * hard * sh * pow(max(dot(n, h), 0.0), tight);
		vec3 mirror = reflect(rd, n);
		float lamp = pow(max(dot(mirror, normalize(flame - hit)), 0.0), 16.0) * u_clock.y;
		col += vec3(1.0, 0.50, 0.18) * lamp * min(hard, 1.0) * 0.55 * ao;
		if ((id > 2.5 && id < 3.5) || (id > 14.5 && id < 15.5)) {
			vec3 e = vec3(1.0, 0.76, 0.48) * smoothstep(0.0, 0.9, mirror.y) * 0.85 + vec3(0.12, 0.20, 0.42) * smoothstep(-0.1, 0.9, -mirror.x) + vec3(0.12, 0.05, 0.02);
			col = col * 0.42 + base * e * (0.35 + 0.65 * ao);
		}
		if (id < 1.5) col += vec3(0.16, 0.20, 0.32) * 0.35 * pow(1.0 - view, 4.0) * ao;
		if (id > 3.5 && id < 4.5) col += vec3(0.10, 0.14, 0.24) * pow(1.0 - view, 2.0) * ao;
		if (id > 10.5 && id < 14.5) col += base * vec3(0.5, 0.6, 1.0) * pow(1.0 - view, 3.0) * 0.8 * ao;
		if (id > 16.5 && id < 17.5) col = base * (0.35 + 0.9 * view) * (0.6 + 0.9 * u_clock.z) + vec3(0.6, 0.9, 1.0) * pow(1.0 - view, 2.0) * 0.6;
		if (id > 19.5 && id < 20.5) col += vec3(1.0, 0.42, 0.12) * u_clock.y * 0.75 * smoothstep(0.20, 0.50, hit.y);
		if (id > 20.5 && id < 21.5) col = mix(vec3(1.6, 0.55, 0.10), vec3(2.6, 2.0, 1.1), smoothstep(0.25, 0.8, view)) * u_clock.y;
	} else t = 9.0;
	// light in the air around the flame and the crystal
	vec3 c = flame - u_from;
	float a = dot(c, rd);
	float d = length(c - rd * a);
	if (a < t + 0.2) col += vec3(1.0, 0.45, 0.13) * u_clock.y * (0.0075 / (0.012 + d * d) * 0.55);
	c = crystal - u_from;
	a = dot(c, rd);
	d = length(c - rd * a);
	if (a < t + 0.2) col += vec3(0.10, 0.62, 0.80) * u_clock.z * 0.0028 / (0.006 + d * d);
	col = col * (2.51 * col + 0.03) / (col * (2.43 * col + 0.59) + 0.14);
	col = pow(clamp(col, 0.0, 1.0), vec3(0.4545));
	vec2 v = v_uv - 0.5;
	col *= 1.0 - 0.75 * dot(v, v);
	col += (hash1(gl_FragCoord.xy) - 0.5) / 160.0;
	gl_FragColor = vec4(col, 1.0);
}
