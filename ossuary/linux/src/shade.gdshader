shader_type spatial;
render_mode unshaded,depth_draw_never, cull_disabled;
void fragment(){
 ALBEDO=vec3(.006,.009,.01);
 ALPHA=(1.-smoothstep(.01,.47,length(UV-.5)))*.82;
}
