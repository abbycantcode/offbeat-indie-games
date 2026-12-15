shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform sampler2D grain: repeat_enable, filter_linear;
uniform vec3 tint;
uniform float seed;
uniform bool fog;
void fragment(){
 vec2 q=UV-.5;
 vec2 at=vec2(UV.x+TIME*.018+seed,UV.y*.41+seed);
 float n=texture(grain,at).r;
 float d=length(VERTEX);
 float edge;
 if(fog){
   edge=max(0.,1.-length(q*2.));
   edge*=.65+texture(grain,at*.46-vec2(TIME*.024,0.)).b;
 }else{
   float path=abs(q.x)*(2.8-UV.y);
   float ray=texture(grain,vec2(UV.x*.7+seed,TIME*.018)).b;
   edge=(1.-smoothstep(.0,1.,path))*smoothstep(0.,.12,UV.y)*(1.-smoothstep(.18,1.,UV.y))*(.34+ray);
 }
 ALBEDO=tint;
 ALPHA=edge*smoothstep(.6,3.,d)*(1.-smoothstep(22.,36.,d))*(.25+n);
}
