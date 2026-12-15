shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled;
#include "res://moonlight.gdshaderinc"

uniform bool specimen = false;
instance uniform float phase = 0.;
varying flat int kind;
varying vec3 tint;
varying vec3 local;
varying vec3 w;
varying vec3 skin_normal;

void vertex() {
	local = VERTEX;
	skin_normal = NORMAL;
	tint = 2. * COLOR.rgb;
	int k = int(round(COLOR.a * 255.));
	kind = k;
	vec3 p = local;
	float t = clock + phase;
	float span = abs(p.x);
	float tail = max(0., -p.z);
	if(k == 22) {
		float stroke = 1.52*t + p.z*.45;
		p.y += 1.48*sin(stroke)*smoothstep(.5,8.7,tail) + .24*sin(t*.93)*max(0.,span-1.2);
		NORMAL.z -= .53*cos(stroke)*NORMAL.y*smoothstep(1.,7.,tail);
	} else if(k == 23 || k == 11) {
		float beat = k == 23 ? 3.8*t + 1.49*p.z : 2.9*t + .97*p.z;
		p.x += sin(beat) * tail * smoothstep(0.,2.,tail) * .19;
		NORMAL.z -= .24*cos(beat)*tail*NORMAL.x;
	} else if(k == 26) {
		float arm = max(0.,span-.43);
		float stroke = t*2.39 - arm*1.45;
		p.y += arm*(.55*sin(stroke)+.13);
		p.z += arm*.24*cos(stroke);
		NORMAL.x -= sign(p.x)*NORMAL.y*(.52*sin(stroke)-.62*arm*cos(stroke));
	} else if(k == 27 || k == 28) {
		p.x *= 1. + .055*sin(t*3.9+p.z*3.);
		p.y += .116*sin(6.*t + p.z*8.)*smoothstep(.29,.72,span);
		p.xy += tail*tail*.082*vec2(sin(t*3.+p.z*3.+p.x*6.),cos(t*3.+p.z*3.+p.y*5.));
	} else if(k == 29 || k == 33) {
		float rate = k == 33 ? 3.4 : 7.3;
		float wave = rate*t+p.z*(k == 33 ? 2.9 : 8.);
		float amp = k == 33 ? .045+.38*smoothstep(.0,3.,tail) : .29*tail;
		p.x += amp*sin(wave);
		NORMAL.z -= 2.9*amp*cos(wave)*NORMAL.x;
	} else if(k == 34) {
		p.y += .051*sin(p.z*18.+t*5.5+phase)*smoothstep(.29,.74,span);
	} else if(k == 35) {
		float crawl = smoothstep(.24,1.53,length(p.xz));
		p.y += .089*crawl*cos(t*2.8+p.x*4.+p.z*3.);
		p.xz += vec2(-p.z,p.x)*.098*crawl*sin(t*1.8+p.x*2.-p.z*4.);
	} else if(k == 15) {
		float sweep = t*1.79 - span*.87;
		p.y += sin(sweep)*span*span*.115;
		NORMAL.x -= sign(p.x)*NORMAL.y*span*(.23*sin(sweep)-.10*span*cos(sweep));
		p.x += tail*.09*sin(t*1.7+p.z*.83);
	} else if(k == 13 || k == 41 || k == 42) {
		float pulse = sin(t*2.32-p.y*1.43);
		p.xz *= 1.+.103*pulse;
		p.y += .071*pulse;
		p.xz += min(0.,p.y)*.104*vec2(sin(t*1.4+p.y*2.2),cos(t*1.6+p.y*2.3));
	} else if(k == 14 || k == 21) {
		p.x += sin(p.z*3.6+t*8.+p.y*2.4)*.082;
	}
	NORMAL = normalize(NORMAL);
	VERTEX = p;
	w = (MODEL_MATRIX * vec4(p,1.)).xyz;
}

// Return the coordinates within one offset row of hexagonal scutes.
vec2 scale_cell(vec2 p) {
	vec2 repeat = vec2(1.,1.73205);
	vec2 a = mod(p+.5*repeat,repeat)-.5*repeat;
	vec2 b = mod(p,repeat)-.5*repeat;
	return dot(a,a) < dot(b,b) ? a : b;
}

vec3 carapace(vec3 p,vec3 fleck) {
	vec2 st = vec2(p.z*2.45,p.x*2.68)/(1.-.22*abs(p.x));
	vec2 cell = abs(scale_cell(st+.065*(fleck.gb-.5)));
	float edge = max(cell.x, dot(cell,vec2(.5,.866)));
	float band = .5+.5*sin(49.*edge+fleck.r*6.);
	float radial = sin(atan(cell.x,cell.y+.001)*21.+fleck.b*5.);
	float tortoise = clamp(.48*fleck.r+.37*band+.19*radial,0.,1.);
	vec3 color = mix(vec3(.19,.054,.034),vec3(1.,.72,.26),tortoise);
	color *= 1.-.63*smoothstep(.354,.45,edge);
	color = mix(color,vec3(1.,.78,.39),smoothstep(.454,.483,edge));
	return mix(color,vec3(.98,.72,.38),1.-smoothstep(-.036,.043,p.y));
}

void fragment() {
	int k = kind;
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 p = local;
	vec3 v = CAMERA_POSITION_WORLD-w;
	float d = length(v);
	v /= max(d,.001);
	if(dot(n,v)<.0) n = -n;
	float facing = clamp(dot(n,v),0.,1.);
	float rim = pow(1.-facing,3.);
	vec3 reflection = reflect(-v,n);
	vec2 coord = vec2(p.z+p.x*.59,p.y-p.x*.73);
	vec3 mottling = texture(grain,coord*(k == 22 ? .21 : .81)).rgb;
	vec3 fleck = texture(grain,coord*(k == 22 ? 1.3 : 4.5)).rgb;
	vec3 color = tint;
	vec3 radiance = vec3(0.);
	float back = skin_normal.y;
	float speckle = smoothstep(.65,.89,fleck.b);
	if(k == 25) {
		color = carapace(p,mottling);
	} else if((k == 24 || k == 26) && tint.g > .23 && tint.r < .86) {
		vec2 uv = k == 26 ? p.xz*vec2(8.,11.) : coord*13.;
		vec2 cell = scale_cell(uv + mottling.gb*.49);
		float border = smoothstep(.33,.49,length(cell));
		color = mix(vec3(.26,.123,.075)+fleck*.28, vec3(1.,.868,.539),border);
		color = mix(color,vec3(.92,.74,.49),smoothstep(.0,.16,-p.y)*.68);
	} else if(k == 22 || k == 23) {
		// Countershading, scars, and the ventral folds of the humpback.
		if(tint.b > .27 && tint.r < .6) {
			float belly = 1.-smoothstep(-.63,-.24,back+.34*(mottling.g-.5));
			vec3 dark = k == 22 ? vec3(.099,.203,.28) : vec3(.17,.349,.435);
			color = mix(dark, vec3(.78,.848,.82), belly);
			color += .098*mottling + .054*speckle;
			if(k == 22) {
				float arc = atan(abs(skin_normal.x),-back);
				float fold = .5+.5*cos(arc*51. + .84*sin(p.z));
				float chin = smoothstep(-2.7,1.1,p.z)*smoothstep(.11,.67,-back);
				color *= 1.-.51*chin*pow(fold,4.);
				color += .12*smoothstep(.6,.76,mottling.r);
			} else {
				float bars = sin(11.*p.z + 7.*p.y + mottling.r);
				color *= 1.-.29*smoothstep(.32,.96,bars)*smoothstep(.06,.7,back);
			}
		}
	} else if(k == 29 && tint.r > .63) {
		vec2 scales = scale_cell(p.zy*vec2(44.,52.));
		float strip = abs(p.z+.041+p.y*.29+.044*cos(7.*p.y));
		float band = min(abs(strip-.191),strip*.76);
		color = mix(vec3(1.,.479,.021),vec3(1.,.885,.15),smoothstep(-.23,.21,p.y));
		color = mix(color,vec3(1.,.956,.77),1.-smoothstep(.057,.081,band));
		color = mix(color,vec3(.055,.065,.093),1.-smoothstep(.032,.052,band));
		color *= .86+.18*smoothstep(.24,.49,length(scales));
		float ocellus = distance(p.zy,vec2(-.213,.156));
		color = mix(color,vec3(.03,.12,.18),1.-smoothstep(.033,.047,ocellus));
	} else if(k == 15 && tint.b > .2) {
		float spots = smoothstep(.58,.81,fleck.r)*smoothstep(.43,.77,mottling.g);
		float blaze = abs(p.z+.34*abs(p.x)-1.02);
		float gills = smoothstep(.38,.57,cos(31.*p.z)) * smoothstep(.06,.24,abs(p.x))
			* (1.-smoothstep(.57,.76,abs(p.x))) * smoothstep(.0,.25,p.z)
			* (1.-smoothstep(.77,.84,p.z));
		color += vec3(.48,.61,.57)*(1.-smoothstep(.06,.23,blaze));
		color += vec3(.36,.62,.64)*spots;
		color = mix(color,vec3(.63,.762,.76)*(.93-.56*gills+.17*mottling.g),smoothstep(.03,.45,-back));
	} else if(k == 33 && tint.b > .29) {
		color += vec3(.08,.51,.42)*smoothstep(.45,.78,mottling.g);
		color *= .73+.33*sin(18.*p.z+6.*p.y+mottling.x*3.);
	} else if(k == 27 || k == 28) {
		float pulse = sin(26.*p.z+clock*3.+mottling.r*4.);
		if(tint.r>.35) color += vec3(.24,.11,.19)*smoothstep(.2,.87,pulse);
		radiance += vec3(.075,.45,.51)*(.18 + .82*rim)*smoothstep(.35,.76,fleck.g);
	} else if(k == 35 || k == 34) {
		if(tint.r>.53 && tint.g<.6) {
			color *= .65+.57*mottling.r;
			color += vec3(.58,.54,.41)*speckle;
			color += vec3(.067,.18,.24)*smoothstep(.64,.8,mottling.g);
		}
	} else if(k == 11 && tint.b>.27) {
		float ribs = pow(.5+.5*sin(16.*p.z+6.*p.y+3.*mottling.g),4.);
		color *= .69+.61*mottling.g+.36*ribs;
		radiance += vec3(.053,.42,.5)*ribs*smoothstep(.46,.76,fleck.r);
	} else if(k == 14) {
		color = mix(vec3(.8,.92,.97),vec3(.049,.293,.388),smoothstep(-.43,.66,back));
		color += vec3(.89,.59,.1)*(1.-smoothstep(.04,.14,abs(back)));
	}

	float depth = smoothstep(-96.,12.,w.y);
	float light = clarity*(.45+.55*depth);
	float cone = smoothstep(.69,.99,dot(v,INV_VIEW_MATRIX[2].xyz));
	float torch = lamp*(.11+cone*.86)/(.92+.021*d*d);
	float caustic = specimen ? .0 : caustics(w)*.67;
	vec3 base = pow(max(color,vec3(.001)),vec3(1.98));
	vec3 diffuse = vec3(.22,.37,.55)*(.77+.57*n.y)*light;
	diffuse += vec3(1.,.96,.84)*torch*(.28+.71*facing);
	diffuse += vec3(.21,.69,.93)*caustic*light;
	diffuse += station_color*.86*(1.-smoothstep(1.,10.,distance(w,station_pos)));
	if(specimen) diffuse = vec3(.53,.57,.64)*(.76+.43*n.y);
	vec3 key = normalize(vec3(-.42,.77,.48));
	float sheen = pow(max(.0,dot(reflection,key)),31.);
	vec3 gloss = vec3(.39,.82,1.)*(.26*rim+.37*sheen)*(.42+.58*light);
	gloss *= .62+.54*fleck.r;
	if(k == 13) {
		float rib = pow(.5+.5*cos(UV.x*100.531),14.);
		float edge = smoothstep(.872,.99,UV.y);
		float lace = smoothstep(.54,.79,fleck.r) * smoothstep(.6,.9,UV.y);
		vec3 gel = mix(vec3(.024,.093,.29),vec3(.21,.058,.42),UV.y);
		radiance = gel + vec3(.13,.86,1.25)*(.56*rim+.38*rib+lace+.68*edge);
		radiance += vec3(.98,.36,.75)*pow(.5+.5*cos(23.*UV.y-clock*2.),7.)*.46;
		base *= .17;
	} else if(k == 41 || k == 42) {
		radiance = base*(.23+.34*rim+.43*pow(.5+.5*cos(p.y*9.+clock*3.),5.));
	} else if(k == 6 || max(tint.g,tint.b)>1.04) {
		radiance = base*1.37;
	}
	EMISSION = base*diffuse + radiance + gloss;
	ALBEDO = min(base,vec3(.85))*(.57+caustic)*(.65+.35*light);
}

void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR*ATTENUATION*ALBEDO*(max(.0,dot(NORMAL,LIGHT))+.12)/PI;
}
