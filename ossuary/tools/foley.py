"""Offline sound and noise fields. No service calls."""
from pathlib import Path
import numpy as np
import scipy.signal as sig
import subprocess as sp
from sys import argv
from scipy.ndimage import gaussian_filter
from PIL import Image
import io
rng=np.random.default_rng(379)
sr=24000
def clock(d):
    global t
    t=np.arange(round(sr*d))/sr
def noise(a,b):
    x=sig.sosfilt(sig.butter(3,[a,b],btype='bandpass',fs=sr,output='sos'),rng.normal(size=len(t)))
    return x/x.std()
def tone(f):
    return np.sin(np.cumsum(np.broadcast_to(f,t.shape))*2*np.pi/sr)
def pulse(a,l,k=900):
    u=np.maximum(t-a,0)
    return (1-np.exp(-u*k))*np.exp(-u*l)
def save(name,x,peak=.85):
    x=x*peak/max(abs(x))
    sp.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(sr),'-ac','1','-i','-','-b:a','80k','web/sound/'+name+'.mp3'],input=x.astype('f').tobytes(),check=True)
# A seamless, diffuse bed. No discrete pitched droplets or pulsing oscillator.
clock(24)
def bed(name,x):
    n=sr*2
    fade=np.linspace(0,np.pi*.5,n)
    x[:n]=x[:n]*np.sin(fade)+x[-n:]*np.cos(fade)
    save(name,x[:-n],.61)
rain=.45*noise(170,660)+.17*noise(860,2900)+.06*noise(2600,6400)
bed('rain',rain*(.92+.052*tone(.09)))
wind=noise(38,104)*.74+noise(100,249)*.18+noise(272,480)*.058
bed('wind',wind*(.82+.12*tone(.081)+.037*tone(.19)))
bed('hymn',noise(42,62)*.6+noise(75,90)*.22+.08*noise(206,230))
clock(4)
save('engine',(.54*tone(53)+.33*tone(107)+.25*noise(50,250)+.072*noise(700,1680))*(.81+.19*tone(12)))
save('drive',.48*tone(77)+tone(154)*.25+tone(462)*.044+.19*noise(85,310)+.063*noise(780,1250))
clock(1.5)
for name,k in [('clack',1),('lever',.36),('step',.22),('hurt',.16),('tin',.85),('relay',.5),('click',.15)]:
    f={'clack':164,'lever':335,'step':96,'hurt':48,'tin':1291,'relay':490,'click':747}[name]
    m=1 if name!='step' else .1
    x=(noise(40,f+110)*.46+noise(2100,6300)*.22*m+tone(f)*.24*m+tone(f*2.37)*.31*m)*pulse(.006,18/k)
    x+=tone(43+83*np.exp(-t*36))*.45*pulse(.012,6/k)
    if name in ('clack','lever','relay','tin'):
        for a in ([.19,.43,.61,.76] if name=='tin' else [.135]):
            x+=(noise(98,f+172)*.48+tone(f*1.06)*.57*m+tone(f*1.72)*.43*m)*pulse(a,11/k)*(.88-a)
    if name=='hurt':x+=noise(38,102)*pulse(.02,3)+noise(1000,3400)*pulse(.02,14)*.28
    if name=='relay':x+=.32*tone(736)*pulse(.25,5,30)+.22*tone(982)*pulse(.41,6,30)
    save(name,x)
save('static',noise(420,5100)*(.33+pulse(.01,14)+pulse(.56,40))*pulse(.004,2))
clock(2)
save('breath',(noise(120,860)*.4+noise(1200,3150)*.13+tone(121+29*tone(1.5)+13*tone(17))*.18)*(pulse(.02,4,6)+pulse(.75,3,9))+.6*tone(51)*(pulse(.14,18)+pulse(.35,15)))
# Derive dropouts and radio bandwidth from local master files.
local_recordings = sorted(Path('recordings').glob('vale?.mp3')) if '--local-recordings' in argv else []
for i,path in enumerate(local_recordings):
    data=sp.check_output(['ffmpeg','-loglevel','error','-i',str(path),'-af','highpass=f=365,lowpass=f=2900,acompressor=threshold=0.04:ratio=5:makeup=3','-ar',str(sr),'-ac','1','-f','f32le','-'])
    a=np.frombuffer(data,dtype='f')
    clock(len(a)/sr)
    save('vale'+str(i),np.tanh(a*2)+noise(460,3200)*(.019+.07*pulse(.08,7)))
if '--local-recordings' in argv:
    for path in Path('recordings').glob('sfx*'):
        sp.run(['ffmpeg','-y','-loglevel','error','-i',str(path),'-af','loudnorm=I=-14:TP=-1.5:LRA=11','-ar','32000','-b:a','96k','web/sound/cantor.mp3'],check=True)
# Seamlessly tiling procedural texture for rust, mist, water and letterpress distress
def field(weights):
    a=np.zeros((512,512))
    for scale,weight in enumerate(weights):
        x=gaussian_filter(rng.normal(size=a.shape),.4*2**scale,mode='wrap')
        a+=x/x.std()*weight
    return np.clip(126+43*a/a.std(),0,255).astype(np.uint8)
rgb=np.stack([field([1,.6,.6,.4,.5,.5]),field([.25,.36,.6,.75,1,1]),field([0,.04,.1,.21,.45,.77,1,1])],axis=-1)
Image.fromarray(rgb).save('game/decay.webp',quality=92)
alpha=np.clip(255-np.maximum(rgb[:,:,0].astype(float)-165,0)*2.4-np.maximum(rgb[:,:,1].astype(float)-190,0)*1.75,0,255)
im=Image.new('RGBA',(512,512),'white')
im.putalpha(Image.fromarray(alpha.astype('uint8')))
im.save('web/wear.webp')
# West Bank. A breaker closes, a motor engages and the four drums latch.
clock(5.35)
air=noise(520,3900)
motor=tone(45+20*pulse(.18,.8,4)+16*pulse(1.7,.57,2))
signal=.31*noise(25,88)*pulse(.075,.7,22)+.09*air*pulse(.21,2,6)
signal+=(.22*motor+.08*noise(122,328))*pulse(.18,.58,9)
for start in [.08,.16,1.04,1.35,1.66,1.97]:
    signal+=(.76*noise(70,365)+.27*air)*pulse(start,24)
    signal+=noise(27,129)*pulse(start+.027,12)*.59
for i in range(6):
    at=.31+i*.17
    signal+=(noise(1200,6200)+noise(160,600))*pulse(at,54)*.26
for i in range(4):
    at=1.04+i*.31
    for j in range(8):
        signal+=air*pulse(at+.044*j,88)*.23
    signal+=noise(201,1600)*pulse(at+.39,27)*.31
signal+=noise(37,158)*pulse(2.43,3.1,38)*.7+air*pulse(2.49,2.68,6)*.12
save('interlock',signal)
# Station combat. Short, synthetic bursts, impacts, fabric and case latches.
clock(1.28)
x=(.55*noise(250,6100)+.35*noise(44,230))*pulse(.008,18)
x+=.67*tone(52+142*np.exp(-t*26))*pulse(.01,10)
x+=.21*noise(100,1600)*(pulse(.125,8)+.62*pulse(.3,6)+.29*pulse(.51,6))
save('report',np.tanh(2.6*x))
save('cut',noise(146,930)*pulse(.01,15,29)+noise(970,5400)*.28*pulse(.08,22,48)+.08*tone(2250-300*t)*pulse(.04,10))
save('crack',noise(210,3800)*pulse(.01,23)+noise(40,240)*.83*pulse(.01,9)+.28*noise(900,6900)*pulse(.15,7))
save('thud',(noise(53,480)+.8*tone(100-42*t))*pulse(.012,16))
save('seal',noise(1500,7000)*pulse(.025,8,25)*.62+tone(689)*pulse(.087,23))
save('slide',(noise(225,2900)+.48*tone(330))*(pulse(.01,27)+pulse(.14,28)*.66))
save('mend',tone(490)*pulse(.01,6,34)+tone(737)*pulse(.14,5,31)+.2*noise(800,4400)*pulse(.06,9))
save('snarl',np.tanh((tone(102+35*tone(2)+16*tone(19))+.57*noise(129,980))*pulse(.02,6,23)*2.1))

clock(2.6)
save('warden',np.tanh((.63*noise(49,191)+.14*noise(728,1710)+tone(89-36*t+7*tone(3.22))*.75)*pulse(.06,2.7,12)*3.)+.25*noise(57,280)*pulse(.29,2.1,5))

# Archive lock. Digit ratchets, rails and the drawer reaching its stop.
rng=np.random.default_rng(147)
clock(.34)
save('ratchet',(noise(1900,5300)*.42+noise(150,910))*pulse(.01,49)+noise(120,485)*pulse(.066,37)*.68)
clock(1.38)
save('drawer',noise(91,210)*pulse(.012,6,23)+noise(620,1400)*.52*pulse(.082,4,6)+noise(45,260)*.76*pulse(.53,15))
clock(1.74)
save('canvas',noise(79,510)*pulse(.021,3.51,6)+noise(780,1700)*.32*pulse(.08,2.7,6)+noise(190,450)*.53*pulse(.51,3.3,13))
clock(1.91)
save('stretcher',noise(56,160)*pulse(.04,3.37,16)+noise(520,1300)*.24*pulse(.12,2.58,7)+noise(290,730)*.48*pulse(.61,24))
clock(.37)
save('switcher',(noise(300,750)+.36*noise(1300,3600))*(pulse(.01,44)+pulse(.074,38)*.52),.75)
clock(3.75)
drone=48+tone(.54)*11+tone(4.6)*2+13*pulse(.07,1.4,6)
save('matriarch',(tone(drone)+tone(2.025*drone)+noise(84,160)*.92+noise(390,880)*.57)*pulse(.02,1.41,4)+noise(30,72)*pulse(.66,1.7,7))
clock(1.45)
save('warning',(tone(82+76*t)+.49*tone(165+162*t)+.71*noise(144,360))*pulse(.012,4,12)+noise(340,960)*pulse(.43,5,8))
clock(2.31)
save('collapse',(noise(32,132)+.46*noise(190,520))*pulse(.01,2.86,62)+noise(760,2600)*pulse(.18,2.96,12)*.36+tone(60-19*t)*pulse(.032,2.48,13))

# Service wings. One-shot cues: bowed metal, a wet casing splitting and air through gills.
rng=np.random.default_rng(6739)
clock(2.1)
save('hiss',(noise(1150,4600)*.29+noise(330,775)+tone(234+tone(4.8)*23+32*t)*.14)*pulse(.022,3.54,15),.69)
clock(2.5)
save('rake',(noise(85,260)+.43*noise(610,1230)+tone(102-18*t)*.62)*pulse(.026,2.15,7)+noise(1180,2530)*pulse(.38,5,16)*.29,.73)
clock(1.72)
save('split',sum((noise(60,250)+noise(1060,3400)*.41)*pulse(.025+i*.057+rng.uniform(0,.043),18) for i in range(7))+noise(56,176)*pulse(.07,3.4,31),.81)
clock(1.48)
save('skitter',sum((noise(170,580)+.44*noise(1210,3600))*pulse(a,28,202) for a in [.07,.218,.29,.76,.817]),.54)

# Wake cue and Choir. Short, dry transients leave space for footsteps.
rng=np.random.default_rng(9217)
clock(1.37)
rind=noise(176,920)*.52+noise(1250,3690)*.24
pops=sum(pulse(t0,51) for t0 in rng.uniform(.014,1.,31))
save('tear',rind*pops*.56+(noise(107,315)+tone(122-70*t+.02*tone(7)))*np.sin(t*np.pi/1.37)**3*.72+noise(57,149)*pulse(.84,9))
clock(.32)
save('choir',noise(63,458)*pulse(.002,26)+.43*noise(1270,5400)*pulse(.002,54)+tone(57+418*np.exp(-55*t))*pulse(.003,24)+.28*tone(916-224*t)*pulse(.046,33),.74)
