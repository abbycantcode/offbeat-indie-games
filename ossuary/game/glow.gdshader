shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, depth_draw_never;
uniform vec3 tint;
uniform float radius;
varying float strength;
void vertex(){
 vec4 center=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.);
 center.z+=min(.48,-center.z*.05);
 center.xy+=VERTEX.xy*radius;
 strength=smoothstep(0.,1.,-center.z)*(1.-smoothstep(30.,69.,-center.z));
 POSITION=PROJECTION_MATRIX*center;
}
void fragment(){
 float r=length(UV-.5)*2.;
 float f=max(0.,1.-r);
 vec2 gap=abs(UV-.5);
 float ray=max(0.,1.-gap.y*58.)*max(0.,1.-gap.x*2.5);
 ALBEDO=tint*(f*f*f+ray*.14)*strength;
}
