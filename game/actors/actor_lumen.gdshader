shader_type spatial;
render_mode unshaded, cull_back;

void fragment() {
	vec3 c = max(COLOR.rgb, vec3(0.0));
	vec3 srgb = mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055,
					12.92 * c, lessThanEqual(c, vec3(0.0031308)));
	ALBEDO = OUTPUT_IS_SRGB ? srgb : c;
}
