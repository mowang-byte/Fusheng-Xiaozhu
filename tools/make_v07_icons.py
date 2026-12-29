"""Native pixel calendar/relationship icons. No external images; Pillow only."""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]/'assets'/'ui'
O='#42302d';B='#795039';L='#d9a76d';W='#fff0c1'
def img():return Image.new('RGBA',(32,32))
def p(a,pts,c,edge=None):ImageDraw.Draw(a).polygon(pts,fill=c,outline=edge)
def r(a,b,c,edge=None):ImageDraw.Draw(a).rectangle(b,fill=c,outline=edge)
def e(a,b,c,edge=None):ImageDraw.Draw(a).ellipse(b,fill=c,outline=edge)
def l(a,pts,c,w=1):ImageDraw.Draw(a).line(pts,fill=c,width=w)
def cloudshape(a,offset=0,c='#a4aaa1'):
 # chunky cluster, with top-left illumination and cool lower edge
 p(a,[(2,12+offset),(4,8+offset),(8,7+offset),(10,3+offset),(16,2+offset),(21,4+offset),(23,7+offset),(27,8+offset),(30,12+offset),(29,16+offset),(25,18+offset),(7,18+offset),(3,16+offset)],c,O)
 p(a,[(4,12+offset),(6,9+offset),(9,9+offset),(11,5+offset),(16,4+offset),(20,6+offset),(22,9+offset),(26,10+offset),(28,12+offset),(27,14+offset),(22,15+offset),(8,15+offset),(5,14+offset)],'#d2d9d0')
 p(a,[(12,6+offset),(16,5+offset),(19,7+offset),(17,8+offset),(12,8+offset),(9,11+offset),(6,12+offset),(7,10+offset)],'#f3ede0')
 l(a,[(7,17+offset),(25,17+offset)],'#737f83',2)
 l(a,[(22,11+offset),(25,12+offset),(27,13+offset)],'#b8c1b9',2)
def rain():
 a=img();cloudshape(a)
 for x,y in [(8,21),(16,23),(24,21)]:
  p(a,[(x,y-1),(x+2,y+2),(x+2,y+5),(x,y+7),(x-2,y+5),(x-2,y+2)],'#478a9c',O)
  l(a,[(x,y+1),(x-1,y+3),(x-1,y+4)],'#a4d9da',1)
 return a
def cloud():
 a=img()
 # double tier cloud and subdued sun peeking behind
 e(a,(15,2,29,16),'#d7b66c',O);e(a,(17,4,27,14),'#ebd69b')
 cloudshape(a,5,'#898f8a')
 p(a,[(6,24),(9,23),(18,23),(21,24),(20,26),(8,26)],'#a3a9a2',O)
 l(a,[(9,24),(18,24)],'#d9d4c2',1)
 return a
def snowflake(a,x,y,radius=4,edge='#5b8392',light='#dceee9'):
 for x2,y2 in [(x,y-radius),(x,y+radius),(x-radius,y),(x+radius,y),(x-radius+1,y-radius+1),(x+radius-1,y+radius-1),(x-radius+1,y+radius-1),(x+radius-1,y-radius+1)]:
  l(a,[(x,y),(x2,y2)],edge,2)
  l(a,[(x,y),(x2,y2)],light,1)
 r(a,(x,y,x,y),'#fff8dd')
def snow():
 a=img();cloudshape(a,0,'#9fb7bf')
 for x,y in [(8,24),(16,25),(24,24)]:snowflake(a,x,y,3)
 return a
def flower(a,x,y,scale=5):
 # iconic pink peach blossom with warm shaded lobes
 pts=[(x-2,y-scale),(x+1,y-scale),(x+3,y-3),(x+scale,y-2),(x+scale,y+1),(x+3,y+3),(x+2,y+scale),(x-1,y+scale),(x-3,y+2),(x-scale,y+1),(x-scale,y-2),(x-3,y-3)]
 p(a,pts,'#db88a3','#81505d')
 p(a,[(x-2,y-scale+1),(x+1,y-scale+1),(x+3,y-2),(x+4,y-1),(x+2,y+2),(x,y+3),(x-3,y+1),(x-4,y-1)],'#f5b4c2')
 r(a,(x-1,y-1,x+1,y+1),'#c86978');r(a,(x,y,x,y),'#f7e3a2')
 r(a,(x-2,y-scale+1,x-1,y-scale+2),'#ffe3cc')
def spring():
 a=img()
 l(a,[(3,28),(8,22),(15,17),(21,8),(25,3)],O,4)
 l(a,[(4,27),(8,22),(15,17),(21,8),(25,3)],'#98704e',2)
 l(a,[(9,22),(5,16),(7,10)],O,2);l(a,[(16,16),(24,17),(28,13)],O,2)
 for x,y in [(8,11),(15,18),(25,9),(24,19)]:flower(a,x,y,5)
 p(a,[(6,24),(2,19),(3,16),(8,19),(10,21)],'#78a153','#405b35')
 l(a,[(4,18),(7,22)],'#b0cf7c')
 return a
def summer():
 a=img()
 # fresh lotus leaf fan on blue water ripples, pink lotus with pointed petals
 e(a,(2,16,29,28),'#427e78',O);e(a,(4,17,27,26),'#80b891')
 p(a,[(4,20),(7,16),(12,13),(19,13),(25,16),(27,20),(25,24),(17,26),(8,25)],'#5c9959','#315739')
 p(a,[(7,19),(12,15),(18,15),(22,17),(23,21),(17,23),(9,23)],'#8cba6a')
 p(a,[(18,19),(26,19),(29,21),(26,23),(18,20)],'#427e78')
 l(a,[(9,21),(17,19),(13,15)],'#cee291');l(a,[(17,19),(13,24)],'#bed687')
 for pts,c in [([(15,17),(7,11),(6,7),(10,7),(15,12)],'#e6a0ad'), ([(15,17),(13,7),(16,2),(19,7),(18,14)],'#f3c2c1'),
               ([(17,17),(23,7),(27,7),(25,12),(21,15)],'#e6a0ad'), ([(9,14),(5,12),(3,13),(9,18),(16,19)],'#d68c9d'),
               ([(16,18),(25,12),(29,13),(25,17),(19,20)],'#dc91a2'), ([(13,14),(18,11),(23,14),(20,18),(16,20)],'#f5bfba')]:
  p(a,pts,c,'#98616f')
 r(a,(17,15,19,16),'#f8d991')
 return a
def autumn():
 a=img()
 # two-fork stem and warm maple leaf; silhouette readable in small calendar badge
 p(a,[(16,2),(20,8),(24,6),(25,11),(29,13),(26,18),(28,20),(22,23),(18,22),(18,27),(13,27),(14,22),(8,24),(5,19),(2,15),(6,13),(7,8),(11,9),(12,5)],'#be683d','#6c4934')
 p(a,[(16,4),(19,10),(23,8),(23,12),(27,14),(24,17),(25,20),(21,21),(17,20),(15,25),(15,20),(9,22),(8,18),(4,15),(8,13),(9,10),(12,12),(13,8)],'#e59d48')
 p(a,[(14,6),(16,6),(17,13),(15,18),(10,16),(7,15),(10,12),(12,14)],'#f6cb72')
 p(a,[(17,13),(21,10),(23,14),(26,15),(22,19),(18,20)],'#c6753e')
 l(a,[(16,27),(16,20),(17,9)],'#905336',2);l(a,[(16,18),(10,13),(8,12)],'#9f6137')
 l(a,[(17,18),(22,15),(25,15)],'#9f6137')
 l(a,[(16,26),(15,29)],'#6f5036',2)
 return a
def winter():
 a=img()
 # winter evergreen under snow, distinct from cloud-snow weather emblem
 p(a,[(15,2),(19,7),(19,9),(24,14),(22,15),(27,21),(24,23),(28,25),(21,27),(11,27),(4,25),(8,22),(5,20),(10,15),(8,14),(12,9),(12,6)],'#4d7d76','#345650')
 p(a,[(15,4),(18,8),(17,10),(22,14),(19,15),(24,20),(20,21),(25,24),(18,25),(11,25),(8,24),(12,21),(8,20),(12,15),(11,14),(14,9)],'#77a894')
 p(a,[(15,3),(19,8),(17,10),(13,10),(12,8)],'#e5eee0','#a0b8b4')
 p(a,[(10,14),(15,11),(20,13),(23,15),(20,17),(14,16),(10,17),(8,16)],'#f2f0da','#94b8b4')
 p(a,[(7,21),(12,18),(19,19),(25,22),(22,24),(14,23),(7,24)],'#f4f1dd','#8fb0ae')
 r(a,(14,25,18,29),'#94734e',O)
 p(a,[(4,28),(10,26),(13,28),(19,27),(24,28),(27,29),(24,30),(8,30)],'#dbece2','#92b1b4')
 return a
def festival():
 a=img()
 # paired traditional lantern and red/gold tassel
 for x,y,s in [(5,8,9),(17,5,11)]:
  l(a,[(x+s//2,y-4),(x+s//2,y)],'#7c5b35',2)
  r(a,(x+1,y-1,x+s-1,y+1),'#c08c3d',O)
  p(a,[(x,y+2),(x+2,y),(x+s-2,y),(x+s,y+2),(x+s+1,y+7),(x+s-1,y+11),(x+1,y+11),(x-1,y+7)],'#b03e32',O)
  p(a,[(x+1,y+3),(x+3,y+1),(x+s-3,y+1),(x+s-1,y+3),(x+s-1,y+8),(x+s-3,y+10),(x+2,y+9)],'#e76a43')
  r(a,(x+3,y+3,x+5,y+8),'#ffab59')
  l(a,[(x+s-3,y+3),(x+s-3,y+9)],'#9c352e')
  r(a,(x+1,y+11,x+s-1,y+13),'#dca746',O)
  l(a,[(x+s//2,y+13),(x+s//2,y+19)],O,3)
  l(a,[(x+s//2,y+14),(x+s//2,y+18)],'#d86c46',1)
  r(a,(x+s//2-1,y+18,x+s//2+1,y+19),'#e7ad56')
 # decorative sparkle in negative space
 r(a,(12,27,13,28),'#f9d58b');r(a,(26,26,27,27),'#f9d58b')
 return a
def social():
 a=img()
 # open relationship book and small inked people emblems
 p(a,[(3,8),(7,5),(14,6),(16,8),(19,6),(26,5),(29,8),(29,26),(20,27),(16,29),(12,27),(3,26)],'#8d6241',O)
 p(a,[(5,8),(8,7),(14,8),(15,10),(15,26),(11,24),(5,24)],'#f1d6a2','#a4784c')
 p(a,[(17,10),(20,8),(26,7),(27,9),(27,24),(21,24),(17,26)],'#e6cca0','#a4784c')
 l(a,[(16,9),(16,27)],'#90633d',2)
 for x,y,c in [(9,11,'#62918b'),(21,11,'#c48b61')]:
  e(a,(x-2,y,x+2,y+4),'#c68e64','#6f513c')
  p(a,[(x-3,y+6),(x-1,y+4),(x+1,y+4),(x+3,y+6),(x+3,y+8),(x-3,y+8)],c,'#715842')
  l(a,[(x-3,y+11),(x+3,y+11)],'#a57f51')
 r(a,(23,4,25,8),'#bc6956',O)
 return a
def birthday():
 a=img()
 # longevity-peach buns in lacquer bowl, not modern Western cake
 e(a,(3,13,29,29),'#ac583d',O);e(a,(4,10,28,25),'#bd714b',O);e(a,(6,12,26,23),'#d9a16d','#7e4c37')
 for x,y in [(7,8),(15,4),(19,11)]:
  p(a,[(x+2,y+2),(x+5,y-1),(x+6,y+2),(x+9,y+3),(x+11,y+7),(x+9,y+11),(x+4,y+12),(x+1,y+9),(x,y+5)],'#e8b5b1','#925c60')
  p(a,[(x+2,y+3),(x+5,y+1),(x+7,y+3),(x+9,y+5),(x+8,y+8),(x+3,y+9),(x+1,y+6)],'#ffd7cd')
  r(a,(x+3,y+3,x+4,y+4),'#fff0d3')
  l(a,[(x+5,y+3),(x+5,y+7)],'#dd9499')
  p(a,[(x+3,y+10),(x+1,y+7),(x+5,y+8),(x+7,y+11)],'#83a35d','#546c43')
 l(a,[(5,25),(10,26),(22,26),(27,23)],'#edbd87')
 return a
def badge():
 a=img()
 # tasteful golden knot/ornament for seasonal festival status or rewards
 p(a,[(16,2),(22,5),(24,10),(28,13),(27,18),(23,21),(22,26),(18,29),(14,29),(10,26),(9,21),(5,18),(4,13),(8,10),(10,5)],'#976636',O)
 p(a,[(16,4),(21,7),(22,11),(26,13),(25,17),(21,20),(20,25),(17,27),(15,27),(12,25),(11,20),(7,17),(6,13),(10,11),(12,7)],'#d0a95e')
 p(a,[(16,8),(23,15),(16,22),(9,15)],'#b3553b','#754631')
 p(a,[(16,10),(21,15),(16,20),(11,15)],'#e18155')
 p(a,[(16,12),(19,15),(16,18),(13,15)],'#f7ce82')
 l(a,[(12,6),(16,4),(21,7)],'#f0d49a',2)
 return a
if __name__=='__main__':
 for n,fn in [('weather_rain',rain),('weather_cloud',cloud),('weather_snow',snow),('season_spring',spring),('season_summer',summer),('season_autumn',autumn),('season_winter',winter),('festival',festival),('social',social),('birthday',birthday),('festival_badge',badge)]:
  a=fn();b=a.getchannel('A').getbbox()
  assert a.size==(32,32) and a.mode=='RGBA' and a.getchannel('A').getextrema()==(0,255) and 0<b[0]<b[2]<32 and 0<b[1]<b[3]<32,(n,b)
  a.save(ROOT/f'{n}.png')
  print(n,a.size,b)
