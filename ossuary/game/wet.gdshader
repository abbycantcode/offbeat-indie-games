shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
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
void vertex(){
 if(flesh>.5){
   // The base stays attached to the masonry. Each spine buckles differently.
   float seed=dot(MODEL_MATRIX[3].xz,vec2(2.7,1.71));
   float y=VERTEX.y;
   float head=smoothstep(.32,.66,y);
   float arc=.57*sin(seed)+.073*sin(2.3*TIME+seed);
   float tilt=arc*head;
   vec2 q=VERTEX.xy-vec2(-.1,.46);
   VERTEX.xy=mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt)))*q+vec2(-.1,.46);
   VERTEX.x+=.087*sin(y*4.+seed);
   VERTEX.y+=.107*VERTEX.x*sin(seed*.41)+.04*sin(seed*1.83);
   float free_end=smoothstep(.38,1.48,abs(y));
   VERTEX.x+=free_end*.084*sin(y*6.7+TIME*2.25+VERTEX.x*9.);
   VERTEX.z+=.04*sin(TIME*1.61+y*5.)+.051*free_end*cos(seed+TIME*2.61+y*3.);
 }
 wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 pigment=COLOR.rgb;
}
void fragment(){
 vec3 v=wp-CAMERA_POSITION_WORLD;
 float dist=length(v);
 vec3 n=normalize(wn);
 if(dot(n,v)>0.)n=-n;
 vec3 p=pigment;
 vec2 uv=(abs(n.y)>.68?wp.xz:(abs(n.x)>.66?wp.zy:wp.xy));
 vec3 grain=texture(patina,uv*.25).rgb;
 vec3 streak=texture(patina,uv*vec2(.07,.014)).rgb;
 float wear=0.22+.62*grain.r+.43*grain.g+.5*(streak.g-.5);
 vec3 albedo=pow(max(p,vec3(.001)),vec3(.48))*wear;
 float sky=.43+.38*n.y+.26*dot(n,vec3(.6,.2,-.52));
 vec3 color=albedo*vec3(.68,.83,.89)*sky;
 float lamp=pow(max(0.,-VERTEX.z/dist),26.)*(1.-smoothstep(2.,21.,dist));
 color+=albedo*vec3(.94,.74,.49)*lamp*(1.15+blink)*(1.-dark*.97);
 float pool=1./(1.+.22*dot(relay-wp,relay-wp));
 color+=mix(vec3(1.,.117,.026),vec3(.15,.81,.59),online)*pool*(.26+albedo);
 // Local pools of light and standing water in the concourse.
 if(dist<27.){
   vec2 base=mod(wp.xz+vec2(4.),vec2(8.))-4.;
   float tube=1./(1.+.25*dot(base,base));
   float wet=clamp((grain.g+.65*streak.b-.68)*4.,0.,1.);
   if(n.y>.86 && abs(wp.y)<.24){
     vec2 ray=reflect(normalize(v),n).xz;
     vec2 mirror=wp.xz-relay.xz+ray*2.25/(.12+abs(v.y)/dist);
     float strip=length(mirror)*.33;
     float contact=min(distance(wp.xz,feet.xy),distance(wp.xz,feet.zw));
     color*=.29+.71*smoothstep(.04,.82,contact);
     color+=vec3(.31,.38,.39)*tube*wet*.38;
     color+=mix(vec3(1.,.12,.025),vec3(.16,.85,.63),online)*wet*.83/(1.+strip*strip*5.);
   }
   float spores=clamp(p.g*.68-p.r,.0,.7);
   color+=spores*vec3(.028,.082,.061);
 }
 float haze=clamp(1.-exp(-.013*dist),0.,1.);
 float edge=smoothstep(68.,121.,dist);
 vec3 air=mix(vec3(.173,.304,.333),vec3(.61,.685,.693),smoothstep(3.,110.,dist));
 air+=.074*(streak.b-.5);
 air.g+=.035*ash;
 if(n.y>.7){
   float shine=pow(1.-abs(dot(n,normalize(v))),4.);
   color+=shine*(.065+.25*grain.b)*vec3(.68,.8,.85);
   color+=vec3(.95,.61,.28)*lamp*.19*grain.g;
 }
 if(p.g>.92 && p.r<.2){color=vec3(.44,1.,.852)*(.37+grain.g*.56+grain.r*.19+sin(TIME*2.+wp.x)*.055)*(.83+.19*n.y);}
 else if(p.r>.94){color=p.g>.3?vec3(1.,.8,.45):mix(vec3(1.,.125,.048),vec3(.18,.96,.68),online*step(.8,pool));}
 float under=smoothstep(5.,18.,-wp.y+flood*18.);
 color=mix(color,vec3(.048,.33,.295)+grain.b*vec3(.1,.22,.19),under*.65);
 color=mix(color,air,haze);
 color=mix(color,vec3(.565,.638,.654),edge);
 // Fragments already occluded by the scene never receive flashlight light.
 if(dark>.001 || beam>.001){
   float lichen=smoothstep(.7,.98,p.g)*step(p.r,.43);
   float emergency=smoothstep(.91,1.,p.r);
   vec3 unlit=color*vec3(.195,.292,.345);
   float rim=pow(1.-max(0.,dot(n,-v/dist)),2.);
   unlit+=vec3(.047,.092,.095)*rim*(.51+grain.g);
   unlit+=albedo*vec3(.019,.031,.034)*(1.-smoothstep(1.,11.,dist));
   color=mix(color,unlit,dark*(1.-.42*lichen-.27*emergency));
   if(beam>.001 && dist<24.){
     vec2 lens=VERTEX.xy/max(.05,-VERTEX.z);
     lens+=vec2(.011*sin(TIME*2.),.034+.009*cos(TIME*3.));
     float r=length(lens);
     float edge_light=1.-smoothstep(.296,.421,r+.022*(grain.r-.5));
     float glass=1.-smoothstep(.165,.22,r);
     float focus=.52*glass+.77*edge_light+.24*(1.-smoothstep(.2,.68,r));
     focus+=.14*(1.-smoothstep(0.,.018,abs(r-.287)));
     float incidence=clamp(dot(n,-v/dist),.0,1.);
     float strength=beam*focus*(.95+blink*.57)*(.51+.62*incidence)/(1.+.0089*dist*dist);
     strength*=1.-smoothstep(15.,23.,dist);
     vec3 white=mix(vec3(.98,1.,.92),vec3(.84,.87,.73),smoothstep(.18,.32,r));
     color+=white*strength*(albedo*.92+.04+pow(incidence,14.)*grain.b*.13);
   }
 }
 if(flesh>.5){
   // Dark wet seams between pale gills, with a flush during the tear.
   float veins=texture(patina,uv*vec2(1.84,.61)).r;
   float pits=smoothstep(.18,.65,veins);
   float glint=pow(max(0.,dot(-v/dist,n)),23.)*beam*lamp;
   color*=mix(vec3(.42,.23,.26),vec3(1.,.91,.82),pits);
   color+=vec3(.43,.48,.39)*glint*pits;
   if(flesh>1.5){
     float surge=.5+.5*sin(wp.y*9.-TIME*11.);
     color+=vec3(.53,.072,.014)*surge*(1.-pits*.6);
   }
 }
 ALBEDO=color*mix(grade,vec3(1.),smoothstep(14.,62.,dist));
}
