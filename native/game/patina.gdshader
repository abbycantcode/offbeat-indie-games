shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled;
#include "res://moonlight.gdshaderinc"
uniform sampler2D siding : repeat_enable,filter_linear_mipmap;
uniform sampler2D iron : repeat_enable,filter_linear_mipmap;
uniform sampler2D moss : repeat_enable,filter_linear_mipmap;
uniform sampler2D brick : repeat_enable,filter_linear_mipmap;
uniform sampler2D timber : repeat_enable,filter_linear_mipmap;
uniform sampler2D tenement : repeat_enable,filter_linear_mipmap;
uniform sampler2D reef : repeat_enable,filter_linear_mipmap;


instance uniform float air=1.;
instance uniform bool room=false;
varying vec3 w;
varying vec3 local;
varying flat int kind;
varying vec3 tint;
void vertex(){
	local=VERTEX;
	int k=int(round(COLOR.a*255.));
	kind=k;
	tint=COLOR.rgb*2.;
	vec3 p=VERTEX;
	float t=clock, phase=MODEL_MATRIX[3].x*.11+MODEL_MATRIX[3].z*.04;
	if(room){
		if(k>=4 && k<=8){
			p.y+=.017*sin(t*2.+phase)*p.y-(1.-smoothstep(.0,.23,air))*.64;
			p.x+=.023*sin(t*1.3+phase)*p.y;
		}
	}else if(k==52){
		p.z += .51 * UV.x * sin(t*1.66 + UV.x*5.2 + UV.y);
	}else if(k==48 || k==49 || k==51){
		float arc = sin(phase + p.y*.82 + 1.23*t);
		p.xz += vec2(.84,.34)*arc*max(p.y,0.)*.066;
		if(k==48) p.y += .086*sin(3.*UV.y+p.z+t*1.65)*UV.y;
	}else if(k==7 || k==31 || k==30 || k==32){
		p.xz+=vec2(1.,.5)*sin(t*1.08+p.x*.65+p.z*.43+p.y*.66)*min(abs(p.y)*.076, k==7?.38:(k==31?.23:.04));
	}
	VERTEX=p;
	w=(MODEL_MATRIX*vec4(p,1.)).xyz;
}
void fragment(){
	int k=kind;
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 a=abs(n);
	vec2 p=a.y>.68?w.xz:(a.x>a.z?w.zy:w.xy);
	vec3 tex=vec3(1.);
	vec3 noise=texture(grain,p*.18).rgb;
	vec2 st=vec2(UV.x,1.-UV.y);
	if(!room){
		if(k==1) tex=texture(siding,p*vec2(.17,.22)).rgb*1.85;
		if(k==2) tex=.26+texture(iron,p*.23).rgb*1.36;
		if(k==3) tex=.18+texture(moss,p*.18).rgb*1.18;
		if(k==4) tex=texture(brick,p*.19).rgb*1.87;
		if(k==5) tex=.24+texture(iron,p*.21).rrr*1.65;
		if(k==16) tex=texture(timber,st).rgb*1.43;
		if(k==17) tex=texture(tenement,st).rgb*1.57;
		if(k==19) tex=texture(reef,p*.25).rgb*1.8;
		if(k==53) {
			vec3 paint=texture(iron,p*.29).rgb;
			float wear=smoothstep(.6,.82,paint.b*.45+noise.r*.77);
			tex=(.74+.44*paint.rrr)*mix(vec3(1.),vec3(.56,.43,.36),wear);
		}
		if(k==52) tex=.26+texture(siding,UV).rgb*1.31;
		if(k==43 || k==44) {
			vec2 metal_uv = k==43 ? vec2(local.z+local.x*.38,local.y) : p;
			vec3 oxide = texture(iron,metal_uv*.129).rgb;
			vec3 leaks = texture(grain,metal_uv*vec2(.076,.008)).rgb;
			tex = .58 + .87*oxide.rrr;
			tex *= mix(vec3(1.),vec3(.78,.43,.27),smoothstep(.46,.79,leaks.r+.24*oxide.b));
			if(k==43) {
				vec2 plate = metal_uv/vec2(4.3,1.77);
				plate.x += .5*floor(plate.y);
				vec2 joint = abs(fract(plate+.5)-.5);
				float seam = min(joint.x*2.4,joint.y);
				tex *= .49+.51*smoothstep(.001, .029, seam);
				float stud = distance(vec2(joint.y,fract(plate.x*13.)*.18),vec2(.06,.09));
				tex += .42*(1.-smoothstep(.009,.031,stud));
			}
		}
		if(k==47) tex=(.57+noise.g*.38+texture(moss,p*.16).rrr*.34)*vec3(1.,.96,.87);
		if(k==48) {
			float offset = abs(UV.x-.5);
			float vein = 1.-smoothstep(.0,.044,offset);
			float ridge = sin(UV.y*96.-offset*12.);
			tex = vec3(.39+.48*UV.y+.085*ridge) + vec3(.32,.23,.039)*vein;
		}
		if(k==30 || k==50 || k==51) tex = .52 + .69*texture(grain,p*1.41).ggg;
		if(k<=5 || (k>=16 && k<=19)){
			tex*=mix(vec3(.77,.83,.82),vec3(1.04),smoothstep(.32,.72,noise.r));
			NORMAL=normalize(NORMAL-vec3(dFdx(tex.g),dFdy(tex.g),0.)*.42);
		}
	}
	vec3 v=CAMERA_POSITION_WORLD-w;
	float d=length(v);
	v/=max(.001,d);
	float face=abs(dot(n,v));
	float rim=pow(1.-min(1.,face),3.);
	float caustic=caustics(w);
	vec3 base=pow(max(vec3(.001),tint*tex),vec3(1.86));
	float cone=smoothstep(.66,.995,dot(v,INV_VIEW_MATRIX[2].xyz));
	float depth=smoothstep(-96.,14.,w.y);
	float skylight=clarity*(.32+.68*depth);
	float torch=lamp*(.073+cone*(.75+1.44*(1.-depth)))*(.32+face*.87)/(1.+.015*d*d);
	vec3 amb=vec3(.16,.29,.38)*skylight*(.77+n.y*.48)+vec3(.028,.047,.073)+vec3(.115,.23,.34)*(1.-depth);
	vec3 refl=reflect(-v,n);
	vec3 glow=base*(amb+vec3(.65,.81,1.)*torch);
	
	float top = .23 + .77 * max(.0, n.y);
	glow += base * vec3(.28, .85, 1.07) * top * caustic * skylight;
	if(k==7 || k==30 || k==31 || (k>=48 && k<=51)) {
		glow += base * (.083 + .19 * noise.g + rim * .28) * (.61 + clarity);
	}
	if(k==48) glow += base * vec3(.082,.22,.134)*UV.y;
	if(k==50) glow += base * vec3(.31,.136,.12) * (.4 + .6*UV.y);
	if(k==51) {
		glow *= 1.-smoothstep(.71,1.,UV.y);
		glow += vec3(.13,1.27,1.34)*exp(-abs(UV.y-.79)*28.);
	}
	if(k==45 || k==46) {
		vec3 bloom = base*(.74+.26*noise.r)*(.26+.74*UV.y);
		glow = bloom*(k==45 ? .79 : .32) + vec3(.017,.078,.127)*rim;
	}
	if(k==47) glow += base*vec3(.072,.111,.132)*(1.15+.4*noise.r);
	if(k==43 || k==44) glow += base*vec3(.158,.168,.17) + vec3(.045,.091,.12)*rim;
	float bd=length((w-station_pos)*vec3(1.,.61,1.));
	glow+=base*station_color*1.23*(1.-smoothstep(2.,9.,bd))*(.32+.3*caustic);
	if(k==2 || k==5 || k==53)glow+=tex*vec3(.24,.41,.77)*(.063*rim+pow(max(dot(refl,normalize(vec3(-.43,.64,.57))),0.),28.)*.43)*(.24+skylight);
	if(k==53) {
		float falloff=.26+.74*smoothstep(-.71,.84,n.y);
		glow=glow*.53*falloff+base*vec3(.14,.12,.11)+vec3(.034,.076,.12)*rim;
		base*=.36;
	}
	if(k==54) {
		float sky=smoothstep(.26,.6,refl.y);
		float stripe=smoothstep(.66,.75,refl.y)*(1.-smoothstep(.81,.86,refl.y));
		float inside=smoothstep(.18,.98,face)*(.43+.57*(1.-smoothstep(-.42,.31,n.y)));
		glow=base*(.047+.57*inside)+vec3(.11,.38,.56)*(rim+.21*sky+.53*stripe);
		glow+=vec3(.22,.54,.75)*pow(max(.0,dot(refl,normalize(vec3(.32,.86,.46)))),18.);
		glow+=vec3(.83,1.,1.21)*pow(max(0.,dot(refl,normalize(vec3(-.51,.64,.55)))),74.);
		base*=.021;
	}
	if(k==16 || k==17)glow+=base*skylight*vec3(.088,.148,.17);
	if(k==6 || k==12 || k==20 || k==32)glow=base*(.96+.11*sin(clock*2.+w.x));
	if(room){
		float water=2.35*(1.-air)+.027*sin(clock*2.+local.x*4.+local.z);
		float dry=smoothstep(water-.025,water+.025,local.y);
		vec3 to_light = vec3(.7,1.79,-1.32) - local;
		float light = 2.8/(.41+dot(to_light,to_light)*.69);
		float diffuse = max(0.,dot(n,normalize(to_light)));
		glow = (base+vec3(.11))*vec3(2.45,1.09,.28)*(.23+light*(.33+.87*diffuse))*(.62+.41*noise.r);
		if(k==2) glow = vec3(5.,2.73,.83);
		if(k>=4 && k<=8) glow = glow*.24 + vec3(.96,.37,.028)*(.56*rim+.094*diffuse);
		glow *= .62+.38*smoothstep(.0,.39,min(2.-abs(local.x),local.y));
		glow=mix(base*vec3(.11,.33,.41),glow,dry)+vec3(.17,.86,.91)*(1.-smoothstep(.0,.035,abs(water-local.y)));
		base*=.01;
	}
	EMISSION=glow;
	ALBEDO=min(base,vec3(.89))*skylight*(.56+caustic*.88);
}
void light(){
	float nl=dot(NORMAL,LIGHT);
	DIFFUSE_LIGHT+=LIGHT_COLOR*ATTENUATION*ALBEDO*(max(0.,nl)+.16*abs(nl))/PI;
}
