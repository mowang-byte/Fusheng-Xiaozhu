"""Original storytellers, traveler, and N-journal icons in native pixel art."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageChops
ROOT=Path(__file__).resolve().parents[1]/'assets'
O='#30252b'; DARK='#302d37'; HA='#514b56'; HA2='#776d70'; HA3='#b4a9a1'
SK='#e8b98e'; HI='#ffe0b1'; SH='#b97a63'
def img(w,h=None):return Image.new('RGBA',(w,h or w))
def p(a,pts,c,edge=None):ImageDraw.Draw(a).polygon(pts,fill=c,outline=edge)
def r(a,b,c,edge=None):ImageDraw.Draw(a).rectangle(b,fill=c,outline=edge)
def e(a,b,c,edge=None):ImageDraw.Draw(a).ellipse(b,fill=c,outline=edge)
def l(a,pts,c,w=1):ImageDraw.Draw(a).line(pts,fill=c,width=w)
def feet(a):
 for x in (22,35):
  p(a,[(x,51),(x+7,51),(x+8,56),(x+8,59),(x,59),(x-1,56)],O)
  r(a,(x+1,53,x+6,57),'#6e5140')
  l(a,[(x+1,54),(x+6,54)],'#a57d56')
  l(a,[(x+1,58),(x+7,58)],'#493632')
def head(a,kind,d,frame):
 side=d=='left';back=d=='up';story=kind=='storyteller'
 # hair/face shapes match our previous original characters
 if back:
  p(a,[(20,15),(25,11),(39,11),(45,15),(47,23),(45,31),(39,35),(24,34),(17,29),(17,21)],DARK,O)
  p(a,[(21,16),(26,12),(38,12),(43,16),(45,23),(43,30),(38,33),(24,32),(19,28),(19,21)],HA)
  p(a,[(23,17),(27,14),(34,13),(39,15),(42,18),(39,20),(32,17),(25,20),(21,25)],HA3 if story else HA2)
  l(a,[(24,20),(29,17),(34,17),(37,20)],HA2,2);l(a,[(42,24),(41,30),(38,32)],DARK,2)
  r(a,(27,32,36,34),SH)
 elif side:
  p(a,[(19,17),(23,12),(38,12),(44,16),(46,25),(43,31),(37,35),(24,34),(19,31),(16,28),(16,23)],O)
  p(a,[(20,18),(25,14),(37,14),(42,18),(44,25),(41,30),(36,33),(24,32),(20,29),(18,26),(18,24)],SK)
  p(a,[(22,20),(27,16),(33,17),(34,21),(30,26),(23,27),(19,25)],HI)
  if frame:l(a,[(21,24),(24,24)],O)
  else:r(a,(21,22,24,26),O);r(a,(22,22,22,23),'#fff0d1')
  l(a,[(20,21),(24,20)],HA3 if story else '#7d584a',2);r(a,(20,28,22,29),SH)
  p(a,[(21,16),(25,12),(36,11),(44,15),(47,21),(46,27),(43,30),(39,28),(38,24),(34,20),(29,18),(25,19),(22,21),(17,22),(17,20)],HA,O)
  p(a,[(22,17),(26,14),(35,13),(41,15),(44,19),(39,17),(34,16),(29,17),(24,20)],HA3 if story else HA2)
  r(a,(37,26,40,29),SH,O);r(a,(38,26,39,27),SK)
  if story:
   p(a,[(19,28),(24,29),(28,28),(33,30),(31,35),(25,39),(22,36),(20,33)],HA3,O)
   l(a,[(23,31),(25,35),(27,36)],HA,1)
  else:
   l(a,[(22,30),(25,30)],'#a5614d')
 else:
  p(a,[(19,16),(24,12),(39,12),(45,17),(47,25),(44,31),(38,35),(25,35),(20,31),(17,26)],O)
  p(a,[(21,17),(25,14),(38,14),(43,18),(45,25),(42,30),(37,33),(26,33),(22,30),(19,26)],SK)
  p(a,[(23,18),(28,15),(36,15),(41,18),(41,25),(36,29),(26,29),(22,25)],HI)
  for x in (25,36):
   l(a,[(x-1,21),(x+2,20),(x+3,21)],HA3 if story else '#8f654f',2)
   if frame:l(a,[(x,24),(x+3,24)],O)
   else:r(a,(x,23,x+2,26),O);r(a,(x,23,x,24),'#fff2d6')
  l(a,[(22,27),(23,28)],SH);r(a,(23,29,25,30),'#e18c77');r(a,(39,28,40,29),SH)
  l(a,[(30,25),(29,27),(32,27)],SH)
  if story:
   p(a,[(22,28),(27,28),(30,29),(33,28),(39,28),(42,30),(38,34),(34,38),(31,39),(26,35),(23,33)],HA3,O)
   l(a,[(28,31),(31,32),(35,30)],HA,1);l(a,[(30,34),(31,37)],'#d6c9b7',1)
  else:l(a,[(29,29),(31,30),(33,29)],'#ae6853')
  p(a,[(20,15),(25,11),(39,11),(44,15),(47,21),(45,26),(42,27),(41,22),(39,19),(35,17),(31,17),(27,20),(23,20),(23,26),(20,27),(17,23),(17,20)],HA,O)
  p(a,[(21,17),(26,13),(32,12),(39,14),(43,17),(39,17),(34,15),(29,17),(26,19),(20,21)],HA3 if story else HA2)
  l(a,[(23,18),(28,15),(34,14),(39,16)],HA2,1)
def storyteller(d,frame):
 if d=='right':return storyteller('left',frame).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 a=img(64);back=d=='up';side=d=='left';e(a,(14,55,50,61),(45,35,35,65));feet(a)
 # deep indigo scholar's robe with pale hem and sash; posture upright in courtyard
 p(a,[(23,29),(40,29),(45,33),(47,41),(44,46),(44,47),(45,55),(40,57),(23,57),(19,55),(21,46),(16,43),(17,34)],'#526181',O)
 p(a,[(20,34),(25,31),(29,35),(27,42),(23,48),(24,54),(21,54),(22,44),(18,41)],'#8696b1')
 p(a,[(38,32),(44,34),(46,41),(42,44),(41,49),(44,54),(39,55),(36,51),(36,40)],'#394c6a')
 p(a,[(28,44),(34,44),(34,50),(36,55),(28,55),(27,52)],'#63789a')
 l(a,[(24,54),(33,56),(42,54)],'#a9afaf',2);l(a,[(26,48),(26,53)],'#b6bdba')
 l(a,[(21,42),(42,42)],O,4);l(a,[(23,42),(40,42)],'#bd9566',2)
 if back:p(a,[(30,42),(34,41),(37,45),(34,46),(32,44),(29,46)],'#a3855d',O)
 else:r(a,(30,41,34,44),'#e5c281',O)
 # robe sleeves
 p(a,[(17,34),(22,36),(23,41),(22,46),(17,46),(16,42)],'#7388a0',O)
 p(a,[(42,33),(46,36),(47,42),(44,46),(41,45),(41,39)],'#657795',O)
 r(a,(18,43,21,46),SK,O);r(a,(42,43,45,46),SK,O)
 # hand fan: warm mustard paper, partially folded at side, explicit original shape
 if not back:
  x=35 if d=='down' else 9;y=32+frame
  p(a,[(x,y+13),(x-1,y+2),(x+2,y-1),(x+7,y-2),(x+12,y),(x+16,y+4),(x+12,y+8)],'#d4ae70',O)
  p(a,[(x+1,y+11),(x+1,y+2),(x+4,y),(x+8,y),(x+13,y+3),(x+11,y+7)],'#f1d6a0')
  for px,py in [(x+2,y+2),(x+6,y),(x+10,y+1),(x+13,y+4)]:l(a,[(x+1,y+11),(px,py)],'#a17a49',1)
  r(a,(x,y+11,x+4,y+14),'#79543c',O);r(a,(x+2,y+12,x+5,y+14),SK,O)
 # head and tall scholar cloth cap with modest mustard pin
 head(a,'storyteller',d,frame)
 p(a,[(20,16),(19,11),(21,5),(27,3),(38,3),(43,7),(45,13),(43,17),(20,17)],'#364559',O)
 p(a,[(21,15),(22,7),(28,4),(37,4),(41,8),(43,13),(41,15)],'#53667b')
 p(a,[(23,7),(28,5),(32,5),(31,12),(25,13),(22,13)],'#6f8498')
 l(a,[(33,5),(36,7),(39,14)],'#394a5f',2)
 l(a,[(21,14),(43,14)],'#b79a69',2)
 if not back:r(a,(30,12,32,14),'#d9bc7c',O)
 # pale collar beneath silver beard
 if back:
  p(a,[(23,32),(31,34+frame),(40,32),(40,35),(31,37),(24,35)],'#bbbaad',O)
 else:
  p(a,[(23,32),(28,34),(32,39),(36,34),(41,32),(40,36),(32,42),(24,36)],'#b8b7ab',O)
  l(a,[(25,34),(32,40),(38,35)],'#e5d9bb')
  if side:p(a,[(21,31),(26,33),(31,31),(29,36),(25,39),(22,35)],HA3,O)
  else:p(a,[(27,32),(31,33),(36,31),(34,37),(31,39),(28,36)],HA3,O)
 return a
def traveler(d,frame):
 if d=='right':return traveler('left',frame).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 a=img(64);back=d=='up';side=d=='left';e(a,(14,55,50,61),(42,35,25,60));feet(a)
 # deep jade travel coat, clay-red scarf, holster/shoulder cloth parcel
 p(a,[(22,29),(40,29),(46,33),(49,42),(46,48),(42,49),(43,55),(39,56),(23,56),(19,54),(21,46),(16,43),(17,34)],'#4d7567',O)
 p(a,[(20,34),(26,31),(29,35),(27,42),(23,48),(24,53),(21,53),(22,43),(18,40)],'#86a58d')
 p(a,[(38,32),(44,34),(46,42),(43,46),(42,50),(41,54),(36,53),(36,43)],'#365a55')
 p(a,[(27,43),(33,44),(34,50),(31,54),(27,53)],'#648874')
 l(a,[(24,53),(33,55),(40,53)],'#b1bfa0',1)
 # leather carry strap and cinch
 l(a,[(21,31),(32,39),(43,48)],O,4);l(a,[(22,31),(32,39),(42,47)],'#b78b54',2)
 l(a,[(21,43),(42,43)],O,3);l(a,[(23,43),(40,43)],'#8d6549',1)
 r(a,(30,42,34,45),'#c5a474',O)
 if back:
  p(a,[(22,33),(39,32),(44,39),(42,49),(23,50),(20,40)],'#ac8b5f',O)
  p(a,[(23,34),(37,34),(42,39),(40,47),(24,48),(22,41)],'#cca576')
  l(a,[(26,34),(28,42),(27,49)],'#7e603e',2);l(a,[(36,33),(35,42),(36,48)],'#8d6946',2)
  l(a,[(24,40),(40,40)],'#e0bb87',2)
 else:
  xx=39 if not side else 10
  p(a,[(xx,41),(xx+10,40),(xx+14,44),(xx+13,53),(xx+3,54),(xx,50)],'#8d6b47',O)
  p(a,[(xx+2,42),(xx+9,42),(xx+12,44),(xx+11,51),(xx+3,51)],'#c59a66')
  l(a,[(xx+3,44),(xx+10,44)],'#e1bb85');r(a,(xx+6,45,xx+8,47),'#765539',O)
 # sleeves and walking staff, staff does not move foot anchor
 p(a,[(17,34),(22,36),(23,41),(21,46),(17,46),(16,42)],'#77a08c',O)
 p(a,[(42,33),(46,36),(47,42),(44,46),(41,46),(41,39)],'#6b8f7a',O)
 r(a,(18,43,21,46),SK,O);r(a,(42,43,45,46),SK,O)
 # straight crooked staff, woven bundle; visual only
 sx=53 if not side else 7
 l(a,[(sx,58),(sx-1,46),(sx+1,30),(sx,17+frame)],O,4)
 l(a,[(sx,58),(sx-1,46),(sx+1,30),(sx,17+frame)],'#9c7248',2)
 l(a,[(sx-1,56),(sx-2,46),(sx,30),(sx-1,18+frame)],'#d9a96c',1)
 r(a,(sx-2,42,sx+2,46),SK,O)
 head(a,'traveler',d,frame)
 # distinctive wide conical reed hat with ochre light, readable silhouette
 p(a,[(5,16),(9,13),(17,11),(23,6),(28,3),(36,3),(42,6),(47,11),(55,13),(59,16),(56,19),(47,21),(17,21),(8,20)],'#9e7e4a',O)
 p(a,[(9,16),(18,13),(24,8),(29,5),(35,5),(41,8),(46,13),(55,16),(54,18),(45,19),(19,19),(9,18)],'#d2b275')
 p(a,[(18,14),(24,9),(29,6),(33,6),(36,9),(41,12),(46,15),(32,14)],'#eac98a')
 for x,y in [(20,13),(24,10),(28,8),(36,8),(40,11),(44,14)]:l(a,[(x,y),(x+3,y+3)],'#a78950')
 l(a,[(9,17),(18,17),(31,18),(46,17),(54,17)],'#edd298',2)
 l(a,[(18,19),(47,19)],'#765c3d')
 # sienna scarf trails at left/right with breathing cycle
 p(a,[(23,31),(28,33),(38,31),(42,34),(39,37),(31,38),(24,36),(20,38+frame),(16,39+frame),(14,36+frame),(20,34)],'#aa6347',O)
 l(a,[(24,33),(31,35),(38,33)],'#dc9470',2)
 return a
def portrait(fn):
 a=img(64);e(a,(1,1,62,62),'#352622');e(a,(3,3,60,60),'#b6814d');e(a,(6,6,57,57),'#f5d28e','#69412d');e(a,(9,9,54,54),'#a07250')
 # portrait crop preserves hat width (traveler) and cap on storyteller
 z=fn('down',0).crop((5,1,59,42)).resize((50,38),Image.Resampling.NEAREST)
 q=img(64);q.alpha_composite(z,(7,10));mask=Image.new('L',(64,64));ImageDraw.Draw(mask).ellipse((7,7,56,56),fill=255)
 q.putalpha(ImageChops.multiply(q.getchannel('A'),mask));a.alpha_composite(q);l(a,[(9,16),(14,9),(22,6),(32,5)],'#f4d69c',2)
 return a
def storybook():
 a=img(32)
 p(a,[(3,7),(7,4),(14,5),(16,7),(19,5),(26,4),(29,7),(29,26),(20,27),(16,29),(12,27),(3,26)],'#426e6b',O)
 p(a,[(5,8),(8,6),(14,7),(15,10),(15,26),(11,24),(5,24)],'#ecd4a2','#9b784d')
 p(a,[(17,10),(20,7),(26,6),(27,8),(27,24),(21,24),(17,26)],'#e0c493','#9b784d')
 l(a,[(16,9),(16,27)],'#88663f',2)
 # mountain chapter illustration plus rows
 p(a,[(6,18),(10,11),(12,15),(15,12),(15,19),(6,21)],'#7f9c86','#4d766d')
 l(a,[(19,11),(25,10)],'#96764a',2);l(a,[(19,14),(25,13)],'#96764a');l(a,[(19,17),(24,17)],'#96764a')
 r(a,(22,4,24,8),'#aa6748',O)
 return a
def journal():
 a=img(32)
 p(a,[(6,5),(25,3),(28,6),(28,27),(24,29),(5,28),(3,25),(4,8)],'#8f5c38',O)
 p(a,[(7,7),(24,5),(26,7),(26,25),(8,26)],'#a47749')
 l(a,[(7,7),(7,25)],'#e5bb78',2)
 r(a,(10,9,23,23),'#e1c595','#785639')
 p(a,[(16,11),(19,16),(16,20),(13,16)],'#519179','#3f6356')
 l(a,[(16,13),(16,18)],'#b6c68f')
 r(a,(23,23,25,27),'#ddc39d',O)
 l(a,[(9,27),(24,27)],'#d8b67b')
 return a
def chapters():
 a=img(32)
 for x,y in [(4,10),(8,6),(12,3)]:
  p(a,[(x,y),(x+15,y-1),(x+18,y+2),(x+18,y+18),(x+2,y+20),(x,y+17)],'#e1c18c',O)
  l(a,[(x+2,y+2),(x+2,y+16)],'#fff0bd',2)
  l(a,[(x+5,y+5),(x+14,y+4)],'#9b794e',2)
  l(a,[(x+5,y+9),(x+13,y+8)],'#b28b58');l(a,[(x+5,y+12),(x+12,y+11)],'#b28b58')
  r(a,(x+14,y+1,x+16,y+6),'#b55e46',O)
 return a
def choices():
 a=img(32)
 # forked path, two colored symbolic endings
 l(a,[(16,29),(16,20),(8,13),(8,8)],O,5);l(a,[(16,29),(16,20),(8,13),(8,8)],'#d2a467',3)
 l(a,[(16,20),(24,13),(24,8)],O,5);l(a,[(16,20),(24,13),(24,8)],'#d2a467',3)
 p(a,[(8,2),(13,7),(8,12),(3,7)],'#85a77c','#426d57')
 p(a,[(24,2),(29,7),(24,12),(19,7)],'#ca8d52','#785139')
 r(a,(7,5,9,7),'#d4db9e');r(a,(23,5,25,7),'#f2d39d')
 return a
def spring_water():
 a=img(32)
 # layered rock basin with water and a small upward spring spray
 p(a,[(3,22),(4,17),(10,14),(23,14),(29,19),(28,25),(23,28),(8,28)],'#7f8980',O)
 p(a,[(5,20),(9,16),(22,16),(27,20),(25,24),(20,26),(9,26)],'#b7baa4')
 e(a,(7,17,25,24),'#57999c','#416b6d')
 l(a,[(9,21),(12,19),(18,19),(22,21)],'#addbd4')
 p(a,[(13,20),(12,16),(15,12),(16,6),(18,12),(21,16),(19,20)],'#78bcbd','#3f8990')
 l(a,[(16,9),(15,14),(16,17)],'#e0efdc',2)
 for x,y in [(11,10),(22,10),(17,3)]:r(a,(x,y,x+1,y+2),'#9ed4cc')
 return a
def forgotten_letter():
 a=img(32)
 # weathered hand-written folded letter with red seal and torn corner
 p(a,[(6,4),(25,5),(28,10),(26,25),(22,28),(4,26),(3,8)],'#d5b37c',O)
 p(a,[(7,6),(24,7),(26,11),(24,25),(7,24),(5,9)],'#f0d5a5')
 p(a,[(7,7),(25,8),(25,12),(16,18),(5,10)],'#e8c99b','#9a754c')
 p(a,[(5,10),(16,18),(25,12),(24,25),(7,24)],'#efd8ad')
 l(a,[(7,24),(16,18),(24,25)],'#a98758')
 r(a,(14,16,18,20),'#b9473a',O);r(a,(15,17,17,19),'#e17e58')
 l(a,[(7,8),(13,8),(16,9)],'#fff0c3')
 return a
def encounter_traveler():
 a=img(32)
 # symbolic silhouette of traveler, sunset disc
 e(a,(4,3,27,26),'#c3955b','#8b5b3f');e(a,(6,5,25,24),'#e4b675')
 r(a,(8,17,23,23),'#cc9561');l(a,[(6,20),(26,20)],'#f2d09a')
 z=traveler('down',0).crop((5,1,59,61)).resize((23,26),Image.Resampling.NEAREST)
 a.alpha_composite(z,(5,5))
 return a
if __name__=='__main__':
 for path in [ROOT/'v09_actors',ROOT/'v09_ui']:path.mkdir(exist_ok=True)
 for n,fn in [('storyteller',storyteller),('traveler',traveler)]:
  sheet=img(128,256)
  for y,d in enumerate(['down','left','right','up']):
   f=[fn(d,i) for i in range(2)]
   assert f[0].tobytes()!=f[1].tobytes(),(n,d)
   for i,frame in enumerate(f):
    b=frame.getchannel('A').getbbox();assert frame.size==(64,64) and frame.mode=='RGBA' and 0<b[0]<b[2]<64 and 0<b[1]<b[3]<64,(n,d,b)
    assert any(frame.getpixel((x,59))[3]==255 for x in range(20,45))
    sheet.paste(frame,(64*i,64*y))
  sheet.save(ROOT/'v09_actors'/f'{n}.png');portrait(fn).save(ROOT/'v09_actors'/f'{n}_portrait.png')
  print(n,sheet.size,'8 frames anchor y59')
 for n,fn in [('storybook',storybook),('journal',journal),('chapters',chapters),('choices',choices),('spring_water',spring_water),('forgotten_letter',forgotten_letter),('traveler',encounter_traveler)]:
  a=fn();b=a.getchannel('A').getbbox();assert a.size==(32,32) and a.mode=='RGBA' and 0<b[0]<b[2]<32 and 0<b[1]<b[3]<32,(n,b)
  a.save(ROOT/'v09_ui'/f'{n}.png');print(n,a.size,b)
