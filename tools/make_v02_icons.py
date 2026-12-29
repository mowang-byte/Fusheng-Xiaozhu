"""Original 32×32 pixel-art icons for Fusheng v0.2. Run with Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw
import hashlib
ROOT=Path(__file__).resolve().parents[1]/'assets'/'ui'
O='#38292a';WOOD='#925530';GOLD='#dca768'
LEAF0='#33583b';LEAF1='#4f8349';LEAF2='#7fb64f';LEAF3='#c5d879'
RED0='#853339';RED1='#c54a45';RED2='#f08059';RED3='#ffbc86'
def im():return Image.new('RGBA',(32,32))
def p(a,pts,col,edge=None):ImageDraw.Draw(a).polygon(pts,fill=col,outline=edge)
def r(a,b,c,edge=None):ImageDraw.Draw(a).rectangle(b,fill=c,outline=edge)
def l(a,pts,c,w=1):ImageDraw.Draw(a).line(pts,fill=c,width=w)
def e(a,b,c,edge=None):ImageDraw.Draw(a).ellipse(b,fill=c,outline=edge)
def leaf(a,x,y,s,dir=1):
 p(a,[(x,y),(x+dir*2,y-s),(x+dir*(s-1),y-s-2),(x+dir*s,y-s//2),(x+dir*(s-3),y+1)],LEAF0,O)
 p(a,[(x+dir,y-1),(x+dir*3,y-s+2),(x+dir*(s-2),y-s),(x+dir*(s-1),y-s//2),(x+dir*(s-3),y)],LEAF2)
 l(a,[(x+dir,y-1),(x+dir*(s-3),y-s+2)],LEAF3)
def herb():
 a=im()
 l(a,[(15,28),(17,13),(20,3)],O,3);l(a,[(15,27),(17,13),(20,4)],LEAF2,1)
 for x,y,s,d in [(16,15,12,-1),(17,17,10,1),(15,23,10,-1),(15,25,11,1),(19,10,7,-1)]:
  leaf(a,x,y,s,d)
 # distinctive white herbal blossom center
 e(a,(17,2,22,7),'#f7edc5',O);r(a,(19,4,20,5),'#d5a44d')
 p(a,[(11,24),(15,25),(19,24),(19,26),(16,28),(12,26)],'#d3ad62',O)
 return a
def fiber():
 a=im()
 # three strips of pale green bamboo fiber, fanned
 for idx,pts in enumerate([[(10,28),(6,20),(5,12),(7,3),(10,8),(9,15),(12,23)],
                            [(15,28),(13,20),(13,8),(16,2),(18,9),(17,18),(18,27)],
                            [(19,29),(18,22),(23,13),(24,4),(28,7),(27,15),(24,22),(22,29)]]):
  p(a,pts,['#6d9948','#769f52','#588349'][idx],O)
  l(a,pts[:4],['#b9cf78','#d1dfa1','#acd477'][idx],2)
  l(a,[(pts[-1][0]-1,pts[-1][1]-1),pts[-2],pts[-3]],'#416640')
 p(a,[(8,21),(23,21),(24,24),(20,26),(11,26),(8,24)],'#b38c59',O)
 l(a,[(10,22),(21,22)],'#e6c389')
 return a
def berry():
 a=im()
 l(a,[(16,15),(15,6),(20,3)],O,3);l(a,[(16,15),(15,6),(20,3)],LEAF1,1)
 leaf(a,15,12,9,-1);leaf(a,17,12,9,1)
 for x,y,size in [(5,10,12),(17,10,12),(10,17,13)]:
  p(a,[(x+3,y),(x+8,y),(x+11,y+2),(x+size-1,y+7),(x+8,y+size-1),(x+3,y+size-1),(x,y+7),(x+1,y+2)],RED1,O)
  p(a,[(x+1,y+3),(x+4,y+1),(x+7,y+2),(x+7,y+5),(x+3,y+7),(x+1,y+5)],RED2)
  r(a,(x+3,y+2,x+4,y+3),RED3);l(a,[(x+8,y+5),(x+9,y+8),(x+6,y+10)],RED0)
  p(a,[(x+3,y+1),(x+5,y-1),(x+8,y+1),(x+6,y+3)],LEAF1)
 return a
def stone():
 a=im()
 for pts,col in [([(4,20),(6,14),(13,13),(18,18),(18,25),(12,29),(5,26)],'#7c8381'),
                 ([(13,18),(13,9),(18,4),(25,5),(29,11),(28,20),(21,24)],'#92998e')]:
  p(a,pts,col,O)
 p(a,[(14,10),(18,6),(24,7),(27,11),(21,15),(16,13)],'#ced0bc')
 p(a,[(19,15),(27,12),(26,19),(22,21)],'#646d70');l(a,[(15,13),(18,16),(20,15)],'#747872')
 p(a,[(6,16),(12,15),(16,19),(12,21),(5,20)],'#bdc3af')
 p(a,[(7,21),(12,23),(16,21),(16,25),(12,27),(7,25)],'#696e6c')
 r(a,(18,7,21,8),'#e4dfc5');r(a,(8,16,10,17),'#e5dfc8')
 return a
def firewood():
 a=im()
 # split logs, light fresh cuts clearly distinguish from whole V0.1 logs
 for x,y in [(3,13),(8,5),(10,14)]:
  p(a,[(x,y+5),(x+12,y-3),(x+19,y-1),(x+19,y+3),(x+7,y+13),(x+1,y+11)],'#653e2a',O)
  p(a,[(x+2,y+5),(x+13,y-2),(x+18,y),(x+6,y+8)],'#edc087',O)
  l(a,[(x+5,y+5),(x+14,y),(x+16,y)],'#a76b43',1)
  p(a,[(x+1,y+6),(x+6,y+8),(x+7,y+12),(x+2,y+10)],'#d3914f',O)
  l(a,[(x+3,y+7),(x+3,y+9)],'#f9d5a4')
  l(a,[(x+9,y+8),(x+17,y+2)],'#a97743')
 return a
def rope():
 a=im()
 # three coils tied with olive twine and visible rope tail
 for box in [(4,7,27,28),(3,4,28,25),(4,3,27,21)]:
  e(a,box,'#a28245',O)
  e(a,(box[0]+5,box[1]+4,box[2]-5,box[3]-4),(0,0,0,0),O)
  l(a,[(box[0]+2,box[1]+7),(box[0]+4,box[1]+4),(box[0]+9,box[1]+2),(box[2]-7,box[1]+2)],'#dfc287',2)
 for x,y in [(6,12),(8,20),(11,4),(20,5),(25,11),(23,19),(18,23),(13,24)]:
  l(a,[(x,y),(x+2,y+2)],'#6f5634')
 l(a,[(22,17),(27,19),(27,24),(25,29),(22,29)],O,4)
 l(a,[(22,17),(27,19),(27,24),(25,29),(22,29)],'#cbae6d',2)
 l(a,[(26,19),(28,24)],'#e5cb93')
 return a
def rod():
 a=im()
 # bowed bamboo pole, line and copper hook with bobber
 l(a,[(4,28),(11,20),(17,10),(23,4),(28,3)],O,4)
 l(a,[(4,28),(11,20),(17,10),(23,4),(28,3)],'#b38b43',2)
 l(a,[(6,26),(13,17),(19,8),(24,4)],'#eac779')
 for x,y in [(10,21),(15,13),(22,5)]:r(a,(x-1,y,x+1,y+1),'#8c643b')
 l(a,[(28,4),(27,10),(25,19),(25,25)],'#554f42')
 l(a,[(27,10),(25,19)],'#dfd6ad')
 e(a,(22,17,27,23),'#edddba',O);r(a,(23,18,26,20),'#c94639')
 l(a,[(25,23),(25,27),(27,28),(29,26),(28,25)],O,2);l(a,[(25,24),(25,27),(27,28),(28,26)],'#bac9b8')
 return a
def wrap():
 a=im()
 # linen medicinal poultice, leaf emblem distinguishes from seed bag
 p(a,[(9,4),(23,4),(25,10),(28,18),(25,26),(21,28),(10,28),(4,24),(3,17),(7,10)],'#d0ab70',O)
 p(a,[(9,8),(20,8),(24,14),(25,20),(22,25),(11,25),(6,21),(6,16)],'#e5cfa0')
 p(a,[(8,11),(12,9),(14,12),(11,20),(15,25),(9,24),(6,20)],'#f6e2b8')
 l(a,[(8,7),(23,7)],O,4);l(a,[(8,7),(23,7)],'#b96b43',2)
 l(a,[(16,7),(12,11),(9,12)],'#9b513a',2);l(a,[(16,7),(20,10),(22,14)],'#9b513a',2)
 l(a,[(16,22),(17,14)],LEAF0,2)
 leaf(a,16,20,6,-1);leaf(a,17,18,6,1)
 r(a,(16,18,17,19),'#d9e3a1')
 return a
def plate(a):
 e(a,(2,11,29,29),'#996438',O)
 e(a,(3,8,28,25),'#dfb474',O)
 e(a,(6,11,25,23),'#f1d6a2','#986e47')
 l(a,[(6,24),(10,26),(21,26),(26,23)],'#b37b44')
def grilled():
 a=im();plate(a)
 # golden brown cooked fish, fins and distinct grill crosshatch
 p(a,[(4,21),(7,19),(4,14),(10,12),(16,5),(23,3),(28,7),(27,12),(22,18),(14,21),(10,25),(5,26)],'#b36835',O)
 p(a,[(6,15),(11,14),(17,8),(23,5),(26,8),(24,13),(20,17),(13,20),(9,23),(6,24)],'#df9c50')
 p(a,[(10,16),(15,12),(20,10),(23,11),(19,17),(12,20),(8,23)],'#f0c078')
 r(a,(23,7,24,8),O);r(a,(17,9,18,10),'#fce2a6')
 for x,y in [(12,14),(15,11),(18,9)]:l(a,[(x,y),(x+2,y+3),(x+3,y+4)],'#8b462d',2)
 l(a,[(4,27),(28,4)],O,2);l(a,[(5,26),(27,5)],'#e4b16c',1)
 # green herb garnish
 p(a,[(21,24),(24,20),(28,19),(27,24),(24,26)],LEAF2,LEAF0)
 return a
def soup():
 a=im()
 # deep celadon ceramic bowl, broth+vegetable leaves
 p(a,[(3,14),(29,14),(27,23),(23,27),(9,27),(5,23)],'#537f79',O)
 p(a,[(5,16),(27,16),(25,23),(21,25),(10,25),(7,22)],'#6da79a')
 l(a,[(7,19),(9,22),(12,23)],'#c0d5b7',2);l(a,[(23,19),(22,23)],'#35575b',2)
 e(a,(3,7,29,18),'#92b3a1',O);e(a,(5,9,27,16),'#d5ac63','#35575b')
 for pts,col in [([(7,12),(9,10),(12,11),(13,15),(9,15)],'#9fbd5d'), ([(15,14),(16,10),(20,10),(22,13),(19,15)],'#6f9e45'),
                 ([(23,11),(26,12),(24,15),(22,14)],'#cbd675'), ([(11,12),(15,11),(15,14),(12,15)],'#f0e6a6')]:p(a,pts,col,LEAF1 if col!='#f0e6a6' else None)
 for x,y in [(11,3),(20,2)]:
  l(a,[(x,y+4),(x-1,y+3),(x+1,y+1),(x,y)],'#c5b99b')
 return a
def berry_dish():
 a=im();plate(a)
 # toasted berry crumble in shallow earthenware bowl
 e(a,(7,9,25,22),'#9d5533',O)
 for x,y in [(9,11),(14,9),(19,12),(12,16),(18,17)]:
  e(a,(x,y,x+5,y+5),'#ae4540','#734139')
  r(a,(x+1,y+1,x+2,y+2),'#ed8460');r(a,(x+3,y+3,x+4,y+4),'#6d3036')
 for x,y in [(9,15),(15,13),(22,16),(14,20),(19,11)]:r(a,(x,y,x+2,y),'#e6b775')
 l(a,[(6,27),(28,21)],O,3);l(a,[(6,26),(26,21)],'#d6b073')
 return a
def water():
 a=im()
 p(a,[(16,2),(20,9),(24,15),(28,20),(27,25),(22,29),(10,29),(5,25),(4,20),(7,15),(12,8)],'#338f9d',O)
 p(a,[(16,4),(19,10),(23,16),(26,21),(25,24),(21,27),(11,27),(7,24),(6,20),(9,15),(13,9)],'#54b6be')
 p(a,[(13,10),(10,16),(8,20),(9,23),(12,25),(14,23),(11,20),(13,15),(16,8)],'#c4e6d5')
 p(a,[(23,17),(25,21),(23,25),(19,27),(15,26),(18,24),(21,22)],'#287b8b')
 r(a,(10,17,11,19),'#e7f5dd')
 return a
def craft():
 a=im()
 # wood mallet on square workbench
 p(a,[(4,19),(28,19),(28,24),(26,24),(25,29),(22,29),(22,24),(10,24),(10,29),(6,29),(6,24),(4,24)],'#8c5735',O)
 r(a,(6,20,26,22),'#e0b375')
 l(a,[(8,23),(8,28)],'#d29c63');l(a,[(24,23),(24,28)],'#d29c63')
 l(a,[(11,25),(21,10)],O,5);l(a,[(11,25),(21,10)],'#b58249',3)
 p(a,[(12,5),(17,2),(28,8),(29,12),(24,16),(13,10)],'#99623c',O)
 p(a,[(13,5),(17,3),(26,8),(22,10)],'#e3b879')
 p(a,[(13,6),(22,11),(22,14),(13,9)],'#bd8a51')
 r(a,(23,10,27,12),'#6b4530')
 return a
def cook():
 a=im()
 # hanging cauldron above small warm flame
 p(a,[(4,10),(28,10),(26,20),(22,24),(10,24),(6,20)],'#3d5152',O)
 e(a,(4,6,28,14),'#735844',O);e(a,(7,8,25,12),'#d6af63','#404a48')
 p(a,[(6,15),(11,17),(11,21),(17,22),(22,20),(24,15),(23,20),(20,22),(11,22)],'#74908a')
 for x,y in [(12,3),(20,2)]:l(a,[(x,y+4),(x-1,y+3),(x+1,y)],'#c8bd9f',1)
 p(a,[(8,27),(8,25),(11,22),(12,25),(15,20),(17,25),(19,23),(23,26),(22,29),(10,29)],'#ce6140',O)
 p(a,[(12,28),(13,25),(15,23),(17,27),(19,26),(20,28)],'#f6ca6c')
 return a
ICONS={'herb':herb,'fiber':fiber,'berry':berry,'stone':stone,'firewood':firewood,'rope':rope,'fishing_rod':rod,'herbal_wrap':wrap,
       'grilled_fish':grilled,'veggie_soup':soup,'berry_dish':berry_dish,'water_drop':water,'thirst':water,'craft':craft,'cook':cook}
if __name__=='__main__':
 for name,func in ICONS.items():
  a=func();alpha=a.getchannel('A');bbox=alpha.getbbox()
  assert a.size==(32,32) and a.mode=='RGBA' and alpha.getextrema()==(0,255)
  assert 0<bbox[0]<bbox[2]<32 and 0<bbox[1]<bbox[3]<32, (name,bbox)
  a.save(ROOT/f'{name}.png')
  print(name,a.size,bbox,hashlib.sha256(a.tobytes()).hexdigest()[:10])
