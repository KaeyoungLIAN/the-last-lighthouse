shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform float pigment_response : hint_range(0.0,1.0) = 1.0;
vec3 srgb_from_linear(vec3 c) {
	return mix(1.055 * pow(max(c, vec3(0.0)), vec3(1.0/2.4)) - 0.055, 12.92*c, lessThanEqual(c, vec3(0.0031308)));
}
void fragment() {
	ALBEDO = OUTPUT_IS_SRGB ? mix(COLOR.rgb,srgb_from_linear(COLOR.rgb),pigment_response) : COLOR.rgb;
	ROUGHNESS = 0.88;
}
