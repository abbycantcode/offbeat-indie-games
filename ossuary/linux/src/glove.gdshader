shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform sampler2D rust : repeat_enable,filter_linear_mipmap;
uniform sampler2D oxide : repeat_enable,filter_linear_mipmap;
uniform float fire;
uniform float heat;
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
 vec3 flakes=texture(rust,uv*.44).rgb;
 vec2 normal_tex=texture(oxide,uv*.44).xy-.5;
 n=normalize(n+vec3(normal_tex*.65,0.));
 p*=mix(vec3(1.),clamp(flakes*vec3(2.2,2.5,2.65),vec3(.21),vec3(1.64)),.56);
 float key=clamp(dot(n,normalize(vec3(-.55,.94,.17))),0.,1.);
 float rim=pow(max(0.,1.-dot(n,eye)),3.);
 float wear=.42+.6*tex.r+.46*tex.g;
 vec3 base=p*(vec3(.27,.29,.32)+key*vec3(.91,1.02,1.05))*wear;
 base+=vec3(.84,.39,.16)*max(n.x,0.)*.34*tex.g;
 base+=rim*vec3(.38,.49,.52)*tex.r;
 base+=vec3(.92,.94,1.)*pow(key,13.)*.22*tex.r;
 float spec=pow(max(0.,dot(normalize(n),normalize(eye+vec3(-.48,.96,.23)))),37.);
 base+=vec3(.97,.88,.71)*(.06+spec*.57)*tex.g;
 base+=vec3(.18,.23,.25)*pow(max(.0,1.-dot(n,eye)),2.)*tex.r;
 vec3 discharge=ammo_lights>=0.?vec3(.16,.93,.78):vec3(1.,.59,.24);
 base+=fire*discharge*(.15+key)*wear;
 base+=heat*heat*discharge*step(.84,local.y)*(.045+.18*tex.r)*rim;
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
