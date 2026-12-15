shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform float clock;
uniform float span=34.;
uniform bool stream=false;
uniform vec3 current;
varying float fade;
varying float luminous;
varying float blur;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	vec4 s=INSTANCE_CUSTOM;
	if(stream){
		p.y+=mod(clock*(.8+s.r*1.4)+s.g*10.,10.);
		p.xz+=vec2(sin(clock+s.g*19.),cos(clock+s.r*10.))*.18;
	}else{
		p+=vec3(.28*sin(s.r*16.+clock*.41),clock*(.032+.095*s.g),.21*cos(s.g*13.+clock*.56))+current;
		p=mod(p-CAMERA_POSITION_WORLD+span*.5,span)-span*.5+CAMERA_POSITION_WORLD;
	}
	float d=distance(p,CAMERA_POSITION_WORLD);
	blur = 1.-smoothstep(.47, 3.4, d);
	fade=(.094+.73*s.b*s.b)*smoothstep(.0,1.2,d)*(1.-smoothstep(span*.23,span*.51,d));
	// Only a few plankton flash at once. The surrounding silt stays dim.
	luminous=stream ? 0. : smoothstep(.87,1.,s.b)*(.62+.38*sin(clock*1.35+18.*s.g));
	vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz;
	float radius = stream ? .086 : .024 + .102*luminous + .063*blur;
	v.xy+=VERTEX.xy*(.36+s.a)*(radius+d*.0011);
	if(stream) v.y+=VERTEX.y*.016*sin(clock*8.+s.g*20.);
	POSITION=PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){
	float r=length(UV-.5)*2.;
	float halo = exp(-r*4.);
	float highlight = exp(-length(UV-vec2(.36,.235))*26.);
	float glow = stream ? exp(-abs(r-.66)*18.)*.56+highlight*3.+halo*.24 :
		mix(halo*1.6, .16*(1.-smoothstep(.46,.87,r)),blur);
	ALBEDO=mix(vec3(.32,.61,.73),vec3(.14,1.21,1.46),luminous);
	ALPHA=glow*fade;
}
