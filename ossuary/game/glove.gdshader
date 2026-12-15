shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform float fire;
uniform float tonic;
uniform float ammo_lights;
uniform float shade;
varying vec3 local;
varying vec3 pigment;
void vertex(){
 local=VERTEX;
 pigment=COLOR.rgb;
}
void fragment(){
 vec3 n=normalize(NORMAL);
 vec3 eye=normalize(-VERTEX);
 if(dot(n,eye)<0.) n=-n;
 vec3 p=pow(max(pigment,vec3(.001)),vec3(.48));
 vec2 uv=vec2(local.x-.63*local.z,local.y+.27*local.z);
 vec3 tex=texture(patina,uv*.58).rgb;
 float key=clamp(dot(n,normalize(vec3(-.55,.94,.17))),0.,1.);
 float rim=pow(max(0.,1.-dot(n,eye)),3.);
 float wear=.42+.6*tex.r+.46*tex.g;
 vec3 base=p*(vec3(.27,.29,.32)+key*vec3(.91,1.02,1.05))*wear;
 base+=vec3(.84,.39,.16)*max(n.x,0.)*.34*tex.g;
 base+=rim*vec3(.38,.49,.52)*tex.r;
 base+=vec3(.92,.94,1.)*pow(key,13.)*.22*tex.r;
 base+=fire*vec3(1.,.59,.24)*(.15+key)*wear;
 base*=mix(vec3(1.),vec3(.28,.36,.39),shade);
 if(pigment.r>.96)base=vec3(1.,.56,.19);
 if(pigment.g>.93&&pigment.r<.25){
   base=mix(vec3(.22,1.,.77),vec3(1.,.68,.19),tonic);
   if(ammo_lights>=0.){
     float bar=round(local.x/.087)+2.;
     float lit=local.z>.54?step(bar+.5,ammo_lights):1.;
     vec3 cell=mix(vec3(1.,.34,.095),vec3(.17,.91,.73),step(1.5,ammo_lights));
     base=mix(vec3(.075,.103,.092),cell,lit);
   }
 }
 ALBEDO=base;
}
