// Pigment beds for the worked coast of the home island. p is world XZ in metres.
float coastal_parcel(vec2 p, vec2 center, vec2 half_size, float yaw, float soft_edge) {
	vec2 v = p-center;
	vec2 axis = vec2(cos(yaw),sin(yaw));
	vec2 q = abs(vec2(dot(v,axis),dot(v,vec2(-axis.y,axis.x)))) - half_size;
	return 1.0-smoothstep(-soft_edge,soft_edge,max(q.x,q.y));
}

vec3 settled_coast_soil(vec2 p, vec3 soil, float local, float area, float grit) {
	// Rolled earth between planted rows. The grain beds and painted parcels share a survey.
	if (p.x>99.0 && p.x<184.0 && p.y>-88.0 && p.y< -29.0) {
		float field = max(coastal_parcel(p,vec2(136.,-61.),vec2(9.6,5.6),-.30,.85),
			coastal_parcel(p,vec2(148.,-72.),vec2(10.4,5.6),-.30,.85));
		field = max(field,coastal_parcel(p,vec2(169.,-53.),vec2(10.6,6.2),-.18,.85));
		field = max(field,coastal_parcel(p,vec2(123.,-43.),vec2(10.3,4.9),-.30,.85));
		vec2 across = p - vec2(136.,-61.);
		float furrow = .5+.5*cos((across.y*.955+across.x*.296)*5.6+.74*(area-.5));
		vec3 loam = mix(vec3(.40,.30,.17),vec3(.64,.53,.28),.26+.35*local+.25*furrow);
		soil = mix(soil,loam,field*.76);
	}
	if (p.x>91.0 && p.x<146.0 && p.y>77.0 && p.y<111.0) {
		float bed = coastal_parcel(p,vec2(118.,95.),vec2(19.3,8.3),.015,2.5);
		float crystals = smoothstep(.43,.74,local*.57+area*.28+grit*.15);
		vec3 salt = mix(vec3(.53,.49,.37),vec3(.78,.76,.64),crystals);
		soil = mix(soil,salt,bed*.80);
	}
	if (p.x>173.0 && p.x<227.0 && p.y>10.0 && p.y<49.0) {
		float yard = coastal_parcel(p,vec2(202.,27.),vec2(14.4,9.),-.24,2.5);
		float ropes = coastal_parcel(p,vec2(189.,37.),vec2(8.9,4.1),-.23,1.5);
		soil = mix(soil,mix(vec3(.49,.39,.29),vec3(.66,.58,.45),local*.7+grit*.3),max(yard,ropes)*.69);
	}
	if (p.x>-47.0 && p.x<49.0 && p.y< -64.0 && p.y> -131.0) {
		float broad = 1.0-smoothstep(.44,1.,length((p-vec2(-3.,-99.))/vec2(46.,30.)));
		float heath = smoothstep(.33,.69,area*.71+local*.29);
		vec3 peat = mix(vec3(.25,.29,.22),vec3(.44,.34,.34),heath*.78);
		soil = mix(soil,peat,broad*(.28+.45*heath));
	}
	if (p.x>40.0 && p.x<109.0 && p.y< -97.0 && p.y> -146.0) {
		float bluff = 1.-smoothstep(.28,1.,length((p-vec2(75.,-118.))/vec2(33.,25.)));
		float seam = smoothstep(.41,.71,local+.11*cos((p.x*.20+p.y*.33)+area*2.1));
		soil = mix(soil,mix(vec3(.38,.43,.41),vec3(.55,.53,.45),seam),bluff*.55);
	}
	if (p.x>40. && p.x<92. && p.y>87. && p.y<135.) {
		float crown = 1.0-smoothstep(.32,1.,length((p-vec2(63.,112.))/vec2(23.,21.)));
		vec3 downland = mix(vec3(.35,.43,.32),vec3(.62,.61,.45),smoothstep(.42,.69,area*.64+local*.36));
		soil = mix(soil,downland,crown*.67);
	}
	return soil;
}
