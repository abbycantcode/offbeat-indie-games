import * as T from 'three';
// Render opaque detail first. The depth buffer gives the glass pass a local
// occlusion estimate. Mip levels provide wide scattering around lit windows.
export function visorPass(renderer, scene, camera, uniforms) {
  const target = new T.WebGLRenderTarget(1, 1, {
    depthTexture: new T.DepthTexture(1, 1, T.UnsignedIntType),
    minFilter: T.LinearMipmapLinearFilter,
    generateMipmaps: true,
  });
  const pixels = new T.Vector2();
  const post = new T.Scene(),
    ortho = new T.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  const optics = {
    ...uniforms,
    source: { value: target.texture },
    depth: { value: target.depthTexture },
    resolution: { value: pixels },
    damage: { value: 0 },
    power: { value: 1 },
    motion: { value: 1 },
  };
  const material = new T.ShaderMaterial({
    uniforms: optics,
    depthWrite: false,
    depthTest: false,
    vertexShader: `varying vec2 coord; void main(){coord=uv;gl_Position=vec4(position.xy,0.,1.);}`,
    fragmentShader: `
  varying vec2 coord;
  uniform sampler2D source,depth,noiseTex;
  uniform vec2 resolution;
  uniform float time,damage,power,motion,burst,rush;
  float z(vec2 p){return 17.15/(245.-texture2D(depth,p).r*244.93);}
  float random(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711056,.00583715))));}
  vec3 scatter(vec2 tc,float level){
   vec3 col=textureLod(source,tc,level).rgb;
   return col*max(col.r,max(col.g,col.b));
  }
  void main(){
    vec2 p=2.*coord-1.;
    float radial=dot(p,p);
    vec2 q=coord-.008*p*radial;
    vec2 scratches=texture2D(noiseTex,coord*1.9+vec2(.13,.21)).rg;
    float sides=smoothstep(.54,1.49,radial);
    q+=sides*(scratches-.5)*.006;
    float oxygen=1.-smoothstep(0.,.27,power);
    float aberration=(.00037+.003*damage+.002*oxygen)*radial;
    q+=motion*(damage+.19*oxygen)*vec2(sin(q.y*41.+time*9.),cos(q.x*33.+time*13.))*.0032;
    vec3 c=texture2D(source,q).rgb;
    c.r=texture2D(source,q+p*aberration).r;
    c.b=texture2D(source,q-p*aberration).b;
    float distance=z(q);
    vec2 pixel=1./resolution;
    float angle=random(gl_FragCoord.xy)*6.283;
    vec2 dir=vec2(cos(angle),sin(angle));
    float shade=0.;
    if(distance<45.)for(int i=1;i<=6;i++){
      vec2 stepper=dir*float(i)*1.35*pixel*clamp(23./distance,.72,3.8);
      float d=distance-z(q+stepper);
      shade+=smoothstep(.012,.17,d)*(1.-smoothstep(.33,2.8,d));
      dir=mat2(-.7374,.6755,-.6755,-.7374)*dir;
    }
    c*=1.-shade*.064*(1.-smoothstep(12.,45.,distance));
    vec3 low=textureLod(source,q,1.6).rgb;
    c+=clamp((c-low)*.34,-.029,.045);
    if(rush>.65){
      float amount=(rush-.65)*sides;
      vec2 spread=p*.016*amount;
      c=mix(c,(texture2D(source,q-spread).rgb+texture2D(source,q+spread).rgb)*.5,amount*1.18);
    }
    c+=vec3(.03,.137,.17)*burst*burst*(.56+radial);
    vec3 bloom=scatter(q,3.)*.15+scatter(q,5.)*.17+scatter(q,6.5)*.13;
    c+=bloom*vec3(1.17,.96,.74);
    c=c*(1.08-.04*c);
    c=mix(c,c*c*(3.-2.*clamp(c,0.,1.)),.14);
    c+=vec3(.008,.016,.021);
    c+=vec3(.018,.008,-.014)*smoothstep(.31,.93,c.g);
    c*=1.-sides*(.29+.34*oxygen);
    c+=sides*vec3(.07,.102,.095)*smoothstep(.49,.81,scratches.r);
    float grain=random(gl_FragCoord.yx+floor(time*23.))-.5;
    c+=grain*(.012+oxygen*.05);
    gl_FragColor=vec4(c,1.);
  }`,
  });
  const plane = new T.Mesh(new T.PlaneGeometry(2, 2), material);
  plane.frustumCulled = false;
  post.add(plane);
  return {
    resize() {
      renderer.getDrawingBufferSize(pixels);
      target.setSize(pixels.x, pixels.y);
    },
    render(hit, power, motion) {
      optics.damage.value = hit;
      optics.power.value = power;
      optics.motion.value = motion;
      renderer.setRenderTarget(target);
      renderer.render(scene, camera);
      renderer.setRenderTarget(null);
      renderer.render(post, ortho);
    },
  };
}
