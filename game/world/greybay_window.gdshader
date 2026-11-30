shader_type spatial;
render_mode diffuse_burley;

uniform float daylight = 1.0;
varying vec3 building;
varying vec3 street;
varying float household;
void vertex() {
	building=VERTEX;
	street=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	household=INSTANCE_CUSTOM.g;
}
void fragment() {
	vec3 ray=normalize((INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).xyz);
	float light_band=smoothstep(-.17,.42,ray.y+.065*sin(street.x*1.33+street.z*.82));
	vec3 sky=mix(vec3(.105,.206,.207),vec3(.36,.55,.60),light_band);
	float amber=.25+.34*household+.12*sin(street.y*2.1+building.x*.44);
	vec3 glass=mix(sky,vec3(.49,.385,.22),amber);
	float lit=(1.-smoothstep(.10,.62,daylight))*(.48+.52*household);
	ALBEDO=mix(glass,vec3(.79,.48,.23),lit);
	EMISSION=vec3(.64,.29,.093)*lit;
	ROUGHNESS=.38;
	SPECULAR=.33;
}
