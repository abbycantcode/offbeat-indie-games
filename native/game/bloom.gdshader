shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

// Local scattering around fixtures is drawn after water attenuation. Bias
// the centre toward the camera just enough to clear the luminous glass.
instance uniform vec3 radiance;
instance uniform float span;
varying float falloff;

void vertex() {
	vec3 p = (VIEW_MATRIX * MODEL_MATRIX)[3].xyz;
	float distance_to_eye = length(p);
	falloff = smoothstep(.13,.49,distance_to_eye/span) * exp(-.03*distance_to_eye);
	p -= normalize(p) * span * .057;
	p.xy += VERTEX.xy * span;
	POSITION = PROJECTION_MATRIX * vec4(p,1.);
}

void fragment() {
	float r = length(UV - .5) * 2.;
	ALBEDO = radiance;
	ALPHA = falloff * (exp(-r*r*6.4)*.25 + exp(-r*8.3)*.86) * (1.-smoothstep(.64,1.,r));
}
