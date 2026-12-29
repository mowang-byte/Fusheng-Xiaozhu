"""Original native pixels for tea mountain / river valley and living NPCs."""
from PIL import Image,ImageDraw,ImageChops
from pathlib import Path
from random import Random
import math,json
P=Path(__file__).resolve().parent; A=P.parent; AC=A/'v13_actors';UI=A/'v13_ui';M={}
def cv(w,h=None,c=None): return Image.new('RGBA',(w,h or w),c or (0,0,0,0))
def p(d,a,c,o=None):d.polygon(a,fill=c,outline=o)
def l(d,a,c,w=1):d.line(a,fill=c,width=w)
def r(d,b,c):d.rectangle(b,fill=c)
def e(d,b,c,o=None):d.ellipse(b,fill=c,outline=o)
def save(n,im,where=P,anchor='bottom-center'):
 im.save(where/(n+'.png'));M[str((where/(n+'.png')).relative_to(A))]={'size':list(im.size),'anchor':anchor,'alpha':list(im.getchannel('A').getextrema()),'source':'V1.3 original native pixels; derived character front poses explicitly noted in README'}
def shadow(d,b):e(d,b,(38,58,42,85))
def leaf(d,b,t,w=3,col='#699b4d',hi='#a0c46e'):
 x,y=b;u,v=t;dx=u-x;dy=v-y;ln=math.hypot(dx,dy) or 1
 a=(round(x+dx*.5-dy/ln*w),round(y+dy*.5+dx/ln*w));z=(round(x+dx*.5+dy/ln*w),round(y+dy*.5-dx/ln*w))
 p(d,[b,a,t,z],col,'#456f43');p(d,[b,a,t],hi);l(d,[b,(round(x+dx*.7),round(y+dy*.7))],'#accb79')
# Distinct tea slopes: darker moist green under tea, terraced stone edge and
# packed ochre lanes. Valley grassy ground, pale sandy cobbled bank and teal water.
for k in range(4):
 rr=Random(1300+k)
 for n,bg,cs in [('tea_ground','#719d4e',['#79a554','#6b9749','#83ab58','#659146']),('valley_ground','#83ae58',['#8db65f','#79a453','#90bc66','#76a650']),('tea_path','#c7ab74',['#d5bd84','#baa06a','#cfb47c','#b69c69']),('valley_path','#c7b895',['#d6c7a4','#b7ab8e','#d0c19c','#c1b290'])]:
  im=cv(32,c=bg);d=ImageDraw.Draw(im)
  for j in range(25):
   x,y=rr.randrange(-4,32),rr.randrange(-2,32);w,h=rr.randrange(3,9),rr.randrange(1,5)
   p(d,[(x,y+1),(x+2,y),(x+w-1,y),(x+w,y+1),(x+w-2,y+h),(x+1,y+h)],rr.choice(cs))
  if 'ground' in n:
   for j in range(8):
    x,y=rr.randrange(2,30),rr.randrange(3,31);l(d,[(x-1,y-2),(x,y),(x+2,y-2)],'#53813e')
    r(d,(x+1,y-2,x+1,y-1),'#a6c576')
  else:
   for j in range(6):
    x,y=rr.randrange(2,29),rr.randrange(2,29);l(d,[(x,y),(x+2,y)],'#e4ca96');r(d,(x,y+1,x+2,y+1),'#a49e85')
  save(n+'_'+str(k),im,anchor='top-left')
 # Terraced retaining embankment is a full tile with grass top, staggered
 # mossy irregular rocks below. Connects laterally, no edge grid.
 im=cv(32,c='#688d48');d=ImageDraw.Draw(im)
 p(d,[(0,10),(5,9),(11,12),(17,10),(22,11),(27,9),(31,10),(31,31),(0,31)],'#566b5c')
 for y,off in [(13,-4),(23,1)]:
  for x in range(off,32,10):
   p(d,[(x,y+2),(x+3,y),(x+8,y+1),(x+10,y+4),(x+8,y+9),(x+1,y+9)],rr.choice(['#889784','#a4aa94','#748677','#919b88']),'#51655a')
   l(d,[(x+3,y+1),(x+7,y+2)],'#bec2a8')
   if rr.random()<.6:r(d,(x+1,y+1,x+4,y+2),'#72994d')
 for x in range(1,32,5):l(d,[(x,11),(x-1,8)],'#a4c574')
 save('tea_terrace_'+str(k),im,anchor='top-left')
 im=cv(32,c='#4d9b9c');d=ImageDraw.Draw(im);rng=Random(700)
 for j in range(26):
  x,y=rng.randrange(32),rng.randrange(32);w=rng.randrange(3,12);h=rng.randrange(1,4)
  p(d,[(x,y),(x+w-2,y),(x+w,y+1),(x+w-2,y+h),(x+1,y+h)],rng.choice(['#429296','#5da6a5','#67b0a9','#3c8790','#73b7ac']))
 for x,y,w in [(1,6,8),(18,13,6),(9,23,11),(27,29,5)]:
  yy=(y+k*2)%32;l(d,[(x,yy),(x+2,yy-1),(x+w-2,yy-1),(x+w,yy)],'#95d7cb');l(d,[(x+2,yy-2),(x+w-3,yy-2)],'#c6e8d5')
 save('valley_water_'+str(k),im,anchor='top-left')
for side in ('left','right'):
 im=cv(32);d=ImageDraw.Draw(im);rr=Random(811)
 p(d,[(0,0),(18,0),(17,6),(22,11),(16,16),(19,22),(15,27),(18,31),(0,31)],'#628253')
 p(d,[(0,0),(12,0),(14,6),(15,12),(11,17),(13,23),(10,31),(0,31)],'#85ac61')
 for x,y in [(16,4),(18,11),(14,18),(17,26)]:
  p(d,[(x-4,y),(x,y-3),(x+5,y),(x+5,y+4),(x,y+6),(x-4,y+4)],'#748c83','#4d7068')
  p(d,[(x-3,y),(x,y-2),(x+4,y),(x+2,y+2),(x-2,y+2)],'#b7c1a9')
 for y in range(3,31,5):
  x=rr.randrange(2,11);l(d,[(x,y),(x+1,y-3)],'#668e48');l(d,[(x+1,y),(x+3,y-2)],'#a4c376')
 if side=='right':im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 save('valley_bank_'+side,im,anchor='top-left')
# Tea hedge forms: three distinct cultivars, each dark inner foliage and
# individual small shiny new leaves. Bases seat into 32px terrace landscape.
for k,(w,h) in enumerate([(48,40),(48,40),(48,40)]):
 im=cv(w,h);d=ImageDraw.Draw(im);rr=Random(341+k);shadow(d,(3,31,45,39))
 for x,y in [(8,30),(20,33),(33,31),(39,29)]:l(d,[(x,34),(x-1,y-12)],'#685a3b',3)
 lobes=[(11,21,10,10),(20,12,12,11),(34,16,12,10),(35,27,10,9),(20,27,12,10)] if k==0 else [(12,24,11,10),(16,13,11,11),(31,12,13,9),(39,22,9,10),(26,27,14,10)] if k==1 else [(10,22,9,9),(20,16,13,10),(33,14,11,11),(39,25,8,10),(21,28,15,8)]
 for cx,cy,rx,ry in lobes:
  pts=[(round(cx+math.cos(a*math.tau/10)*rx),round(cy+math.sin(a*math.tau/10)*ry)) for a in range(10)]
  p(d,pts,'#38633c','#315637');p(d,[(round(cx+math.cos(a*math.tau/10)*(rx-2)),round(cy-2+math.sin(a*math.tau/10)*(ry-2))) for a in range(10)],['#608d49','#729b4b','#4c8050'][k])
  for j in range(14):
   x=cx+rr.randrange(-rx+3,rx-2);y=cy+rr.randrange(-ry+3,ry-2)
   if (x-cx)**2/rx**2+(y-cy)**2/ry**2>0.78:continue
   leaf(d,(x,y),(x+rr.choice([-4,4]),y-rr.randrange(2,5)),1,['#67984b','#80a951','#619850'][k],rr.choice(['#9fbd67','#b5cf79','#8db967']))
 save('tea_bush_'+str(k),im)
# Tiered slate faces / moss. Tea rock is low angular; valley stone is
# larger smooth waterworn and blue-gray tones. Not simple recolors.
for n,w,h in [('tea_rock',64,48),('valley_rock',72,56)]:
 im=cv(w,h);d=ImageDraw.Draw(im);shadow(d,(2,h-13,w-2,h-1))
 if n=='tea_rock':
  pts=[(2,35),(6,17),(19,5),(40,3),(55,13),(62,32),(52,43),(13,44)]
  p(d,pts,'#455e54')
  p(d,[(7,18),(19,6),(39,5),(54,14),(44,26),(22,27),(7,25)],'#a4af9d')
  p(d,[(19,7),(37,6),(41,12),(28,17),(12,18)],'#c6cbb4')
  p(d,[(7,25),(22,27),(44,26),(54,14),(60,32),(50,41),(30,42),(12,39)],'#778a80')
  for x,y in [(10,18),(21,9),(43,11),(13,34),(44,37)]:
   p(d,[(x-4,y+2),(x,y-3),(x+8,y-2),(x+10,y+3),(x+3,y+5)],'#6a934e')
   l(d,[(x,y-1),(x+5,y-1)],'#a9c46c')
 else:
  p(d,[(2,39),(7,25),(16,14),(31,8),(52,11),(65,24),(70,39),(57,50),(14,51)],'#4b6260')
  p(d,[(7,31),(12,19),(31,9),(51,12),(62,22),(55,35),(33,40),(12,37)],'#9eafa7')
  p(d,[(15,20),(30,11),(47,14),(52,19),(39,25),(20,27)],'#c2c8b6')
  p(d,[(9,36),(31,40),(55,35),(62,24),(68,39),(57,47),(36,49),(15,46)],'#748a86')
  for x,y in [(13,39),(28,43),(53,37)]:l(d,[(x,y),(x+8,y+1)],'#b4c8b8')
 save(n,im)
# Field stone steps, staggered cut blocks; bamboo field fence.
im=cv(64,40);d=ImageDraw.Draw(im);shadow(d,(2,29,62,39))
for y,x,w in [(6,11,42),(14,7,50),(22,3,58),(30,1,61)]:
 p(d,[(x,y),(x+w,y),(x+w-2,y+7),(x+2,y+7)],'#647973','#485d55')
 r(d,(x+2,y+1,x+w-2,y+4),'#a3b09e');l(d,[(x+2,y),(x+w-2,y)],'#c6ccb3')
 for xx in range(x+13,x+w-3,13):l(d,[(xx,y+1),(xx,y+5)],'#788a7e')
save('tea_steps',im)
im=cv(64,32);d=ImageDraw.Draw(im);shadow(d,(2,24,62,31))
for x in [4,23,42,60]:
 r(d,(x-2,3,x+3,29),'#476d3f');r(d,(x-1,4,x+1,27),'#99b365');l(d,[(x-1,4),(x-1,27)],'#d5d28e')
 for y in [11,22]:l(d,[(x-2,y),(x+3,y)],'#5e7b47',2)
for y in [8,17]:
 r(d,(1,y,63,y+3),'#799857');l(d,[(1,y),(63,y)],'#c5cf85')
save('tea_fence',im)
# Tiled open tea pavilion with visible lattice bits and an open work table
im=cv(112,100);d=ImageDraw.Draw(im);shadow(d,(3,82,108,99))
p(d,[(5,86),(14,77),(97,77),(106,87),(100,96),(11,96)],'#66776d')
r(d,(14,79,97,85),'#bfc5b0')
for x in range(14,95,13):l(d,[(x,80),(x,92)],'#879789')
for x in [16,94]:
 r(d,(x-3,31,x+4,87),'#594632');r(d,(x-1,32,x+2,84),'#b68a55');l(d,[(x-1,33),(x-1,80)],'#e3b982')
r(d,(19,40,91,45),'#87633e')
for x in [27,84]:l(d,[(x,45),(x,78)],'#694f36',3)
p(d,[(26,63),(85,63),(90,69),(88,76),(23,76),(21,69)],'#885c37');r(d,(24,65,87,69),'#c9a169')
for x in [30,78]:r(d,(x,75,x+3,87),'#825838')
e(d,(41,59,67,66),'#88994c','#544c32');l(d,[(44,60),(63,60)],'#c8cd83')
p(d,[(3,30),(18,17),(40,6),(72,6),(93,17),(110,30),(105,38),(7,38)],'#34444b')
for row in range(5):
 y=9+row*5;left=37-row*7;right=75+row*7
 for x in range(left,right,7):
  p(d,[(x,y),(x+5,y),(x+7,y+4),(x+1,y+5)],'#657680','#344850');l(d,[(x+1,y+1),(x+5,y+1)],'#a6afa9')
l(d,[(39,6),(73,6)],'#9aa49f',3)
r(d,(8,34,104,38),'#6e533b')
for x in range(11,104,8):r(d,(x,36,x+3,41),'#b9875c')
save('tea_pavilion',im)
# Actual kiln visual fixed scenery (no flame as activity indicator).
im=cv(72,64);d=ImageDraw.Draw(im);shadow(d,(4,52,69,63))
p(d,[(7,29),(15,17),(28,11),(45,11),(58,22),(65,34),(65,53),(58,60),(13,60),(6,52)],'#53645d')
p(d,[(10,31),(17,20),(31,14),(43,14),(56,24),(61,34),(61,53),(56,57),(15,57),(10,51)],'#aba99a')
for y in [26,35,44,53]:
 l(d,[(12,y),(59,y)],'#777f73');l(d,[(13,y-1),(57,y-1)],'#c6c7b4')
 for x in range(17+(y%2)*4,59,11):l(d,[(x,y),(x,y+7)],'#81887a')
p(d,[(26,55),(26,35),(31,29),(42,29),(47,35),(47,55)],'#3a3931','#5f5e52')
p(d,[(29,53),(29,37),(33,32),(40,32),(44,37),(44,53)],'#534437')
r(d,(30,48,43,53),'#836e53')
p(d,[(42,16),(42,3),(54,3),(54,26),(48,25)],'#687c72')
r(d,(44,5,51,22),'#a5ad9d');r(d,(40,2,56,6),'#526a63')
save('tea_kiln',im)
# Drying rack: two layers of bamboo trays with tea leaves, permanent art only.
im=cv(64,52);d=ImageDraw.Draw(im);shadow(d,(2,39,62,51))
for x in [7,54]:
 r(d,(x-2,4,x+3,48),'#5c4937');r(d,(x-1,5,x+1,46),'#bd9458')
 l(d,[(x,9),(x+14 if x<30 else x-14,45)],'#9a774c',2)
for y in [7,26]:
 e(d,(6,y,58,y+15),'#80613b','#514736');e(d,(7,y,57,y+11),'#d0b879','#8b7448');e(d,(11,y+2,53,y+9),'#87974e')
 for x in range(15,51,7):
  p(d,[(x-3,y+6),(x,y+2),(x+4,y+5),(x+1,y+8)],'#608b4c','#496f3e');l(d,[(x-1,y+4),(x+2,y+4)],'#bdca78')
 l(d,[(8,y+11),(56,y+11)],'#e2c88e')
save('tea_drying',im)
# Boat: realistic curved plank hull, shallow inside benches and oar. Mooring
# scenery only; its render anchor remains stable and independent of water.
im=cv(100,50);d=ImageDraw.Draw(im);shadow(d,(4,31,97,47))
p(d,[(1,19),(13,13),(37,8),(65,9),(85,13),(98,21),(91,35),(75,44),(30,43),(12,35)],'#5c4434')
p(d,[(4,19),(15,15),(37,10),(65,11),(84,15),(95,21),(84,32),(66,37),(32,37),(15,30)],'#c19b64','#674e37')
p(d,[(10,20),(20,16),(39,13),(64,14),(81,17),(89,21),(78,29),(63,33),(35,33),(21,28)],'#725537')
for x in range(25,81,8):
 l(d,[(x,16),(x,31)],'#aa824d');l(d,[(x+1,17),(x+1,30)],'#d1ac71')
for x in [25,49,72]:
 p(d,[(x-3,15),(x+4,15),(x+6,33),(x-2,34)],'#b4824e','#73583a');l(d,[(x-2,16),(x+4,16)],'#dfb477')
l(d,[(5,20),(15,30),(32,38),(66,38),(85,32),(95,21)],'#e0b477',2)
l(d,[(13,36),(30,42),(74,42),(91,34)],'#986d49',2)
l(d,[(37,13),(78,6)],'#4e4030',4);l(d,[(37,12),(78,5)],'#c59860',2);p(d,[(75,4),(86,1),(90,4),(80,9),(76,8)],'#c39a61','#76573b')
save('valley_boat',im)
# Wooden pier: standing platform and extended path, independent low props.
im=cv(96,64);d=ImageDraw.Draw(im);shadow(d,(3,48,93,63))
p(d,[(3,30),(23,17),(69,17),(92,30),(91,53),(6,56)],'#544936')
p(d,[(4,29),(23,15),(69,15),(92,29),(90,45),(6,46)],'#b88b55','#735237')
for x in range(10,91,8):
 l(d,[(x,30),(x+1,45)],'#785433');l(d,[(x+1,30),(x+2,44)],'#e0b57a')
for x,y in [(6,29),(24,16),(68,16),(89,29)]:
 r(d,(x-2,y-10,x+2,y+10),'#68492f');r(d,(x-1,y-9,x+1,y+8),'#bf8e52')
 l(d,[(x-1,y-10),(x+1,y-10)],'#e5bc83',2)
l(d,[(6,23),(24,11),(68,11),(89,23)],'#89633f',3);l(d,[(6,22),(24,10),(68,10),(89,22)],'#d6aa75')
save('valley_pier',im)
# Bamboo arch bridge, railings distinct from main home wooden bridge.
im=cv(128,64);d=ImageDraw.Draw(im)
p(d,[(1,34),(31,20),(63,17),(95,20),(127,34),(127,51),(95,38),(63,35),(31,39),(1,51)],'#516344')
p(d,[(2,32),(31,17),(63,14),(95,17),(126,32),(126,42),(95,29),(63,25),(31,30),(2,43)],'#b1ae6d','#5d7145')
for x in range(4,126,6):
 y=round(32-18*math.sin(math.pi*x/127))
 l(d,[(x,y),(x,y+11)],'#69814b');l(d,[(x+1,y+1),(x+1,y+10)],'#d7d094')
for off in [0,13]:
 pts=[(1,29+off),(31,14+off),(63,11+off),(95,14+off),(127,29+off)]
 l(d,pts,'#4f6d43',4);l(d,[(x,y-1) for x,y in pts],'#94ad65',2)
 for x in [3,22,42,63,84,105,124]:
  y=round(29-18*math.sin(math.pi*x/127))+off
  r(d,(x-2,y-11,x+2,y+1),'#476a40');r(d,(x-1,y-10,x+1,y-1),'#adc779');r(d,(x-2,y-8,x+2,y-7),'#72854d')
 pts=[(1,17+off),(31,2+off),(63,0+off),(95,2+off),(127,17+off)]
 l(d,pts,'#4f7044',4);l(d,[(x,y+1) for x,y in pts],'#c5ce87',2)
save('valley_bridge',im)
# River herbs: rushes, water lily and hanging willow.
im=cv(40,48);d=ImageDraw.Draw(im);shadow(d,(3,39,36,47))
for x,h in [(8,27),(14,39),(19,31),(25,44),(31,30),(36,22)]:
 y=43-h;l(d,[(x,43),(x-1,y+3)],'#4e7b45',2)
 p(d,[(x,42),(x-7,26),(x-5,25),(x-1,32)],'#9db963','#507a49')
 p(d,[(x,41),(x+8,27),(x+6,26),(x+2,32)],'#78a351','#4c7545')
 if h>29:r(d,(x-2,y,x,y+9),'#9c754e');r(d,(x-1,y,x,y+6),'#cfad72')
save('valley_reed',im)
im=cv(32);d=ImageDraw.Draw(im)
for x,y,s in [(9,21,7),(21,24,8),(17,14,7)]:
 p(d,[(x-s,y),(x-s+2,y-4),(x,y-5),(x+s-2,y-3),(x+s,y+1),(x+3,y+4),(x+1,y),(x-1,y+4),(x-s+1,y+3)],'#4e8f5a','#386d50')
 l(d,[(x-s+3,y-3),(x,y-4),(x+s-2,y-2)],'#a8c983')
x,y=17,10
p(d,[(x,y-5),(x+2,y-2),(x+5,y-3),(x+4,y+2),(x+1,y+5),(x-2,y+4),(x-5,y+1),(x-3,y-3),(x-1,y-2)],'#e4a8bd','#986781')
p(d,[(x,y-4),(x+1,y),(x+3,y-1),(x+1,y+3),(x-1,y+3),(x-3,y)],'#f8d9d9')
r(d,(x-1,y+1,x+1,y+2),'#d8b354')
save('valley_lily',im)
im=cv(112,124);d=ImageDraw.Draw(im);rr=Random(69);shadow(d,(6,103,105,122))
p(d,[(35,118),(42,99),(44,73),(37,60),(26,48),(31,45),(47,59),(54,50),(63,40),(69,44),(61,55),(54,74),(57,100),(69,118),(59,119),(50,108),(44,119)],'#4f4331')
p(d,[(40,115),(47,99),(48,75),(43,64),(50,66),(52,78),(51,99),(61,114),(55,115),(48,107),(44,117)],'#a17a4b')
l(d,[(48,99),(49,89),(47,77)],'#c49a62',2)
# Branch fan, layers of hanging drooping lanceolate leaves (not round crown)
for cx,cy in [(16,28),(27,15),(43,11),(59,10),(76,18),(93,29),(29,35),(50,28),(72,37),(90,47)]:
 l(d,[(50,60),(cx,cy)],'#655b38',3)
 for j in range(8):
  x=cx+rr.randrange(-8,9);y=cy+rr.randrange(-3,5);h=rr.randrange(13,39)
  dx=rr.choice([-6,-3,2,5]);p(d,[(x,y),(x+4,y+4),(x+dx+4,y+h-6),(x+dx,y+h),(x+dx-2,y+h-9),(x-2,y+6)],rr.choice(['#527e43','#6e9d44','#89b652','#4b8948']),'#466e40')
  l(d,[(x+1,y+3),(x+dx+1,y+h-5)],rr.choice(['#a7ca68','#95b85c','#718f48']))
save('valley_willow',im)
# Three resource source props (harvest availability shown by actual game
# state, independent sprites only).
im=cv(36,34);d=ImageDraw.Draw(im);shadow(d,(3,27,33,33))
for x,y in [(8,22),(16,13),(25,18),(29,23)]:
 l(d,[(18,29),(x,y)],'#636844',2)
 for u,v in [(x-7,y-5),(x+2,y-9),(x+6,y+1)]:leaf(d,(x,y),(u,v),2,'#52844b','#9aba65')
save('resource_wild_tea',im)
im=cv(34,40);d=ImageDraw.Draw(im);shadow(d,(2,33,32,39))
for x,y in [(6,19),(12,6),(19,13),(26,3),(30,18)]:
 l(d,[(x,35),(x-1,y+5)],'#75a868',2);r(d,(x-2,y,x+1,y+9),'#c39965')
 leaf(d,(x,34),(x-5,24),2,'#558c54','#a8c475')
save('resource_river_reed',im)
im=cv(36,36);d=ImageDraw.Draw(im);shadow(d,(3,29,33,35))
for x,y in [(9,20),(17,11),(26,18),(29,24)]:
 l(d,[(17,31),(x,y)],'#60834f',2)
 for u,v in [(x-5,y-3),(x+4,y-5)]:leaf(d,(x,y),(u,v),3,'#627951','#9eae6c')
 for a,b in [(x,y-5),(x+2,y-3),(x-2,y-2)]:e(d,(a-2,b-2,a+2,b+2),'#ab83ab','#715e86');r(d,(a,b,a,b),'#e4bad2')
save('resource_mountain_medicine',im)
# Characters at native 64px grid. Individual professions shape unique hats,
# robe hems and accessories; body/feet and wrist positions change independently.
O='#30262a';SK='#e8b88f';HI='#ffe2b7';SH='#b67965'
styles={
 'tea_master':('#527b63','#88ad81','#34594a','#b89558','#34343b','tea'),
 'boatman':('#547b91','#85abaf','#35566b','#aa7950','#89817d','boat'),
 'herbalist':('#9c779a','#c2a0bc','#705a81','#c7ad73','#403a49','herb'),
 'lin':('#936445','#c49261','#774c37','#997757','#34343b','lin'),
 'lu':('#66766a','#8ea694','#405d56','#8c5d3c','#34343b','lu'),
 'yue':('#c98995','#efbcb7','#ae687c','#6c9778','#34343b','yue'),
 'zhou':('#9d7755','#c1a17b','#735740','#86958d','#9a9390','zhou'),
 'storyteller':('#526181','#8696b1','#394c6a','#bd9566','#b4a9a1','story')}
def npc(n,dir,col):
 if dir=='right':return npc(n,'left',col).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 main,bright,dark,trim,hair,kind=styles[n]
 side=dir=='left';back=dir=='up';front=dir=='down';walk=col>=2
 phase=([0,1,0,-1][col-2] if walk else 0)
 sway=phase; blink=(col==1)
 im=cv(64);d=ImageDraw.Draw(im);shadow(d,(13,55,50,61))
 # Feet swing opposite; planted sole always y59, no pixel below shadow.
 for j,x in enumerate([22,35]):
  z=3 if walk and ((phase>0 and j==1) or (phase<0 and j==0)) else (1 if walk and phase==0 and j==(0 if col==2 else 1) else 0)
  x+= (phase if j==0 else -phase)*(3 if side else 1)
  p(d,[(x,50),(x+7,50),(x+8,55-z),(x+9,58-z),(x+8,59-z),(x,59-z),(x-1,56-z)],O)
  p(d,[(x+1,52),(x+6,52),(x+7,56-z),(x+8,58-z),(x+1,58-z)],'#785742')
  l(d,[(x+1,55-z),(x+6,55-z)],'#b48b63')
 # Silhouette and lower robe, varied length by role
 hem=54 if kind in ['boat','lu'] else 56
 wide=kind in ['lin','boat','tea','zhou']
 p(d,[(23,29),(40,29),(46,34),(48 if wide else 45,43),(43,46),(44,hem),(39,hem+1),(24,hem+1),(19,hem-1),(21,46),(16,43),(17,34)],main,O)
 p(d,[(20,34),(25,31),(28,36),(26,44),(23,50),(24,hem-1),(21,hem-2),(22,45),(18,41)],bright)
 p(d,[(38,32),(44,34),(46,42),(42,45),(41,50),(43,hem-1),(38,hem),(36,50),(36,39)],dark)
 if kind in ('tea','lin','lu'):
  apron='#8a784e' if kind=='tea' else '#365772' if kind=='lin' else '#8c5d3c'
  p(d,[(25,33),(28,33),(29,41),(36,41),(37,33),(39,33),(42,hem-2),(22,hem-2)],apron,O)
  l(d,[(26,42),(25,hem-3)],'#c0ad78' if kind=='tea' else '#a28e70')
 elif kind=='yue':
  p(d,[(23,44),(40,44),(42,55),(38,57),(24,57),(21,54)],'#719879',O)
 elif kind=='boat':
  # patched indigo fisher's breeches, ochre vest and tied waist
  p(d,[(24,33),(27,32),(31,39),(36,33),(39,34),(41,47),(23,47)],'#9a7750',O)
  l(d,[(25,36),(27,45)],'#cda879')
 elif kind=='herb':
  l(d,[(23,52),(32,54),(41,52)],'#d7bfac',2)
 # cross-collar / back stitch
 if back:
  l(d,[(23,32),(32,35),(40,32)],trim,2);l(d,[(31,36),(31,43)],dark,2)
 else:
  p(d,[(24,31),(29,33),(35,39),(31,41),(22,34)],'#e6d6b6',O)
  l(d,[(39,32),(33,38),(28,42)],dark,2)
 l(d,[(21,43),(42,43)],O,4);l(d,[(22,43),(41,43)],trim,2)
 if not back:r(d,(30,42,34,44),'#e1c38d')
 # Independent sleeve motion and hand swing
 for j,x in [(0,18),(1,42)]:
  dy=sway*(2 if j==0 else -2)
  p(d,[(x-2,34),(x+3,33),(x+5,39),(x+3,45+dy),(x-1,46+dy),(x-3,41)],main,O)
  l(d,[(x-1,35),(x-1,40)],bright,2)
  r(d,(x-1,43+dy,x+2,46+dy),SK);l(d,[(x-1,46+dy),(x+2,46+dy)],SH)
 # tools/accessories held or strapped, render before head
 if kind=='tea':
  x=41 if not side else 8;y=42+sway
  e(d,(x-2,y,x+14,y+11),'#86663d',O);e(d,(x-1,y,x+13,y+7),'#ccae72')
  e(d,(x+1,y+1,x+11,y+5),'#658d50')
  l(d,[(x+1,y+2),(x+8,y+1)],'#bad17c')
 elif kind=='boat':
  x=49 if not side else 11
  l(d,[(x-2,47+sway),(x+3,11+sway)],O,4);l(d,[(x-1,47+sway),(x+3,11+sway)],'#b48755',2)
  p(d,[(x,15+sway),(x+1,4+sway),(x+5,3+sway),(x+7,7+sway),(x+4,17+sway)],'#b7905e',O)
 elif kind=='herb':
  x=43 if not side else 9;y=42+sway
  p(d,[(x-2,y),(x+12,y),(x+11,y+12),(x+1,y+13)],'#857346',O);r(d,(x,y+2,x+10,y+9),'#c0a56c')
  for xx in [x+2,x+6,x+9]:l(d,[(xx,y+3),(xx,y+10)],'#8e7549')
  for xx,yy in [(x+2,y-5),(x+6,y-7),(x+10,y-4)]:leaf(d,(x+5,y+3),(xx,yy),2,'#57874d','#accb75')
  e(d,(x+5,y-5,x+9,y-1),'#b78eb5','#755b83')
 elif kind=='lu':
  l(d,[(44,47+sway),(52,35+sway)],O,4);l(d,[(44,47+sway),(52,35+sway)],'#b58459',2)
  p(d,[(46,31+sway),(49,28+sway),(59,35+sway),(55,40+sway),(44,34+sway)],'#ab7b50',O)
 elif kind=='yue':
  x=43 if not side else 8;y=44+sway
  p(d,[(x-2,y),(x+12,y),(x+11,y+10),(x+1,y+11)],'#b28852',O)
  for xx in range(x,x+11,4):l(d,[(xx,y+2),(xx,y+10)],'#795937')
 elif kind in ('zhou','story'):
  x=43 if not side else 10;y=38+sway
  p(d,[(x,y),(x+8,y-3),(x+11,y),(x+2,y+13)],'#dac18c',O);l(d,[(x+2,y+1),(x+7,y-1)],'#fff1c5')
 # Head shape FRONT / SIDE / BACK is genuinely different.
 if back:
  p(d,[(18,16),(24,11),(39,11),(45,16),(47,24),(44,32),(38,35),(24,34),(17,29),(17,21)],hair,O)
  p(d,[(21,18),(26,14),(37,13),(42,17),(43,21),(35,17),(26,20),(21,25)],'#77776f' if kind in ('boat','zhou','story') else '#5b5360')
  l(d,[(25,19),(29,16),(36,17),(40,20)],'#96918a' if kind in ('boat','zhou','story') else '#70636b')
  r(d,(27,32,36,34),SH)
 elif side:
  p(d,[(20,17),(24,12),(39,12),(45,18),(46,26),(43,32),(37,35),(24,34),(19,30),(16,27),(17,23)],SK,O)
  p(d,[(20,19),(26,15),(33,17),(34,21),(28,27),(21,26)],HI)
  if blink:l(d,[(22,24),(25,24)],O)
  else:r(d,(22,22,24,26),O);r(d,(22,22,22,23),'#fff0cc')
  l(d,[(22,29),(25,29)],SH)
  p(d,[(19,17),(24,13),(38,11),(44,15),(46,22),(44,29),(40,29),(38,22),(32,18),(26,19),(22,21),(18,22)],hair,O)
  l(d,[(23,17),(29,14),(36,14),(41,17)],'#b9aea0' if kind in ('boat','zhou','story') else '#6d6267',2)
  r(d,(37,26,40,29),SH);r(d,(38,26,39,27),SK)
 else:
  p(d,[(19,16),(24,12),(39,12),(45,17),(47,25),(44,31),(38,35),(25,35),(20,31),(17,26)],SK,O)
  p(d,[(22,17),(27,14),(37,15),(42,18),(41,25),(36,29),(26,29),(22,25)],HI)
  for x in [25,36]:
   if blink:l(d,[(x,24),(x+3,24)],O)
   else:r(d,(x,23,x+2,26),O);r(d,(x,23,x,24),'#fff1d0')
   l(d,[(x-1,21),(x+2,20)],'#a38b7d' if kind in ('boat','zhou','story') else '#885b4d')
  l(d,[(29,28),(32,29),(34,28)],SH)
  p(d,[(20,16),(25,11),(39,11),(44,15),(47,21),(44,27),(42,25),(41,21),(36,17),(31,17),(27,20),(24,20),(22,26),(19,27),(17,23)],hair,O)
  l(d,[(23,17),(28,14),(34,13),(41,16)],'#b9aea0' if kind in ('boat','zhou','story') else '#665b62',2)
 # age details / different headwear silhouettes
 if kind in ['boat','zhou','story'] and not back:
  p(d,[(23,28),(29,29),(31,30),(36,29),(41,28),(38,34),(33,38),(28,36),(24,33)],'#c8b9aa',O)
  l(d,[(27,31),(31,32),(36,30)],'#837c79')
 if kind=='boat':
  # broad rattan conical hat with curved fibre crown
  p(d,[(7,17),(12,13),(23,7),(30,2),(34,2),(43,7),(54,13),(58,17),(51,20),(13,20)],'#ba9b5b',O)
  p(d,[(13,16),(24,9),(32,4),(40,9),(51,16)],'#e0c486')
  for x in range(16,51,7):l(d,[(32,5),(x,16)],'#a98a55')
  l(d,[(9,17),(55,17)],'#e7d39d',2);l(d,[(13,19),(51,19)],'#866d45')
 elif kind=='tea':
  # tied cloth headband and compact high bun
  p(d,[(23,10),(23,5),(27,2),(36,2),(41,6),(40,12),(25,13)],'#30343a',O)
  l(d,[(25,5),(31,3),(37,5)],'#66636a',2)
  l(d,[(20,15),(28,14),(37,14),(44,16)],'#81985f',3);l(d,[(22,14),(40,14)],'#d0d29c')
  p(d,[(42,15),(48,18),(49,25),(45,23),(42,20)],'#8ca466',O)
 elif kind=='herb':
  # long braid on opposite side of violet robe, brass hairpin
  p(d,[(23,7),(25,3),(35,3),(41,7),(40,12),(24,15)],hair,O)
  l(d,[(24,7),(29,5),(35,6)],'#756676',2)
  p(d,[(40,25),(46,28),(47,36),(44,42),(40,38),(42,32)],hair,O)
  l(d,[(43,29),(44,38)],'#806a7d',2)
  l(d,[(30,9),(45,6)],'#dcc189',2);r(d,(44,5,47,7),'#f4dba4')
  e(d,(40,9,46,14),'#cc9bc5',O);r(d,(43,10,44,11),'#f8d7de')
 elif kind=='story':
  p(d,[(20,15),(19,9),(23,3),(39,3),(44,8),(45,15)],'#42556a',O);l(d,[(22,13),(43,13)],'#c0a47b',2)
 else:
  p(d,[(24,11),(22,6),(27,3),(36,3),(41,7),(39,13),(24,14)],hair,O)
  l(d,[(26,6),(31,4),(36,6)],'#a39b91' if kind=='zhou' else '#6c6265',2)
  if kind=='lin':l(d,[(32,6),(46,9)],'#dfbd77',2)
  elif kind=='lu':l(d,[(20,16),(43,16)],'#50887d',3)
  elif kind=='yue':l(d,[(26,13),(40,13)],'#d28ba2',2)
 return im
# Existing original front idle frames are preserved exactly in new sheet
# where available. Other directions independently drawn to match palette.
orig={'lin':('v03_npcs',False),'lu':('v03_npcs',False),'yue':('v03_npcs',False),'zhou':('v08_actors',True),'storyteller':('v09_actors',True)}
for n in styles:
 sheet=cv(384,256)
 for row,di in enumerate(['down','left','right','up']):
  for col in range(6):
   im=npc(n,di,col)
   if n in orig and row==0:
    old=Image.open(A/orig[n][0]/(n+'.png')).convert('RGBA')
    if col<2:
     im=old.crop((col*64,0,(col+1)*64,64))
    else:
     # Preserve exactly the established front face, hat, clothing silhouette
     # across the walk; only below the old robe hem replace the planted feet.
     old=old.crop((0,0,64,64))
     old.paste(im.crop((0,56,64,64)),(0,56))
     im=old
   sheet.paste(im,(col*64,row*64))
 save(n,sheet,AC,'64px grid foot (32,59)')
 if n in orig:portrait=Image.open(A/orig[n][0]/(n+'_portrait.png')).convert('RGBA')
 else:
  portrait=cv(64);d=ImageDraw.Draw(portrait)
  e(d,(1,1,62,62),'#382a2a');e(d,(3,3,60,60),'#b78650');e(d,(6,6,57,57),'#e2bd83','#755039');e(d,(9,9,54,54),'#a47b58')
  face=sheet.crop((12,1,52,39)).resize((48,46),Image.Resampling.NEAREST)
  layer=cv(64);layer.alpha_composite(face,(8,7));mask=Image.new('L',(64,64));ImageDraw.Draw(mask).ellipse((7,7,56,56),fill=255)
  layer.putalpha(ImageChops.multiply(layer.getchannel('A'),mask));portrait.alpha_composite(layer)
 save(n+'_portrait',portrait,AC,'center')
# Unique resource & recipe icon images. Cropped original resource sprite
# not a whole scene, visually independent and no gameplay state inferred.
for n in ['wild_tea','river_reed','mountain_medicine']:
 im=cv(32);d=ImageDraw.Draw(im)
 if n=='wild_tea':
  for b,t,w in [((14,27),(3,8),4),((14,27),(15,2),5),((15,27),(28,8),5),((15,27),(28,22),3)]:leaf(d,b,t,w,'#527c46','#91b961')
 elif n=='river_reed':
  for x,y in [(7,7),(12,4),(17,9),(22,3),(26,11)]:
   l(d,[(x,y+5),(15,28)],'#a4b16a',2);r(d,(x-2,y,x+1,y+7),'#c8a56c');l(d,[(x-1,y+1),(x-1,y+5)],'#e6d39a')
  l(d,[(10,22),(20,22)],'#9a7651',3)
 else:
  for x,y in [(9,12),(16,7),(23,17)]:
   leaf(d,(16,27),(x,y),4,'#6e8c66','#9bae79')
   e(d,(x-4,y-5,x+3,y+2),'#b084b2','#725978');r(d,(x-1,y-2,x+1,y),'#e6cae1')
 save('item_'+n,im,UI,'center')
for n in ['wild_tea_brew','reed_basket','mountain_tonic']:
 im=cv(32);d=ImageDraw.Draw(im)
 if n=='reed_basket':
  e(d,(4,3,27,22),'#937744','#5d5034');e(d,(7,5,24,18),(0,0,0,0))
  p(d,[(3,14),(29,14),(26,26),(21,29),(10,29),(5,26)],'#ba9f61','#6b603d')
  e(d,(3,12,29,19),'#d1bc7b','#7f7044')
  for x in range(7,27,4):l(d,[(x,19),(x+1,26)],'#8d7848');l(d,[(x+1,19),(x+2,25)],'#e3cb86')
  l(d,[(5,23),(27,23)],'#9e8952')
 else:
  e(d,(3,23,29,29),'#739a93','#486f67')
  p(d,[(5,12),(25,12),(23,23),(18,26),(10,26),(7,23)],'#86ae9f' if n=='wild_tea_brew' else '#96849d','#4e716b')
  l(d,[(7,15),(9,22),(12,24)],'#d4dfc7',2)
  e(d,(4,9,26,16),'#c6d8be','#597d73');e(d,(7,10,23,14),'#9caa5b' if n=='wild_tea_brew' else '#a78078')
  l(d,[(9,11),(16,11)],'#e2d8a0')
  for x,y in [(12,5),(19,4)]:l(d,[(x,y+3),(x+1,y),(x,y-3)],(238,240,218,190))
 save('item_'+n,im,UI,'center')
# Homestead visible actual upgrades, level-specific standalone props.
im=cv(48,56);d=ImageDraw.Draw(im);shadow(d,(3,45,45,55))
# Timber frame supporting a wide clay cistern, water surface visible.
p(d,[(6,20),(42,20),(43,47),(36,53),(12,53),(5,47)],'#6c503c')
for x in [7,38]:
 r(d,(x-2,24,x+3,51),'#563e2d');r(d,(x-1,25,x+1,48),'#c18c58')
p(d,[(9,15),(15,8),(33,8),(40,15),(42,29),(39,44),(32,49),(15,49),(9,43),(6,29)],'#8d6548','#574835')
p(d,[(11,16),(17,12),(31,12),(37,17),(39,30),(36,43),(31,46),(16,46),(11,41),(9,29)],'#b08b64')
for y in [23,36]:
 l(d,[(10,y),(39,y)],'#775b43',2);l(d,[(12,y-1),(37,y-1)],'#d1ac7c')
e(d,(8,8,40,22),'#675b46');e(d,(10,8,38,18),'#d0ba8a');e(d,(14,10,34,16),'#4a8790','#3b666c');l(d,[(17,11),(28,11)],'#a3cebd')
r(d,(7,43,41,47),'#775438');l(d,[(8,43),(40,43)],'#c8a16e')
save('reservoir_tier1',im)
# Roof catcher with visible rain gutter, copper pipe and broad catch trough.
im=cv(80,64);d=ImageDraw.Draw(im);shadow(d,(3,51,76,63))
for x in (9,70):
 r(d,(x-3,20,x+3,58),'#614730');r(d,(x-1,21,x+1,55),'#b98a57')
p(d,[(4,29),(17,11),(58,11),(77,29),(75,34),(4,34)],'#34484a')
for y in [14,20,26]:
 left=17-(y-14)//2;right=58+(y-14)
 for x in range(left,right,7):
  p(d,[(x,y),(x+5,y),(x+6,y+5),(x+1,y+5)],'#6b7c7d','#3c4e50');l(d,[(x+1,y+1),(x+5,y+1)],'#a7b0a7')
l(d,[(6,32),(75,32)],'#9ca89b',4);l(d,[(5,31),(76,31)],'#c1c7b4',2)
l(d,[(70,34),(70,42),(61,46)],'#493b32',5);l(d,[(70,35),(70,42),(61,46)],'#c29a67',3)
p(d,[(14,44),(65,44),(72,49),(69,60),(12,60),(8,49)],'#675642')
p(d,[(13,45),(65,45),(70,49),(65,54),(15,54),(10,49)],'#b0aa91','#6f7161')
p(d,[(16,46),(63,46),(67,49),(63,51),(17,51),(13,49)],'#4d9198')
l(d,[(19,47),(37,47)],'#9dd4cb');l(d,[(44,50),(61,50)],'#85c4be')
for x in [16,30,45,60]:l(d,[(x,54),(x,58)],'#90826a')
save('reservoir_tier2',im)
# Tiny independent destination icons: tea terrace leaves/pavilion and creek
# boat/arching pale water. No screenshot or map background.
im=cv(32);d=ImageDraw.Draw(im);shadow(d,(1,24,30,31))
p(d,[(1,23),(8,13),(15,6),(23,13),(31,24),(28,29),(4,29)],'#628951','#426940')
for y,x in [(15,7),(21,4),(26,3)]:
 p(d,[(x,y),(31-x,y),(30-x,y+3),(x+1,y+3)],'#94b96a','#55794b')
for x,y in [(10,13),(18,12),(23,20),(11,22)]:
 leaf(d,(x,y+4),(x-3,y-3),2,'#437645','#9ec775')
 leaf(d,(x,y+4),(x+4,y-4),2,'#528749','#b7d382')
save('tea_hills',im,UI,'center')
im=cv(32);d=ImageDraw.Draw(im);shadow(d,(2,24,29,31))
p(d,[(3,15),(8,11),(24,10),(30,15),(28,24),(21,28),(8,27),(2,22)],'#4f9d9f','#376f76')
l(d,[(7,18),(13,17),(18,17)],'#9ed5cd');l(d,[(16,24),(24,23)],'#9ed5cd')
p(d,[(3,13),(10,10),(21,10),(29,14),(25,20),(16,22),(8,19)],'#8d6545','#594835')
p(d,[(6,13),(11,11),(21,11),(26,14),(21,17),(10,17)],'#c49d67','#79563c')
l(d,[(11,12),(12,17)],'#79563c');l(d,[(19,12),(20,17)],'#79563c')
l(d,[(13,14),(27,5)],'#b88d58',2)
save('creek_valley',im,UI,'center')
(P/'manifest.json').write_text(json.dumps({'origin':'All original hand-painted native pixels, no sampled concept art or outside assets','assets':M},ensure_ascii=False,indent=2))
