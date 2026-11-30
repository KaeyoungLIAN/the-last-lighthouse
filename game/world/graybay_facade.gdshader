shader_type spatial;
render_mode diffuse_burley, specular_disabled;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 local_point;
varying vec4 variation;
void vertex() {
	local_point=VERTEX;
	variation=INSTANCE_CUSTOM;
}
void fragment() {
	vec3 c=COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		vec3 display=mix(1.055*pow(max(c,vec3(0.)),vec3(1./2.4))-.055,12.92*c,lessThanEqual(c,vec3(.0031308)));
		c=mix(c,display,.76);
	}
	float boards=smoothstep(.035,.15,c.r-c.b)*(1.-smoothstep(.50,.78,c.g));
	float paint=smoothstep(.015,.11,c.g-c.r);
	vec3 stain=mix(vec3(.96,.85,.79),vec3(.84,.94,.92),variation.r);
	c*=mix(vec3(1.),stain,.76*boards);
	c*=mix(vec3(1.),mix(vec3(.78,.93,.96),vec3(.91,.98,.79),variation.g),paint);
	float grain=texture(brush,UV*vec2(.79,1.45)).r;
	float base=1.-smoothstep(.05,1.40,local_point.y);
	ALBEDO=c*(.69+.15*grain)*(1.-.13*base);
	ROUGHNESS=.89;
}
