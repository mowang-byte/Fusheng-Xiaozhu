"""Original procedural environmental loops and feedback cues for Fusheng V1.1.
All sound is synthesized from mathematical functions/noise; no recordings/samples.
Requires NumPy + SciPy. Original V1.0 music/five cues are not modified.
"""
from pathlib import Path
import wave
import numpy as np
from scipy.signal import butter,sosfilt
ROOT=Path(__file__).resolve().parents[1]/'assets'/'audio'
SR=24000
DUR=20.0
OVER=.65
rng=np.random.default_rng(110128)
def tm(d):return np.arange(round(d*SR))/SR
def smooth(t,d,a=.025,r=.06):
    return np.sin(np.pi/2*np.minimum(t/a,1))**2*np.sin(np.pi/2*np.minimum(np.maximum(d-t,0)/r,1))**2
def noise(d,lo,hi,order=2):
    t=tm(d)
    n=sosfilt(butter(order,[lo,hi],btype='bandpass',fs=SR,output='sos'),rng.standard_normal(len(t)))
    return n/(np.std(n)+1e-9)
def normalize(x,db):
    return x*(10**(db/20)/max(np.max(np.abs(x)),1e-9))
def writewav(path,x):
    assert np.all(np.isfinite(x))
    pcm=(np.clip(x,-1,1)*32767).astype('<i2')
    with wave.open(str(path),'wb') as f:
        f.setnchannels(2 if pcm.ndim==2 else 1);f.setsampwidth(2);f.setframerate(SR);f.writeframes(pcm.tobytes())
def add(dst,x,at,pan=0):
    off=round(at*SR);n=min(len(x),len(dst)-off)
    if n<=0:return
    angle=(pan+1)*np.pi/4
    dst[off:off+n,0]+=x[:n]*np.cos(angle)
    dst[off:off+n,1]+=x[:n]*np.sin(angle)
def stereo_noise(d,lo,hi):
    return np.stack([noise(d,lo,hi),noise(d,lo,hi)],axis=1)
def bird_chirp(f0,f1,d):
    t=tm(d)
    phase=2*np.pi*(f0*t+(f1-f0)*t*t/(2*d)+.04*np.sin(2*np.pi*13*t))
    return (np.sin(phase)+.22*np.sin(2*phase+.2)+.09*noise(d,1700,4500))*smooth(t,d,.012,.035)
def birds(d):
    t=tm(d);out=stereo_noise(d,150,1600)*.013
    out*= (.75+.15*np.sin(2*np.pi*t/6))[:,None]
    # Nonmusical short irregular synthetic birds, restrained foreground loudness.
    for at,pan,pitches in [(1.15,-.6,[(1850,2670,.10),(2500,2050,.11)]),(4.2,.5,[(2200,3100,.12),(2630,1950,.09),(2050,2540,.13)]),
                           (8.85,-.25,[(1700,2280,.12),(2300,1940,.16)]),(13.4,.65,[(2450,2850,.10),(2910,2180,.12)]),(17.05,-.4,[(1760,2470,.15),(2300,2040,.13)])]:
        elapsed=at
        for f0,f1,width in pitches:
            add(out,bird_chirp(f0,f1,width)*.037,elapsed,pan)
            elapsed+=width+.09
    return out
def rain(d):
    t=tm(d);out=stereo_noise(d,310,6400)*.032+stereo_noise(d,90,850)*.017
    out*= (.88+.11*np.sin(2*np.pi*t/5.8))[:,None]
    # Small isolated droplets against continuous soft patter, not loud thunder.
    for at in np.arange(.35,d-.25,.24):
        at+=rng.uniform(-.075,.075);tt=tm(.11);f=rng.uniform(450,1100)
        transient=(np.sin(2*np.pi*(f*tt+1000*tt*tt))+noise(.11,1200,6100)*.32)*smooth(tt,.11,.002,.045)*np.exp(-tt*32)
        add(out,transient*rng.uniform(.021,.041),at,rng.uniform(-.9,.9))
    return out
def river(d):
    t=tm(d);out=stereo_noise(d,115,1100)*.028+stereo_noise(d,480,4400)*.018
    out*= (.76+.15*np.sin(2*np.pi*t/3.2)+.07*np.sin(2*np.pi*t/1.37))[:,None]
    for at in np.arange(.6,d-.3,.65):
        tt=tm(.19);f=rng.uniform(280,730)
        bubble=np.sin(2*np.pi*(f*tt+280*tt**2))*smooth(tt,.19,.01,.07)*np.exp(-tt*13)
        add(out,bubble*.014,at,rng.uniform(-.75,.75))
    return out
def insects(d):
    t=tm(d);out=stereo_noise(d,135,1250)*.010
    # Soft cricket-like tremolo in irregular sparse pairs. No musical pitches.
    for k,at in enumerate(np.arange(.75,d-1.2,1.77)):
        at+=rng.uniform(-.18,.18);width=rng.uniform(.45,.72);tt=tm(width)
        f=rng.uniform(2800,3600)
        trill=(np.sin(2*np.pi*f*tt)+.12*np.sin(2*np.pi*(f+45)*tt))*((.5+.5*np.sin(2*np.pi*rng.uniform(18,27)*tt))**3)
        add(out,trill*smooth(tt,width,.09,.12)*.031,at,(-.65 if k%2==0 else .63))
    return out
def forest(d,winter=False):
    t=tm(d)
    out=(stereo_noise(d,90,720)*.025+stereo_noise(d,470,2500)*.014)
    wave=.48+.31*np.sin(2*np.pi*t/7.8)+.17*np.sin(2*np.pi*t/3.7+.4)
    out*=wave[:,None]
    for k,at in enumerate([2.8,9.9,16.2]):
        width=1.8 if winter else 1.05;tt=tm(width)
        rush=noise(width,200 if winter else 900,2500 if winter else 5000)*smooth(tt,width,.30,.45)*.017
        add(out,rush,at,(-.7 if k%2==0 else .7))
    return out
def summer(d):
    # mixed sparse insect chirrs and warm low outdoor air, different from evening
    t=tm(d);out=stereo_noise(d,140,1900)*.017
    for k,at in enumerate([1.7,5.3,9.4,14.0,18.1]):
        tt=tm(.5);f=rng.uniform(2400,3000)
        chirr=(np.sin(2*np.pi*f*tt)+.25*np.sin(2*np.pi*(f+77)*tt))*((.5+.5*np.sin(2*np.pi*22*tt))**2)
        add(out,chirr*smooth(tt,.5,.07,.14)*.023,at,(-.45 if k%2==0 else .55))
    return out
def seamless(fn):
    a=fn(DUR+OVER);n=round(DUR*SR);h=round(OVER*SR)
    q=a[:n].copy();t=np.linspace(0,1,h)
    # Tail continues into next start. Raised cosine makes seam equivalent
    # to adjacent source samples, not a dropout or cross-fade to silence.
    blend=(.5-.5*np.cos(np.pi*t))[:,None]
    q[:h]=a[n:n+h]*(1-blend)+a[:h]*blend
    # Constrain actual digital boundary with a short tapered correction.
    correction=q[-1]-q[0];k=round(.008*SR)
    q[:k]+=correction*(.5+.5*np.cos(np.pi*np.linspace(0,1,k)))[:,None]
    return normalize(q,-18.0)
def impact(d,f,decay=20):
    t=tm(d)
    return (np.sin(2*np.pi*f*t)*np.exp(-t*decay)+.26*np.sin(2*np.pi*f*2.3*t)*np.exp(-t*(decay+13)))*smooth(t,d,.004,.035)
def step(kind):
    d=.15;t=tm(d)
    if kind=="wood":y=.33*impact(d,155,30)+.09*noise(d,420,2500)*np.exp(-t*37)
    elif kind=="stone":y=.18*impact(d,280,35)+.12*noise(d,1500,6800)*np.exp(-t*48)
    else:y=.11*noise(d,210,2100)*np.exp(-t*27)+.085*impact(d,105,37)
    return normalize(y*smooth(t,d,.006,.037),-19.0)
def tool():
    d=.25;t=tm(d);y=.15*noise(d,360,2800)*np.exp(-t*16)+.35*impact(d,180,25)
    return normalize(y*smooth(t,d,.008,.06),-13.0)
def build():
    d=.38;y=np.zeros(round(d*SR))
    for at,f,v in [(0.0,250,.8),(.135,360,.55)]:
        a=impact(.19,f,27)*v;i=round(at*SR);y[i:i+len(a)]+=a
    return normalize(y*smooth(tm(d),d,.004,.045),-12.5)
def reward():
    d=.72;y=np.zeros(round(d*SR))
    for at,f,v in [(0.0,493.88,.66),(.16,659.26,.47),(.32,587.33,.32)]:
        tt=tm(.38);a=(np.sin(2*np.pi*f*tt)+.15*np.sin(2*np.pi*2.04*f*tt))*np.exp(-tt*8)*smooth(tt,.38,.006,.08)*v
        i=round(at*SR);y[i:i+len(a)]+=a
    return normalize(y*smooth(tm(d),d,.007,.08),-12.5)
if __name__=='__main__':
    ROOT.mkdir(parents=True,exist_ok=True)
    for n,fn in [('birds',birds),('rain',rain),('river',river),('night_insects',insects),('forest_wind',forest),('winter_wind',lambda d:forest(d,True)),('summer_field',summer)]:
        writewav(ROOT/f'amb_{n}.wav',seamless(fn))
    for n,fn in [('step_ground',lambda:step('ground')),('step_wood',lambda:step('wood')),('step_stone',lambda:step('stone')),('tool',tool),('build',build),('reward',reward)]:
        writewav(ROOT/f'{n}.wav',fn())
    print('7 original 20s ambient stereo loops, 6 original one-shot actions.')
