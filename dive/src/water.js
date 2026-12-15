import * as T from 'three';
import sand from '../materials/coast_sand_rocks_02.webp';
import boards from '../materials/weathered_plank_siding.webp';
import iron from '../materials/rusty_metal_02.webp';
import stone from '../materials/concrete_moss.webp';
import brick from '../materials/castle_brick_02_red.webp';
import tenement from '../materials/tenement.webp';
import timber from '../materials/timber.webp';
import reef from '../materials/reef.webp';
import { visorPass } from './optics.js';
import { rng } from './districts.js';

export const V = T.Vector3;
const rand = rng(4849181);
function noiseField() {
  const n = 512,
    dst = new Uint8Array(n * n * 4);
  for (let channel = 0; channel < 3; channel++) {
    const src = Float32Array.from({ length: n * n }, () => rand());
    const at = (x, y, k) => src[(x % k) + (y % k) * n];
    for (let i = 0; i < n * n; i++) {
      let res = 0,
        amp = 0.53;
      for (let m = 0, k = channel === 1 ? 16 : 8; m < 6; m++, k *= 2) {
        const u = ((i % n) * k) / n,
          v = (Math.floor(i / n) * k) / n,
          x = Math.floor(u),
          y = Math.floor(v);
        let a = u - x,
          b = v - y;
        a *= a * (3 - 2 * a);
        b *= b * (3 - 2 * b);
        res +=
          amp *
          ((1 - b) * ((1 - a) * at(x, y, k) + a * at(x + 1, y, k)) +
            b * ((1 - a) * at(x, y + 1, k) + a * at(x + 1, y + 1, k)));
        amp *= 0.49;
      }
      dst[i * 4 + channel] = Math.min(255, 255 * res);
    }
  }
  const tex = new T.DataTexture(dst, n, n);
  tex.wrapS = tex.wrapT = T.RepeatWrapping;
  tex.magFilter = T.LinearFilter;
  tex.minFilter = T.LinearMipmapLinearFilter;
  tex.generateMipmaps = true;
  tex.needsUpdate = true;
  return tex;
}
const common = `
uniform float time, density, day, lamp, sweep, burst;
uniform vec3 flashAt;
uniform vec3 water, eyeDir, origin;
uniform sampler2D noiseTex,shadeSun;
uniform mat4 sunMatrix;
const vec3 sun=vec3(-.174,.66,-.731);
float wave(vec2 p){return texture2D(noiseTex,p).r;}
float shadeAt(vec3 p){
 vec3 q=(sunMatrix*vec4(p,1.)).xyz*.5+.5;
 float border=max(abs(q.x-.5),abs(q.y-.5));
 if(border>=.5)return 1.;
 float bias=q.z-.00094;
 vec2 h=vec2(.00081,0.);
 float open=step(bias,texture2D(shadeSun,q.xy).r)*2.;
 open+=step(bias,texture2D(shadeSun,q.xy+h).r);
 open+=step(bias,texture2D(shadeSun,q.xy-h).r);
 open+=step(bias,texture2D(shadeSun,q.xy+h.yx).r);
 open+=step(bias,texture2D(shadeSun,q.xy-h.yx).r);
 return mix(open/6.,1.,smoothstep(.4,.5,border));
}
float sunshaft(vec3 p){
 vec2 q=p.xz-p.y*sun.xz/sun.y;
 vec3 a=texture2D(noiseTex,q*.013+time*.003).rgb;
 return smoothstep(.4,.82,a.r*.8+a.g*.38+.085*sin(q.x*1.3+2.*a.g+time*.5));
}
vec3 ocean(vec3 d) {
 float h=d.y*.5+.5;
 float s=clamp(dot(d,sun),0.,1.);
 vec3 col=water*(.29+.68*h+.87*h*h+.47*pow(s,6.));
 col+=vec3(.37,.39,.34)*pow(s,28.)*day;
 return col;
}
vec3 mist(vec3 color,vec3 p){
 vec3 ray=p-cameraPosition;
 float len=length(ray);
 vec3 d=ray/max(len,.001);
 float fog=1.-exp(-max(len-1.,0.)*density*(1.08-.16*smoothstep(5.,18.,p.y)));
 float streak=(sunshaft(cameraPosition+ray*.24)+sunshaft(cameraPosition+ray*.6)+sunshaft(p))*.333;
 float scatter=smoothstep(4.,36.,len);
 streak*=.45+.55*scatter;
 vec3 crossSun=cross(d,sun);
 float angle=atan(crossSun.z+.04,crossSun.x+.001);
 float shaft=texture2D(noiseTex,vec2(angle*.92+sin(time*.24)*.024,time*.013)).g;
 float rays=pow(shaft,3.3)*pow(max(0.,dot(d,sun)),3.)*scatter;
 vec3 ambient=ocean(d)*(.83+streak*.36);
 vec3 c=mix(color,ambient,fog);
 float beam=max(dot(d,eyeDir),0.);
 c+=lamp*vec3(.047,.06,.052)*pow(beam,9.)*(.3+.7*fog);
 if(burst>.01)c+=vec3(.22,1.05,1.25)*burst*(.084+1.85*exp(-length(flashAt-p)*.42));
 c+=day*vec3(.18,.23,.17)*fog*streak*(.45+.55*max(d.y,0.));
 c+=day*vec3(.47,.49,.37)*rays*fog;
 float wisps=texture2D(noiseTex,vec2(angle*3.4+.033*sin(time*.22),time*.018)).r;
 c+=vec3(.21,.33,.29)*day*fog*scatter*pow(max(0.,dot(sun,d)),4.)*smoothstep(.34,.92,shaft*.58+wisps*.52);
 c+=vec3(.24,.85,.81)*max(0.,1.-abs(length(p-origin)-sweep)*.46)*.4;
 return c;
}
`;
const vert = `
attribute vec3 tint;
attribute float kind;
uniform float time;
varying vec3 w,n,col,localPt;
flat varying float k;
varying vec2 st;
void main(){
 st=uv;
 vec3 pos=position;
 if(kind==14. || kind==21.)pos.x+=sin(position.z*3.6-time*8.+position.y*2.4)*.082;
 if(kind==15.)pos.y+=sin(time*1.79+abs(pos.x)*.87)*pos.x*pos.x*.107;
 if(kind==13.)pos.xz+=min(0.,pos.y)*vec2(.09,.14)*sin(time*1.52+pos.y*2.);
 if(kind==7.)pos.xz+=vec2(.21,.09)*sin(time*1.1+position.x*.61+position.z*.42+position.y*.55)*min(position.y*.33,1.4);
 if(kind>=10. && kind<12.){
  float lead=max(0.,-position.z+.08);
  pos.x+=sin(time*(kind==11.?2.9:6.4)+position.z*2.15)*lead*.235;
 }
 // Tails, pliant flippers and tentacles use local coordinates.
 float seed=modelMatrix[3].x*.07+modelMatrix[3].z*.03;
 if(kind==22.){
   float tail=smoothstep(.4,8.6,-pos.z);
   pos.y+=sin(time*1.56+pos.z*.34)*tail*1.28;
   pos.y+=sin(time*.93)*max(0.,abs(pos.x)-1.2)*.16;
 }
 if(kind==23.)pos.x+=sin(time*3.8+pos.z*1.23+seed)*pow(max(0.,.16-pos.z),1.53)*.106;
 if(kind==26.){float flap=max(0.,abs(pos.x)-.4);pos.y+=flap*.57*sin(time*2.5+flap*.97+seed);pos.z+=flap*.21*cos(time*2.5+seed);}
 if(kind==27.||kind==28.){
  if(kind==27.)pos.x*=1.+.074*sin(time*3.9+pos.z*3.);
  else pos.xy+=max(0.,-pos.z-.15)*vec2(.126,.18)*sin(time*3.+seed+pos.z*4.+position.x*7.);
 }
 if(kind==29.)pos.x+=sin(time*6.+seed+pos.z*3.6)*.16*max(0.,.34-pos.z);
 if(kind==30.||kind==31.||kind==32.){
   float h=kind==31.?.19:.028;
   pos.xz+=sin(pos.y*.9+time*1.14+pos.x*.5+pos.z*.53)*vec2(1.,.5)*h;
 }
 if(kind==33.)pos.x+=sin(time*4.1+pos.z*3.7+seed+position.y)*.49*smoothstep(.0,2.,-pos.z);
 if(kind==34.)pos.y+=.044*sin(pos.z*18.+time*5.5+seed)*smoothstep(.29,.74,abs(pos.x));
 if(kind==35.)pos.y+=.095*cos(time*1.92+pos.x*4.+pos.z*2.)*min(1.,length(pos.xz));
 vec4 world=modelMatrix*vec4(pos,1.);
 n=mat3(modelMatrix)*normal;
 w=world.xyz;localPt=position;col=tint;k=kind;
 gl_Position=projectionMatrix*viewMatrix*world;
}`;
const frag =
  common +
  `
uniform sampler2D grains,steel,stucco,bricks,siding,shade;
uniform sampler2D timber,tenement,reef;
varying vec2 st;
uniform vec3 stationPos,stationColor;
varying vec3 w,n,col,localPt;
flat varying float k;
void main(){
 vec3 N=normalize(n);
 if(!gl_FrontFacing) N*=-1.;
 vec3 a=abs(N);
 vec2 p=a.y>.68?w.xz:a.x>a.z?w.zy:w.xy;
 vec3 tex=vec3(1.);
 if(k<.5) tex=mix(texture2D(grains,w.xz*.18).rgb,texture2D(reef,w.xz*.142).rgb,
   smoothstep(.27,.55,wave(w.xz*.02)))*1.74;
 else if(k<1.5) tex=texture2D(siding,p*vec2(.17,.22)).rgb*1.89;
 else if(k<2.5) tex=texture2D(steel,p*.26).rgb*1.88;
 else if(k<3.5) tex=texture2D(stucco,p*.18).rgb*1.42;
 else if(k<4.5) tex=texture2D(bricks,p*.19).rgb*1.8;
 else if(k<5.5) tex=texture2D(steel,p*.21).rrr*2.7;
 else if(k==16.) tex=texture2D(timber,st).rgb*1.76;
 else if(k==17.) tex=texture2D(tenement,st).rgb*1.76;
 else if(k==53.) tex=.72+.73*texture2D(steel,p*.29).rrr;
 else if(k==19.) tex=texture2D(reef,p*.25).rgb*1.89;
 if(k==0.||k==16.||k==17.||k==53.||k==19.||k==3.||k==2.){
   vec2 grad=vec2(dFdx(tex.g),dFdy(tex.g));
   vec3 gradW=vec3(grad.x,grad.y,0.)*mat3(viewMatrix);
   N=normalize(N-gradW*.81);
 }
 vec2 g=w.xz+vec2(w.y*.2,w.y*.15);
 vec3 v=cameraPosition-w;
 float dist=length(v);vec3 view=v/max(dist,.001);
 vec3 mottling=texture2D(noiseTex,p*.19).rgb;
 float grime=smoothstep(.33,.81,mottling.r+.10*wave(p*.9));
 if(k<5.5)tex*=.64+.48*grime;
 vec3 base=tex*col;
 if(k<5.5||(k>=16.&&k<20.))base=mix(base,base*vec3(.41,.82,.51),smoothstep(.54,.81,mottling.b+.09*N.y));
 float depth=clamp(.73+w.y*.042,.59,1.55);
 float occlusion=texture2D(shade,w.xz/260.+.5).r;
 float ao=mix(occlusion,1.,smoothstep(.05,19.,w.y));
 float lit=shadeAt(w+N*.071);
 float diffuse=max(dot(N,sun),0.)*(.18+.82*lit);
 vec2 cp=(w.xz-w.y*sun.xz/sun.y)*.054;
 vec2 warp=texture2D(noiseTex,cp*.51-time*.009).gb-.5;
 vec2 ripples=texture2D(noiseTex,cp+warp*.19+time*.012).rg;
 float caustic=pow(1.-min(1.,abs(ripples.x+ripples.y-1.03)*1.65),10.);
 vec2 lens=cp*1.35+warp*.89;
 vec2 bands=texture2D(noiseTex,lens+time*vec2(.026,-.021)).rg;
 float a1=bands.r,a2=bands.g;
 float web=1.-smoothstep(.0,.064,min(abs(a1-.53),abs(a2-.44)));
 caustic=caustic*.72+web*(.33+.42*day);
 float light=sunshaft(w);
 vec3 amb=vec3(.25,.41,.41)*(.79+N.y*.21)+vec3(.52,.69,.62)*diffuse*(.38+caustic*.96+light*.64);
 vec3 result=base*amb*depth*day*(.48+.52*ao)*(.63+.37*lit);
 if(k==1.||k==4.||k==3.)result+=base*vec3(.24,.34,.31)*day*(.64+caustic*.92);
 float face=max(dot(view,N),0.);
 float cone=.34+.56*smoothstep(.59,.994,dot(-view,eyeDir));
 result+=lamp*base*vec3(.69,.83,.78)*cone*(.17+face*.95)/(1.+.011*dist*dist);
 vec3 b=stationPos-w;
 float rad=length(b*vec3(1.,.61,1.));
 float shaft=(1.-smoothstep(0.,5.,length(b.xz)-max(0.,b.y*.22)))*smoothstep(-2.,1.,b.y)*(1.-smoothstep(2.,17.,b.y));
 result+=stationColor*((base+.11)*shaft*(.5+.5*N.y)*(.81+.47*caustic)+base*.43*(1.-smoothstep(2.,9.,rad)));
 if(k==5.||k==2.)result+=vec3(.47,.44,.28)*(pow(max(dot(reflect(-view,N),sun),0.),18.)+.19*pow(1.-face,3.))*tex;
 if(k==5.)result+=base*.19;
 if(k==16.||k==17.){
  float weather=.92+.15*mottling.g-.17*smoothstep(.67,.7,st.y);
  result+=base*vec3(.49,.57,.55)*(.66+caustic*.79)*day;
  result*=weather;
 }
 if(k==53.){
    result*=.45+.55*smoothstep(-.77,.66,N.y);
    result+=base*vec3(.29,.22,.18)+vec3(.12,.24,.27)*pow(1.-face,3.);
 }
 if(k==54.){
   vec3 r=reflect(-view,N);
   float stripe=smoothstep(.64,.75,r.y)*(1.-smoothstep(.82,.88,r.y));
   result=col*(.12+.52*face)+vec3(.14,.41,.57)*(pow(1.-face,3.)+.27*smoothstep(.36,.54,r.y)+stripe*.5);
   result+=vec3(.83,1.,1.21)*pow(max(0.,dot(r,normalize(vec3(-.51,.64,.55)))),74.);
 }
 if(k==20.)result=vec3(1.59,.72,.19)*(.51+.68*mottling.g+.23*sin(st.y*2.8+time*.85));
 if(k==6.||k==12.)result=col*(.94+.06*sin(time*2.+w.x));
 if(k==13.)result=col*(.32+.29*mottling.r+.19*cos(st.x*82.)+.12*sin(time*3.+w.y*5.)+pow(1.-face,2.)*.72);
 if(k==14.||k==15.)result+=col*(.15+.25*diffuse)*day;
 if(k>=10.&&k<12.)result+=col*vec3(.09,.18,.19)+vec3(.12,.23,.22)*pow(1.-face,3.);
 if(k==14.){
   float flank=sin(st.x*6.283185);
   float band=1.-smoothstep(.02,.048,abs(flank+.044));
   float bars=smoothstep(.38,.87,sin(st.y*103.+flank*4.+sin(flank*8.)));
   float pattern=bars*smoothstep(.03,.4,flank)*(1.-smoothstep(.46,.6,st.y));
   vec3 silver=vec3(.66,.84,.88);
   result*=1.03-.63*pattern-.47*flank;
   result+=band*vec3(.42,.31,.12);
   result+=silver*pow(max(0.,dot(reflect(-view,N),sun)),9.)*.62;
   result+=silver*pow(1.-face,3.)*.16*day;
   result*=.90+.16*mottling.g;
   result*=1.-.39*(1.-smoothstep(.0,.02,abs(st.y-.541+.031*flank*flank)));
 }
 if(k==15.){
  float pat=texture2D(noiseTex,localPt.xz*1.32).g;
  result=result*(.66+.54*pat)+vec3(.13,.17,.19)*smoothstep(.6,.8,pat);
  result+=vec3(.23,.28,.28)*smoothstep(.68,.97,-N.y);
  result*=.65+.35*day;
 }
 if(k==11.){
   vec3 scales=texture2D(noiseTex,st*vec2(4.,9.)).rgb;
   vec3 wet=reflect(-view,N);
   float shimmer=pow(max(0.,dot(wet,normalize(vec3(-.29,.91,-.47)))),6.);
   result*=.59+.74*scales.r+.21*cos(st.y*73.+15.*scales.g);
   result+=vec3(.47,.65,.59)*(shimmer*.55+.22*pow(1.-face,4.))*scales.b;
   if(k==11.)result+=vec3(.16,.43,.36)*smoothstep(.74,.88,scales.g)*smoothstep(.45,.9,abs(st.y));
 }
 if(k>=22.&&k<53.){
   vec3 ref=reflect(-view,N);
   float sheen=pow(max(0.,dot(ref,normalize(vec3(-.55,.75,-.35)))),9.);
   vec3 surface=texture2D(noiseTex,st*vec2(9.,6.)).rgb;
   float wet=pow(1.-face,3.);
   result=base*(vec3(.30,.43,.46)*(.69+day*.34)+(.44+.63*caustic)*diffuse*vec3(.95,1.1,1.)*day);
   result+=base*lamp*vec3(.66,.63,.49)*(.35+.65*face)/(1.+.022*dist*dist);
   result+=vec3(.33,.58,.58)*(sheen*.33+wet*.27)*day;
   if(k==22.||k==23.){
    float belly=1.-smoothstep(-.46,-.16,N.y);
    result=mix(result,result*vec3(1.45,1.46,1.65)+vec3(.11,.12,.12),belly*.67);
    result*=.64+.43*surface.r;
    result+=vec3(.46,.67,.76)*smoothstep(.73,.88,surface.g)*.39*day;
   }
   if(k==24.||k==25.||k==26.){
     float ridge=sin(34.*st.x+surface.g*6.)*sin(29.*st.y+surface.r*8.);
     result*=.69+surface.r*.73+ridge*.17;
     result+=vec3(.45,.36,.12)*sheen*.37;
   }
   if(k==27.||k==28.||k==35.){
     float signal=pow(.5+.5*sin(st.y*34.-time*4.3),6.);
     result+=base*(.23+surface.g*.44)+vec3(.28,.52,.83)*(.1+signal*.39)*wet;
     result+=smoothstep(.66,.75,surface.g)*vec3(.13,.47,.49)*.65;
   }
   if(k==29.) result+=base*(.22+.26*surface.g)+wet*vec3(.15,.21,.17);
   if(k==30.||k==31.){
     result+=base*(.18+.33*mottling.g+.13*caustic);
     result*=.52+.73*texture2D(noiseTex,p*1.9).g;
   }
   if(k==32.)result=base*(.98+.36*sin(w.y*3.+time*1.84)+.13*sin(w.x*14.+time*2.));
   if(k==33.){
     float stripe=smoothstep(.77,.89,cos(st.y*57.+st.x*2.+surface.r));
     result+=vec3(.13,.84,.93)*stripe*.64+base*.36;
   }
   if(k==34.)result+=base*.26;
   // Filter the red end of the spectrum and break up large uninterrupted
   // areas of skin. Sampling in model coordinates keeps marks on the swimmer.
   vec2 flesh=localPt.zy+vec2(localPt.x*.34,localPt.x*.63);
   float pores=texture2D(noiseTex,flesh*2.4).g;
   float flakes=texture2D(noiseTex,flesh*11.6).g;
   if(k!=32.){
    result*=vec3(.83,.925,.97)*(.63+.28*pores+.25*flakes)*(.72+.28*lit);
    result+=vec3(.13,.27,.32)*pow(1.-face,5.)*(.28+.72*lit);
   }
   if(k==25.){
    vec2 q=vec2(localPt.x*2.51,localPt.z*2.5)+.029*vec2(pores,flakes);
    vec2 repeat=vec2(1.732,1.);
    vec2 f1=abs(mod(q+.5*repeat,repeat)-repeat*.5);
    vec2 f2=abs(mod(q,repeat)-repeat*.5);
    vec2 hex=dot(f1,f1)<dot(f2,f2)?f1:f2;
    float edge=max(hex.y,dot(hex,vec2(.866,.5)));
    float seam=smoothstep(.448,.492,edge);
    result*=vec3(1.19,1.08,.88)*(.77+.19*cos(edge*52.+pores*15.));
    result+=vec3(.31,.21,.11)*smoothstep(.394,.441,edge)*(1.-seam)*(.4+pores);
    result*=1.-seam*.71;
   }
   if(k==29.){
    float body=1.-smoothstep(.21,.285,abs(localPt.y));
    float cheek=abs(localPt.z-.19+localPt.y*.19);
    float flank=abs(localPt.z+.144+localPt.y*.19+.45*localPt.y*localPt.y);
    result*=1.-.86*(1.-smoothstep(.038,.051,cheek))*body;
    result*=1.-.89*(1.-smoothstep(.062,.076,flank));
    result+=vec3(.44,.35,.24)*smoothstep(.061,.075,flank)*(1.-smoothstep(.075,.106,flank));
    result+=vec3(.57,.48,.27)*smoothstep(.23,.35,localPt.y)*pores;
    float stripe=smoothstep(.85,1.,sin(localPt.z*46.+localPt.y*7.));
    result*=.95-.15*stripe;
    result+=vec3(.37,.33,.19)*pow(max(dot(ref,normalize(vec3(.31,.94,-.13))),0.),21.)*pores;
   }
   if(k==33.)result*=.69+.22*pores;
 }
 gl_FragColor=vec4(mist(result,w),1.);
}`;
const skyFrag =
  common +
  `
varying vec3 w;
void main(){
 vec3 d=normalize(w-cameraPosition);
 float sunward=max(dot(d,sun),0.);
 vec2 uv=(d.xz/max(.045,d.y))*vec2(.56,.79)+cameraPosition.xz*.008;
 vec2 currents=texture2D(noiseTex,uv*.6+time*.007).rg;
 vec2 waves=uv+currents*.185;
 float a=wave(waves*1.1-time*.009)*.67+wave(waves*3.+time*.011)*.33;
 float b=wave(waves*2.2+time*.013);
 float ripple=smoothstep(.43,.59,a*.75+b*.25);
 float rim=pow(max(0.,1.-abs(a+b-1.04)*2.7),5.);
 vec3 surface=water*(.64+ripple*.98)+vec3(.46,.52,.41)*(rim*.44+.32*ripple)*day;
 surface+=pow(sunward,12.)*(.075+rim*.4+ripple*.49)*vec3(.96,.91,.7)*day;
 float fine=wave(uv*8.+waves*1.4+time*.016);
 surface+=vec3(.62,.87,.79)*pow(sunward,5.)*day*smoothstep(.52,.79,fine)*(.18+rim*.42);
 vec3 bg=mist(ocean(d),cameraPosition+d*71.);
 gl_FragColor=vec4(mix(bg,surface,smoothstep(.27,.72,d.y)*day),1.);
}`;
export function rendererFor(canvas) {
  const renderer = new T.WebGLRenderer({
    canvas,
    alpha: false,
    antialias: false,
    powerPreference: 'high-performance',
  });
  const camera = new T.PerspectiveCamera(74, 1, 0.07, 245);
  const scene = new T.Scene();
  let pass,
    renderWidth = 0,
    renderHeight = 0,
    renderRatio = 0;
  function resize(scale = 1) {
    let w = innerWidth,
      h = innerHeight;
    const ratio = Math.min(1.5, devicePixelRatio, Math.sqrt(2150000 / (w * h))) * scale;
    if (
      renderWidth === w &&
      renderHeight === h &&
      renderRatio === ratio &&
      canvas.width === Math.floor(w * ratio) &&
      canvas.height === Math.floor(h * ratio)
    )
      return;
    renderWidth = w;
    renderHeight = h;
    renderRatio = ratio;
    renderer.setPixelRatio(ratio);
    renderer.setSize(w, h, false);
    camera.aspect = w / h;
    camera.fov = w < h ? 86 : 74;
    camera.updateProjectionMatrix();
    pass?.resize();
  }
  resize();
  const loader = new T.TextureLoader();
  function tile(file) {
    let t = loader.load(file);
    t.wrapS = t.wrapT = T.RepeatWrapping;
    t.anisotropy = 4;
    return t;
  }
  const mask = document.createElement('canvas');
  mask.width = mask.height = 768;
  const shade = new T.CanvasTexture(mask),
    ctx = mask.getContext('2d');
  const uniforms = {};
  // The sun sees only the solid geometry on layer two. Reuse the animated
  // vertex function so flippers, weeds and the large migrations cast shadows.
  const lightCam = new T.OrthographicCamera(-52, 52, 52, -52, 0.2, 194);
  lightCam.layers.set(2);
  const lightTarget = new T.WebGLRenderTarget(1280, 1280, {
    depthTexture: new T.DepthTexture(1280, 1280, T.UnsignedIntType),
    minFilter: T.NearestFilter,
    magFilter: T.NearestFilter,
  });
  const sunMatrix = new T.Matrix4(),
    lightAt = new V();
  const lightDir = new V(-0.174, 0.66, -0.731).normalize();
  let lastShade = -20;
  const bounds = [],
    centre = new V();
  function cast(root) {
    lastShade = -20;
    bounds.length = 0;
    // Distant details are lost in silt. Keep large silhouettes and use
    // tighter bounds for dynamic shadows than for the main view.
    const horizon = Math.max(71, 3.04 / uniforms.density.value);
    root.traverse((obj) => {
      if (obj.material !== material) return;
      const g = obj.geometry;
      if (!g.boundingSphere) g.computeBoundingSphere();
      const { radius, center } = g.boundingSphere;
      const pad = radius * Math.max(1, obj.scale.x, obj.scale.y, obj.scale.z) + 2;
      bounds.push({ obj, center, far: (horizon + pad) ** 2, shade: (39 + pad) ** 2 });
    });
  }

  for (const [key, value] of Object.entries({
    sunMatrix,
    shadeSun: lightTarget.depthTexture,
    time: 0,
    noiseTex: noiseField(),
    water: new V(),
    lamp: 1,
    flashAt: new V(),
    burst: 0,
    rush: 0,
    eyeDir: new V(),
    stationPos: new V(),
    stationColor: new V(),
    sweep: -10,
    origin: new V(),
    density: 0.03,
    day: 1,
    grains: tile(sand),
    siding: tile(boards),
    bricks: tile(brick),
    stucco: tile(stone),
    steel: tile(iron),
    shade,
    tenement: tile(tenement),
    timber: tile(timber),
    reef: tile(reef),
  }))
    uniforms[key] = { value };
  const material = new T.ShaderMaterial({
    uniforms,
    vertexShader: vert,
    fragmentShader: frag,
    side: T.DoubleSide,
  });
  const occluder = new T.ShaderMaterial({
    side: T.DoubleSide,
    colorWrite: false,
    uniforms: { time: uniforms.time },
    vertexShader: vert,
    fragmentShader: 'void main(){gl_FragColor=vec4(0.);}',
  });
  const sky = new T.Mesh(
    new T.SphereGeometry(176, 36, 18),
    new T.ShaderMaterial({
      uniforms,
      side: T.BackSide,
      depthWrite: false,
      vertexShader:
        'varying vec3 w;void main(){w=(modelMatrix*vec4(position,1.)).xyz;gl_Position=projectionMatrix*viewMatrix*vec4(w,1.);}',
      fragmentShader: skyFrag,
    }),
  );
  sky.renderOrder = 10;
  sky.frustumCulled = false;
  scene.add(sky);
  // The painted height mask supplies broad contact shadows without a second scene pass.
  function shadow(x, z, w, h, amount = 0.86) {
    ctx.save();
    ctx.translate(x, z);
    ctx.scale(w, h);
    let g = ctx.createRadialGradient(0, 0, 0.22, 0, 0, 0.92);
    g.addColorStop(0, 'rgba(0,0,0,' + amount + ')');
    g.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = g;
    ctx.fillRect(-1, -1, 2, 2);
    ctx.restore();
  }
  function setLevel(d) {
    ctx.setTransform(768 / 260, 0, 0, -768 / 260, 384, 384);
    ctx.fillStyle = 'white';
    ctx.fillRect(-131, -131, 262, 262);
    shade.needsUpdate = true;
    uniforms.water.value.fromArray(d.water);
    uniforms.stationPos.value.fromArray(d.station);
    uniforms.stationColor.value.fromArray(d.accent);
    uniforms.density.value = d.mist;
    uniforms.day.value = d.light;
  }
  pass = visorPass(renderer, scene, camera, uniforms);
  pass.resize();
  function draw(t, lit, range, hit = 0, power = 1, motion = 1) {
    uniforms.time.value = t;
    uniforms.lamp.value = lit ? 1 : 0;
    uniforms.sweep.value = range;
    camera.getWorldDirection(uniforms.eyeDir.value);
    sky.position.copy(camera.position);
    const refresh = t - lastShade > 0.095;
    for (const { obj, center, far, shade } of bounds) {
      if (!obj.visible) continue;
      centre.copy(center).multiply(obj.scale).applyQuaternion(obj.quaternion).add(obj.position);
      const d = centre.distanceToSquared(camera.position);
      obj.layers.mask = (d <= far ? 1 : 0) | (d <= shade ? 4 : 0);
    }
    if (refresh) {
      lastShade = t;
      lightAt.copy(camera.position).multiplyScalar(0.5).round().multiplyScalar(2);
      lightCam.position.copy(lightAt).addScaledVector(lightDir, 94);
      lightCam.lookAt(lightAt);
      renderer.setRenderTarget(lightTarget);
      scene.overrideMaterial = occluder;
      renderer.render(scene, lightCam);
      scene.overrideMaterial = null;
      sunMatrix.multiplyMatrices(lightCam.projectionMatrix, lightCam.matrixWorldInverse);
    }
    pass.render(hit, power, motion);
  }
  return { renderer, scene, camera, resize, material, uniforms, shadow, setLevel, draw, cast };
}

export function plankton(world) {
  const data = [],
    sizes = [];
  for (let i = 0; i < 4100; i++) {
    data.push(rand() * 42 - 21, rand() * 42 - 21, rand() * 42 - 21);
    sizes.push(rand());
  }
  const geometry = new T.BufferGeometry();
  geometry.setAttribute('position', new T.Float32BufferAttribute(data, 3));
  geometry.setAttribute('mass', new T.Float32BufferAttribute(sizes, 1));
  const mat = new T.ShaderMaterial({
    uniforms: world.uniforms,
    transparent: true,
    depthWrite: false,
    blending: T.AdditiveBlending,
    vertexShader: `uniform float time,lamp;attribute float mass;varying float alpha;
 void main(){
 vec3 p=position+vec3(time*.16+sin(position.y+time*.4)*.5,time*.11*(1.+mass),.18*cos(time+mass));
 vec3 dif=mod(p-cameraPosition+21.,42.)-21.;
 vec4 cam=viewMatrix*vec4(dif+cameraPosition,1.);
 float lit=lamp*(1.-smoothstep(.04,.36,length(cam.xy)/max(.1,-cam.z)));
 float firefly=smoothstep(.92,.99,mass)*(.5+.5*sin(time*2.+position.x*10.));
 alpha=(1.-smoothstep(8.,21.,length(dif)))*(.15+mass*.52)*(.62+lit*1.4+firefly*.65);
 gl_Position=projectionMatrix*cam;gl_PointSize=clamp((31.+firefly*21.)*mass/max(.5,-cam.z),.85,6.);
 }`,
    fragmentShader: `varying float alpha;void main(){gl_FragColor=vec4(.8,.95,.83,alpha*(1.-smoothstep(.0,.5,length(gl_PointCoord-.5))));}`,
  });
  const mesh = new T.Points(geometry, mat);
  mesh.frustumCulled = false;
  world.scene.add(mesh);
}
