"""Original V1.4 courtyard ornaments at native pixel scale. No external image."""
from PIL import Image,ImageDraw
from pathlib import Path
from random import Random
import math,json
P=Path(__file__).resolve().parent; A=P.parent; U=A/'v14_ui'; M={}
def cv(w,h=None,c=None):return Image.new('RGBA',(w,h or w),c or (0,0,0,0))
def p(d,pts,c,o=None):d.polygon(pts,fill=c,outline=o)
def l(d,pts,c,w=1):d.line(pts,fill=c,width=w)
def r(d,b,c):d.rectangle(b,fill=c)
def e(d,b,c,o=None):d.ellipse(b,fill=c,outline=o)
def save(n,im,path=P,anchor='bottom-center'):
 im.save(path/(n+'.png'));M[str((path/(n+'.png')).relative_to(A))]={'size':list(im.size),'anchor':anchor,'alpha':list(im.getchannel('A').getextrema()),'origin':'Original V1.4 hand-placed native pixel artwork'}
def shade(d,b):e(d,b,(48,61,42,85))
def leaf(d,b,t,w=2,c='#527c43',hi='#93b75c'):
 x,y=b;u,v=t;dx=u-x;dy=v-y;ln=math.hypot(dx,dy) or 1
 a=(round(x+dx*.5-dy/ln*w),round(y+dy*.5+dx/ln*w));z=(round(x+dx*.5+dy/ln*w),round(y+dy*.5-dx/ln*w))
 p(d,[b,a,t,z],c,'#426b3f');p(d,[b,a,t],hi);l(d,[b,(round(x+dx*.6),round(y+dy*.6))],'#b2ca76')
def bloom(d,x,y,c='#e0a0b5',hi='#ffe0db',o='#a36a82'):
 p(d,[(x-1,y-3),(x+1,y-3),(x+2,y-1),(x+4,y),(x+2,y+2),(x,y+3),(x-2,y+2),(x-4,y),(x-2,y-1)],c,o)
 p(d,[(x,y-2),(x+1,y-1),(x+3,y),(x+1,y+1),(x,y+2),(x-2,y+1)],hi)
 r(d,(x,y,x+1,y),'#c69c59')
# 1. Tea table, front-facing low lacquered timber seat/table, porcelain
# teapot with intentional small spout and cups, separate lower stool.
im=cv(64,48);d=ImageDraw.Draw(im);shade(d,(2,34,62,47))
for x,y in [(8,28),(54,28),(18,35),(47,35)]:
 p(d,[(x-2,y),(x+3,y),(x+2,y+10),(x-2,y+12)],'#6f4531','#49352b')
 r(d,(x-1,y+1,x,y+8),'#c3915e')
l(d,[(9,38),(54,38)],'#98643f',3);l(d,[(10,37),(53,37)],'#d5a66a')
p(d,[(4,25),(12,15),(52,15),(61,25),(59,32),(5,32)],'#633e2d')
p(d,[(4,24),(13,14),(51,14),(60,24),(51,29),(13,29)],'#b78555','#65462e')
p(d,[(9,24),(15,16),(50,16),(56,23),(49,27),(15,27)],'#cfaa71')
for y in (19,22,25):l(d,[(15,y),(49,y)],'#af7f4d')
l(d,[(6,29),(58,29)],'#e4bc80');r(d,(11,31,53,33),'#7a4e32')
# porous tea tray, porcelain green teapot and two fired clay cups
p(d,[(13,18),(48,18),(52,24),(47,27),(12,27),(9,24)],'#745537','#51402e')
p(d,[(15,19),(46,19),(48,24),(45,25),(14,25),(12,24)],'#987747')
for x in range(15,46,4):l(d,[(x,20),(x,24)],'#bea06a')
e(d,(24,10,39,24),'#46736c','#354c49');e(d,(25,11,38,21),'#8ab8a4')
e(d,(38,13,45,20),'#628f80','#3b6055');e(d,(40,15,43,18),'#c6a36a')
p(d,[(25,15),(20,12),(18,13),(21,17),(25,18)],'#86b5a0','#456e62')
e(d,(26,8,37,13),'#b7d2bc','#567d70');r(d,(31,7,33,9),'#456f61')
l(d,[(27,14),(27,19),(30,21)],'#c5dfc2',2)
for x,y in [(16,20),(43,21)]:
 e(d,(x-4,y-3,x+4,y+2),'#86a799','#385b53');e(d,(x-3,y-3,x+3,y),'#e3dfaf')
 l(d,[(x-3,y+1),(x+2,y+1)],'#c1d5af')
save('build_tea_table',im)
# 2. Compact viewing pavilion 2x2 footprint: double curved eave roof,
# actual open transparent middle, carved lattice, glazed trim, stone plinth.
im=cv(64,84);d=ImageDraw.Draw(im);shade(d,(2,66,61,83))
p(d,[(3,69),(11,63),(53,63),(62,71),(58,80),(7,80)],'#58685e')
p(d,[(5,69),(12,64),(52,64),(59,70),(54,74),(10,74)],'#b8bdab')
for x in range(10,58,10):l(d,[(x,74),(x,80)],'#7c8b7e');l(d,[(x+1,74),(x+1,76)],'#d2d2bb')
r(d,(22,76,42,82),'#849186');l(d,[(22,76),(42,76)],'#d5d5bf')
for x in (9,54):
 r(d,(x-3,24,x+3,72),'#5d3f2d');r(d,(x-1,25,x+1,69),'#b17c4e');l(d,[(x-1,28),(x-1,69)],'#e2b47d')
 r(d,(x-4,68,x+4,72),'#727f73')
# Inner balustrade and open sightline, no opaque background
for y in [55,62]:
 r(d,(12,y,51,y+2),'#8a5d3d');l(d,[(13,y),(50,y)],'#d0a06a')
for x in range(14,51,7):
 l(d,[(x,57),(x,65)],'#6b4d35',2)
# carved transverse lintel, hanging red lantern
r(d,(6,35,58,39),'#6f4730');l(d,[(7,35),(57,35)],'#c89560')
for x in range(9,57,8):p(d,[(x,39),(x+4,39),(x+2,43)],'#c39764','#724930')
# Lower broad roof and raised smaller upper cupola.
p(d,[(1,27),(8,18),(19,11),(45,11),(56,18),(63,27),(60,32),(4,32)],'#2e4146')
for row in range(4):
 y=12+row*4;left=18-row*4;right=46+row*4
 for x in range(left,right,6):
  p(d,[(x,y),(x+4,y),(x+6,y+3),(x+1,y+4)],'#61737a','#35464c')
  l(d,[(x+1,y+1),(x+4,y+1)],'#9fa9a3')
l(d,[(3,28),(61,28)],'#9aa7a2');r(d,(5,30,59,34),'#62432e')
for x in range(7,59,7):r(d,(x,32,x+3,35),'#a57b54')
p(d,[(16,13),(22,6),(29,2),(35,2),(42,6),(48,13),(46,17),(18,17)],'#394a50')
for x,y in [(21,12),(26,7),(31,4),(36,6),(41,10)]:
 p(d,[(x-3,y),(x+2,y),(x+4,y+4),(x,y+5)],'#7b898a','#46565a');l(d,[(x-1,y+1),(x+2,y+1)],'#bdc3b6')
l(d,[(28,2),(36,2)],'#b9bfac',2)
# visible small lantern under eave, not actual light effect
l(d,[(32,38),(32,42)],'#a87e49');e(d,(27,41,37,51),'#b85440','#6c4035');r(d,(29,43,35,48),'#dd7d50');l(d,[(32,51),(32,54)],'#d7a65f')
save('build_viewing_pavilion',im)
# 3. Open diamond bamboo lattice privacy fence, delicate horizontal rails
# and woven crossing gaps entirely transparent; two posts.
im=cv(32,48);d=ImageDraw.Draw(im);shade(d,(2,39,30,47))
for x in (3,28):
 r(d,(x-2,3,x+2,44),'#48683f');r(d,(x-1,4,x,41),'#99b064');l(d,[(x-1,5),(x-1,41)],'#d1d096')
 for y in (13,25,36):l(d,[(x-2,y),(x+2,y)],'#667d4d',2)
for a in range(-22,25,7):
 # draw clipped native diamond lattice inside panel bounds
 for slope in [1,-1]:
  for y in range(10,38):
   x=5+a+slope*(y-10)
   if 6<=x<=25:r(d,(x,y,x+1,y),'#8fa95e' if slope==1 else '#c1c67e')
for y in [7,38]:
 r(d,(3,y,28,y+2),'#829053');l(d,[(4,y),(27,y)],'#d6cc86')
for x,y in [(6,10),(12,17),(19,24),(25,31)]:
 r(d,(x,y,x+1,y+1),'#b7a36e')
save('build_bamboo_lattice',im)
# 4. Scholar's rock, sculptural vertical limestone with naturally pierced
# negative space and moss. Carved planes rather than flat gray polygon.
im=cv(32,40);d=ImageDraw.Draw(im);shade(d,(2,31,29,39))
p(d,[(5,34),(4,25),(8,17),(6,9),(13,3),(23,5),(27,12),(25,19),(29,28),(27,35),(17,38),(7,37)],'#4b625d')
p(d,[(7,25),(10,17),(8,10),(14,5),(22,7),(25,13),(22,18),(26,28),(24,33),(16,35),(9,33)],'#9baaa0')
p(d,[(9,12),(14,6),(21,8),(22,12),(18,16),(13,15)],'#c6cdba')
p(d,[(10,18),(16,15),(20,17),(22,26),(19,33),(11,31)],'#7e8f84')
p(d,[(16,15),(20,13),(24,15),(21,20),(18,23),(14,21)],'#4b625b')
p(d,[(17,16),(20,15),(22,16),(20,19),(18,21),(16,20)],(0,0,0,0))
p(d,[(4,33),(9,30),(15,31),(17,35),(11,38),(6,36)],'#71974e')
l(d,[(6,33),(10,31),(13,32)],'#aec773')
p(d,[(23,26),(27,28),(27,33),(23,36),(20,34)],'#658a49')
save('build_garden_rock',im)
# 5. Potted miniature willow, tiered stone pot with curved wooden trunk and
# thin hanging foliage; independent silhouette readable at 32px.
im=cv(32,64);d=ImageDraw.Draw(im);rr=Random(39);shade(d,(2,54,30,63))
p(d,[(5,47),(27,47),(25,59),(21,62),(11,62),(7,59)],'#4f7168','#3e524b')
p(d,[(7,48),(25,48),(23,58),(20,60),(12,60),(9,58)],'#88a69a')
l(d,[(8,49),(10,57),(12,59)],'#b9c9b0',2)
e(d,(3,43,29,51),'#9fb7a6','#42655c');e(d,(7,44,25,49),'#695c43')
p(d,[(14,47),(16,37),(14,25),(11,18),(14,16),(18,24),(19,35),(17,46),(22,48),(15,49)],'#624934')
l(d,[(16,46),(17,36),(15,26)],'#b48d5b',2)
for cx,cy in [(7,13),(12,6),(20,5),(25,13),(16,16)]:
 l(d,[(17,28),(cx,cy)],'#5e7644',2)
 for j in range(5):
  x=cx+rr.randrange(-3,4);y=cy+rr.randrange(-2,3);h=rr.randrange(9,22);dx=rr.choice([-3,0,3])
  p(d,[(x,y),(x+2,y+3),(x+dx+2,y+h-4),(x+dx,y+h),(x+dx-1,y+h-5)],rr.choice(['#578844','#7ca54e','#94b762']),'#4d7843')
  l(d,[(x+1,y+2),(x+dx,y+h-4)],'#b7ce83')
save('build_willow_planter',im)
# 6. Irregular pebble path tile, transparent grass border and warm neutral
# stone mosaic with varied naturally flattened shapes, walkable grid.
im=cv(32);d=ImageDraw.Draw(im);rr=Random(63)
p(d,[(2,12),(5,5),(12,2),(20,3),(27,7),(31,14),(29,23),(23,29),(7,30),(1,24)],'#8e927d')
for x,y,w,h in [(4,7,9,7),(14,4,8,7),(23,8,6,9),(8,16,9,7),(19,15,10,8),(3,23,9,6),(14,24,8,6),(24,24,6,5)]:
 p(d,[(x,y+2),(x+2,y),(x+w-3,y),(x+w,y+2),(x+w-2,y+h),(x+2,y+h)],rr.choice(['#b3baaa','#c5c4ae','#a6ad9d','#d2c7b0']),'#747f72')
 l(d,[(x+2,y+1),(x+w-3,y+1)],'#ddd8c1')
save('build_pebble_path',im,anchor='top-left')
# 7. Two-cell long flowering bed: white stone rim, layered foliage,
# three flower colors and visible petal/stamen distinctions.
im=cv(64,32);d=ImageDraw.Draw(im);rr=Random(27);shade(d,(1,22,62,31))
p(d,[(2,16),(10,10),(54,10),(62,16),(60,28),(5,28)],'#5c6961')
p(d,[(4,16),(11,11),(53,11),(60,16),(55,22),(9,22)],'#b8bdb0')
p(d,[(9,15),(13,13),(51,13),(55,16),(51,19),(13,19)],'#655f44')
for x in range(9,58,8):l(d,[(x,23),(x,27)],'#859288')
l(d,[(7,23),(57,23)],'#d1d2bf')
for x,y in [(9,15),(16,10),(24,14),(32,7),(39,12),(47,9),(55,15)]:
 l(d,[(x,21),(x,y)],'#506f40',2);leaf(d,(x,20),(x-5,y+2),2);leaf(d,(x,18),(x+5,y+3),2)
 bloom(d,x,y,*rr.choice([('#e4a0b5','#ffe4df','#9e6f85'),('#e0bf70','#fff0b5','#9e854c'),('#d8a4ca','#f3d5e5','#947299')]))
save('build_flower_bed',im)
# 8. Hanging lantern pole: weathered wood post and designed red hex lantern,
# two full RGBA variants share exact alpha & anchor. Night brightens core.
im=cv(32,52);d=ImageDraw.Draw(im);shade(d,(3,42,28,51))
p(d,[(7,44),(15,41),(23,44),(23,49),(7,49)],'#6f8277','#4d6257')
l(d,[(8,44),(21,44)],'#b0bcaa')
r(d,(12,5,17,46),'#5f402d');r(d,(13,6,15,43),'#ba8551');l(d,[(13,7),(13,44)],'#e1b77f')
p(d,[(13,6),(16,3),(29,3),(31,6),(28,10),(14,10)],'#815a3b','#563c2d');l(d,[(16,4),(28,4)],'#d0a06d')
l(d,[(27,8),(27,15)],'#c6a05d',2)
p(d,[(20,15),(29,15),(31,19),(31,29),(28,33),(21,33),(18,29),(18,19)],'#ac4c3c','#69382f')
p(d,[(21,16),(28,16),(29,20),(29,28),(27,31),(22,31),(20,28),(20,20)],'#e56b48')
r(d,(23,18,26,29),'#f29b56');l(d,[(19,18),(30,18)],'#e1ab60');l(d,[(20,30),(29,30)],'#e1ab60')
r(d,(23,33,26,35),'#b99451');l(d,[(24,35),(24,40)],'#d4ab61',2);l(d,[(25,37),(27,40)],'#c58848')
save('build_hanging_lantern',im)
night=im.copy();d=ImageDraw.Draw(night);r(d,(23,18,26,29),'#ffe2a0');r(d,(20,20,22,28),'#ffa45f');r(d,(27,20,28,28),'#ffa45f');l(d,[(23,19),(23,28)],'#fff2b5')
save('build_hanging_lantern_night',night)
# 9. Walkable garden arch: timber and gray double-eave gate with airy open
# center. Clear transparent passage; feet occupy only two supports.
im=cv(64,72);d=ImageDraw.Draw(im);shade(d,(2,61,62,71))
# only tiny stone bases, not a physical barrier
for x in (10,54):
 p(d,[(x-5,61),(x+5,61),(x+6,67),(x+4,70),(x-4,70),(x-6,67)],'#78877b','#4e645a')
 l(d,[(x-4,62),(x+4,62)],'#c3cab3')
 r(d,(x-3,22,x+3,64),'#65442d');r(d,(x-1,23,x+1,61),'#b48251');l(d,[(x-1,25),(x-1,60)],'#e1b880')
 # scarved brace from pillar to beam
 p(d,[(x-2,29),(x+2,29),(x+(9 if x<32 else -9),39),(x+(7 if x<32 else -7),41)],'#987049','#65482f')
r(d,(6,25,58,29),'#684731');l(d,[(7,25),(57,25)],'#cf9b66')
r(d,(22,28,42,35),'#60432f');r(d,(24,29,40,34),'#b68b55')
for x in range(27,40,5):p(d,[(x,30),(x+1,31),(x,33),(x-1,31)],'#e3c78d')
p(d,[(1,20),(9,14),(20,6),(44,6),(55,14),(63,20),(60,25),(4,25)],'#39494e')
for row in range(3):
 y=8+row*5;left=19-row*6;right=45+row*6
 for x in range(left,right,6):
  p(d,[(x,y),(x+4,y),(x+6,y+4),(x+1,y+5)],'#77858a','#405053');l(d,[(x+1,y+1),(x+4,y+1)],'#aeb9b2')
l(d,[(18,6),(46,6)],'#9da79d',2);l(d,[(3,21),(61,21)],'#a3aca5')
r(d,(5,24,59,26),'#765438')
save('build_garden_arch',im)
# 10. Separate three irregular paving slabs for natural winding route.
im=cv(32);d=ImageDraw.Draw(im)
for x,y,w,h in [(2,5,14,11),(15,14,15,10),(5,23,14,7)]:
 p(d,[(x,y+3),(x+3,y),(x+w-4,y),(x+w,y+3),(x+w-3,y+h),(x+3,y+h)],'#718277','#4e675f')
 p(d,[(x+1,y+3),(x+4,y+1),(x+w-4,y+1),(x+w-2,y+3),(x+w-4,y+h-2),(x+3,y+h-2)],'#b9c2b0')
 l(d,[(x+4,y+2),(x+w-4,y+2)],'#e0dfc6')
 l(d,[(x+2,y+h-2),(x+w-4,y+h-2)],'#93a395')
save('build_stepping_stone',im,anchor='top-left')
# independent ambient accents for expanded yard, not actual buildings
im=cv(40,32);d=ImageDraw.Draw(im);shade(d,(2,25,38,31))
for x,y in [(5,12),(10,5),(19,2),(29,6),(35,14),(21,11)]:
 l(d,[(20,28),(x,y)],'#527b41',2)
 for u in range(2,5):
  a=round(x+(20-x)*u/5);b=round(y+(28-y)*u/5)
  leaf(d,(a,b),(a-4,b-3),2);leaf(d,(a,b),(a+4,b-3),2)
save('yard_fern',im)
im=cv(42,32);d=ImageDraw.Draw(im);shade(d,(1,25,41,31))
for x,y in [(5,17),(12,10),(21,16),(28,8),(35,15)]:
 l(d,[(x,28),(x,y)],'#62874a',2);leaf(d,(x,26),(x-4,y+3),2);leaf(d,(x,24),(x+4,y+3),2)
 bloom(d,x,y,'#e2b0a8','#f7d9d0','#ae7c7c')
save('yard_flower_cluster',im)
im=cv(48,36);d=ImageDraw.Draw(im);shade(d,(2,29,46,35))
for x,y,w,h in [(2,18,22,15),(24,11,22,21),(14,23,15,10)]:
 p(d,[(x,y+4),(x+5,y),(x+w-5,y+1),(x+w,y+6),(x+w-3,y+h),(x+4,y+h)],'#5a6e64')
 p(d,[(x+2,y+4),(x+6,y+1),(x+w-5,y+2),(x+w-2,y+6),(x+w-6,y+10),(x+4,y+10)],'#a8b6a4')
 l(d,[(x+6,y+2),(x+w-6,y+2)],'#d1d6be')
 p(d,[(x+1,y+h-4),(x+7,y+h-6),(x+11,y+h-3),(x+8,y+h),(x+3,y+h)],'#769b55')
save('yard_boulder_cluster',im)
# Independent build UI icons, actual asset silhouettes downsampled nearest.
for n in ['tea_table','viewing_pavilion','bamboo_lattice','garden_rock','willow_planter','pebble_path','flower_bed','hanging_lantern','garden_arch','stepping_stone']:
 im=Image.open(P/f'build_{n}.png').convert('RGBA'); art=im.crop(im.getbbox());art.thumbnail((28,28),Image.Resampling.NEAREST)
 i=cv(32);i.alpha_composite(art,((32-art.width)//2,29-art.height))
 save('build_'+n,i,U,'center');save('item_'+n,i,U,'center')
# Seasonal variants preserve exact anchor/canvas, flower display follows
# real season from world, not an independent gameplay state.
orig=Image.open(P/'build_flower_bed.png').convert('RGBA')
for season in ['summer','autumn','winter']:
 im=orig.copy()
 for y in range(im.height):
  for x in range(im.width):
   R,G,B,aa=im.getpixel((x,y))
   if aa==255 and y<23:
    if R>G*1.15 and B>G*.85 and R>140:
     if season=='summer':im.putpixel((x,y),(min(255,R+5),min(255,G+10),max(0,B-38),aa))
     elif season=='autumn':im.putpixel((x,y),(min(255,R+8),max(0,G-10),max(0,B-40),aa))
     else:im.putpixel((x,y),(min(245,R+9),min(245,G+24),min(245,B+20),aa))
    elif G>R and G>B:
     if season=='autumn':im.putpixel((x,y),(min(255,R+35),max(0,G-12),max(0,B-3),aa))
     elif season=='winter':im.putpixel((x,y),(min(255,R+50),min(255,G+29),min(255,B+48),aa))
 if season=='winter':
  d=ImageDraw.Draw(im)
  # Dusting on stone rim and foliage, original alpha contours remain
  # unchanged; flowers read as pale dormant blooms/frost.
  for x,y in [(8,17),(14,12),(22,16),(32,10),(41,14),(49,12),(55,18)]:
   for xx in range(x-2,x+3):
    if im.getpixel((xx,y))[3]==255:r(d,(xx,y,xx,y),'#e7eee1')
 save('build_flower_bed_'+season,im)
# Miniature willow deliberately bare in winter. Same clay pot, trunk and
# root geometry preserved; crown is now branches lightly dusted with snow.
base=Image.open(P/'build_willow_planter.png').convert('RGBA')
im=base.copy()
for y in range(43):
 for x in range(32):
  R,G,B,aa=im.getpixel((x,y))
  if aa==255 and G>R and G>B: im.putpixel((x,y),(0,0,0,0))
d=ImageDraw.Draw(im)
for a,b,c in [((17,36),(13,20),(5,12)),((16,25),(20,13),(26,8)),((14,25),(9,14),(10,5)),((17,30),(23,20),(29,17)),((15,31),(7,23),(3,19))]:
 l(d,[a,b,c],'#7c6c52',2);l(d,[b,(c[0],c[1]-1)],'#dfe8d8')
l(d,[(11,46),(19,46)],'#e1e8db')
save('build_willow_planter_winter',im)
# A warm anonymous visitor, original native pixel design, for a real guest
# only (main logic can prefer a real known villager sheet).
AC=A/'v14_actors';AC.mkdir(exist_ok=True)
def visitor(col):
 im=cv(64);d=ImageDraw.Draw(im);shade(d,(14,55,50,61));o='#33282a'
 for x in [22,35]:
  p(d,[(x,51),(x+7,51),(x+9,57),(x+8,59),(x,59),(x-1,56)],'#72503e',o);l(d,[(x+1,54),(x+6,54)],'#b58b62')
 p(d,[(23,29),(40,29),(45,34),(46,43),(42,46),(44,55),(40,57),(24,57),(20,55),(22,46),(17,43),(18,35)],'#b28a60',o)
 p(d,[(20,35),(24,32),(28,35),(26,44),(23,52),(24,55),(21,54),(22,46),(18,41)],'#ddbb86')
 p(d,[(39,33),(44,35),(45,42),(42,45),(41,52),(42,55),(38,55),(36,45)],'#8d6647')
 p(d,[(24,31),(28,33),(35,39),(31,41),(22,34)],'#e9dcc0',o)
 l(d,[(21,43),(42,43)],o,4);l(d,[(22,43),(41,43)],'#6e8372',2)
 p(d,[(17,34),(22,36),(23,43),(20,47),(16,45)],'#c9a574',o)
 p(d,[(42,34),(46,37),(46,43),(43,47),(39,45)],'#bd965f',o)
 r(d,(18,44,21,47),'#e6b58d');r(d,(41,44,44,47),'#e6b58d')
 # embroidered fan held in the visitor's right hand
 x,y=37,36+col
 p(d,[(x,y+11),(x-1,y+2),(x+3,y-2),(x+9,y-3),(x+15,y+1),(x+12,y+6)],'#d7c698',o)
 for xx,yy in [(x+3,y),(x+8,y-1),(x+13,y+1)]:l(d,[(x+1,y+10),(xx,yy)],'#a38a5f')
 l(d,[(x+3,y+1),(x+6,y+3),(x+10,y)],'#68937a')
 # face and dark swept hairstyle, brimless cloth cap and brass tassel
 p(d,[(19,16),(24,12),(39,12),(45,17),(47,25),(44,31),(38,35),(25,35),(20,31),(17,26)],'#e8b88f',o)
 p(d,[(22,17),(27,14),(37,15),(42,18),(41,25),(36,29),(26,29),(22,25)],'#ffe0b4')
 for x in [25,36]:
  if col:l(d,[(x,24),(x+3,24)],o)
  else:r(d,(x,23,x+2,26),o);r(d,(x,23,x,24),'#fff1d0')
 l(d,[(29,29),(32,30),(34,29)],'#be806b')
 p(d,[(20,16),(25,11),(39,11),(44,15),(47,21),(44,27),(42,25),(41,21),(36,17),(31,17),(27,20),(24,20),(22,26),(19,27),(17,23)],'#39333d',o)
 p(d,[(20,15),(19,10),(21,5),(26,3),(38,3),(43,7),(45,13),(43,16)],'#506d63',o)
 l(d,[(22,8),(28,5),(38,6)],'#83a091',2);l(d,[(20,14),(43,14)],'#cfb47f',2)
 r(d,(30,12,33,14),'#dfc18c')
 return im
sheet=cv(128,64)
for col in (0,1):sheet.paste(visitor(col),(col*64,0))
save('garden_visitor',sheet,AC,'64px cells foot(32,59)')
portrait=cv(64);d=ImageDraw.Draw(portrait);e(d,(1,1,62,62),'#382929');e(d,(3,3,60,60),'#b4814d');e(d,(6,6,57,57),'#e4c28a','#76533b');e(d,(9,9,54,54),'#a67b58')
face=visitor(0).crop((14,1,50,39)).resize((45,47),Image.Resampling.NEAREST)
from PIL import ImageChops
layer=cv(64);layer.alpha_composite(face,(9,6));mask=Image.new('L',(64,64));ImageDraw.Draw(mask).ellipse((7,7,56,56),fill=255);layer.putalpha(ImageChops.multiply(layer.getchannel('A'),mask));portrait.alpha_composite(layer)
save('garden_visitor_portrait',portrait,AC,'center')
# Theme seal: warm cinnabar stamp with stylized leaf and moon-gate silhouette,
# not a real Chinese character or a claim of earned achievement.
im=cv(32);d=ImageDraw.Draw(im)
p(d,[(5,5),(26,5),(28,8),(28,27),(25,29),(5,29),(3,26),(3,8)],'#a54d42','#71392f')
r(d,(6,8,25,26),'#d88368');r(d,(8,10,23,24),'#b35345')
l(d,[(10,22),(10,16),(14,11),(18,11),(22,16),(22,22)],'#f5d6a5',2)
leaf(d,(16,24),(20,16),2,'#c79f68','#f4deb0')
save('garden_theme_seal',im,U,'center')
# Focused original home transition polish: preserve every alpha pixel and
# image dimension, brighten tiny grass tips, shape moss blocks and pebble
# highlights while keeping the original layout and palette. This works with
# existing atlas/season sampling.
S=P/'source'
base=Image.open(S/'path_edge_n.png').convert('RGBA');d=ImageDraw.Draw(base);rr=Random(49)
for x in range(1,31,3):
 y=max((yy for yy in range(32) if base.getpixel((x,yy))[3]==255),default=0)
 if y>1:
  r(d,(x,y-1,x,y-1),'#9fc36a')
  if y>=3 and x%2: l(d,[(x,y-2),(x,y-3)],'#5e8d49')
  if y>=4 and x%3==1:r(d,(x-1,y-4,x,y-4),'#a7c976')
for n,rot in [('n',0),('e',270),('s',180),('w',90)]:
 im=base.rotate(rot,expand=False)
 old=Image.open(S/f'path_edge_{n}.png').convert('RGBA')
 # restore exact source alpha mask, including any orientation variation
 im.putalpha(old.getchannel('A'));save('path_edge_'+n,im,A/'world','top-left')
for side in ['left','right']:
 im=Image.open(S/f'bank_{side}.png').convert('RGBA');old=im.copy();d=ImageDraw.Draw(im)
 # source stones get dark green moss edge, one short top-left plane highlight
 for y in [1,9,18,26]:
  x=16 if side=='left' else 15
  for xx,yy,c in [(x-1,y+2,'#c7c9b2'),(x,y+2,'#b1b9a4'),(x+1,y+3,'#8fa08a'),(x-2,y+4,'#7a9855')]:
   if 0<=xx<32 and 0<=yy<32 and old.getpixel((xx,yy))[3]==255:r(d,(xx,yy,xx,yy),c)
 im.putalpha(old.getchannel('A'));save('bank_'+side,im,A/'world','top-left')
im=Image.open(S/'flowers.png').convert('RGBA');old=im.copy();d=ImageDraw.Draw(im)
for x,y in [(6,14),(12,12),(22,13),(26,20),(16,20),(8,23)]:
 if old.getpixel((x,y))[3]==255:r(d,(x,y,x,y),'#e6ae52')
 if old.getpixel((x-1,y-1))[3]==255:r(d,(x-1,y-1,x-1,y-1),'#fff3d4')
 for xx,yy in [(x,y+4),(x+1,y+5)]:
  if 0<=xx<32 and 0<=yy<32 and old.getpixel((xx,yy))[3]==255:r(d,(xx,yy,xx,yy),'#aac36c')
im.putalpha(old.getchannel('A'));save('flowers',im,A/'world')
(P/'manifest.json').write_text(json.dumps({'origin':'Original V1.4 hand-placed independent pixel garden pieces, no external source','assets':M},ensure_ascii=False,indent=2))
