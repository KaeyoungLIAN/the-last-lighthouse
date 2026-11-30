shader_type spatial;

// Wind-cut sandstone exposes inclined sediment beds along the arch.
uniform vec4 ochre : source_color = vec4(.65,.43,.32,1.);
uniform vec4 chalk : source_color = vec4(.80,.64,.47,1.);
uniform vec4 oxide : source_color = vec4(.54,.37,.30,1.);
varying vec3 beds;

void vertex() {
	beds = VERTEX;
	float shelf = smoothstep(-.7,4.8,VERTEX.y);
	VERTEX.x += 1.75*shelf;
	// Inverse transpose of the lateral shear keeps raking light on the carved face.
	float t = clamp((beds.y+.7)/5.5,0.,1.);
	NORMAL = normalize(vec3(NORMAL.x,NORMAL.y - NORMAL.x*1.75*6.*t*(1.-t)/5.5,NORMAL.z));
}

void fragment() {
	float seam = beds.y + beds.x*.11 + .16*sin(beds.x*.86+beds.z*.63);
	float fine = .5+.5*sin(seam*8.8);
	float exposed = .5+.5*sin(.71*beds.x+.28*beds.z+sin(seam));
	float pale = smoothstep(.62,.99,fine)*(.08+.24*exposed) + .17*smoothstep(1.,4.4,seam);
	vec3 color = mix(ochre.rgb,chalk.rgb,pale);
	ALBEDO = mix(color,oxide.rgb,.22*smoothstep(.75,.99,sin(seam*3.2)));
	ROUGHNESS = .94;
}
