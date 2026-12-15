shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D source : hint_screen_texture, filter_linear;
uniform sampler2D depth_buf : hint_depth_texture, filter_nearest;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D optics : repeat_enable, filter_linear_mipmap;
uniform float clarity;
uniform float clock;
uniform float surface;
uniform vec3 water;
uniform vec3 station_pos;
uniform vec3 station_color;
uniform vec3 origin;
uniform vec3 moon_dir;
uniform float wave=-1.;
uniform float flash=0.;
uniform float hurt=0.;

void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}

// Keep the wave field in ocean coordinates. Use a higher frequency across
// the current to break the reflection into streaks as the view grazes it.
vec3 surface_light(vec3 d, vec3 eye, float depth, float sun) {
	vec2 uv = (eye.xz + d.xz * (12. + depth * .6) / max(.08, d.y)) * vec2(.009, .016);
	vec2 tide = clock * vec2(.003, -.006);
	vec2 slope = texture(optics, uv + tide).gb - .5;
	vec3 wavelet = texture(optics, uv * vec2(2.1, 3.7) - tide + slope * .043).rgb;
	slope += (wavelet.gb - .5) * .49;
	float roll = smoothstep(-.33, .38, slope.x + slope.y * .44);
	float streak = smoothstep(.27, .61, slope.x + slope.y);
	vec3 east = normalize(cross(moon_dir, vec3(0., 1., 0.)));
	vec2 offset = vec2(dot(d, east), dot(d, cross(east, moon_dir)));
	vec2 p = (offset + slope * vec2(.021, .036)) / .045;
	float disc = (1. - smoothstep(.94, 1.04, length(p))) * sun;
	float crescent = smoothstep(.86, 1.05, length(p - vec2(.66, .32)));
	vec3 moon = disc * vec3(1.1, 1.82, 2.35) * mix(.021, 1.32, crescent);
	float glitter = exp(-length(offset + slope * .34) * 6.) * sun;
	vec3 sky = water * (.123 + roll * .72 + .85 * wavelet.r);
	sky += vec3(.027,.112,.24) * streak * (.24 + sun);
	sky += vec3(.156,.43,.78) * glitter * (.35 + 1.35 * streak + wavelet.r);
	return sky + moon * exp(-.022 * max(0., depth - 25.));
}

// Integrate blue-green light scattered by suspended sediment. The sample
// planes are perpendicular to the moon rays so the streaks have parallax.
float shafts(vec3 eye, vec3 d, float dist) {
	vec2 slope = moon_dir.xz / moon_dir.y;
	vec2 uv = (eye.xz - eye.y * slope) * .006;
	vec2 projected = (d.xz - d.y * slope) * .006;
	float sum = 0.;
	for (int i = 0; i < 6; i++) {
		float travel = 6. + float(i) * 8.;
		vec2 q = uv + projected * travel + clock * vec2(.0012, -.0018);
		vec3 field = textureLod(grain, q, 2.1).rgb;
		float opening = smoothstep(.47, .82, field.g * .64 + field.b * .36);
		sum += opening * (.5 + field.r) * smoothstep(travel - 6., travel + 6., dist);
	}
	return sum / 6.;
}

void fragment(){
	vec2 uv=SCREEN_UV;
	vec2 sc=uv*2.-1.;
	float z=textureLod(depth_buf,uv,0.).x;
	vec4 pos=INV_PROJECTION_MATRIX*vec4(sc,z,1.);
	vec3 ray=mat3(INV_VIEW_MATRIX)*pos.xyz;
	vec3 d=normalize(ray);
	float dist=min(500.,length(ray)/max(pos.w,.00001));
	vec3 eye=CAMERA_POSITION_WORLD;
	vec3 w=eye+d*dist;
	float depth=max(0.,surface-eye.y);
	float upper = 1. - smoothstep(33., 159., depth);
	float up = smoothstep(-.55, .81, d.y);
	float alignment = max(0., dot(moon_dir, d));
	float sun = pow(alignment, 8.);
	vec3 sea = mix(vec3(.007, .087, .165), water, upper);
	vec3 haze = sea * (.194 + up * 1.02 + sun * upper * .32);
	float attenuation = mix(.011, .020, upper);
	vec3 through = exp(-dist * attenuation * vec3(1.63, 1., .87));
	vec3 c = textureLod(source, uv, 0.).rgb * through;
	float ceiling = smoothstep(.09, .54, d.y) * upper;
	if (z < .000001 && ceiling > .0) {
		haze = mix(haze, surface_light(d, eye, depth, sun), ceiling);
	}
	c += haze * (1. - through) * smoothstep(1., 39., dist);
	float light = shafts(eye, d, dist);
	vec3 scattering = mix(vec3(.024, .129, .19), vec3(.055, .265, .46), upper);
	c += scattering * light * (.09 + up * .46 + .45 * sun) * (.53 + .47 * clarity);
	// Thin bands beyond the near scattering volume converge on the moon.
	vec3 east = normalize(cross(moon_dir, vec3(0.,1.,0.)));
	vec2 radial = vec2(dot(d, east), dot(d, cross(east, moon_dir)));
	float radius = length(radial);
	vec2 angle = radial / max(.004, radius);
	vec2 bands = textureLod(grain, angle * .56 + eye.xz * .001 + .004 * clock, 1.).rg;
	float rays = smoothstep(.48, .88, bands.x * .7 + bands.y * .3);
	float beam = pow(alignment, 5.) * smoothstep(.01,.15,radius) * (.08 + .92*smoothstep(-.16,.11, radial.y));
	c += vec3(.093,.42,.57) * rays * beam * smoothstep(9., 56., dist) * upper;
	c += vec3(.055,.138,.24) * pow(alignment, 36.) * smoothstep(16., 62., dist) * upper;
	// A small local halo on the station lamp.
	vec3 bpos=station_pos-eye;
	float l=clamp(dot(bpos,d),0.,dist);
	float cone=length(bpos-d*l);
	c+=station_color*(exp(-cone*1.31)+.11*exp(-cone*.38))*exp(-.038*l)*.69;
	if(wave>0.)c+=vec3(.11,.94,.89)*exp(-abs(length(w-origin)-wave)*1.84)*(1.-smoothstep(48.,106.,wave));
	c+=vec3(.25,.92,1.)*flash*(.14+exp(-length(sc)*12.));
	c*=1.-smoothstep(.3,1.66,length(sc))*.42;
	c+=hurt*vec3(.61,.026,.009)*smoothstep(.28,1.21,length(sc));
	ALBEDO=c;
}
