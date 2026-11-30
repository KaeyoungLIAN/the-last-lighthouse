shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform float charge : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float radial = UV.y;
	float edge = min(UV.x, 1.0 - UV.x);
	float rim = smoothstep(0.967, 0.979, radial);
	float rule = 1.0 - smoothstep(0.003, 0.011, abs(radial - 0.92));
	float boundary = (1.0 - smoothstep(0.005, 0.017, edge)) * smoothstep(0.10, 0.24, radial);
	// Graduations on the outside arc read like a sounding dial from deck level.
	float divisions = abs(fract(16.0 * UV.x + 0.5) - 0.5);
	float ticks = (1.0 - smoothstep(0.047, 0.09, divisions)) * smoothstep(0.865, 0.89, radial);
	float sweep = 1.0 - smoothstep(0.01, 0.035, abs(radial - charge));
	float ink = max(max(rim, boundary), max(ticks, max(rule * 0.62, sweep)));
	float filled = 1.0 - smoothstep(charge - 0.03, charge, radial);
	vec3 paper = mix(vec3(0.57, 0.14, 0.12), vec3(0.77, 0.30, 0.13), filled);
	vec3 line = mix(vec3(0.98, 0.57, 0.28), vec3(1.0, 0.89, 0.63), smoothstep(0.65, 1.0, charge));
	ALBEDO = mix(paper, line, ink);
	ALPHA = (0.17 + 0.14 * filled + 0.66 * ink) * smoothstep(0.01, 0.09, radial);
}
