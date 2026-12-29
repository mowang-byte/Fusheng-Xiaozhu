"""Original V1.3 nature ambience. No external recordings or melodies.
Uses prior original helper functions, but independent seed and event profiles.
Creates only the two new WAVs; does not overwrite earlier assets.
"""
import numpy as np
import make_v11_audio as base

base.rng=np.random.default_rng(130728)

def tea_terrace(d):
    t=base.tm(d)
    # Low soft hillside air, faint leaves brushed by intermittent breezes,
    # each side independently filtered to preserve a broad stereo image.
    air=base.stereo_noise(d,90,850)*.020
    leaves=base.stereo_noise(d,750,4300)*.009
    gust=.58+.25*np.sin(t*2*np.pi/6.6+.3)+.12*np.sin(t*2*np.pi/2.91)
    out=air+leaves*gust[:,None]
    for k,at in enumerate([1.6,6.4,11.9,16.65]):
        w=1.1 if k%2==0 else .85
        tt=base.tm(w)
        whisk=base.noise(w,1150,5500)*base.smooth(tt,w,.20,.35)*.024
        base.add(out,whisk,at,(-.65 if k%2==0 else .72))
    # Three scattered brief nonmusical bird calls, distinct from home birds.
    for at,pan,f0,f1 in [(3.5,-.72,2600,1980),(10.2,.60,2020,2970),(18.4,-.28,2780,2290)]:
        base.add(out,base.bird_chirp(f0,f1,.17)*.016,at,pan)
        base.add(out,base.bird_chirp(f1*.92,f0*.9,.10)*.012,at+.26,pan)
    return out

def creek_run(d):
    t=base.tm(d)
    # Small brook: continuous water noise is lighter than the shrine's river,
    # with quiet irregular bubbles around different points of the stream bed.
    soft=base.stereo_noise(d,160,1450)*.020
    flow=base.stereo_noise(d,530,5200)*.017
    out=(soft+flow)*(.84+.10*np.sin(2*np.pi*t/4.4)+.05*np.sin(2*np.pi*t/1.63))[:,None]
    for at in np.arange(.37,d-.28,.48):
        at+=base.rng.uniform(-.15,.15)
        dur=base.rng.uniform(.075,.21)
        tt=base.tm(dur)
        f=base.rng.uniform(430,1210)
        bubble=(np.sin(2*np.pi*(f*tt+580*tt**2))+.21*base.noise(dur,970,3900))
        bubble*=base.smooth(tt,dur,.006,.04)*np.exp(-tt*21)*base.rng.uniform(.013,.026)
        base.add(out,bubble,at,base.rng.uniform(-.85,.85))
    return out

if __name__=='__main__':
    for label,fn in [('tea_terrace',tea_terrace),('creek_run',creek_run)]:
        a=base.seamless(fn)
        base.writewav(base.ROOT/f'amb_{label}.wav',a)
        print(label,a.shape,float(np.max(np.abs(a))),20*np.log10(np.sqrt(np.mean(a*a))),float(np.max(np.abs(a[0]-a[-1]))))
