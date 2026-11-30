// RGB is the painted shore, alpha is its roof/terrain elevation (-4..64 m).
// The short ray takes place in the real waterfront survey, in world metres.
uniform sampler2D shore_survey : repeat_disable, filter_linear_mipmap;
uniform sampler2D cloud_reflection : repeat_enable, filter_linear_mipmap;
uniform vec3 sun_vector = vec3(.45,.54,-.72);
uniform float daylight : hint_range(0.,1.) = 1.;
uniform float drift = 0.;

vec3 water_sky(vec3 dir) {
	float dusk=1.-smoothstep(.05,.53,abs(daylight-.47));
	vec3 zenith=mix(vec3(.071,.11,.21),vec3(.20,.42,.56),daylight);
	vec3 horizon=mix(vec3(.16,.195,.264),vec3(.55,.64,.61),daylight);
	float facing=max(dot(dir,sun_vector),0.);
	horizon=mix(horizon,vec3(.78,.46,.34),dusk*(.28+.59*facing));
	vec2 uv=vec2(fract(atan(dir.x,-dir.z)/TAU+.5+drift),asin(clamp(dir.y,0.,1.))/(PI*.5));
	vec2 cumulus=textureLod(cloud_reflection,uv,2.7).rg;
	vec3 sky=mix(horizon,zenith,smoothstep(0.,.74,dir.y));
	sky=mix(sky,mix(horizon,vec3(.78,.77,.67),daylight*.72),cumulus.r*.55);
	return sky+vec3(.22,.15,.074)*pow(facing,67.)*(.4+.6*daylight);
}

vec4 cast_shore(vec3 origin,vec3 dir,vec3 square,float idx) {
	vec4 hit=vec4(0.);
	vec2 uv=(origin.xz-square.xy)/square.z;
	if (min(uv.x,uv.y)<0. || max(uv.x,uv.y)>1.) return hit;
	float dist=1.18;
	for (int i=0;i<26;i++) {
		vec3 point=origin+dir*dist;
		uv=(point.xz-square.xy)/square.z;
		if (min(uv.x,uv.y)<.002 || max(uv.x,uv.y)>.998 || point.y>58.) break;
		vec4 terrain=textureLod(shore_survey,vec2((idx+uv.x)/3.,uv.y),.42);
		float height=terrain.a*68.-4.;
		if (height>point.y && height>origin.y+.18) {
			float vapor=exp(-dist*.006);
			vec3 shore=terrain.rgb*mix(vec3(.21,.25,.34),vec3(.65,.76,.76),daylight);
			hit=vec4(shore,vapor);
			break;
		}
		dist+=.78+float(i)*.235;
	}
	return hit;
}

vec3 estuary_image(vec3 origin,vec3 ray,float glaze,bool inland) {
	vec3 reflected=water_sky(ray);
	if (glaze<.06) return reflected;
	vec4 shore=vec4(0.);
	if (inland) shore=cast_shore(origin,ray,vec3(357.,-74.,184.),1.);
	else if (origin.x<0.) shore=cast_shore(origin,ray,vec3(-115.,-9.,112.),0.);
	else if (origin.x>160.) shore=cast_shore(origin,ray,vec3(165.,-19.,88.),2.);
	return mix(reflected,shore.rgb,shore.a*.89);
}

float lantern_ribbon(vec3 p,vec3 ray,vec3 lamp,float chop) {
	vec2 off=lamp.xz-p.xz;
	float d=length(off);
	float along=dot(off,ray.xz)/max(.02,length(ray.xz));
	float side=length(off-normalize(ray.xz+vec2(.0001))*along);
	float spread=.22+.034*min(26.,d);
	float y=p.y+along*ray.y/max(.055,length(ray.xz));
	float shape=exp(-side*side/(spread*spread))*exp(-abs(y-lamp.y)*.63);
	return shape*smoothstep(.0,2.,along)*smoothstep(.38,.85,chop)*(1.-smoothstep(24.,58.,d));
}
