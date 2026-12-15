shader_type sky;
uniform sampler2D clouds: repeat_enable,filter_linear_mipmap;
void sky(){
 vec3 d=EYEDIR;
 vec2 uv=d.xz/((abs(d.y)+.13)*5.);
 vec3 a=texture(clouds,uv).rgb;
 vec3 b=texture(clouds,uv*.48).rgb;
 float breaks=smoothstep(.21,.88,a.r*.43+b.b*.92-.07);
 float glow=pow(max(dot(d,normalize(vec3(-.39,.27,-.72))),0.),7.);
 vec3 fog=vec3(.59,.67,.68);
 vec3 vapour=mix(vec3(.158,.208,.24),vec3(.68,.72,.7),breaks);
 vapour+=vec3(.55,.38,.21)*glow*(.46+breaks);
 COLOR=mix(fog,vapour,smoothstep(.005,.39,d.y));
 COLOR=mix(COLOR,vec3(.075,.25,.237),smoothstep(.01,.36,-d.y));
}
