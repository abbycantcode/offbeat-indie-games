shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float clock=0.;
uniform vec3 glint=vec3(.52,1.,.87);
uniform float clarity=1.;
varying vec3 shade;
varying vec2 flank;
void vertex(){
	vec4 s=INSTANCE_CUSTOM;
	float t=clock;
	float a=s.x+(t*.19+s.w*.21)+.16*sin(t*.48+s.y*.24);
	float radius=s.y+1.9*sin(t*.6+s.z*.17)+.6*sin(a*4.);
	float y=s.z+1.3*sin(a*2.+t*.61)+sin(a*2.3+s.w*5.1)*.52;
	vec3 center=vec3(radius*sin(a),y,radius*cos(a)*.74);
	vec3 dir=normalize(vec3(cos(a),.11*cos(a*2.+t*.61),-.74*sin(a)));
	vec3 side=normalize(cross(dir,vec3(0.,1.,0.)));
	vec3 up=cross(side,dir);
	vec3 local=VERTEX;
	flank=local.zy;
	float bend=sin(t*(6.+s.w*3.)+s.x*2.+local.z*5.);
	local.x+=.29*bend*max(0.,.1-local.z);
	vec3 world_center=(MODEL_MATRIX*vec4(center,1.)).xyz;
	vec3 flee=world_center-CAMERA_POSITION_WORLD;
	float avoid=1.-smoothstep(.01,6.,length(flee));
	center+=normalize(flee+vec3(.001))*avoid*3.5;
	VERTEX=center+mat3(side,up,dir)*local*(.48+.61*s.w);
	vec3 n=normalize(mat3(side,up,dir)*NORMAL);
	vec3 v=normalize(-flee);
	float silver=pow(max(.0,dot(reflect(-v,n),normalize(vec3(-.3,.71,-.65)))),16.);
	float dapple=.72+.28*sin(17.*s.w+t*2.+s.z*3.);
	vec3 dorsal=mix(vec3(.034,.091,.18),glint,.08+.18*s.w);
	shade=mix(vec3(.45,.66,.68),dorsal,smoothstep(-.074,.082,local.y))*dapple*(.23+.51*clarity);
	shade+=glint*silver*.86;
}

void fragment(){
	float stripe = 1.-smoothstep(.006,.018,abs(flank.y-.012*cos(flank.x*6.)));
	vec3 pigment = shade + stripe*glint*.22;
	float eye = distance(flank,vec2(.263,.029));
	pigment = mix(pigment,vec3(.92,.63,.12),1.-smoothstep(.019,.026,eye));
	pigment = mix(pigment,vec3(.009,.019,.037),1.-smoothstep(.01,.018,eye));
	ALBEDO = mix(pigment,vec3(.67,.41,.091),smoothstep(.27,.44,-flank.x));
}
