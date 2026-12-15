shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float clock;
varying vec3 steam;
varying float fade;
varying float phase;

void vertex() {
	vec4 seed = INSTANCE_CUSTOM;
	float t = fract(seed.x + clock * (.11 + .05 * seed.y));
	float height = t * (13. + seed.z*9.);
	phase = seed.w * 7.;
	vec3 center = MODEL_MATRIX[3].xyz;
	center.y += height;
	center.xz += vec2(.146, -.037) * height + vec2(cos(phase+4.*t),sin(phase+5.*t)) * (t*2.+.47);
	vec3 p = (VIEW_MATRIX*vec4(center,1.)).xyz;
	float d = length(p);
	float r = 2.6 + t * (5.7+3.4*seed.w);
	p.xy += VERTEX.xy*r;
	POSITION = PROJECTION_MATRIX*vec4(p,1.);
	steam = mix(vec3(1.26,.35,.06), vec3(.032,.114,.173),smoothstep(.0,.27,t));
	fade = (1. - smoothstep(.38,1.,t))*smoothstep(.0,.06,t)*smoothstep(r,2.*r,d)*exp(-d*.013);
}

void fragment() {
	vec2 flow = UV*.24 + vec2(phase, clock*.031);
	vec2 noise = texture(grain, flow).rg;
	float cloud = smoothstep(.18,.67, noise.r) * (1.-smoothstep(.04,.49,length(UV-.5)));
	ALBEDO = steam * (.65+noise.g);
	ALPHA = .34 * cloud * fade;
}
