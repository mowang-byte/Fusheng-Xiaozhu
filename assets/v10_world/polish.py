"""Native-pixel V1.0 polish from original V0.9 assets. Deterministic; no external image sampled."""
from pathlib import Path
from PIL import Image, ImageDraw
from random import Random
import json, math
P=Path(__file__).resolve().parent
A=P.parent
S=P/'source'
manifest={}
def save(name,im,anchor,source,where=P):
    im.save(where/(name+'.png'))
    manifest[str((where/(name+'.png')).relative_to(A))]={'size':list(im.size),'anchor':anchor,'source':source,'alpha_extrema':list(im.getchannel('A').getextrema())}
def img(n): return Image.open(S/(n+'.png')).convert('RGBA')
def color(v): return tuple(bytes.fromhex(v.lstrip('#')))
def lerp(v,w,t): return tuple(round(x+(y-x)*t) for x,y in zip(v,w))
def rect(d,box,c): d.rectangle(box,fill=c)
def line(d,pts,c,w=1): d.line(pts,fill=c,width=w)
# Low-fuss, coherent pixel clusters with fewer dark specks. Same vegetation palette,
# but light/mid texture has a tightly grouped luminance to make silhouettes stand out.
for k in range(4):
    r=Random(1000+k)
    im=Image.new('RGBA',(32,32),'#83b34b');d=ImageDraw.Draw(im)
    for _ in range(28):
        x,y=r.randrange(32),r.randrange(32);w,h=r.randint(3,8),r.randint(2,5)
        col=r.choice(['#80af47','#86b74d','#8bba50','#7daa45','#91be54'])
        d.polygon([(x,y+1),(x+1,y),(x+w-2,y),(x+w,y+1),(x+w,y+h-1),(x+w-1,y+h),(x+1,y+h),(x,y+h-1)],fill=col)
    for _ in range(8):
        x,y=r.randrange(2,30),r.randrange(3,31)
        line(d,[(x,y),(x,y-2),(x-1,y-3)],'#679943')
        if r.random()<.8:line(d,[(x+1,y-1),(x+2,y-2)],'#a3ce66')
    save('grass_'+str(k),im,'top-left','V1.0 original improved grass',A/'world')
    # Seasonal replacement and irregular semi-transparent layer.
    winter=Image.new('RGBA',(32,32),'#c9d8c5');dw=ImageDraw.Draw(winter)
    frost=Image.new('RGBA',(32,32));df=ImageDraw.Draw(frost)
    for _ in range(24):
        x,y=r.randrange(32),r.randrange(32);w,h=r.randint(3,9),r.randint(2,5)
        pts=[(x,y+1),(x+2,y),(x+w-1,y),(x+w,y+2),(x+w-1,y+h),(x+1,y+h),(x,y+h-1)]
        dw.polygon(pts,fill=r.choice(['#d6e0d0','#e2e8dc','#b8cbb7','#d1dfd0']))
        if r.random()<.55:
            df.polygon(pts,fill=(*r.choice([color('#e7eee0'),color('#d8e5dc'),color('#b9d2cc')]),r.randrange(150,230)))
    for _ in range(5):
        x,y=r.randrange(2,29),r.randrange(4,31)
        line(dw,[(x,y),(x,y-2),(x-1,y-3)],'#8caa8f');line(dw,[(x+1,y-1),(x+2,y-2)],'#f1f4e8')
    save('winter_grass_'+str(k),winter,'top-left','V1.0 original snow-covered grass')
    save('winter_frost_'+str(k),frost,'top-left','V1.0 original irregular frost clusters')
# River has gentle static water surface and seamless moving highlights (only
# animated glints change between frames). Keep existing frame count and colors.
for frame in range(4):
    im=Image.new('RGBA',(32,32),'#439ca0');d=ImageDraw.Draw(im);r=Random(233)
    for i in range(32):
        x,y=r.randrange(32),r.randrange(32);w=r.randrange(3,12)
        c=r.choice(['#3d959b','#41999c','#4aa1a5','#51a6a9','#479ea3','#389399'])
        line(d,[(x,y),(x+w,y)],c, r.choice([1,2,3]))
    for n,(x,y,w) in enumerate([(1,5,7),(17,13,6),(8,23,9),(26,29,5)]):
        y=(y+frame*2)%32
        line(d,[(x,y),(x+w,y)],'#70bfc0')
        if n%2==0: line(d,[(x+2,(y-1)%32),(x+w-2,(y-1)%32)],'#93d6cd')
    save('water_'+str(frame),im,'top-left','V1.0 original restrained ripples',A/'world')
# Preserve exact building silhouette. Reface roof with aligned rain-channel
# courses instead of isolated checkerboard tiles, richer wooden panels/window
# highlights and cool white plaster weathered near the foundation.
im=img('house');mask=im.getchannel('A');d=ImageDraw.Draw(im);r=Random(321)
roof_mask=Image.new('L',im.size);rm=ImageDraw.Draw(roof_mask)
rm.polygon([(15,11),(170,11),(187,55),(185,58),(5,58),(3,55)],fill=255)
roof=Image.new('RGBA',im.size,'#575e62');dr=ImageDraw.Draw(roof)
for col in range(26):
    for row in range(9):
        y=11+row*5
        a=round(15-row*1.2+col*(155+row*2.4)/26)
        b=round(15-(row+1)*1.2+col*(155+(row+1)*2.4)/26)
        w=round((155+row*2.4)/26)
        c=r.choice(['#687176','#626b70','#6b7477','#5e686d','#586166'])
        dr.polygon([(a,y),(a+w-1,y),(b+w,y+4),(b,y+4)],fill=c)
        line(dr,[(a,y),(a+w-1,y)],'#858b89')
        line(dr,[(a+1,y+1),(b+1,y+3)],'#7b8282')
        line(dr,[(a+w-1,y+1),(b+w-1,y+4)],'#454e54')
        line(dr,[(b,y+4),(b+w,y+4)],'#41494d')
im.paste(roof,(0,0),roof_mask);d=ImageDraw.Draw(im)
# Eaves, ridgeline and restrained weathering; existing geometry untouched.
for x in range(6,187,9):
    rect(d,(x+1,61,x+4,62),'#939494')
    rect(d,(x+1,66,x+2,68),'#b28964')
for x in range(19,170,10):
    if r.random()<.65:
        y=r.randrange(12,50)
        if roof_mask.getpixel((x,y)): line(d,[(x,y),(x+1,y)],'#a0a39b')
for x0,x1 in [(19,23),(52,60),(128,136),(163,169)]:
    for _ in range(9):
        x=r.randint(x0,x1);y=r.randint(77,125)
        v=im.getpixel((x,y))
        if v[0]>165 and v[1]>140 and v[2]>100:
            im.putpixel((x,y),(*lerp(v[:3],color('#ece6d3'),.5),v[3]))
for x in [15,64,124,173]:
    for y in range(78,126,9):
        if r.random()<.7: line(d,[(x,y),(x,y+2)],'#b68760')
im.putalpha(mask)
save('house',im,'bottom-center','V0.9 original house revised roof courses and trim, source/house.png',A/'world')
# Blossom and bamboo preserve exact alpha and anchor, calm tiny high-contrast
# flecks and shade crown vertically for spatial separability.
for name in ['peach_tree','bamboo']:
    im=img(name)
    for y in range(im.height):
        for x in range(im.width):
            R,G,B,a=im.getpixel((x,y))
            if a!=255: continue
            if name=='peach_tree' and R>B>G and R>135 and B>90 and y<78:
                center=color('#dea0b3') if y<35 else color('#bd6c8d')
                t=.20 if R<210 else .28
                im.putpixel((x,y),(*lerp((R,G,B),center,t),a))
            if name=='bamboo' and G>R and G>B:
                target=color('#688f47') if G<150 else color('#91b263')
                im.putpixel((x,y),(*lerp((R,G,B),target,.24),a))
    save(name,im,'bottom-center','V0.9 original vegetation color refinement, source/'+name+'.png',A/'world')
# Seven map icons are independently derived from the existing ORIGINAL props,
# each with silhouette framing, no map bitmap. Use tightly cropped source
# and nearest sampling for sharp small forms.
for name,source in [('home','world/house.png'),('village','v03_world/village_shop.png'),('forest','v04_world/forest_pine.png'),('yard','v05_world/build_coop.png'),('shop','v06_world/shop_counter.png'),('estate','v08_world/estate_hall_3.png'),('shrine','v09_world/shrine_hall.png')]:
    art=Image.open(A/source).convert('RGBA'); art=art.crop(art.getbbox())
    art.thumbnail((28,27),Image.Resampling.NEAREST)
    im=Image.new('RGBA',(32,32));d=ImageDraw.Draw(im)
    d.ellipse((3,24,28,29),fill=(73,87,65,130))
    im.alpha_composite(art,((32-art.width)//2,28-art.height))
    save(name,im,'center','Original independently generated '+source,A/'v10_ui')
(P/'manifest.json').write_text(json.dumps({'origin':'Original Fusheng V1.0 pixel polish, no external or reference-sampling assets','sprite_records':manifest},ensure_ascii=False,indent=2))
