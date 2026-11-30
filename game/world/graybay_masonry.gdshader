shader_type spatial;
uniform sampler2D mineral : source_color, repeat_enable, filter_linear_mipmap;
void fragment() {
	vec3 chip = OUTPUT_IS_SRGB ? 1.055*pow(max(COLOR.rgb,vec3(.0001)),vec3(1.0/2.4))-.055 : COLOR.rgb;
	float grain = texture(mineral, UV).r;
	float fine = texture(mineral, UV*vec2(2.3,.84)+.42).r;
	ALBEDO = chip*(.57+.30*grain+.13*fine);
	ROUGHNESS = .94;
	SPECULAR = .12;
}
