shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform bool high;
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
float eye_depth(vec2 uv){
 float d=textureLod(depth_map,uv,0.).r;
 return .022/(d*(1.-.022/123.)+.022/123.);
}
void fragment(){
 vec2 u=SCREEN_UV;
 vec2 unit=1./VIEWPORT_SIZE;
 float depth=eye_depth(u);
 vec3 src=textureLod(scene,u,0.).rgb;
 vec3 gloss=vec3(0.);
 float sum=0.;
 float count=high?6.:4.;
 float rad=clamp(92./depth,2.,17.);
 float limit=clamp(depth*.06,.019,.57);
 for(int i=0;i<6;i++){
   if(float(i)>=count)break;
   float a=(float(i)+.23)*3.141593/count;
   vec2 axis=vec2(cos(a),sin(a));
   vec2 o=axis*unit*rad*(.41+.19*mod(float(i),3.));
   vec2 delta=(depth-vec2(eye_depth(u-o),eye_depth(u+o)))/limit;
   vec2 occ=smoothstep(vec2(.05),vec2(.52),delta)*(1.-smoothstep(vec2(.76),vec2(2.6),delta));
   sum+=max(0.,occ.x+occ.y-smoothstep(.0,.6,-min(delta.x,delta.y)));
   vec2 shift=axis*unit*(3.+float(i)*2.);
   gloss+=max(vec3(.0),textureLod(scene,u+shift,0.).rgb-.49);
   gloss+=max(vec3(.0),textureLod(scene,u-shift,0.).rgb-.49);
 }
 src*=1.-clamp(sum/count,0.,.7)*.71*(1.-smoothstep(9.,31.,depth));
 src+=gloss/count*.29;
 vec3 rgb=max(vec3(0.),src-.022);
 float y=dot(rgb,vec3(.25,.62,.13));
 rgb=mix(rgb,vec3(y),.079);
 rgb*=mix(vec3(.97,1.04,1.065),vec3(1.14,1.07,.99),smoothstep(.05,.69,y));
 ALBEDO=rgb/(1.+max(vec3(.0),rgb-.73)*.31);
 ALPHA=1.;
}
