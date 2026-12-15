shader_type sky;
uniform sampler2D clouds: repeat_enable,filter_linear_mipmap;
void sky(){
  vec2 uv=EYEDIR.xz/((abs(EYEDIR.y)+.16)*6.)+vec2(.13,0.);
  float c=texture(clouds,uv).b;
  COLOR=mix(vec3(.567,.64,.656),vec3(.154,.204,.245)+.38*c,smoothstep(.015,.58,EYEDIR.y));
  COLOR=mix(COLOR,vec3(.082,.28,.257),smoothstep(.01,.36,-EYEDIR.y));
}
