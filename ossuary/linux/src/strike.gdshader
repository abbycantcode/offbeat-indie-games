shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec3 dye;
uniform float age;
uniform float phase;
uniform int kind;
void fragment(){
	vec2 q=UV*2.-1.;
	float r=length(q);
	vec2 offset=vec2(phase,.17*phase);
	float mottling=texture(grain,offset+UV*.44+vec2(.03,.11)*age).r;
	float rough=texture(grain,offset.yx-UV*1.24-vec2(.16,.026)*age).g;
	float angle=atan(q.y,q.x);
	if(kind==0){
		// A split flare and hot centre, falling away in separate rings.
		float ray=pow(abs(sin(angle*4.+phase+.27*mottling)),7.);
		float d=r*(1.44-.73*ray)+.49*rough+.2*mottling;
		ALBEDO=mix(dye,vec3(1.,.953,.826),1.-smoothstep(.22,.67,d));
		ALPHA=(1.-smoothstep(.42,.94,d+age*.32))*pow(1.-age,.72);
	}else if(kind==1){
		float t=age*.3+rough*.31+mottling*.26;
		ALBEDO=mix(dye,vec3(.62,.65,.59),age*.77+.19*rough);
		ALPHA=.46*(1.-smoothstep(.29,1.19,r+t))*(1.-age);
	}else if(kind==2){
		// Scorched rings with a hot lip and short radial fractures.
		float d=r+.27*mottling+.22*rough+.054*sin(angle*13.+phase);
		float crack=pow(max(0.,cos(angle*6.+rough*2.+phase)),36.);
		float ring=smoothstep(.41,.52,d)*(1.-smoothstep(.53,.62,d));
		ALBEDO=mix(vec3(.047,.031,.023),vec3(.51,.39,.27),ring*.83);
		ALBEDO+=dye*ring*exp(-age*59.);
		ALPHA=(1.-smoothstep(.54,.76,d-.24*crack))*(1.-smoothstep(.73,1.,age));
	}else{
		// Current between colonies. Wave displacement dies at both contacts.
		float arc=sin(UV.x*3.141593);
		float y=q.y+arc*(sin(q.x*16.+phase+age*4.)*.18+sin(q.x*41.+rough)*.071+rough*.34-.13);
		float a=abs(y);
		ALBEDO=mix(dye,vec3(.93,1.,.95),1.-smoothstep(.0,.083,a));
		ALPHA=(1.-age)*(.71*(1.-smoothstep(.02,.114,a))+.26*(1.-smoothstep(.09,.61,a)));
	}
}
