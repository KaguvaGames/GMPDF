// Makes the bytes of a picture for a PDF: u_way.x 0 copies, 1 gives the colours, 2 the transparency. In 1 and 2 every texel is the
// difference to its left neighbour, as PDF readers expect it (predictor 2): that packs much smaller. u_way.y is one texel
#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;
#else
precision mediump float;
#endif
varying vec2 v_uv;
uniform vec4 u_way;
void main() {
	vec4 a = texture2D(gm_BaseTexture, v_uv);
	if (u_way.x < 0.5) {
		gl_FragColor = a;
		return;
	}
	vec4 b = v_uv.x < u_way.y ? vec4(0.0) : texture2D(gm_BaseTexture, v_uv - vec2(u_way.y, 0.0));
	if (u_way.x > 1.5) {
		a = a.aaaa;
		b = v_uv.x < u_way.y ? vec4(0.0) : b.aaaa;
	}
	vec3 d = mod(floor(a.rgb * 255.0 + 0.5) - floor(b.rgb * 255.0 + 0.5) + 256.0, 256.0) / 255.0;
	gl_FragColor = vec4(u_way.z > 0.5 ? d.bgr : d, 1.0);
}
