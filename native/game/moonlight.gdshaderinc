uniform sampler2D optics : repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float clock;
uniform float clarity = 1.;
uniform float lamp = 1.;
uniform vec3 station_pos;
uniform vec3 station_color;

float caustics(vec3 w) {
	vec2 p = (w.xz + w.y * vec2(.31, 1.72)) * .052;
	vec2 current = vec2(.007, -.009) * clock;
	vec2 distortion = texture(optics, p * .52 + current).gb - .5;
	float first = texture(optics, p + distortion * .06 - current).r;
	float second = texture(optics, p * 1.37 + distortion * .11 + current.yx).r;
	return first + second * .65;
}
