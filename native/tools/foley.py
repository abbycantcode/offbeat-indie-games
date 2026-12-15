"""Offline pipe organ, hydrophone calls, regulator and current loops."""
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.io import wavfile
from scipy.ndimage import map_coordinates
rng=np.random.default_rng(511)
R=32000
pi=np.pi
s=np.sin
def band(t,lo,hi):
    data=sosfilt(butter(3,[lo,hi],fs=R,btype="bandpass",output="sos"),rng.normal(size=t.shape))
    return data/(data.std()+1e-9)
def wave(t,f):
    return s(2*pi*np.cumsum(t*0+f)/R)
def time(n):return np.arange(int(n*R))/R
def save(name,y,gain=.66):
    t=time(len(y)/R)
    y=y*np.minimum(1,np.minimum(t,t[-1]-t)*170)
    y=(y*gain*32767/(np.max(abs(y))+1e-9)).astype('int16')
    wavfile.write('.cache/audio.wav',R,y)
    subprocess.run(['ffmpeg','-loglevel','error','-y','-i','.cache/audio.wav','-q:a','5','game/media/'+name+'.ogg'],check=True)
def pipe(t,f):
    env=(1-np.exp(-t*13))*np.exp(-t*1.28)
    reeds=sum(wave(t,(f+1.14*s(t*17))*r)*a for r,a in [(1,1),(2,.28),(3,.19),(4,.055)])
    return env*(reeds+.044*band(t,610,2800))
t=time(2.3)
lock=(wave(t,57+111*np.exp(-t*34))+.35*band(t,61,411))*np.exp(-t*6.8)
air=band(t,270,1540)*.34*(1-np.exp(-t*16))*np.exp(-t*2.85)
save('pressure',lock+air+np.roll(lock,int(R*.32))*.56)
for i,f in enumerate((255,307,383)):save('note'+str(i),pipe(t,f))
t=time(2.8)
save('ping',wave(t,880+510*np.exp(-t*42))*np.exp(-t*2.4)+.36*wave(t,1319)*np.exp(-t*3))
save('whale',sum(wave(t,(155+87*s(.91*t)+5*s(t*7)+34*np.exp(-t*8))*k)*a for k,a in [(1,1),(2,.3),(3,.14)])*s(t*pi/2.8)**2)
save('roar',(.27*band(t,110,350)+wave(t,75+15*s(t*13)+23*t)+.5*wave(t,132+11*s(t*14)))*s(pi*t/2.8)**2)
save('crush',(.5*band(t,55,520)+wave(t,150*np.exp(-t*3)+26))*np.exp(-t*2.6))
t=time(1.4)
save('beam',(wave(t,2100*np.exp(-t*26)+105)+band(t,145,1395)*.49)*np.exp(-t*6)+wave(t,700)*.16*np.exp(-t*3))
save('tick',(wave(t,455+282*np.exp(-t*56))+.42*band(t,610,2600))*np.exp(-t*36),.36)
save('knock',sum(np.roll((wave(t,159)+band(t,70,422)*.5)*np.exp(-t*23),int(q*R)) for q in [.02,.32]))
def bubbles(t,n):
    x=0*t
    for i in range(n):
        pos=rng.integers(0,len(t)-int(R*.17))
        a=t[:int(R*.17)]
        x[pos:pos+len(a)]+=wave(a,rng.uniform(270,1590)*(1+3*a))*s(np.minimum(a*115,pi/2))*np.exp(-a*34)*rng.uniform(.2,.95)
    return x
t=time(5)
save('breath',band(t,240,910)*.47*np.exp(-((t-1.2)/.67)**2)+(bubbles(t,155)+.2*band(t,200,610))*np.exp(-((t-3.3)/.72)**2))
save('vent',bubbles(t,271)+band(t,145,665)*.28)
t=time(36)
bed=band(t,40,170)*.39+band(t,170,490)*.058+band(t,780,1500)*.013+wave(t,48.5)*.112
save('sea',bed,.65)
music=0*t
for j,f in enumerate([48.5,72.75,97,145.5,194,230.7,291,388,436.5]):
    music+=wave(t,f+.3*s(t*.52+j))*(.53+.46*s(j*3+t*2*pi/36*(j%4+1)))/(1+.36*j)
for j,f in enumerate([291,436.5,388,194,230.7,218.25,145.5,291]):
    part=time(7)
    music+=.53*np.roll(np.pad(pipe(part,f)*np.minimum(1,part*1.7),(0,len(t)-len(part))),int(R*(j*4.5+.4)))
save('organ',music)
# Periodic turbulence fields for the surface and caustic projections.
grid=np.indices((512,512)) / 512
layers=[]
for i in range(3):
    field=sum(map_coordinates(rng.normal(size=(n,n)),grid*n,order=3,mode='grid-wrap')*(8/n)**.77 for n in [8,16,32,64,128,256])
    layers.append(np.clip(128+field*45,0,255))
np.stack(layers,axis=2).astype('uint8').tofile('.cache/field.rgb')
