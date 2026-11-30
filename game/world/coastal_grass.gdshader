shader_type spatial;
render_mode world_vertex_coords, cull_disabled, diffuse_lambert, specular_disabled;

// Native verge meshes have hand-mixed face values; imported grasses use glTF linear RGB.
uniform float pigment_response : hint_range(0.,1.) = 1.;

void vertex() {
	// UV.y increases from the rooted base to the tips of leaves and flower stems.
	vec2 base = MODEL_MATRIX[3].xz;
	float breeze = sin(TIME * 1.32 + dot(base, vec2(.35, .21)));
	float gust = sin(TIME * 2.27 + dot(base, vec2(-.18, .43)));
	VERTEX.xz += vec2(.085, .042) * (.7 * breeze + .3 * gust) * UV.y * UV.y;
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	// glTF COLOR_0 stores linear pigments even in the Compatibility renderer.
	vec3 c = COLOR.rgb;
	vec3 pigment = mix(1.055*pow(max(c, vec3(0.0)), vec3(1.0/2.4))-.055,
			12.92*c, lessThanEqual(c, vec3(.0031308)));
	ALBEDO = OUTPUT_IS_SRGB ? mix(c,pigment,pigment_response) : c;
	ROUGHNESS = .95;
}
