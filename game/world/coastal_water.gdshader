shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
#include "res://world/coastal_water.gdshaderinc"
#include "res://world/shore_reflection.gdshaderinc"

uniform bool inside_mirror_room = false;
varying vec3 sea;

void vertex() {
    sea = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec2 p = sea.xz;
    if (inside_mirror_room && distance(p, vec2(0.0, 130.0)) < 16.8) { discard; }
    float depth = max(0.0, sea.y - bed_height(p));
    float close_view = 1.0 - smoothstep(28.0, 138.0, length(VERTEX));
    float shoal = exp(-depth * .68);
    float pool = wash_noise(p * .155 + vec2(TIME * .016, 0.0));
    float dusk = 1.0 - smoothstep(.0,.33,abs(daylight-.45));
    vec3 deep = mix(vec3(.035,.095,.162),vec3(.070,.234,.291),daylight);
    vec3 shallows = mix(vec3(.12,.39,.37),vec3(.38,.57,.44),pool);
    vec3 pigment = mix(deep, shallows, shoal * (.42 + .58*daylight));

    vec2 slope = wind_slope(p,TIME,close_view)*.75;
    NORMAL = normalize((VIEW_MATRIX * vec4(-slope.x, 1.0, -slope.y, 0.0)).xyz);
    float glaze = pow(1.0 - clamp(dot(VIEW,NORMAL),0.0,1.0), 3.);
    vec3 reflected_ray=normalize((INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).xyz);
    vec3 mirror=estuary_image(sea,reflected_ray,glaze,false);
    pigment=mix(pigment,mirror,(.17+.74*glaze)*(.91+.09*close_view));
    // Narrow broken horizontal marks follow the wind across the reflections.
    float current = wash_noise(vec2(p.x*.32+p.y*.08, p.y*2.3) + vec2(-TIME*.12,TIME*.24));
    float glint = smoothstep(.69,.83,current) * smoothstep(.38,.73,pool) * close_view;
    pigment += mix(vec3(.08,.145,.14),vec3(.25,.15,.07),dusk)*glint;
    // Two interrupted contour lines wash in and out along the actual sea floor.
    float swell = sin(TIME*.93 + pool*4.0)*.09;
    float shore = depth + (current-.5)*.145 + swell;
    float lace = 1.0-smoothstep(.012,.048+fwidth(depth),abs(shore-.21));
    float afterwash = 1.0-smoothstep(.008,.041+fwidth(depth),abs(shore-.46));
    float foam = (lace + .55*afterwash)*smoothstep(.18,.64,pool)*close_view;
    float curl=sin(p.y*7.2+3.9*pool+TIME*.8)+sin(p.x*5.4+p.y*1.33+TIME*.56);
    float filaments=(1.-smoothstep(.04,.26,abs(curl)))*(1.-smoothstep(.10,.80,depth));
    foam+=filaments*afterwash*.66;
    pigment+=vec3(.072,.079,.044)*filaments*shoal*close_view*daylight;
    if (daylight<.59 && p.x< -40. && p.x> -105. && p.y<31. && p.y>1.) {
        float lamps=lantern_ribbon(sea,reflected_ray,vec3(-81.45,3.29,23.2),current)+lantern_ribbon(sea,reflected_ray,vec3(-68.0,3.29,20.),current)
            +lantern_ribbon(sea,reflected_ray,vec3(-86.5,3.29,22.75),current);
        pigment+=vec3(.76,.36,.106)*lamps*(1.-smoothstep(.08,.59,daylight));
    }
    ALBEDO = mix(pigment, vec3(.76,.85,.79), clamp(foam,0.0,1.0)*.83);
    ROUGHNESS = mix(.39,.74,clamp(foam,0.0,1.0));
    SPECULAR = .35;
}
