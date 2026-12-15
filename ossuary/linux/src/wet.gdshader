shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D patina : repeat_enable,filter_linear_mipmap;
uniform sampler2D moss : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D roots : repeat_enable,filter_linear_mipmap;
uniform sampler2D stone : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D bump : repeat_enable,filter_linear_mipmap;
uniform sampler2D rust : repeat_enable,filter_linear_mipmap;
uniform sampler2D oxide : repeat_enable,filter_linear_mipmap;
uniform mat4 platform;
uniform float width=13.;
uniform float depth=27.;
uniform vec3 light_tint=vec3(1.,.62,.29);
uniform float sun;
uniform float flare;
uniform vec3 flare_hue=vec3(1.,.54,.18);
uniform vec4 splash;
uniform float storm_time;
uniform bool garden;
uniform bool detail=true;
uniform float flood;
uniform vec4 feet;
uniform float blink;
uniform vec3 relay;
uniform float online;
uniform float ash;
uniform float dark;
uniform float beam;
uniform float flesh;
uniform vec3 grade=vec3(1.);
varying vec3 wp;
varying vec3 wn;
varying vec3 pigment;
varying vec3 lp;
void vertex(){
 if(flesh>.5){
   float seed=dot(MODEL_MATRIX[3].xz,vec2(2.7,1.71));
   float y=VERTEX.y;
   float tilt=(.57*sin(seed)+.073*sin(2.3*TIME+seed))*smoothstep(.32,.66,y);
   vec2 q=VERTEX.xy-vec2(-.1,.46);
   VERTEX.xy=mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt)))*q+vec2(-.1,.46);
   VERTEX.x+=.087*sin(y*4.+seed);
   VERTEX.y+=.107*VERTEX.x*sin(seed*.41)+.04*sin(seed*1.83);
   VERTEX.x+=smoothstep(.38,1.48,abs(y))*.084*sin(y*6.7+TIME*2.25+VERTEX.x*9.);
   VERTEX.z+=.04*sin(TIME*1.61+y*5.)+.051*smoothstep(.38,1.48,abs(y))*cos(seed+TIME*2.61+y*3.);
 }
 lp=VERTEX;
 wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
 if(garden&&COLOR.g>COLOR.b*1.75){
   float breeze=sin(dot(wp,vec3(.77,.93,1.45))+TIME*1.41)+.52*sin(TIME*2.81+wp.x*3.);
   VERTEX.x+=.028*breeze*min(1.,abs(VERTEX.y)*1.32);
 }
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 pigment=COLOR.rgb;
}
float atten(vec3 p,float falloff){return 1./(1.+dot(p,p)*falloff);}
void fragment(){
 vec3 v=wp-CAMERA_POSITION_WORLD;
 float dist=max(.001,length(v));
 vec3 view=-v/dist;
 vec3 n=normalize(wn);
 if(dot(n,view)<0.)n=-n;
 vec3 p=pigment;
 vec3 station=(platform*vec4(wp,1.)).xyz;
 vec3 normal=mat3(platform)*n;
 vec3 look=mat3(platform)*view;
 vec3 base=pow(max(p,vec3(.001)),vec3(.48));
 float red=smoothstep(.025,.134,p.r-p.g);
 float brass=step(.023,p.r-p.b)*step(.64,base.r);
 float paint=step(.27,abs(p.r-p.g)+abs(p.g-p.b));
 float grey=(1.-red)*(1.-paint);
 bool ground=n.y>.81&&abs(wp.y)<.084;
 bool in_station=station.x>1.12&&station.x<width+.22&&station.z<5.2&&station.z>-depth;
 bool organic=(flesh>.1||red>.75)&&!ground;
 vec3 mapping=organic?lp:wp;
 if(in_station&&!organic)mapping=station;
 vec3 norm=in_station?normal:n;
 vec2 uv=abs(norm.y)>.67?mapping.xz:abs(norm.x)>.68?mapping.zy:mapping.xy;
 vec3 grain=texture(patina,uv*.25).rgb;
 vec3 streak=texture(patina,uv*vec2(.07,.014)).rgb;
 vec3 diffuse=base*(.36+.46*grain.r+.42*grain.g+.25*streak.g);
 float damp=.0;
 float verdigris=0.;
 float glass=0.;
 if(detail&&dist<46.){
   vec2 st=uv*(ground?.223:organic?.94:.253);
   vec3 flake=texture(stone,st).rgb;
   vec3 rusted=texture(rust,st*.83).rgb;
   float oxide_mix=organic?.68:clamp(.22+.63*red+1.27*(grain.g-.42)+.5*(streak.r-.48),.0,1.);
   vec3 normalmap=mix(texture(bump,st).rgb,texture(oxide,st*.83).rgb,oxide_mix);
   vec3 material=mix(flake*vec3(1.82,1.97,2.),rusted*vec3(2.05,2.34,2.43),oxide_mix);
   verdigris=grey*smoothstep(.36,.74,grain.r*.53+streak.g*.39+streak.r*.27+(ground?.028:.0))*(.8-.61*dark);
   material=mix(material,texture(moss,st*.77).rgb*vec3(2.,2.3,1.72),verdigris);
   if(verdigris>.02)normalmap=mix(normalmap,texture(roots,st*.77).rgb,verdigris);
   diffuse*=mix(vec3(1.),clamp(material,vec3(.18),vec3(1.8)),organic?.67:.83);
   vec2 relief=(normalmap.xy-.5)*1.65;
   vec3 delta=abs(n.y)>.67?vec3(relief.x,0.,relief.y):abs(n.x)>.68?vec3(0.,relief.y,relief.x):vec3(relief,0.);
   n=normalize(n+delta*(organic?.93:.66));
   damp=smoothstep(.39,.62,grain.g*.56+streak.b*.47+flake.r*.36-.056);
   glass=smoothstep(.57,.68,.77*grain.g+.44*streak.b+.19*flake.r);
 }
 float sky=.54+.34*n.y+.29*dot(n,vec3(-.68,.26,-.43));
 vec3 color=diffuse*vec3(.69,.86,.93)*sky;
 float lamp=pow(max(0.,-VERTEX.z/dist),17.)*(1.-smoothstep(2.,19.,dist));
 float nv=clamp(dot(n,view),0.,1.);
 float fresnel=pow(1.-nv,3.);
 float rim=fresnel*(.06+.24*grain.b+.13*damp);
 float spark=pow(max(0.,dot(n,normalize(view+vec3(-.52,.75,.13)))),22.);
 color+=diffuse*vec3(.94,.74,.49)*lamp*(.87+blink)*(1.-dark*.97);
 color+=vec3(.78,.92,.97)*(rim+spark*(.09+.17*damp));
 if(in_station){
   float mid=(width+1.2)*.5;
   vec3 tube=vec3(station.x-mid,station.y-4.17,mod(station.z+4.,8.)-4.);
   vec3 reflect_ray=reflect(-look,normalize(mat3(platform)*n));
   float occlusion=(1.-smoothstep(.0,1.36,abs(station.x-width+1.)))*.34;
   float shaft=1.-smoothstep(.01,1.8,abs(station.x-4.6+wp.y*.48));
   shaft*=1.-smoothstep(.45,2.33,abs(tube.z+.7));
   float direct=(.28+.86*max(normal.y,0.)+.42*max(-normal.x,0.));
   color=mix(color,color*vec3(.70,.77,.77),.51);
   color+=diffuse*vec3(.69,.85,1.)*shaft*direct*.91;
   color+=light_tint*diffuse*(1.17+blink)*atten(tube,.115)*direct;
   vec3 nectar=vec3(station.x-3.3,station.y-1.,mod(station.z,8.)-4.);
   color+=vec3(.083,.92,.67)*atten(nectar,.77)*(.021+.64*diffuse);
   color*=1.-occlusion;
   if(ground){
     if(detail&&dist<16.&&dark<.26){
       // Leaking roof. One expanding pair of rings per cell in platform space.
       vec2 cell=station.xz*1.57;
       vec2 key=floor(cell);
       float seed=fract(dot(fract(key*vec2(.363,.587)),vec2(41.27,28.93)));
       float phase=fract(storm_time*(.63+.56*seed)+seed);
       vec2 v2=fract(cell)-.5+.36*(vec2(seed,fract(seed*17.34))-.5);
       float r=length(v2);
       float d=r-phase*.52;
       float ring=(1.-smoothstep(.0,.021,min(abs(d),abs(d+.052))));
       ring*=(1.-smoothstep(.18,.34,r))*smoothstep(.01,.11,phase)*(.36+.64*glass);
       vec2 from_step=station.xz-splash.xy;
       float edge=abs(length(from_step)-splash.z*.99);
       float stride=(1.-smoothstep(.0,.035,edge))*(1.-smoothstep(.025,.56,splash.z))*splash.w;
       reflect_ray.xz+=v2*ring*.31+from_step*stride*.37;
       color+=vec3(.28,.37,.39)*(ring*.57+stride)*(.43+damp);
     }
     vec2 projected=station.xz+reflect_ray.xz*(4.18/max(.07,reflect_ray.y));
     vec2 strip=vec2(max(0.,abs(projected.x-mid)-1.56),mod(projected.y+4.,8.)-4.);
     float mirror=1./(1.+dot(strip,strip*vec2(1.,.49)));
     color*=1.-.36*glass;
     color+=light_tint*mirror*(.24+.56*glass);
     color+=(vec3(.48,.59,.63)+.27*light_tint)*damp*(.076+.19*glass);
     color*=.65+.35*smoothstep(.23,1.04,length(nectar.xz));
   }
 }
 float pool=atten(relay-wp,.22);
 vec3 signal_light=mix(vec3(1.,.117,.026),vec3(.15,.81,.59),online);
 color+=signal_light*pool*(.26+diffuse);
 if(ground){
   vec2 ray=reflect(-view,n).xz;
   vec2 mirror=wp.xz-relay.xz+ray*2.25/(.12+abs(v.y)/dist);
   color+=signal_light*(.33+.72*damp)/(1.+dot(mirror,mirror)*.57);
   color+=vec3(.16,.23,.26)*(.15+damp*.53)*fresnel;
 }
 color+=vec3(.55,.67,.79)*max(0.,sun)*(.12+sky)*(.5+diffuse);
 if(garden&&p.g>p.r&&p.g>p.b)color+=diffuse*.36;
 if(p.g>.92&&p.r<.2)color=vec3(.42,1.,.81)*(.64+grain.g*.56+sin(TIME*2.+wp.x)*.066)*(.87+.13*n.y);
 else if(p.r>.94)color=p.g>.3?vec3(1.,.85,.53):mix(vec3(1.,.125,.048),vec3(.18,.96,.68),online*step(.8,pool));
 float under=smoothstep(5.,18.,-wp.y+flood*18.);
 color=mix(color,vec3(.048,.33,.295)+grain.b*vec3(.1,.22,.19),under*.65);
 float haze=clamp(1.-exp(-.018*dist),0.,1.);
 vec3 air=mix(vec3(.205,.361,.389),vec3(.61,.685,.693),smoothstep(2.,83.,dist));
 air+=.082*(streak.b-.5);
 air.g+=.035*ash;
 color=mix(color,air,haze);
 color=mix(color,vec3(.59,.67,.68),smoothstep(65.,121.,dist));
 if(dark>.001||beam>.001){
   float lichen=smoothstep(.7,.98,p.g)*step(p.r,.43);
   float emergency=smoothstep(.91,1.,p.r);
   vec3 unlit=color*vec3(.204,.31,.355)+vec3(.038,.083,.092)*fresnel*(.51+grain.g);
   unlit+=diffuse*vec3(.029,.047,.054)*(1.-smoothstep(1.,11.,dist));
   color=mix(color,unlit,dark*(1.-.52*lichen-.32*emergency));
   if(beam>.001&&dist<24.){
     vec2 lens=VERTEX.xy/max(.05,-VERTEX.z);
     lens+=vec2(.011*sin(TIME*2.),.034+.009*cos(TIME*3.));
     float r=length(lens);
     float focus=.44*(1.-smoothstep(.15,.26,r))+.78*(1.-smoothstep(.26,.46,r+.022*(grain.r-.5)))+.3*(1.-smoothstep(.21,.68,r));
     focus+=.1*(1.-smoothstep(0.,.024,abs(r-.32)));
     float strength=beam*focus*(.95+blink*.57)*(.56+.65*nv)/(1.+.0089*dist*dist);
     strength*=1.-smoothstep(15.,23.,dist);
     color+=mix(vec3(.98,1.,.92),vec3(.84,.87,.73),smoothstep(.18,.32,r))*strength*(diffuse+.047+pow(nv,14.)*grain.b*.18);
   }
 }
 color+=flare_hue*flare*(.47+diffuse)*(.23+.63*nv)/(1.+.21*dist*dist);
 if(flesh>.5){
   float veins=texture(patina,uv*vec2(1.84,.61)).r;
   float pits=smoothstep(.18,.65,veins);
   color*=mix(vec3(.42,.23,.26),vec3(1.,.91,.82),pits);
   color+=vec3(.43,.48,.39)*pow(nv,23.)*beam*lamp*pits;
   if(flesh>1.5)color+=vec3(.53,.072,.014)*(.5+.5*sin(wp.y*9.-TIME*11.))*(1.-pits*.6);
 }
 ALBEDO=color*mix(grade,vec3(1.),smoothstep(14.,62.,dist));
}
