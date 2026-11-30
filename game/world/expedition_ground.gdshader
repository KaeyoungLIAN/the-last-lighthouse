shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
#include "res://world/settled_coast_ground.gdshaderinc"

uniform int province = -1;
uniform sampler2D ground_pigments : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D ground_impressions : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D harbor_flagstones : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D road_survey : repeat_disable, filter_linear_mipmap;
varying vec3 position_ws;
varying vec3 normal_ws;
varying vec4 western;
varying vec2 eastern;

float hash21(vec2 q) {
	vec3 h = fract(vec3(q.xyx)*vec3(.1031,.1030,.0973));
	h += dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
float wash(vec2 q) {
	vec2 c=floor(q), d=fract(q);
	d=d*d*(3.-2.*d);
	return mix(mix(hash21(c),hash21(c+vec2(1.,0.)),d.x),mix(hash21(c+vec2(0.,1.)),hash21(c+1.),d.x),d.y);
}

void vertex() {
	position_ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	normal_ws=MODEL_NORMAL_MATRIX*NORMAL;
	western=CUSTOM0;
	eastern=UV2;
	if (province >= 0) {
		western=vec4(float(province==0),float(province==1),float(province==2),float(province==3));
		eastern=vec2(float(province==4),float(province==5));
	}
}

void fragment() {
	vec2 p=position_ws.xz;
	float h=position_ws.y;
	vec3 n=normalize(normal_ws);
	float home=clamp(1.-dot(western,vec4(1.))-dot(eastern,vec2(1.)),0.,1.);
	float snow=western.r, salt=western.g, lava=western.b, sand=western.a;
	float lake=eastern.x, forest=eastern.y;
	float area=wash(p*.058);
	float local=wash(p*.34);
	float grit=wash(p*1.58);
	float detail=1.-smoothstep(.06,.65,max(fwidth(p.x),fwidth(p.y)));
	mat2 turn=mat2(vec2(.8,.6),vec2(-.6,.8));
	vec2 curl=vec2(area-.5,local-.5)*.095;
	vec3 brush=texture(ground_pigments,turn*p*.147+curl).rgb-.5;
	vec3 stamps=texture(ground_impressions,p*.163+curl).rgb;
	float earth=(stamps.g-.445)*detail;
	float leaves=(stamps.b-.467)*detail;
	float sweep=smoothstep(.23,.80,area+.19*(local-.5));
	float bank=smoothstep(.56,.85,n.y);
	float meadow=clamp(home+lake+.65*forest+.45*salt,0.,1.)*smoothstep(.72,2.7,h);

	// Large patches follow the same bank from the skyline down to the verge.
	vec3 soil=COLOR.rgb*mix(vec3(.74,.83,.85),vec3(1.11,1.06,.87),sweep)*(.95+.08*local);
	vec3 turf=mix(vec3(.72,.87,.84),vec3(1.12,1.02,.75),sweep);
	soil*=mix(vec3(1.),turf,meadow*.64);
	soil*=1.+meadow*bank*(leaves*.75+brush.r*.34);
	if (snow>.001) {
		float comb=.5+.5*sin(p.y*1.64+p.x*.62+3.6*local+.44*grit);
		float powder=smoothstep(.19,.75,area+.15*n.z+.16*local)*smoothstep(.52,.98,n.y);
		vec3 snowfield=mix(soil*vec3(.70,.81,.91),vec3(.49,.63,.68),powder*.88);
		soil=mix(soil,snowfield*(.96+.065*comb*detail),snow);
	}
	if (salt>.001) {
		float gully=abs(wash(vec2(.12*p.x+.06*p.y,.27*p.y))-.47);
		float wet=(1.-smoothstep(.012,.104,gully))*(1.-smoothstep(2.4,6.8,h));
		float ribs=sin(p.y*5.5+p.x*1.48+2.5*local);
		float dry=smoothstep(1.6,5.8,h+.85*area);
		vec3 tidal=mix(vec3(.217,.258,.207),vec3(.412,.381,.288),dry*.67+.26*sweep);
		tidal=mix(tidal,soil,.24);
		tidal=mix(tidal,vec3(.125,.193,.19),wet*.66);
		tidal*=.93+.075*smoothstep(-.72,.67,ribs)*detail+.17*earth;
		soil=mix(soil,tidal,salt);
	}
	if (lava>.001) {
		float clinker=smoothstep(.46,.78,area+.22*(grit-.5));
		vec3 ash=mix(vec3(.165,.153,.175),soil*vec3(1.13,1.00,.94),.38+.58*clinker);
		soil=mix(soil,ash*(.93+.17*local+.46*earth),lava);
	}
	if (sand>.001) {
		float line=dot(p,vec2(1.28,4.7))+1.72*sin(.21*p.x)+2.6*local;
		float ripples=pow(.5+.5*sin(line),3.2);
		float slip=smoothstep(.18,.78,.51+n.x*.52+n.z*.74+(area-.5)*.72);
		soil=mix(soil,soil*mix(vec3(.87,.72,.68),vec3(1.10,1.04,.91),slip)*(.91+.14*ripples*detail),sand);
	}
	if (lake>.001) {
		float strand=(1.-smoothstep(1.8,4.7,h))*smoothstep(.28,.72,local+.2*grit);
		soil=mix(soil,mix(soil,vec3(.31,.33,.215),.65*strand)*(1.+earth*.24),lake);
	}
	if (forest>.001) {
		float litter=smoothstep(.24,.72,area+.30*(local-.5));
		vec3 mulch=mix(vec3(.105,.14,.079),vec3(.25,.194,.097),litter);
		soil=mix(soil,mix(soil,mulch,.61*litter+.10)*(1.+.94*leaves+.33*brush.r),forest);
	}
	// Weathered bedding continues around a cut face. Oblique projections preserve
	// the width of cracks even where the shoulder rises steeply.
	vec3 face_weights=abs(n);
	vec2 rock_uv=p*.145;
	rock_uv += vec2(n.x,n.z)*h*.080;
	float plates=texture(ground_impressions,rock_uv+curl*.6).r;
	if (n.y<.83) {
		float side_x=texture(ground_impressions,vec2(p.y,h)*vec2(.14,.18)+curl).r;
		float side_z=texture(ground_impressions,vec2(p.x,h)*vec2(.14,.18)+curl).r;
		float face=mix(side_z,side_x,face_weights.x/max(.001,face_weights.x+face_weights.z));
		plates=mix(plates,face,1.-smoothstep(.37,.83,n.y));
	}
	float stonework=COLOR.a;
	float bare=max(stonework*.79,1.-smoothstep(.57,.89,n.y));
	bare=max(bare,smoothstep(.55,.77,.56*area+.29*local+.15*grit)*(.23+.42*lava+.33*snow));
	float weather=smoothstep(.20,.80,local*.53+area*.47);
	vec3 rock=home*mix(vec3(.160,.196,.185),vec3(.34,.34,.255),weather)
		+snow*mix(vec3(.178,.239,.29),vec3(.42,.50,.54),weather)
		+salt*mix(vec3(.202,.239,.203),vec3(.41,.387,.273),weather)
		+lava*mix(vec3(.143,.135,.161),vec3(.31,.226,.192),weather)
		+sand*mix(vec3(.37,.198,.132),vec3(.57,.365,.193),weather)
		+lake*mix(vec3(.17,.214,.20),vec3(.37,.39,.291),weather)
		+forest*mix(vec3(.12,.159,.133),vec3(.255,.28,.185),weather);
	float strata=.5+.5*sin(h*3.24+p.x*.17+p.y*.28+1.5*area);
	rock*=.74+.52*plates+(.07+.09*sand+.11*lava)*strata+brush.b*.35;
	soil=mix(soil,rock,bare*(.78+.18*smoothstep(.24,.66,plates)));
	if (home>.001) soil=mix(soil,settled_coast_soil(p,soil,local,area,grit),home);

	// Ruts and trail edges use the measured line, including over coarse terrain.
	float road_distance=texture(road_survey,(p-vec2(-500.,-526.))/vec2(1152.,1056.)).r*6.;
	float edge=road_distance+(local-.5)*.45+(grit-.5)*.23;
	float road_width=1.28+.51*home+.17*salt+.19*sand;
	float trail=(1.-smoothstep(road_width-.38,road_width+.48,edge))*smoothstep(-.48,.85,h);
	float verge=(1.-smoothstep(road_width+.10,road_width+1.1,edge))*(1.-trail)*smoothstep(.0,1.35,h);
	float rut=(1.-smoothstep(.075,.295,abs(edge-(.68+.12*home))))*(.16+.72*home+.26*sand);
	float walked=(1.-smoothstep(.14,1.02,edge));
	vec3 dirt=home*vec3(.348,.263,.163)+snow*vec3(.303,.359,.374)+salt*vec3(.392,.334,.216)
		+lava*vec3(.245,.169,.134)+sand*vec3(.454,.295,.158)+lake*vec3(.332,.296,.188)+forest*vec3(.244,.182,.105);
	dirt*=.91+.16*area+.07*grit+.52*earth+.52*brush.g;
	dirt*=1.-rut*.18+walked*.045;
	vec3 base=mix(soil,soil*(.92+.60*earth)+vec3(.025,.022,.010),verge*.72);
	base=mix(base,dirt,trail*(.86-.12*sand-.08*snow));

	// Individual laid streets have their own coping and joints. This compacted
	// gravel underbed also carries their colour to the grass at the quay edge.
	if (p.x> -45. && p.x< -24. && p.y>18. && p.y<42.) {
		vec3 cobble=texture(harbor_flagstones,turn*p*.232+.006*curl).rgb;
		float worn=trail*.56*cobble.r;
		base=mix(base,vec3(.263,.274,.249)*(.83+.32*cobble.g),worn);
	}
	ALBEDO=base;
	ROUGHNESS=mix(.96,.79,bare*.65);
}
