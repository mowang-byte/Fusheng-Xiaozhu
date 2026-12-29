from PIL import Image, ImageDraw
from pathlib import Path
from random import Random
ROOT=Path(__file__).resolve().parents[1]/'assets'
rng=Random(3517)
def img(w,h):return Image.new('RGBA',(w,h))
def p(im,pts,c,o=None):ImageDraw.Draw(im).polygon(pts,fill=c,outline=o)
def r(im,b,c,o=None):ImageDraw.Draw(im).rectangle(b,fill=c,outline=o)
def e(im,b,c,o=None):ImageDraw.Draw(im).ellipse(b,fill=c,outline=o)
def l(im,pts,c,w=1):ImageDraw.Draw(im).line(pts,fill=c,width=w)
O='#34332d';B='#54392b';g0='#34572e';g1='#45733a';g2='#62963c';g3='#87b84b';g4='#b8d75b';g5='#e0e889'
def leaf(im,x,y,side,s,c,edge=None):
 pts=[(x,y),(x+side*s,y-s//3),(x+side*(s+1),y+s//3+1),(x+side*(s//2+1),y+s),(x,y+s+1)]
 pts=[(max(1,min(im.width-2,px)),max(1,min(im.height-2,py))) for px,py in pts]
 p(im,pts,c,edge)
 if s>4:l(im,[(x+side,y+1),(x+side*(s-1),y)],g4,1)
def grass(im,x,y,s,colors=(g0,g1,g3)):
 p(im,[(x,y),(x-s,y-s),(x-2,y-s//2),(x-2,y-s-3),(x+1,y-s),(x+3,y-s-1),(x+4,y-s//2),(x+s,y-s),(x+5,y-1)],colors[0])
 p(im,[(x,y-1),(x-s+2,y-s+2),(x-1,y-s//2),(x-1,y-s-1),(x+1,y-s+1),(x+4,y-1)],colors[1])
 l(im,[(x-1,y-s),(x+1,y-3)],colors[2])
def willow():
 im=img(96,128)
 e(im,(16,114,80,126),(46,60,31,70))
 # Root flare and rugged branching main trunk
 p(im,[(40,121),(31,120),(40,115),(43,103),(44,86),(41,67),(34,55),(21,43),(22,37),(33,42),(43,50),(48,40),(47,24),(54,21),(58,40),(57,56),(65,43),(76,36),(79,40),(68,51),(60,66),(55,85),(55,105),(61,117),(69,120),(60,123),(51,120),(43,124)],B,O)
 p(im,[(44,121),(46,110),(48,94),(46,76),(42,63),(34,52),(26,44),(31,44),(45,55),(51,45),(51,26),(55,26),(55,48),(52,69),(57,63),(65,50),(72,45),(60,64),(52,83),(52,103),(56,115),(61,119),(54,119),(50,115),(46,120)],'#88623d')
 l(im,[(48,106),(50,91),(47,75),(44,65),(37,57)],'#b2874e',2)
 l(im,[(52,114),(51,106),(52,98)],'#aa7748',2)
 for y,x in [(104,47),(90,50),(79,45),(68,47),(114,44)]:l(im,[(x,y),(x+4,y-4)],'#60402b',2)
 # silhouette arcing foliage, layered lobes
 p(im,[(5,32),(8,21),(17,15),(23,7),(33,8),(43,3),(57,2),(68,6),(78,7),(88,17),(93,33),(96-2,44),(91,57),(94,78),(89,96),(84,87),(81,102),(74,91),(69,81),(63,91),(59,73),(49,61),(44,79),(40,72),(35,91),(30,81),(24,99),(18,89),(14,74),(7,87),(5,69),(1,58),(4,42)],g0,'#334b2e')
 p(im,[(7,31),(10,23),(19,19),(26,10),(34,11),(44,5),(55,5),(68,9),(78,11),(86,18),(92,33),(88,49),(84,59),(87,80),(83,85),(80,74),(75,59),(70,57),(69,73),(64,69),(57,54),(50,47),(43,54),(39,66),(31,66),(25,84),(20,69),(11,64),(6,55)],g1)
 p(im,[(11,28),(19,19),(28,13),(34,14),(42,8),(56,7),(67,12),(77,17),(84,22),(88,32),(84,39),(76,34),(73,42),(65,35),(60,41),(51,29),(44,38),(37,33),(29,42),(24,33),(17,43),(12,38)],g2)
 # falling strands, dark masked branches layered (independent tapered ribbons)
 strands=[(13,32,10,83),(19,28,18,75),(26,17,24,94),(33,15,34,89),(40,14,42,72),(47,9,49,61),
          (53,9,58,73),(60,14,63,87),(67,17,73,95),(75,23,80,102),(83,31,88,92),(90,42,91,79)]
 for i,(x0,y0,x1,y1) in enumerate(strands):
  # curving axis
  pts=[(x0,y0),(int(x0+(x1-x0)*.35)-2,y0+(y1-y0)//3),(x1-1,y1-13),(x1,y1)]
  l(im,pts,g0,5);l(im,pts,g2,2)
  for j,y in enumerate(range(y0+3,y1-3,6)):
   f=(y-y0)/(y1-y0)
   x=int(x0+(x1-x0)*f)-int(2*(1-f))
   x=max(7,min(88,x))
   side=-1 if (j+i)%2==0 else 1
   size=max(3,min(6,6-int(f*2)))
   c=[g1,g2,g3,g4][(j+i*3)%4]
   leaf(im,x,y,side,size,c,g0 if j%3==0 else None)
   if j%2==0:leaf(im,x,y+3,-side,size-1,g3 if i%2 else g4)
  l(im,[(x1,y1-8),(x1,y1-2)],g3)
 # broad sunlit crown highlights
 for cx,cy in [(18,24),(25,18),(33,13),(43,10),(52,11),(62,15),(70,18),(80,24)]:
  for dx,dy in [(-4,2),(0,-1),(4,2),(-1,5)]:
   side=-1 if dx<0 else 1
   leaf(im,cx+dx,cy+dy,side,rng.randint(3,5),rng.choice([g3,g4,g4,g5]))
 # fine leaf strands overlay the chunky canopy; dark tapered lines establish
 # the characteristic willow drape, with alternating small lanceolate leaflets
 for n,(sx,sy,ex,ey) in enumerate([(12,27,8,88),(18,22,16,83),(24,20,21,98),(34,17,31,91),(42,16,38,79),(59,16,60,82),(65,19,68,99),(73,22,77,108),(81,29,86,100),(88,35,90,92)]):
  curve=[(sx,sy),(int((sx+ex)/2)-2,sy+(ey-sy)//2),(ex,ey)]
  l(im,curve,g0,2)
  l(im,[(sx+1,sy+1),(int((sx+ex)/2)-1,sy+(ey-sy)//2),(ex,ey-1)],g2,1)
  for j,y in enumerate(range(sy+3,ey-2,5)):
   t=(y-sy)/(ey-sy);x=int(sx+(ex-sx)*t-2*min(t,1-t))
   sign=-1 if (j+n)%2 else 1
   p(im,[(x,y),(x+2*sign,y-1),(x+3*sign,y+1),(x+2*sign,y+4),(x,y+3)],g3 if (n+j)%3 else g4)
   if (n+j)%3==0:r(im,(x+sign,y,x+sign,y+1),g5)
 # little grasses at the base
 for x,y,s in [(32,124,8),(38,125,6),(60,124,6),(63,123,7),(66,121,4)]:grass(im,x,y,s)
 return im
def shrub():
 im=img(48,32);e(im,(2,23,45,30),(38,53,28,70))
 p(im,[(3,24),(2,19),(6,15),(4,12),(9,7),(14,8),(19,3),(25,5),(29,2),(34,7),(41,7),(45,14),(46,21),(41,26),(33,27),(27,29),(17,28),(11,28)],g0,'#314531')
 for x,y,s in [(8,12,5),(14,8,6),(20,10,7),(28,9,7),(36,11,6),(39,16,6),(9,19,7),(17,18,7),(26,15,9),(35,21,7),(20,24,6)]:
  p(im,[(x-s,y),(x-3,y-s),(x+2,y-s),(x+s,y-1),(x+s-1,y+4),(x+1,min(y+s,30)),(x-s+1,y+3)],rng.choice([g1,g2,g3]),g0)
  leaf(im,x-2,y-1,-1,s-2,g3);leaf(im,x+1,y-3,1,s-2,g4)
  l(im,[(x,y),(x,y+4)],g1)
 for x,y,s in [(5,28,4),(8,29,6),(29,28,5),(41,28,4)]:grass(im,x,y,s)
 for x,y in [(12,13),(22,8),(32,12),(37,17)]:r(im,(x,y,x+1,y+1),'#e5ea9f')
 return im
def yellow():
 im=img(40,32);e(im,(2,24,37,30),(50,61,32,45))
 for x,y,s in [(7,28,6),(10,27,7),(17,29,8),(23,27,6),(30,28,8),(33,27,4)]:grass(im,x,y,s)
 for x,y in [(7,13),(15,7),(22,13),(28,6),(33,16),(17,20),(6,21)]:
  end=26+rng.randrange(4)
  l(im,[(x,y+2),(x-1,end)],g0,2);l(im,[(x,y+2),(x,end)],g3,1)
  if y+7<26:leaf(im,x,y+7,1,4,g2)
  if y+10<25:leaf(im,x,y+10,-1,4,g3)
  p(im,[(x-4,y-1),(x-2,y-3),(x-1,y-5),(x+2,y-4),(x+3,y-2),(x+5,y),(x+3,y+3),(x+1,y+4),(x-2,y+4),(x-5,y+2)],'#d59d32','#7c7435')
  r(im,(x-3,y-1,x+3,y+1),'#f7cf4b');r(im,(x-1,y-3,x+1,y+3),'#ffdb61')
  r(im,(x-1,y-1,x+1,y+1),'#b56f28');r(im,(x-2,y-3,x-1,y-2),'#fff4a6')
 return im
def stones():
 im=img(64,28)
 for x,y,w,h in [(2,12,16,9),(18,8,17,9),(37,4,21,10),(34,18,17,8),(51,15,10,7),(14,21,9,4)]:
  e(im,(x,y+2,x+w,y+h),(64,68,45,68))
  p(im,[(x,y+3),(x+3,y+1),(x+w-4,y),(x+w,y+4),(x+w-3,y+h-1),(x+5,y+h)],'#84847a','#655d50')
  p(im,[(x+1,y+3),(x+4,y+2),(x+w-4,y+1),(x+w-2,y+4),(x+w-5,y+h-3),(x+5,y+h-2)],'#c9c4ad')
  l(im,[(x+2,y+4),(x+5,y+2),(x+w-5,y+2)],'#e6d9be')
  l(im,[(x+6,y+5),(x+8,y+4),(x+w-5,y+4)],'#b0ad9c')
  if w>14:
   l(im,[(x+w-3,y+5),(x+w-8,y+4),(x+w-10,y+5)],'#a29b86')
 return im
def rack():
 im=img(48,72)
 e(im,(2,61,45,70),(55,43,27,58))
 # frame supports, angled rear braces
 for x,y,h in [(7,11,57),(37,11,57),(13,7,51),(42,7,51)]:
  p(im,[(x-2,y),(x+3,y),(x+4,y+1),(x+4,y+h),(x-2,y+h),(x-3,y+h-2)],'#5a3928','#392c23')
  r(im,(x-1,y+1,x+1,y+h-1),'#ac7040')
  l(im,[(x-1,y+3),(x-1,y+h-3)],'#e2ad66')
  l(im,[(x+2,y+3),(x+2,y+h-1)],'#7d4d30')
  r(im,(x-2,y+1,x+3,y+3),'#c38d4d')
 for y in (11,33,57):
  p(im,[(4,y),(42,y),(43,y+5),(4,y+6)],'#60432a','#392c23')
  l(im,[(6,y+1),(40,y+1)],'#d09c58',2)
  for x in (8,38):r(im,(x-1,y+2,x+1,y+4),'#d8ba77','#745037')
 # Two wicker/wheat trays
 for y in (20,44):
  e(im,(7,y-7,40,y+8),'#755031','#3e2e25')
  e(im,(8,y-9,39,y+5),'#c58d48','#63452c')
  e(im,(11,y-6,36,y+3),'#ebc97a','#a36a37')
  for _ in range(32):
   x=rng.randint(12,35); z=rng.randint(y-5,y+1)
   if ((x-23.5)/12.0)**2+((z-y+2)/4)**2 <= 1:
    r(im,(x,z,x+1,z),rng.choice(['#b97933','#fff0ad','#d69a4c','#e3b458']))
  for x in range(10,38,4):l(im,[(x,y+4),(x+1,y+6)],'#e7bc77')
 return im
def pot():
 im=img(32,40);e(im,(4,33,29,38),(50,35,24,67))
 p(im,[(9,10),(24,10),(27,16),(29,27),(26,34),(22,37),(11,37),(7,34),(4,27),(6,16)],'#794135','#432e27')
 p(im,[(9,14),(13,13),(12,21),(14,28),(13,33),(11,34),(8,30),(6,25),(8,18)],'#b77551')
 p(im,[(22,14),(25,18),(27,27),(24,33),(21,35),(20,29),(22,24)],'#5e3a30')
 for y,x in [(18,11),(24,9),(29,11)]:l(im,[(x,y),(20,y+1),(25,y-1)],'#9c573d')
 e(im,(8,6,25,15),'#c58a53','#58352a');e(im,(10,8,23,13),'#543931')
 # tied fabric cloth lid
 p(im,[(7,9),(9,4),(14,3),(20,4),(25,7),(27,11),(23,12),(24,17),(20,14),(16,18),(13,14),(9,16),(10,12)],'#bd503c','#6b352f')
 p(im,[(9,8),(13,5),(20,6),(23,8),(20,12),(16,11),(12,14),(12,9)],'#e67950')
 l(im,[(8,11),(13,12),(20,12),(25,10)],'#f1b370',2)
 r(im,(22,11,24,13),'#b98246','#50372c')
 return im
def moon():
 im=img(32,32);o='#3b3029'
 p(im,[(16,3),(20,3),(24,6),(27,10),(28,17),(25,23),(20,27),(13,28),(7,25),(4,21),(3,15),(4,10),(8,6),(12,4),(12,7),(9,11),(10,16),(14,19),(20,19),(24,16),(25,12),(23,8),(19,5)],'#e0b863',o)
 p(im,[(16,5),(20,6),(23,9),(24,13),(22,17),(17,21),(12,20),(8,17),(7,12),(9,8),(6,11),(5,15),(6,20),(10,24),(15,26),(21,24),(25,20),(26,15),(24,10),(21,7)],'#fce3a0')
 for x,y in [(5,24),(26,4),(23,1)]:
  l(im,[(x-1,y),(x+1,y)],'#fbeab6');l(im,[(x,y-1),(x,y+1)],'#fbeab6')
 return im
names={'willow':willow,'shrub':shrub,'yellow_flowers':yellow,'stepping_stones':stones,'drying_rack':rack,'clay_pot':pot}
if __name__=='__main__':
 for name,fn in names.items():fn().save(ROOT/'decor'/f'{name}.png')
 moon().save(ROOT/'ui/moon.png')
