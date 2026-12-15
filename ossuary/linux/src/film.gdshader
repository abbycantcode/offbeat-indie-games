shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D a : source_color, repeat_disable, filter_linear;
uniform sampler2D b : source_color, repeat_disable, filter_linear;
uniform sampler2D c : source_color, repeat_disable, filter_linear;
uniform sampler2D d : source_color, repeat_disable, filter_linear;
uniform sampler2D mask : repeat_disable, filter_linear;
uniform bool title;
uniform bool cab;
uniform bool playing;
uniform bool motion;
uniform vec2 offset;
uniform float clock;
uniform float wound;
uniform float fever;
uniform float impact;
uniform float lamp;
uniform float storm;
uniform float speed;

float noise(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*.1031);
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
vec3 plate(vec2 uv){
 vec2 t=uv*2.;
 if(t.y<1.)return t.x<1.?texture(a,t).rgb:texture(b,t-vec2(1,0)).rgb;
 return t.x<1.?texture(c,t-vec2(0,1)).rgb:texture(d,t-1.).rgb;
}
// Rain collects on the windscreen. Each row has its own acceleration and trail.
vec3 drops(vec2 p,float t){
 vec2 cell=floor(p);
 float h=noise(cell);
 vec2 q=fract(p)-.5;
 q.x+=(h-.5)*.72;
 q.y+=.37*sin(t*1.4+h*37.);
 q.y*=1.45;
 float r=dot(q,q);
 float bead=(1.-smoothstep(.003,.009,r))*step(.74,h);
 float trail=(1.-smoothstep(.0,.013,abs(q.x)))*step(.74,h)*smoothstep(.0,.32,-q.y);
 return vec3(q*bead,bead*(.1+q.y*2.)+trail*.034);
}
void fragment(){
 vec2 u=UV;
 vec2 ctr=u-.5;
 float grain=noise(FRAGCOORD.xy+fract(clock*31.)*71.)-.5;
 vec3 col;
 if(title){
   vec2 v=(ctr*vec2(-1.,1.))*.912+vec2(.522,.491)+offset*.023;
   if(motion)v+=vec2(sin(clock*.16),cos(clock*.14))*.011;
   col=plate(v);
   float left=smoothstep(.0,.63,u.x);
   col=mix(vec3(.019,.037,.037),col*(.96+.18*left),.12+.88*left);
   col+=vec3(.94,.65,.36)*exp(-length((v-vec2(.364,.27))*vec2(1.,.58))*24.)*(.17+.032*sin(clock*7.));
   col+=storm*.18*left;
   col*=1.-.76*smoothstep(.55,1.13,u.y);
 }else{
   vec2 glass_uv=ctr*.974+.5+offset;
   vec3 rain=vec3(0.);
   if(cab){
     rain=drops(u*vec2(41.,17.)-vec2(0.,clock*.55),clock)+drops(u*vec2(73.,41.)-vec2(.0,clock*.14),clock*.42);
   }
   vec2 at=SCREEN_UV+rain.xy*.057;
   col=texture(screen,at).rgb;
   if(wound>.02&&motion){
     vec2 split=ctr*wound*.012;
     col.r=texture(screen,at+split).r;
     col.b=texture(screen,at-split).b;
   }
   if(cab){
     vec3 metal=plate(glass_uv);
     float frame=texture(mask,glass_uv).a;
     col=mix(col*vec3(.88,.96,.98)+metal*.052+rain.z,metal*(.95+.048*sin(clock*4.))+lamp*vec3(.166,.057,.013)*(1.-u.y),frame);
   }
   col+=vec3(1.,.66,.3)*impact*.095;
   float edge=dot(ctr,ctr);
   col=mix(col,vec3(.49,.038,.008),min(.92,edge*2.6*wound));
   col+=vec3(.14,.36,.04)*fever*edge;
   col*=1.-.48*smoothstep(.63,1.04,u.y);
   if(playing){
     float side=smoothstep(.105,.336,abs(ctr.x));
     float top=1.-smoothstep(.116,.275,u.y);
     col*=1.-side*top*.52;
   }
 }
 col=mix(col,vec3(.01,.018,.02),smoothstep(.125,.58,dot(ctr,ctr))*.69);
 col+=grain*.028;
 COLOR=vec4(col,1.);
}
