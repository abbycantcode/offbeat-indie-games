shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;
#include "res://moonlight.gdshaderinc"

uniform sampler2D sand : repeat_enable, filter_linear_mipmap;
uniform sampler2D reef : repeat_enable, filter_linear_mipmap;
uniform sampler2D shade : repeat_disable, filter_linear;
uniform vec3 wreck;
varying vec3 w;

void vertex() {
	w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 v = CAMERA_POSITION_WORLD-w;
	float d = length(v);
	v /= max(d,.001);
	vec3 bed = texture(grain,w.xz*.0061).rgb;
	vec2 uv = w.xz + (bed.gb-.5)*4.9;
	vec3 fine = texture(grain,uv*.063).rgb;
	float ripple = sin(uv.x*8.1+uv.y*2.85+fine.g*4.);
	float relief = smoothstep(.41,.81,bed.g+fine.r*.36-abs(n.y)*.31);
	vec3 beach = texture(sand,uv*.087).rgb;
	vec3 stone = texture(reef,uv*.112).rgb;
	// Blend broad sandbars with mineral streaks along the steeper slopes.
	vec3 base = mix((.33+beach*.69)*(.87+.105*ripple),stone*.96,relief);
	base *= mix(vec3(.52,.64,.68),vec3(1.07,.91,.72),bed.b);
	base *= base;
	float occlusion = texture(shade,w.xz/256.+.5).r;
	vec2 hull = abs(w.xz-wreck.xz);
	float footing = length(max(vec2(0.),hull-vec2(7.,39.)));
	occlusion *= mix(.13,1.,smoothstep(0.,10.,footing));
	float sun = clarity*smoothstep(-108.,6.,w.y);
	float lines = caustics(w);
	float lamp_cone = smoothstep(.71,.997,dot(v,INV_VIEW_MATRIX[2].xyz));
	float light = lamp*(.16+.95*lamp_cone)/(1.+.012*d*d);
	vec3 sky = vec3(.149,.269,.375)+vec3(.17,.51,.57)*sun*(.29+lines);
	EMISSION = base * (sky*occlusion + vec3(.77,.87,1.)*light*sqrt(occlusion));
	ALBEDO = base * occlusion * (.43+sun*(.52+1.17*lines));
}

void light() {
	DIFFUSE_LIGHT += ALBEDO*LIGHT_COLOR*ATTENUATION*max(.0,dot(NORMAL,LIGHT))/PI;
}
