"""Original, fully procedural audio for Fusheng V1.0. No recordings/samples.
Requires NumPy, SciPy, ffmpeg. Rebuild from checked-in original note/event design.
"""
from pathlib import Path
import math, subprocess, wave, tempfile, json
import numpy as np
from scipy.signal import butter, sosfilt
ROOT=Path(__file__).resolve().parents[1]/'assets'/'audio'
SR=44100
DURATION=54.0
rng=np.random.default_rng(419061)
def time(d):return np.arange(round(d*SR),dtype=np.float64)/SR
def hz(note):return 440*2**((note-69)/12)
def smooth(t,d,a=.014,r=.20):
    return np.sin(np.pi/2*np.minimum(t/max(a,.0001),1))**2 * np.sin(np.pi/2*np.minimum(np.maximum(d-t,0)/max(r,.0001),1))**2
def low_noise(t,lo=350,hi=2800):
    n=rng.standard_normal(len(t))
    sos=butter(2,[lo,hi],btype='bandpass',fs=SR,output='sos')
    y=sosfilt(sos,n)
    return y/(np.std(y)+1e-9)
def pluck(note,d=2.8,vel=1):
    t=time(d);f=hz(note)
    # Additive decaying string modes, soft attack and slight transient pitch settling.
    y=np.zeros_like(t)
    phase=2*np.pi*f*t+0.18*(1-np.exp(-t*17))
    for k,amp,tau in [(1,1.0,1.12),(2,.32,.63),(3,.17,.40),(4,.105,.28),(5,.049,.17),(7,.022,.12),(9,.011,.08)]:
        y+=amp*np.sin(phase*k+0.004*k*k*2*np.pi*f*t)*np.exp(-t/tau)
    y+=.025*low_noise(t,900,5600)*np.exp(-t/.032)
    return vel*y*smooth(t,d,.011,.38)*.18
def flute(note,d,vel=1):
    t=time(d);f=hz(note)
    # Breath-led mostly sine tone with restrained vibrato, delayed onset.
    freq=f*(1+.0009*np.sin(2*np.pi*4.1*t)*(1-np.exp(-t*2))-.005*np.exp(-t*6))
    ph=2*np.pi*np.cumsum(freq)/SR
    tone=np.sin(ph)+.18*np.sin(2*ph+.3)+.047*np.sin(3*ph+.8)+.012*np.sin(4*ph)
    air=low_noise(t,850,4200)*.054
    env=smooth(t,d,.24,.42)*(0.7+.3*np.sin(np.pi*t/d)**2)
    return (tone+air)*env*.13*vel
def warm(note,d,vel=1):
    t=time(d);f=hz(note)
    env=smooth(t,d,0.62,.8)*(0.85+.15*np.sin(np.pi*t/d))
    return (np.sin(2*np.pi*f*t)+.13*np.sin(4*np.pi*f*t+.15))*env*.06*vel
def bell(note,d=.9,vel=1):
    t=time(d);f=hz(note)
    return vel*(np.sin(2*np.pi*f*t)*np.exp(-t*6)+.29*np.sin(2*np.pi*f*2.01*t)*np.exp(-t*10)+.16*np.sin(2*np.pi*f*3.06*t)*np.exp(-t*20))*smooth(t,d,.004,.1)*.22
def wood(d=.17,vel=1,f=310):
    t=time(d)
    return (np.sin(2*np.pi*f*t)*np.exp(-t*24)+.24*np.sin(2*np.pi*f*2.44*t)*np.exp(-t*45)+.08*low_noise(t,500,6000)*np.exp(-t*70))*smooth(t,d,.002,.05)*vel*.22
def add(dst,mono,start,pan=0):
    i=round(start*SR);count=min(len(mono),len(dst)-i)
    if count<=0:return
    # equal power pan; no unintended stereo phase discontinuity
    theta=(pan+1)*np.pi/4
    dst[i:i+count,0]+=mono[:count]*np.cos(theta)
    dst[i:i+count,1]+=mono[:count]*np.sin(theta)
def room(mix):
    # deterministic discrete early reflections; algorithmic, no impulse response samples.
    out=mix.copy()
    for delay,gain,flip in [(.073,.105,True),(.147,.084,False),(.241,.060,True),(.367,.042,False),(.557,.032,True),(.803,.020,False),(1.13,.013,True),(1.57,.008,False)]:
        n=int(delay*SR)
        source=mix[:-n,::-1] if flip else mix[:-n]
        out[n:]+=source*gain
    return out
def normalize(x,target_db):
    peak=np.max(np.abs(x))
    return x*(10**(target_db/20)/max(peak,1e-9))
def writewav(path,x):
    s=(np.clip(x,-1,1)*32767).astype('<i2')
    with wave.open(str(path),'wb') as w:
        w.setnchannels(2 if s.ndim==2 else 1);w.setsampwidth(2);w.setframerate(SR);w.writeframes(s.tobytes())
def music():
    mix=np.zeros((round(DURATION*SR),2),dtype=np.float64)
    # Original motif in D pentatonic colours: wandering notes, balanced pauses,
    # no repeated four-bar hook; warm open fifths and delayed breath responses.
    notes=[
       (.9, 62,.69),(2.85,69,.51),(5.4,76,.55),(8.35,71,.51),
       (10.75,66,.50),(13.65,69,.54),(16.10,64,.47),
       (20.15,69,.61),(21.9,78,.40),(25.1,76,.52),(28.20,71,.58),(31.3,66,.50),
       (35.4,64,.55),(36.65,69,.60),(39.55,74,.55),(42.40,71,.51),
       (45.70,64,.45),(48.60,62,.53),(50.5,69,.37)
    ]
    for idx,(at,n,v) in enumerate(notes):
        add(mix,pluck(n,2.5+(.3 if idx%3==0 else 0),v),at,-.32+.12*(idx%3))
    # Alternate low accompaniment, spacious chord colours, avoid busy ostinato.
    for at,n,d,v in [(1.05,50,4.8,.55),(10.25,47,4.1,.45),(15.0,57,3.8,.38),
                     (20.35,50,5.0,.5),(27.2,54,4.4,.46),(34.8,52,4.3,.44),
                     (41.85,47,4.7,.48),(48.0,50,3.5,.45)]:
        add(mix,warm(n,d,v),at,.12)
    for at,n,d,v in [(4.65,69,1.9,.46),(7.2,71,1.6,.39),(12.15,74,2.15,.44),
                     (17.4,66,1.65,.37),(23.01,76,1.9,.49),(26.1,71,1.6,.42),
                     (31.99,69,1.8,.35),(38.2,66,1.9,.41),(43.7,74,1.55,.49),(46.75,69,1.8,.4)]:
        add(mix,flute(n,d,v),at,.29)
    for at,n in [(2.5,55),(14.9,57),(27.65,55),(40.7,54),(49.2,50)]:
        add(mix,wood(.22,.11,hz(n)),at,.06)
    out=room(mix)
    t=time(DURATION)
    # Soft floor air, deterministic and periodic, with silence at seam.
    ambient=low_noise(t,750,1900)*.00065
    out[:,0]+=ambient;out[:,1]+=np.roll(ambient,113)*.94
    out*=smooth(t,DURATION,.65,2.2)[:,None]
    # Quiet source with no clipping; game has independent Music bus.
    return normalize(out,-13.0)
def make_effect(name):
    d={'water':.58,'harvest':.40,'coin':.60,'confirm':.22,'reject':.24}[name]
    y=np.zeros(round(d*SR))
    def ins(x,at):
        i=round(at*SR);n=min(len(x),len(y)-i);y[i:i+n]+=x[:n]
    if name=='water':
        t=time(d);env=smooth(t,d,.014,.15)*(np.exp(-t*2.0))
        y+=low_noise(t,480,6500)*env*.06
        for at,f in [(0.02,310),(.08,500),(.16,420),(.23,610),(.31,460)]:
            tt=time(.18);phase=2*np.pi*(f*tt+180*tt*tt)
            ins(.14*np.sin(phase)*np.exp(-tt*17)*smooth(tt,.18,.004,.05),at)
    elif name=='harvest':
        t=time(.28);ins(low_noise(t,650,5100)*smooth(t,.28,.008,.08)*np.exp(-t*7)*.03,0)
        ins(pluck(69,.26,.56),.04);ins(pluck(76,.22,.36),.15)
    elif name=='coin':
        ins(bell(76,.4,.47),0);ins(bell(81,.42,.38),.09);ins(bell(78,.37,.24),.21)
    elif name=='confirm':
        ins(wood(.115,.38,650),0);ins(bell(78,.15,.25),.06)
    elif name=='reject':
        ins(wood(.18,.34,300),0);ins(wood(.14,.2,230),.075)
    y*=smooth(time(d),d,.003,.065)
    return normalize(y,-11.0)
if __name__=='__main__':
    ROOT.mkdir(parents=True,exist_ok=True)
    loop=music()
    with tempfile.TemporaryDirectory() as tmp:
        w=Path(tmp)/'orig.wav'
        writewav(w,loop)
        subprocess.run(['ffmpeg','-v','error','-y','-i',str(w),'-ar','24000','-c:a','pcm_s16le',str(ROOT/'pastoral_loop.wav')],check=True)
    for cue in ['water','harvest','coin','confirm','reject']:writewav(ROOT/f'{cue}.wav',make_effect(cue))
    print('original pastoral loop 54.0s + five procedural one-shots created at 44100 Hz')
