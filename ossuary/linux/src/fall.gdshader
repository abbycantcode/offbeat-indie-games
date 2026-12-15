shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,fog_disabled;
uniform bool rain;
varying float f;
void vertex(){
 vec3 p=INSTANCE_CUSTOM.xyz;
 float r=INSTANCE_CUSTOM.w;
 p=(p-.5)*vec3(22.,13.,22.);
 vec3 motion=rain?vec3(1.2,-10.-r*4.,.41):vec3(.24,.15-r*.22,-.11);
 p=mod(p+motion*TIME-CAMERA_POSITION_WORLD+vec3(11.,6.5,11.),vec3(22.,13.,22.))-vec3(11.,6.5,11.);
 if(!rain)p.xz+=vec2(.28*sin(TIME*.73+r*83.),.25*cos(TIME*.54+r*9.));
 vec3 at=mat3(VIEW_MATRIX)*p;
 vec2 span=rain?vec2(.009,.182):vec2(.018+.024*r);
 vec2 q=span*VERTEX.xy;
 if(rain)q.x-=q.y*.16;
 f=(.52+r*.4)*smoothstep(.41,1.6,-at.z)*(1.-smoothstep(6.,11.,-at.z));
 POSITION=PROJECTION_MATRIX*vec4(at+vec3(q,0.),1.);
}
void fragment(){
 ALBEDO=rain?vec3(.62,.79,.84):vec3(1.,.89,.58);
 ALPHA=f*(1.-smoothstep(.0,.53,length(UV-.5)))*(rain?.31:.68);
}
