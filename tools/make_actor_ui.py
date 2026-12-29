from PIL import Image, ImageDraw
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]/'assets'
(ROOT/'actors').mkdir(parents=True,exist_ok=True)
(ROOT/'ui').mkdir(parents=True,exist_ok=True)
def canvas(w,h=None):return Image.new('RGBA',(w,h or w))
def p(im,points,c,outline=None):
 d=ImageDraw.Draw(im);d.polygon(points,fill=c,outline=outline)
def r(im,box,c,outline=None):ImageDraw.Draw(im).rectangle(box,fill=c,outline=outline)
def line(im,pts,c,w=1):ImageDraw.Draw(im).line(pts,fill=c,width=w)
def oval(im,box,c,outline=None):ImageDraw.Draw(im).ellipse(box,fill=c,outline=outline)
OUT='#29202a'; HAIR='#211f2b'; HAIRM='#3b3445'; HIGHL='#50495a'; HAIRS='#131724'
SKIN='#f9c5a0'; SKSH='#d88771'; SKHI='#ffe3b5'; RED='#b43132'; REDHI='#f25244'; REDSH='#7a252c'
TEAL='#287e80'; TEALHI='#56b7ad'; TEALSH='#23535e'; TEALMID='#369b95'; BELT='#614136'; GOLD='#d3a065'
def player(direction,col):
 im=canvas(64)
 if direction=='right':return player('left',col).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 front=direction=='down'; side=direction=='left'; back=direction=='up'
 walk=2<=col<=5; use=col>=6; step=[0,1,0,-1][col-2] if walk else 0
 phase = 1 if col in (1,4) else 0
 # shadow anchored to constant feet y59
 oval(im,(16,55,48,61),(46,39,35,63))
 # pants, feet / walking foreshortening, keep planted sole y59
 lstep=1 if step==1 else (-3 if step==-1 else 0)
 rstep=1 if step==-1 else (-3 if step==1 else 0)
 if step==1:lstep=0
 if step==-1:rstep=0
 for x,o in [(22,lstep),(34,rstep)]:
  p(im,[(x,47),(x+8,47),(x+8,53+o),(x+11,54+o),(x+11,59+o),(x+1,59+o),(x-1,57+o),(x-1,52+o)],OUT)
  r(im,(x+1,48,x+7,53+o),TEALSH)
  p(im,[(x,54+o),(x+6,54+o),(x+10,56+o),(x+10,58+o),(x+1,58+o)],'#684338')
  r(im,(x+1,55+o,x+6,55+o),'#986448')
  line(im,[(x+1,59+o),(x+10,59+o)],'#151821')
 # scarf tail visible behind
 if front or side:
  p(im,[(26,32),(22,32),(18,37),(12,36+step-phase),(8,38+step-phase),(9,43+step-phase),(15,42+step-phase),(21,43),(28,37)],OUT)
  p(im,[(25,33),(22,34),(18,39),(11,38+step-phase),(10,41+step-phase),(16,40+step-phase),(21,42),(27,37)],RED)
  line(im,[(12,39+step-phase),(17,39+step-phase),(22,35)],REDHI,2)
 # torso robe silhouette
 p(im,[(23,29),(38,29),(43,33),(46,43),(43,46),(44,53),(40,54),(24,54),(20,52),(22,44),(18,43),(18,35)],OUT)
 p(im,[(24,31),(38,31),(42,34),(43,43),(40,44),(42,51),(39,52),(24,52),(22,50),(24,43),(20,41),(20,35)],TEAL)
 p(im,[(24,32),(28,34),(28,46),(26,50),(23,50),(25,43),(21,40),(21,35)],TEALHI)
 p(im,[(38,34),(41,36),(41,42),(39,44),(41,50),(38,51),(36,48),(36,38)],TEALSH)
 p(im,[(29,42),(32,43),(33,50),(31,51),(28,50)],TEALMID)
 if back:
  line(im,[(31,34),(31,41),(30,50)],TEALSH,2)
  line(im,[(24,37),(28,38)],TEALHI,2)
 else:
  p(im,[(24,32),(27,32),(35,40),(30,42),(22,33)],'#eee2ba')
  line(im,[(36,33),(33,39),(28,43)],TEALSH,2)
  line(im,[(26,47),(26,51)],'#a0d7b4',1)
 # belt
 r(im,(21,43,42,46),OUT)
 r(im,(22,44,41,45),BELT)
 if not back:
  r(im,(30,43,34,46),GOLD,OUT)
  r(im,(31,44,33,45),'#e3b57c')
 # sleeve hands move around body
 armshift=(1 if col==3 else -1 if col in (4,5) else 0)
 if use:
  armshift=[-4,-8,-2][col-6]
 p(im,[(19,34),(23,35),(24,42+armshift),(22,46+armshift),(18,45+armshift),(17,38)],OUT)
 p(im,[(20,35),(22,36),(22,42+armshift),(19,44+armshift),(18,38)],TEALHI)
 r(im,(18,42+armshift,22,44+armshift),SKIN,OUT)
 p(im,[(40,33),(44,35),(45,42-armshift//2),(42,46-armshift//2),(39,43-armshift//2),(40,38)],OUT)
 p(im,[(41,34),(43,36),(43,42-armshift//2),(41,43-armshift//2),(40,39)],TEALMID)
 r(im,(40,42-armshift//2,44,45-armshift//2),SKIN,OUT)
 # head + bun: stable top/bottom frame. intentional pixel bangs, sideburns
 p(im,[(26,3),(37,3),(42,7),(42,13),(39,16),(25,16),(21,12),(21,7)],OUT)
 p(im,[(26,4),(36,4),(40,7),(40,11),(37,13),(26,13),(23,10),(23,7)],HAIR)
 line(im,[(25,6),(29,5),(36,6)],HAIRM,2)
 line(im,[(25,12),(37,12)],REDHI,2)
 # face silhouette differs side/back
 if side:
  p(im,[(19,17),(23,12),(38,12),(45,17),(46,27),(43,32),(38,34),(23,33),(19,30),(16,28),(16,24),(18,22)],OUT)
  p(im,[(20,18),(25,15),(37,15),(42,19),(43,27),(40,31),(36,32),(24,32),(20,30),(18,27),(19,24)],SKIN)
  p(im,[(21,19),(28,17),(32,17),(30,21),(23,21),(21,24),(20,24)],SKHI)
  r(im,(19,23,20,26),OUT)
  r(im,(20,23,20,23),'#fff6db')
  r(im,(19,28,22,29),SKSH)
  r(im,(26,28,28,29),'#ce8268')
  p(im,[(23,13),(35,11),(42,13),(46,17),(46,26),(43,30),(39,29),(38,24),(34,20),(29,18),(24,19),(21,21),(17,22),(17,19),(19,16)],HAIR,OUT)
  p(im,[(21,16),(27,13),(35,13),(41,15),(44,19),(43,21),(38,18),(32,16),(26,17),(21,19)],HAIRM)
  line(im,[(24,16),(29,14),(36,14),(40,16)],HIGHL)
  r(im,(37,26,40,29),SKSH,OUT);r(im,(38,26,39,27),SKIN)
  if col==1:line(im,[(22,24),(24,24)],OUT)
  else:r(im,(22,22,24,26),OUT);r(im,(22,22,22,23),SKHI)
  r(im,(19,27,21,28),SKSH)
 elif back:
  p(im,[(20,15),(25,11),(39,11),(45,15),(48,23),(46,32),(39,35),(24,34),(17,29),(17,21)],OUT)
  p(im,[(21,16),(26,12),(38,12),(44,16),(46,23),(44,31),(38,33),(24,32),(19,28),(19,21)],HAIR)
  p(im,[(22,17),(26,14),(34,13),(39,15),(42,17),(39,18),(31,16),(25,20),(21,25)],HAIRM)
  line(im,[(24,20),(29,17),(34,17),(37,19)],HIGHL)
  line(im,[(43,23),(43,29),(38,32)],HAIRS,2)
  r(im,(27,32,36,34),SKSH)
 else:
  p(im,[(19,16),(24,12),(39,12),(44,17),(46,26),(42,31),(37,34),(26,34),(21,32),(17,27),(17,21)],OUT)
  p(im,[(21,17),(25,14),(37,14),(42,18),(43,26),(40,30),(36,32),(26,32),(22,30),(19,26),(19,21)],SKIN)
  p(im,[(23,18),(28,15),(36,15),(40,18),(40,22),(37,22),(37,27),(24,27),(23,24)],SKHI)
  r(im,(19,26,21,28),SKSH);r(im,(41,25,43,28),SKSH)
  r(im,(23,29,25,30), '#e58471');r(im,(38,29,40,30),'#e58471')
  for x in (25,36):
   r(im,(x,23,x+3,27),OUT);r(im,(x+1,23,x+1,24),'#fef5db')
  r(im,(31,29,33,29),'#a4675a')
  p(im,[(21,15),(26,11),(38,11),(44,15),(47,21),(46,27),(42,28),(42,22),(39,19),(35,19),(35,17),(31,16),(30,20),(26,23),(24,23),(23,26),(19,27),(17,24),(17,20)],HAIR,OUT)
  p(im,[(20,19),(25,15),(31,13),(37,13),(41,15),(44,18),(40,17),(35,16),(30,17),(27,20),(22,22)],HAIRM)
  line(im,[(24,17),(28,15),(33,14),(37,14)],HIGHL,2)
  line(im,[(19,23),(23,21)],HAIRS,2)
  if col==1:
   for x in (25,36):
    r(im,(x,23,x+3,27),SKHI);r(im,(x,25,x+3,25),OUT)
 # scarf collar
 p(im,[(22,32),(27,33),(39,32),(42,34),(40,37),(33,38),(25,36)],OUT)
 p(im,[(23,33),(28,34),(39,33),(40,34),(39,36),(33,37),(26,35)],RED)
 line(im,[(25,34),(31,35+phase),(38,34)],REDHI,1)
 if back and phase:r(im,(26,36,29,37),REDSH)
 # visible red bun tie
 line(im,[(26,11),(35,11),(39,12)],REDHI,1)
 # tool arc: a plain wood hoe, separate action frame
 if use:
  if front or side:
   endpoints=[((42,42),(14,53)),((43,31),(54,12) if front else (6,12)),((42,45),(10,52))][col-6]
  else:endpoints=[((40,41),(51,29)),((40,29),(51,8)),((41,42),(55,36))][col-6]
  start,end=endpoints
  line(im,[start,end],OUT,5);line(im,[start,end],'#aa7545',3);line(im,[(start[0],start[1]-1),(end[0],end[1]-1)],'#e1b477',1)
  ex,ey=end
  p(im,[(ex-3,ey-4),(ex+3,ey-3),(ex+5,ey+5),(ex+1,ey+8),(ex-5,ey+3)],OUT)
  p(im,[(ex-2,ey-3),(ex+2,ey-2),(ex+3,ey+4),(ex+1,ey+6),(ex-4,ey+2)],'#708495')
  line(im,[(ex-3,ey+2),(ex+1,ey+6)],'#bcc6c6',1)
 return im
def cat(col):
 im=canvas(32)
 o='#43282a';dark='#ad5b2b'; mid='#df8a30'; hi='#f9b34e'; white='#fff0cf'
 oval(im,(5,26,28,30),(50,32,22,66))
 y=1 if col in (3,5) else -1 if col==4 else 0
 p(im,[(22,21),(26,18),(27,13+y),(24,9+y),(26,7+y),(30,10+y),(30,17+y),(27,23),(24,25)],o)
 p(im,[(23,21),(27,17),(28,13+y),(26,10+y),(27,9+y),(29,11+y),(29,17+y),(26,22)],mid)
 oval(im,(6,13,25,26),mid,o)
 p(im,[(8,15),(10,13),(20,14),(24,19),(23,22),(18,24),(10,23)],hi)
 p(im,[(8,15),(7,10),(9,5),(13,7),(15,10),(20,10),(23,5),(25,6),(26,13),(27,17),(25,22),(20,24),(12,23),(7,20),(6,17)],o)
 p(im,[(9,14),(8,10),(10,7),(13,9),(15,11),(20,11),(23,7),(24,8),(25,14),(26,17),(24,21),(19,22),(13,22),(8,19),(7,17)],mid)
 p(im,[(9,8),(11,9),(12,12),(9,12)],'#f6b1a2');p(im,[(23,8),(24,12),(21,12)],'#f6b1a2')
 p(im,[(9,15),(12,12),(17,14),(22,12),(25,15),(22,17),(17,19),(12,17)],hi)
 p(im,[(9,18),(13,17),(16,18),(18,16),(21,17),(24,18),(23,21),(20,23),(12,22)],white)
 line(im,[(14,12),(15,14)],dark,2);line(im,[(18,12),(18,15)],dark,2)
 line(im,[(22,15),(24,15)],dark,2)
 for x in [12,21]:
  r(im,(x,16,x+1,18),o) if col!=1 else line(im,[(x,17),(x+2,17)],o)
 r(im,(16,18,18,19),'#b65050');r(im,(17,20,17,21),o)
 # moving feet
 for x,d in [(9,(-2 if col==3 else -1 if col==4 else 0)),(19,(-2 if col==5 else -1 if col==2 else 0))]:
  r(im,(x,24+d,x+5,29+d),o);r(im,(x+1,24+d,x+4,28+d),white)
 return im
def chicken(col):
 im=canvas(32);o='#463032';iv='#e9dbc2';hi='#fff6d6';sh='#b3a185'
 oval(im,(3,26,28,30),(50,32,22,58))
 # feet gait, head tilt for peck
 for x,k in [(12,-1 if col==1 else 0),(18,-1 if col==2 else 0)]:
  line(im,[(x,22),(x,27+k),(x+3,28+k)],o,3);line(im,[(x,23),(x,27+k),(x+3,27+k)],'#d79b43',1)
 p(im,[(6,19),(4,13),(2,10),(6,9),(10,13),(10,9),(13,12),(14,16),(21,15),(26,18),(25,24),(20,27),(11,27),(5,24)],o)
 p(im,[(6,19),(5,13),(4,11),(7,12),(11,15),(12,11),(14,17),(21,16),(25,19),(24,24),(19,26),(11,26),(6,23)],iv)
 p(im,[(8,17),(13,15),(20,17),(20,22),(15,24),(10,23),(8,21)],hi)
 line(im,[(9,19),(12,20),(14,23),(19,22)],sh,1)
 # neck+head moves down for peck
 y=9 if col==3 else 0
 x=0
 p(im,[(19+x,17),(17+x,12+y),(18+x,8+y),(20+x,8+y),(20+x,5+y),(22+x,4+y),(23+x,7+y),(25+x,5+y),(27+x,8+y),(27+x,11+y),(30+x//2,13+y),(27+x//2,16+y),(27,21),(23,23)],o)
 p(im,[(19+x,16),(18+x,12+y),(19+x,9+y),(25+x,9+y),(26+x,12+y),(25+x,16+y),(25,20),(23,21)],hi)
 r(im,(21+x,6+y,22+x,8+y),'#d95144',o);r(im,(24+x,6+y,25+x,8+y),'#d95144')
 r(im,(24+x,11+y,25+x,12+y),o);p(im,[(26+x//2,12+y),(29+x//2,13+y),(27+x//2,15+y),(25+x//2,14+y)],'#f1ab4a',o)
 r(im,(25+x//2,15+y,26+x//2,17+y),'#d04a34')
 return im
def sheets():
 a=canvas(576,256)
 for row,d in enumerate(['down','left','right','up']):
  for col in range(9):a.paste(player(d,col),(col*64,row*64))
 a.save(ROOT/'actors/player.png')
 c=canvas(192,64)
 for i in range(6):
  s=cat(i);c.paste(s,(i*32,0));c.paste(s.transpose(Image.Transpose.FLIP_LEFT_RIGHT),(i*32,32))
 c.save(ROOT/'actors/cat.png')
 c=canvas(128,64)
 for i in range(4):
  s=chicken(i);c.paste(s,(i*32,0));c.paste(s.transpose(Image.Transpose.FLIP_LEFT_RIGHT),(i*32,32))
 c.save(ROOT/'actors/chicken.png')
def icon(name):
 im=canvas(32);o='#38292a';steel='#648390';shi='#bfd1c9';wood='#9a5c36';wh='#e2b475'
 if name in ('hoe','axe'):
  line(im,[(5,27),(21,9)],o,7);line(im,[(5,27),(21,9)],wood,5);line(im,[(4,26),(20,8)],wh,1)
  if name=='hoe':pts=[(18,4),(23,4),(25,7),(29,15),(26,19),(20,12),(17,9)]
  else:pts=[(18,5),(23,3),(25,6),(23,10),(29,15),(26,20),(21,18),(16,13)]
  p(im,pts,steel,o);line(im,[(25,9),(28,15),(26,17)],shi,2);line(im,[(18,6),(23,6)],'#415361',2)
 elif name=='watering_can':
  p(im,[(8,11),(12,11),(13,8),(15,5),(21,5),(24,8),(24,12),(27,12),(29,16),(29,21),(26,24),(22,24),(20,29),(8,29),(5,25),(5,20),(1,14),(2,10),(5,9)],o)
  p(im,[(7,12),(11,13),(13,15),(14,9),(16,7),(20,7),(22,9),(22,13),(26,14),(27,16),(27,21),(24,23),(22,23),(20,27),(9,27),(7,24),(7,20),(3,13),(4,11)],'#39888a')
  p(im,[(16,9),(19,9),(21,11),(21,13),(16,13)],o)
  p(im,[(23,15),(25,16),(25,20),(23,21)],'#f8ce8f',o)
  p(im,[(9,15),(13,14),(15,16),(19,14),(21,16),(21,23),(18,26),(9,25)],TEALMID)
  line(im,[(9,16),(9,23),(11,25)],'#89c5bc',2);line(im,[(13,15),(20,15)],'#9ec7b5',1)
 elif name in ('cabbage_seed','bag'):
  p(im,[(9,4),(23,4),(26,7),(22,11),(27,17),(29,25),(25,29),(7,29),(3,26),(5,17),(10,11),(6,7)],o)
  p(im,[(10,5),(22,5),(24,7),(20,11),(25,17),(27,25),(24,27),(8,27),(5,25),(7,17),(12,11),(8,7)],'#d2995e')
  p(im,[(9,8),(21,8),(19,11),(12,11)],'#71442d')
  line(im,[(10,12),(21,12)],'#8c4d39',3)
  p(im,[(8,17),(12,14),(16,17),(15,25),(8,26),(7,23)],'#edc58d')
  p(im,[(20,15),(24,19),(25,24),(23,26),(20,23)],'#b16e40')
  if name=='cabbage_seed':
   line(im,[(15,23),(16,18)],'#426a40',2);p(im,[(16,20),(10,16),(9,13),(14,14),(17,18)],'#4c8f47',o);p(im,[(16,18),(20,14),(24,14),(23,18)],'#82b64b',o)
  else: line(im,[(9,12),(22,12)],'#bf4537',2);line(im,[(15,12),(13,16),(10,17)],'#b83b32',2);line(im,[(17,12),(20,16),(21,19)],'#b83b32',2)
 elif name=='wood':
  for x,y in [(3,12),(7,5),(8,15)]:
   p(im,[(x,y+6),(x+15,y-3),(x+20,y-1),(x+22,y+4),(x+7,y+14),(x+2,y+13)],o)
   p(im,[(x+4,y+6),(x+15,y-2),(x+19,y),(x+20,y+4),(x+7,y+12)],'#855032')
   line(im,[(x+6,y+6),(x+17,y)],'#c1834b',2);line(im,[(x+7,y+9),(x+18,y+3)],'#a8673c',1)
   oval(im,(x+1,y+5,x+9,y+13),'#d69a57',o);oval(im,(x+3,y+7,x+7,y+11),'#a56a3e');r(im,(x+4,y+8,x+5,y+9),'#dcaa74')
 elif name=='fish':
  p(im,[(2,24),(7,24),(5,18),(10,16),(17,6),(24,3),(29,7),(28,13),(22,20),(14,24),(10,28),(4,29)],o)
  p(im,[(4,25),(9,25),(7,19),(11,17),(18,8),(24,5),(27,8),(26,13),(21,19),(14,22),(10,26),(5,27)],'#6f98b1')
  p(im,[(10,19),(17,12),(21,12),(25,9),(26,13),(21,19),(14,22),(10,24)],'#c1d0be')
  p(im,[(15,12),(13,7),(19,9),(22,11)],'#46617a',o);p(im,[(15,20),(18,24),(22,20)],'#527588',o)
  r(im,(24,7,25,8),o);line(im,[(21,7),(19,10),(20,14)],'#3c586b')
  for x,y in [(11,17),(14,15),(17,17),(18,12)]:line(im,[(x,y),(x+2,y+1)],'#9bc0cf')
 elif name=='bun':
  oval(im,(3,12,29,29),'#8f5634',o);oval(im,(4,10,28,26),'#cc964f',o);oval(im,(7,12,25,24),'#edbf74','#7a4c31')
  for x,y in [(10,9),(18,13),(6,15)]:
   p(im,[(x,y+6),(x,y+2),(x+3,y),(x+4,y-3),(x+5,y),(x+8,y+2),(x+8,y+6),(x+6,y+8),(x+2,y+8)],'#fff4db',o)
   line(im,[(x+4,y),(x+2,y+3),(x+2,y+5)],'#c8a68b');line(im,[(x+4,y),(x+6,y+3)],'#d5bca0')
 elif name=='coin':
  oval(im,(3,3,28,28),'#b26b1a',o);oval(im,(5,4,27,26),'#f3c648','#fff0a0');oval(im,(8,7,24,23),'#eab130','#aa6a1c')
  p(im,[(11,10),(21,10),(21,20),(11,20)],'#b77926');r(im,(13,12,19,18),o);r(im,(14,13,18,17),'#4f3626')
  line(im,[(8,12),(8,18),(12,23)],'#ffe277',2)
 elif name=='cabbage':
  for pts,c in [([(4,20),(2,11),(7,5),(14,7),(18,3),(25,7),(29,18),(23,27),(10,29)],'#386c38'), ([(5,18),(4,12),(9,7),(14,10),(13,23),(8,25)],'#80ac42'), ([(15,25),(11,15),(15,5),(20,7),(23,16),(21,24)],'#a6cc58'), ([(21,27),(18,19),(24,9),(27,15),(27,23)],'#568a3a'), ([(9,26),(10,15),(14,19),(16,7),(19,12),(18,21),(23,18),(22,25),(18,28)],'#e4ebae')]:
   p(im,pts,c,o if c=='#386c38' else None)
  line(im,[(13,25),(16,22),(17,13)],'#f5f5ce',2)
 elif name=='heart':
  p(im,[(5,6),(10,4),(16,8),(22,4),(27,6),(29,11),(28,17),(16,28),(4,17),(3,11)],'#ba3025',o)
  p(im,[(5,8),(10,6),(16,10),(22,6),(27,8),(27,15),(16,25),(6,15)],'#f46046')
  line(im,[(7,10),(10,8),(13,11)],'#ffe2ab',2)
 elif name=='energy':
  p(im,[(17,2),(6,18),(14,18),(11,30),(26,12),(18,12),(22,2)],'#efb948',o);line(im,[(16,6),(10,15),(16,15),(14,24)],'#fff19e',2)
 elif name=='food':
  p(im,[(16,3),(21,6),(27,9),(30,16),(27,24),(21,29),(11,29),(4,24),(2,16),(5,9),(11,6)],'#dcb06c',o);p(im,[(5,17),(11,11),(20,10),(27,17),(24,23),(17,26),(9,23)],'#fff0c6');line(im,[(8,15),(15,12),(22,13)],'#fffce2',2)
 elif name=='sun':
  for x,y in [(16,2),(16,29),(2,16),(29,16),(5,5),(26,5),(5,26),(26,26)]:
   line(im,[(16,16),(x,y)],'#aa682c',4);line(im,[(16,16),(x,y)],'#ffce4c',2)
  oval(im,(6,6,25,25),'#e49e23',o);oval(im,(8,8,23,23),'#ffdc54');oval(im,(10,10,17,16),'#ffed9e')
 return im
def border(size,selected=False):
 im=canvas(size);s=size
 p(im,[(4,0),(s-5,0),(s-1,4),(s-1,s-5),(s-5,s-1),(4,s-1),(0,s-5),(0,4)],'#38251f')
 p(im,[(5,2),(s-6,2),(s-3,5),(s-3,s-6),(s-6,s-3),(5,s-3),(2,s-6),(2,5)],'#aa743e' if not selected else '#e9ab29')
 r(im,(5,5,s-6,s-6),'#5b3c2b')
 r(im,(7,7,s-8,s-8),'#e4b77b' if not selected else '#ffde85')
 line(im,[(5,s-7),(5,5),(s-7,5)],'#f4d69d' if not selected else '#fff3a1',2)
 line(im,[(s-6,7),(s-6,s-6),(7,s-6)],'#785033',2)
 for x,y in [(5,5),(s-6,5),(5,s-6),(s-6,s-6)]:
  r(im,(x-1,y-1,x+1,y+1),'#755033');r(im,(x,y,x,y),'#fbe0a2')
 return im
def ui():
 for name in ('hoe','axe','watering_can','cabbage_seed','wood','fish','bun','bag','coin','cabbage','heart','energy','food','sun'):icon(name).save(ROOT/f'ui/{name}.png')
 for n,s,b in [('slot',40,False),('slot_selected',40,True),('panel',64,False)]:border(s,b).save(ROOT/f'ui/{n}.png')
 im=canvas(64);oval(im,(1,1,62,62),'#352622');oval(im,(3,3,60,60),'#b6814d');oval(im,(6,6,57,57),'#fada96', '#6c442d');oval(im,(9,9,54,54),'#9b6950')
 face=player('down',0).crop((15,1,49,38)).resize((44,48),Image.Resampling.NEAREST)
 im.alpha_composite(face,(10,9));im.save(ROOT/'ui/portrait.png')
if __name__=='__main__':sheets();ui()
