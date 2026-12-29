"""Original garden basin ambience and single visitor bell; no recordings.
Reuses our established V1.1 noise/loop helpers, writes new files only.
"""
import numpy as np
import make_v11_audio as base
base.rng=np.random.default_rng(140711)

def garden_basin(d):
    t=base.tm(d)
    # Open-air, still-water garden ambience: broad whisper of leaves and
    # tiny, infrequent ripple sounds rather than a loud artificial fountain.
    out=base.stereo_noise(d,120,1700)*.018
    out*= (.81+.12*np.sin(2*np.pi*t/7.4))[:,None]
    for i,at in enumerate([.9,3.7,7.4,10.8,14.9,17.7]):
        tt=base.tm(.35); f=base.rng.uniform(340,620)
        x=(np.sin(2*np.pi*(f*tt+310*tt**2))+.31*base.noise(.35,650,3200))*base.smooth(tt,.35,.014,.08)*np.exp(-tt*16)
        base.add(out,x*.017,at,(-.3 if i%2==0 else .4))
    return out

def visitor_bell():
    # An original single struck ceramic resonance with inharmonic partials,
    # no sequence of notes or quotation.
    t=base.tm(.82)
    y=np.zeros_like(t)
    for f,a,decay in [(703,.64,4.7),(1327,.28,7.4),(2099,.12,10.5),(2864,.08,16)]:
        y+=a*np.sin(2*np.pi*f*t)*np.exp(-t*decay)
    y+=.018*base.noise(.82,1200,5000)*np.exp(-t*70)
    return base.normalize(y*base.smooth(t,.82,.004,.08),-18)

if __name__=='__main__':
    base.writewav(base.ROOT/'amb_garden_basin.wav',base.seamless(garden_basin))
    base.writewav(base.ROOT/'visitor_bell.wav',visitor_bell())
    print('original garden basin loop, ceramic arrival bell')
