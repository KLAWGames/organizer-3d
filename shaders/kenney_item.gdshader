shader_type spatial;
render_mode cull_back, diffuse_toon, specular_disabled, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_disable;
uniform float hue_shift : hint_range(0.0, 1.0) = 0.0;
uniform float albedo_alpha : hint_range(0.0, 1.0) = 1.0;
uniform vec3 emission_color : source_color = vec3(0.0);
uniform float emission_energy : hint_range(0.0, 4.0) = 0.0;
uniform bool hologram = false;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	if (tex.a * albedo_alpha < 0.5) {
		discard;
	}
	vec3 hsv = rgb2hsv(tex.rgb);
	if (hsv.y > 0.06) {
		hsv.x = fract(hsv.x + hue_shift);
	}
	vec3 rgb = hsv2rgb(hsv);
	ALBEDO = rgb;
	ROUGHNESS = 0.85;
	if (hologram) {
		EMISSION = rgb * 0.45 + emission_color * emission_energy;
	} else {
		EMISSION = emission_color * emission_energy;
	}
}
