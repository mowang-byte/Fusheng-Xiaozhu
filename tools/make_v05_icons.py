"""Native pixel art for V0.5 chick animations, material icons, and construction catalogue.
Build icons derived from original project world objects when present, not the A concept image.
"""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]/'assets'
O='#47302b';D='#9a5c2a';M='#df9f36';HI='#ffe186';L='#f4bd50';Y='#f4cd62';W='#fff0bf'
def img(w,h=None):return Image.new('RGBA',(w,h or w))
def p(a,pts,c,edge=None):ImageDraw.Draw(a).polygon(pts,fill=c,outline=edge)
def r(a,b,c,edge=None):ImageDraw.Draw(a).rectangle(b,fill=c,outline=edge)
def e(a,b,c,edge=None):ImageDraw.Draw(a).ellipse(b,fill=c,outline=edge)
def l(a,pts,c,w=1):ImageDraw.Draw(a).line(pts,fill=c,width=w)
def chick(frame):
 a=img(32);e(a,(4,26,27,30),(51,38,25,52))
 # petite feet; same anchor regardless of blink
 for x in (12,19):
  l(a,[(x,23),(x,27),(x+3,29)],O,3)
  l(a,[(x,24),(x,27),(x+2,28)],'#dba257',1)
 # fluff silhouette, stubby wings, tiny tail
 p(a,[(4,19),(5,16),(3,13),(7,13),(10,16),(14,13),(21,13),(25,16),(27,21),(25,25),(21,27),(11,27),(6,24)],M,O)
 p(a,[(6,19),(7,16),(11,17),(15,14),(20,15),(24,17),(25,21),(24,24),(20,26),(12,26),(7,23)],L)
 p(a,[(8,17),(14,15),(19,16),(21,20),(18,22),(11,23),(8,21)],HI)
 p(a,[(10,18),(14,17),(19,20),(18,23),(14,24),(10,22)],Y,'#d19a3a')
 l(a,[(11,19),(14,19),(16,21)],'#ffebad')
 l(a,[(9,24),(12,25),(20,25),(24,22)],M)
 # cheeky round head with fluff spikes
 p(a,[(13,14),(11,10),(12,7),(15,5),(15,3),(18,5),(20,3),(22,6),(25,8),(27,13),(26,17),(23,19),(17,19),(13,17)],M,O)
 p(a,[(14,13),(13,10),(14,8),(17,6),(18,5),(20,6),(21,5),(23,7),(25,9),(25,13),(24,16),(21,18),(17,18),(14,16)],L)
 p(a,[(14,10),(16,7),(20,7),(23,8),(24,10),(22,12),(19,11),(17,13),(15,13)],HI)
 if not frame:r(a,(22,11,23,13),O);r(a,(22,11,22,11),W)
 else:l(a,[(21,12),(24,12)],O)
 r(a,(18,14,20,15),'#ec9b69')
 p(a,[(24,13),(28,14),(25,17),(24,16)],'#d78435',O)
 r(a,(25,14,25,14),'#ffe091')
 return a
def feed():
 a=img(32)
 # grain-filled open wooden scoop and visible spill
 p(a,[(3,21),(8,12),(16,8),(26,10),(29,15),(27,23),(20,27),(9,27),(4,25)],'#a86f3b',O)
 p(a,[(6,21),(10,14),(17,11),(25,12),(27,16),(25,22),(20,25),(10,25)],'#ca9149')
 p(a,[(6,22),(10,23),(20,23),(25,20),(25,23),(20,26),(9,26)],'#895b36')
 e(a,(8,9,27,19),'#ebc477',O)
 for x,y,c in [(10,12,'#fae9ae'),(13,11,'#a96b33'),(16,12,'#fff2c8'),(19,11,'#d59643'),(23,12,'#ffdf8c'),(11,15,'#b8843a'),(15,15,'#e4a73e'),(18,14,'#fce2a0'),(22,16,'#fbe9b5'),(25,14,'#aa6a36')]:
  p(a,[(x,y),(x+2,y-1),(x+3,y+1),(x+1,y+2)],c)
 l(a,[(9,21),(21,21),(25,18)],'#edbd70',2)
 # stalks and seed heads behind scoop
 for x,y,d in [(9,4,1),(6,5,1),(13,3,-1)]:
  l(a,[(x+4*d,y+9),(x,y)],'#8e6b38')
  e(a,(x-2,y,x+1,y+4),'#e0aa52',O)
  r(a,(x-1,y+1,x,y+2),'#f7d58b')
 for x,y in [(5,29),(2,27),(24,28),(28,25)]:r(a,(x,y,x+2,y+1),'#dca557','#865b34')
 return a
def egg():
 a=img(32)
 # two ivory eggs, cool neutral shadows and one straw-coloured base
 for x,y,s in [(9,5,13),(17,9,12)]:
  p(a,[(x+3,y),(x+7,y-1),(x+10,y+2),(x+s-1,y+10),(x+s-2,y+15),(x+9,y+18),(x+3,y+18),(x,y+15),(x-1,y+10)],'#dfcbab',O)
  p(a,[(x+3,y+1),(x+7,y),(x+9,y+3),(x+s-3,y+10),(x+s-4,y+14),(x+8,y+16),(x+3,y+16),(x+1,y+13),(x,y+10)],'#fff0d2')
  p(a,[(x+3,y+3),(x+6,y+2),(x+7,y+5),(x+4,y+9),(x+2,y+10),(x+2,y+6)],'#fff9e6')
  p(a,[(x+s-4,y+9),(x+s-3,y+13),(x+8,y+16),(x+3,y+16),(x+1,y+14),(x+6,y+15)],'#d7c3a6')
 p(a,[(3,24),(9,25),(12,26),(19,25),(24,26),(29,25),(27,28),(20,30),(9,30),(4,28)],'#a77a3f',O)
 l(a,[(5,25),(10,27),(16,27),(22,26),(27,26)],'#e3b66e',2);l(a,[(8,29),(15,28),(24,28)],'#d3a15c')
 return a
def hammer():
 a=img(32)
 l(a,[(5,28),(20,10)],O,6);l(a,[(5,28),(20,10)],'#926039',4);l(a,[(5,27),(20,9)],'#dba46b',1)
 p(a,[(11,5),(16,2),(29,9),(30,13),(25,17),(11,10)],'#8d603a',O)
 p(a,[(13,5),(16,3),(28,9),(25,11)],'#e1b16e')
 p(a,[(12,7),(24,13),(24,15),(12,10)],'#c18b50')
 l(a,[(27,10),(29,13),(25,16)],'#633c28',2)
 return a
def validate(a,name):
 b=a.getchannel('A').getbbox();assert a.size==(32,32) and a.mode=='RGBA' and 0<b[0]<b[2]<32 and 0<b[1]<b[3]<32,(name,b)
 assert a.getchannel('A').getextrema()==(0,255)
def world_icon(filename):
    """Resample project-original object silhouette into an independent icon.
    No screenshot or scene backdrop is used. Leave a two-pixel transparent frame.
    """
    a=Image.open(ROOT/'v05_world'/(filename+'.png')).convert('RGBA')
    a=a.crop(a.getchannel('A').getbbox())
    if max(a.size)>28:
        factor=28/max(a.size)
        a=a.resize((max(1,round(a.width*factor)),max(1,round(a.height*factor))),Image.Resampling.NEAREST)
    out=img(32);out.alpha_composite(a,((32-a.width)//2,(32-a.height)//2))
    return out
BUILD_ASSETS={'build_fence':'build_fence_h','build_stone_path':'build_stone_path','build_lamp':'build_lamp','build_bench':'build_bench_h','build_flower_pot':'build_flower_pot','build_rug':'build_rug','build_coop':'build_coop'}
def build_icons():
    for dest,src in BUILD_ASSETS.items():
        a=world_icon(src);validate(a,dest);a.save(ROOT/'ui'/f'{dest}.png')
        print(dest,a.size,a.getchannel('A').getbbox())
def main():
 (ROOT/'v05_actors').mkdir(exist_ok=True)
 f1,f2=chick(0),chick(1);sheet=img(64,32)
 for i,f in enumerate((f1,f2)):
  validate(f,'chick'+str(i));assert any(f.getpixel((x,29))[3]==255 for x in range(10,24))
  sheet.paste(f,(i*32,0))
 assert f1.tobytes()!=f2.tobytes()
 sheet.save(ROOT/'v05_actors'/'chick.png')
 for name,a in [('chick',f1),('feed',feed()),('egg',egg()),('build_hammer',hammer())]:
  validate(a,name);a.save(ROOT/'ui'/f'{name}.png')
 print('chick 64x32, two unique 32px frames and four icon PNGs passed')
if __name__=='__main__':
 import sys
 if '--build-only' in sys.argv:build_icons()
 else:
  main()
  if all((ROOT/'v05_world'/f'{src}.png').exists() for src in BUILD_ASSETS.values()):build_icons()
