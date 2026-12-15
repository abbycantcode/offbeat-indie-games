shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float departure = -1.0;
void vertex(){
	float id=float(INSTANCE_ID);
	float phase=fract(sin(id*43.3)*346.93);
	float t=max(0.,departure-phase*.71);
	float flap=t*(15.+6.*phase);
	float wing=abs(VERTEX.x);
	float a=mix(-1.16, .98*sin(flap)-.14*cos(flap*2.),smoothstep(.0,.22,t));
	a=mix(a,.09+.11*sin(flap*.32),smoothstep(2.,3.1,t));
	float span=max(0.,wing-.067);
	VERTEX.y+=span*sin(a);
	VERTEX.x-=sign(VERTEX.x)*span*(1.-cos(a));
	VERTEX.z+=span*.14*cos(flap);
	float across=1.-smoothstep(.0,1.7,t)*.59;
	VERTEX+=vec3(t*(1.8+phase*4.)*across,t*(1.12+phase*2.)+.6*sin(t*1.7+phase)*smoothstep(0.,1.,t),-t*(3.1+phase*1.8));
}
void fragment(){
	float fog=1.-exp(-.017*length(VERTEX));
	ALBEDO=mix(vec3(.03,.027,.024),vec3(.32,.46,.48),fog);
}
