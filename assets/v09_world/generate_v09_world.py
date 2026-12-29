"""Original Fusheng 古渡祠 world pixel assets, deterministic native-grid work."""
from PIL import Image,ImageDraw
from pathlib import Path
from random import Random
import math,json
OUT=Path(__file__).resolve().parent
M={}
def blank(w,h,bg=None):return Image.new("RGBA",(w,h),bg or (0,0,0,0))
def rect(d,xy,c):d.rectangle(xy,fill=c)
def poly(d,p,c,o=None):d.polygon(p,fill=c,outline=o)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def ell(d,xy,c,o=None):d.ellipse(xy,fill=c,outline=o)
def shadow(d,xy,a=80):ell(d,xy,(42,57,40,a))
def save(n,im,desc,anchor="bottom-center",collision=None):
    im.save(OUT/(n+".png"));M[n]={"file":n+".png","size":[im.width,im.height],"anchor":anchor,"description":desc,"collision_hint":collision}
# Mossy hillside ground. Green spring shades slightly cooler than estate and warmer than dense forest.
for i in range(4):
    im=blank(32,32,"#77a344");d=ImageDraw.Draw(im);r=Random(175+i)
    for _ in range(62):
        x,y=r.randrange(32),r.randrange(32)
        rect(d,(x,y,min(31,x+r.choice([2,3,4,5,6])),min(31,y+r.choice([1,2,3]))),r.choice(["#6b983d","#83af49","#69943b","#5f8d3b","#8cb84e","#a2c45a","#739e40"]))
    for _ in range(18):
        x,y=r.randrange(2,30),r.randrange(3,32)
        line(d,[(x,y),(x-1,y-2),(x,y-3)],"#4b7934")
        if r.random()<.56:rect(d,(x+1,y-2,x+1,y-1),"#a9c75f")
    for _ in range(8):
        x,y=r.randrange(32),r.randrange(32)
        rect(d,(x,y,min(31,x+1),y),r.choice(["#a0a966","#b5aa72","#82ad4c"]))
    save("shrine_ground" if i==0 else f"shrine_ground_{i}",im,"古渡祠山谷草地砖","top-left")
# Gray-green aged stone slabs of irregular lengths over narrow earth joints, chips and moss.
for i in range(4):
    r=Random(215+i);im=blank(32,32,"#909c82");d=ImageDraw.Draw(im)
    for row in range(3):
        yy=row*11;off=(row%2)*7
        for x in range(-off,32,15):
            if yy>=32:continue
            pts=[(x+1,yy+2),(x+3,yy+1),(x+11,yy+1),(x+14,yy+4),(x+13,min(31,yy+9)),(x+3,min(31,yy+10)),(x+1,min(31,yy+7))]
            poly(d,pts,r.choice(["#b1b9a5","#bfc4af","#a6b3a0","#b7c0ad"]),"#839581")
            line(d,[(x+3,yy+2),(x+10,yy+2)],"#d4d9c0")
            if r.random()<.65:line(d,[(x+4,min(31,yy+6)),(x+6,min(31,yy+5)),(x+7,min(31,yy+7))],"#97a695")
            for _ in range(3):
                xx=x+r.randint(3,11);y=min(31,yy+r.randint(3,7))
                if 0<=xx<32:rect(d,(xx,y,min(31,xx+1),y),r.choice(["#9caa96","#c9cdb8","#afbca5"]))
            if r.random()<.3:
                xx=x+r.randint(3,9);y=min(31,yy+9)
                if 0<=xx<30:rect(d,(xx,y,xx+2,y),"#78935f")
    save("shrine_path" if i==0 else f"shrine_path_{i}",im,"古祠青石古径","top-left")
# Clear spring creek, bright turquoise with subtle four-frame ripples and stones.
for f in range(4):
    r=Random(501);im=blank(32,32,"#3096a1");d=ImageDraw.Draw(im)
    for _ in range(42):
        x,y=r.randrange(32),r.randrange(32)
        rect(d,(x,y,min(31,x+r.choice([3,4,6,8])),min(31,y+r.choice([0,1,2,3]))),r.choice(["#247a8a","#3495a0","#41a3ac","#4bb0b5","#2c8998","#368d9a"]))
    for i,(x,y,w) in enumerate([(2,5,9),(19,12,6),(7,22,10),(25,29,5)]):
        yy=(y+2*f)%32
        line(d,[(x,yy),(min(31,x+w),yy)],"#70c9c9")
        if i%2==0:line(d,[(x+2,max(0,yy-1)),(min(31,x+w-2),max(0,yy-1))],"#c2e7da")
    save("shrine_water" if f==0 else f"shrine_water_{f}",im,"谷溪独立四帧流波","top-left")
for side in ["left","right"]:
    im=blank(32,32);d=ImageDraw.Draw(im);r=Random(71)
    poly(d,[(0,0),(19,0),(23,5),(16,10),(21,16),(18,22),(22,27),(19,31),(0,31)],"#526f4b")
    poly(d,[(0,0),(15,0),(17,5),(13,9),(15,15),(12,21),(18,27),(14,31),(0,31)],"#74a245")
    for x,y in [(15,3),(14,13),(18,24)]:
        poly(d,[(x-4,y+4),(x-2,y-2),(x+4,y-1),(x+8,y+3),(x+6,y+8),(x-1,y+7)],"#596f68")
        poly(d,[(x-3,y+1),(x-1,y-2),(x+4,y),(x+6,y+3),(x+1,y+5),(x-2,y+4)],"#9eafa0")
        line(d,[(x-1,y-1),(x+3,y)],"#d2ddc8")
        poly(d,[(x-3,y+3),(x,y+2),(x+3,y+4),(x+2,y+6)],"#7aa04a")
    for y in range(3,31,4):
        x=r.randrange(4,11);line(d,[(x,y),(x-2,y-3)],"#598c39",2)
    if side=="right":im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    save("shrine_bank_"+side,im,"水岸石苔透叠层","top-left")
# building helpers. Inherit old warm wood and old gray slate tones with subtle moss accent.
def foundation(d,x,y,w,h=12):
    poly(d,[(x+5,y),(x+w-6,y),(x+w-1,y+5),(x+w-3,y+h),(x+2,y+h),(x,y+5)],"#626f64")
    rect(d,(x+4,y+2,x+w-4,y+6),"#a6b3a0")
    for xx in range(x+8,x+w-4,12):line(d,[(xx,y+2),(xx,y+6)],"#839282")
    rect(d,(x+4,y+7,x+w-5,y+h-1),"#788b7e")
def post(d,x,y,b,w=6,shade="#986844"):
    rect(d,(x,y,x+w,b),"#593e2d")
    rect(d,(x+1,y+1,x+w-2,b-1),shade)
    line(d,[(x+1,y+1),(x+1,b-2)],"#c69863")
    for yy in [y+3,b-5]:rect(d,(x,yy,x+w,yy+1),"#6e4d35")
def plaster(d,l,t,r,b,rng):
    rect(d,(l,t,r,b),"#5a4938")
    rect(d,(l+3,t+3,r-3,b-3),"#ded1b0")
    rect(d,(l+3,t+3,r-3,t+8),"#bcaf94")
    rect(d,(l+3,b-11,r-3,b-3),"#afaa96")
    for _ in range(max(1,int((r-l)*(b-t)*.03))):
        xx=rng.randint(l+4,r-4);yy=rng.randint(t+8,b-4)
        rect(d,(xx,yy,min(r-4,xx+rng.randint(1,4)),min(b-3,yy+rng.randint(0,1))),rng.choice(["#eaddc0","#d3c5a7","#f0debb","#c5b69e","#dfd1ad"]))
    # weathered plaster near base, faint moss spots
    for xx in range(l+5,r-7,11):
        yy=rng.randint(b-13,b-5);rect(d,(xx,yy,xx+2,yy+1),rng.choice(["#a2a78b","#9aaa89","#c3bba2"]))
    post(d,l,t,b);post(d,r-6,t,b)
def lattice(d,x,y,w,h):
    rect(d,(x,y,x+w,y+h),"#5a402e")
    rect(d,(x+2,y+2,x+w-2,y+h-2),"#b0814e")
    rect(d,(x+4,y+4,x+w-4,y+h-4),"#494131")
    for xx in range(x+5,x+w-4,5):rect(d,(xx,y+4,xx+1,y+h-4),"#956a43")
    for yy in range(y+6,y+h-4,5):rect(d,(x+4,yy,x+w-4,yy+1),"#b07e4d")
    line(d,[(x+2,y+2),(x+w-2,y+2)],"#d0a166")
    rect(d,(x-1,y+h,x+w+1,y+h+2),"#785136")
def tiled_roof(d,l,r,t,b,rng,moss=True):
    rl=l+max(8,(r-l)//12);rr=r-max(8,(r-l)//12)
    poly(d,[(rl,t),(rr,t),(r,b-6),(r,b),(l,b),(l,b-6)],"#323940")
    poly(d,[(rl+1,t+3),(rr-1,t+3),(r-3,b-6),(l+3,b-6)],"#5a6267")
    for row in range(max(4,(b-t)//5)):
        y=t+3+row*5
        if y+4>=b:break
        q=(y-t)/(b-t);xmin=int(rl+(l+2-rl)*q);xmax=int(rr+(r-2-rr)*q);off=(row%2)*2
        for x in range(xmin,xmax-6,8):
            xx=x+off
            if xx+7>xmax:continue
            poly(d,[(xx,y),(xx+6,y),(xx+7,y+4),(xx+1,y+5)],rng.choice(["#4e565f","#646c73","#555e66","#747b7c","#485761"]),"#344047")
            line(d,[(xx+1,y+1),(xx+5,y+1)],"#929999")
            if moss and rng.random()<.14:
                rect(d,(xx+2,y+2,xx+4,y+3),rng.choice(["#71865d","#607951","#86966a"]))
            else:
                if rng.random()<.45:rect(d,(xx+2,y+2,xx+3,y+3),"#777e81")
            line(d,[(xx+2,y+4),(xx+6,y+4)],"#374248")
    rect(d,(rl-3,t-1,rr+3,t+3),"#3e4a4d")
    for x in range(rl-2,rr+2,7):
        rect(d,(x,t-2,min(rr+3,x+5),t+1),"#737d80");line(d,[(x,t-2),(min(rr+3,x+5),t-2)],"#a6adaa")
    # characteristic upturned eaves
    for x,s in [(rl,-1),(rr,1)]:
        poly(d,[(x+6*s,t),(x+8*s,t-5),(x+3*s,t-2),(x-s,t+3),(x+4*s,t+5)],"#535d63")
    rect(d,(l,b-5,r,b),"#29353d")
    for x in range(l+1,r-3,8):
        rect(d,(x,b-4,x+5,b-1),"#56646e");rect(d,(x+1,b-4,x+4,b-4),"#959e9c")
    rect(d,(l+5,b+1,r-5,b+5),"#604731");line(d,[(l+7,b+1),(r-7,b+1)],"#a87948")
    for x in range(l+7,r-6,8):rect(d,(x,b+2,x+3,b+5),"#88613e")
def lantern(d,x,y):
    line(d,[(x+7,y),(x+7,y+3)],"#674c35",2)
    poly(d,[(x+3,y+4),(x+11,y+4),(x+14,y+9),(x+13,y+17),(x+10,y+19),(x+4,y+19),(x+1,y+15),(x,y+9)],"#8b4635")
    poly(d,[(x+3,y+6),(x+11,y+6),(x+12,y+9),(x+11,y+16),(x+9,y+17),(x+5,y+17),(x+2,y+14),(x+2,y+9)],"#c26740")
    rect(d,(x+5,y+6,x+9,y+16),"#e99b50")
    rect(d,(x+4,y+19,x+10,y+21),"#be9250");rect(d,(x+6,y+21,x+8,y+24),"#994336")
def sign(d,x,y,w,h):
    poly(d,[(x,y+2),(x+3,y),(x+w-3,y),(x+w,y+2),(x+w-2,y+h),(x+2,y+h)],"#5a4230")
    rect(d,(x+2,y+2,x+w-2,y+h-2),"#af8e55")
    rect(d,(x+4,y+4,x+w-4,y+h-4),"#53736c")
    for cx in [x+8,x+w-8]:poly(d,[(cx-2,y+h//2),(cx,y+h//2-2),(cx+2,y+h//2),(cx,y+h//2+2)],"#d8bd7e")

# Old shrine hall: aged slate temple, timber colonnade, white plaster side wings, recessed double wooden door.
im=blank(164,130);d=ImageDraw.Draw(im);r=Random(31);shadow(d,(3,109,160,129),93)
foundation(d,8,110,148,14)
plaster(d,13,62,151,111,r)
# lower dark temple entry with carved door and fluted columns
rect(d,(51,69,113,112),"#4e3c2c")
rect(d,(55,73,109,109),"#3e3228")
rect(d,(58,76,106,109),"#95673e")
line(d,[(82,75),(82,109)],"#5b3a29",2)
for x in range(60,107,5):
    line(d,[(x,77),(x,108)],"#755032")
    if x%2==0:line(d,[(x+1,78),(x+1,107)],"#b47e4b")
for x in [62,88]:
    rect(d,(x,80,x+13,95),"#65472f")
    rect(d,(x+2,82,x+11,93),"#af7c47")
    poly(d,[(x+6,83),(x+10,87),(x+6,91),(x+2,87)],"#7a5a3d")
for x in [76,86]:
    ell(d,(x,98,x+3,101),"#d5b16e")
lattice(d,24,76,24,23);lattice(d,115,76,25,23)
# broad entrance stone threshold and layered steps
rect(d,(47,109,116,114),"#c3cab5")
rect(d,(43,115,120,118),"#9fae9f")
rect(d,(39,119,124,124),"#778b7c")
line(d,[(40,119),(123,119)],"#ccd2bc")
# lower eaves then second central roof and upper window band
tiled_roof(d,3,160,24,64,r,True)
plaster(d,50,17,114,48,r);lattice(d,65,25,34,15)
tiled_roof(d,42,121,4,31,r,True)
# frieze on lower roof and timber brackets
rect(d,(7,65,157,68),"#654633");line(d,[(8,65),(155,65)],"#b28654")
for x in range(10,155,10):
    poly(d,[(x,67),(x+6,67),(x+4,73),(x+1,73)],"#89603c")
    rect(d,(x+2,67,x+4,68),"#cd9f67")
for x in [17,49,109,143]:post(d,x,69,112,5)
sign(d,50,63,64,15)
lantern(d,35,73);lantern(d,115,73)
# Old copper patina and weathered moss along tile edges. Small pixel clusters, never paint an entire roof.
for cx,cy in [(16,55),(32,58),(130,55),(147,58),(54,24),(108,24)]:
    for dx,dy,c in [(-2,0,"#678063"),(0,-1,"#80956b"),(2,0,"#617a59"),(1,1,"#8eaa72")]:
        rect(d,(cx+dx,cy+dy,cx+dx+2,cy+dy),c)
# Some vertical water stains on the old plaster side posts.
for x,y in [(21,102),(34,106),(137,103),(145,106)]:
    line(d,[(x,y-4),(x,y),(x+1,y+2)],"#9b9e85")

# ancient carved stone animal-like ornamental plinths (nonliving rock finials) and moss touches
for x in [18,145]:
    poly(d,[(x-7,107),(x+5,107),(x+8,116),(x+5,121),(x-7,121),(x-9,116)],"#809383")
    poly(d,[(x-5,108),(x+1,108),(x+5,112),(x+2,116),(x-5,116)],"#b6c2ac")
    rect(d,(x-4,107,x-1,109),"#cad2b8")
    rect(d,(x+2,119,x+5,120),"#6f9c53")
save("shrine_hall",im,"古祠灰瓦双檐、旧白墙、深木刻门、色淡灯笼、青石台阶",collision=[-73,-26,146,22])
# Stone stele: upright weathered granite slab, beveled top, cracked edge, moss at base.
im=blank(36,48);d=ImageDraw.Draw(im);r=Random(12);shadow(d,(1,39,35,47),82)
poly(d,[(3,39),(8,33),(28,33),(34,39),(33,44),(29,47),(7,47),(2,44)],"#63756c")
poly(d,[(5,39),(9,35),(27,35),(32,39),(29,42),(8,42)],"#acb7a4")
poly(d,[(9,6),(14,2),(24,2),(29,7),(30,36),(26,39),(9,38),(6,34),(6,9)],"#64766d")
poly(d,[(11,7),(15,4),(23,4),(26,8),(26,34),(23,36),(11,36),(9,33),(9,10)],"#a6b6a9")
poly(d,[(11,7),(15,4),(23,4),(25,7),(23,10),(12,10)],"#ced6bc")
poly(d,[(26,10),(29,8),(29,35),(26,38),(24,35)],"#85998b")
# half-eroded inscription strokes deliberately unreadable, UI reveals actual writing 
for y,w in [(13,7),(17,10),(21,8),(25,10),(29,6)]:
    x=15-(w//3)
    line(d,[(x,y),(x+w,y)],"#788f7e")
    line(d,[(x+1,y+1),(x+w-1,y+1)],"#8fa598")
line(d,[(13,10),(12,16),(14,20),(12,25)],"#899d8c")
for _ in range(17):
    x=r.randint(11,24);y=r.randint(11,34)
    rect(d,(x,y,x,y),r.choice(["#c4cdb9","#8ca093","#9dac9f"]))
# moss clusters at side and foundation
for cx,cy,w in [(9,35,7),(25,34,6),(8,43,7),(26,43,10)]:
    poly(d,[(cx-w//2,cy),(cx-2,cy-3),(cx+2,cy-4),(cx+w//2,cy-1),(cx+1,cy+2)],"#5d8b46")
    rect(d,(cx-1,cy-3,cx+1,cy-2),"#94b15d")
save("shrine_stone",im,"古祠石碑，风化刻痕、裂缝与石底苔藓",collision=[-14,-10,28,9])
# Mountain spring: rock face with waterfall trickle feeding a circular blue pool, little reeds and moss.
im=blank(64,60);d=ImageDraw.Draw(im);r=Random(43);shadow(d,(1,47,63,59),77)
# back crag layered rock planes 
poly(d,[(4,34),(7,18),(16,8),(27,3),(43,5),(55,13),(60,30),(58,39),(47,44),(15,43)],"#536b65")
poly(d,[(7,25),(13,14),(26,6),(41,7),(51,14),(54,29),(46,36),(17,36)],"#99afa0")
poly(d,[(13,15),(27,5),(39,7),(43,12),(36,19),(21,23),(11,21)],"#c6d2ba")
poly(d,[(43,13),(51,15),(55,28),(50,38),(39,38),(37,26)],"#738e83")
poly(d,[(8,26),(14,22),(23,25),(21,35),(14,38),(8,34)],"#a7b9a5")
# rock cracks and moss irregular clusters
for p in [[(26,8),(24,16),(28,21),(24,26)],[(42,11),(39,20),(43,27),(39,35)],[(12,20),(15,25),(12,32)]]:
    line(d,p,"#708a80")
for _ in range(28):
    x,y=r.randint(10,52),r.randint(11,36)
    if im.getpixel((x,y))[3]:rect(d,(x,y,x+r.choice([0,1]),y),r.choice(["#7b9689","#c0cebb","#91a99a"]))
for cx,cy,w in [(9,27,10),(18,12,7),(46,16,10),(53,32,9),(19,36,8)]:
    poly(d,[(cx-w//2,cy),(cx-2,cy-4),(cx+2,cy-3),(cx+w//2,cy),(cx+1,cy+3)],"#5d8e43")
    rect(d,(cx-1,cy-3,cx+2,cy-2),"#9fbd65")
# cascade issuing from natural rock split and curling into pool
poly(d,[(30,7),(34,9),(35,18),(33,26),(34,34),(30,42),(26,40),(30,31),(29,24),(31,16)],"#419fa8")
line(d,[(32,10),(33,17),(31,25),(32,32),(28,40)],"#8bd1cb",2)
line(d,[(33,13),(33,18),(32,24)],"#dbf0df")
line(d,[(31,29),(30,35),(28,39)],"#c9ead9")
# shallow stone-rim basin with blue reflections
ell(d,(3,28,61,57),"#5a776d")
ell(d,(5,29,59,53),"#b0bfa8")
ell(d,(10,32,54,51),"#3d8e99")
ell(d,(13,34,51,48),"#4bb3b8")
for p in [[(17,38),(24,37),(35,37),(44,38)],[(14,44),(23,45),(39,44),(47,42)],[(24,41),(33,42),(41,41)]]:
    line(d,p,"#a1d9cc")
for x,y in [(17,36),(30,34),(38,47),(50,40)]:rect(d,(x,y,x+3,y),"#d6ecdf")
# ring joints and stone facets
for x,y in [(7,34),(13,30),(25,28),(42,29),(54,32),(58,41),(47,51),(32,54),(17,53),(6,43)]:
    line(d,[(x,y),(x+(1 if x<32 else -1),y+3)],"#768d7f")
# Tiny mossy pebble at pool front, cool reflective highlights distinct from the water mask.
poly(d,[(6,52),(9,48),(15,49),(18,52),(17,55),(9,56)],"#7a9584")
poly(d,[(8,51),(10,49),(14,50),(16,52),(13,53),(9,53)],"#b3c5ae")
# reeds at edges, no baked surrounding terrain
for x,y in [(5,49),(55,48),(58,45)]:
    line(d,[(x,y),(x-1,y-6),(x-3,y-9)],"#477d3c",2)
    line(d,[(x,y),(x+3,y-5),(x+4,y-9)],"#8ab851")
save("shrine_well",im,"山泉赠饮地标：岩缝清瀑、苔石与青蓝池",collision=[-28,-20,56,17])
# Old letter pavilion: open four-post stone terrace, layered slate hip roof, actual visible letter table.
im=blank(108,100);d=ImageDraw.Draw(im);r=Random(66);shadow(d,(1,80,106,99),94)
foundation(d,8,80,92,13)
rect(d,(25,91,84,94),"#c5ceba");rect(d,(21,95,87,98),"#819486")
# floor raised wood planks/stone edge; rear columns under roof
poly(d,[(12,50),(96,50),(101,76),(95,83),(13,83),(6,76)],"#a68a62")
poly(d,[(14,53),(94,53),(97,75),(91,79),(17,79),(10,74)],"#c7ad78")
for y in [58,64,70,75]:
    line(d,[(14,y),(95,y)],"#997d54");line(d,[(15,y-1),(93,y-1)],"#d9c596")
for x in [12,91]:post(d,x,36,82,5)
# rear wood rail and rear small decorative brackets, open middle
for y in [51,58]:
    rect(d,(18,y,91,y+2),"#905f3d");rect(d,(19,y,90,y),"#bf9360")
for x in [22,39,68,85]:rect(d,(x,49,x+2,66),"#7e5437")
# stone letter table: square stone pedestal and folded old paper
poly(d,[(35,67),(70,67),(73,72),(70,80),(35,80),(32,72)],"#667a6e")
poly(d,[(37,68),(68,68),(70,72),(67,75),(38,75),(34,72)],"#b3bfaa")
rect(d,(38,76,66,79),"#809789")
poly(d,[(41,68),(55,65),(66,69),(60,74),(44,74)],"#b7a279","#786449")
poly(d,[(43,68),(55,67),(64,69),(59,72),(45,72)],"#ead7af")
line(d,[(45,69),(57,69)],"#a89569");line(d,[(46,71),(57,71)],"#af9c77")
rect(d,(57,71,59,72),"#b76249")
# open bench/rail down left and right
for x in [18,76]:
    poly(d,[(x,72),(x+15,72),(x+17,76),(x+15,79),(x,79),(x-2,76)],"#745132")
    rect(d,(x,73,x+15,75),"#b78b50");rect(d,(x+1,77,x+3,80),"#835d3d")
# central front columns support layered gray roof; doorway clear at midpoint.
for x in [12,91]:post(d,x,40,89,6)
# upper layered pagoda roof, overhang
tiled_roof(d,2,105,20,44,r,True)
tiled_roof(d,19,88,4,26,r,True)
# aged brackets and faded red ornaments at roof front
for x in [16,34,72,90]:
    poly(d,[(x-3,45),(x+4,45),(x+2,51),(x-1,51)],"#805b3c")
    rect(d,(x,45,x+2,46),"#cfa471")
sign(d,38,44,32,10)
lantern(d,24,49);lantern(d,70,49)
save("shrine_pavilion",im,"故人旧信亭：重瓣灰瓦、木柱开廊、石台与旧信",collision=[-47,-16,94,13])
# independent small letter paper object for optionally displaying encounter status.
im=blank(20,16);d=ImageDraw.Draw(im)
poly(d,[(2,5),(12,2),(18,5),(17,12),(5,14),(2,10)],"#8b7251")
poly(d,[(3,5),(12,3),(17,5),(16,11),(5,13),(3,10)],"#ead8b2")
line(d,[(5,6),(13,5)],"#b7a071");line(d,[(5,8),(14,7)],"#bba275")
line(d,[(6,10),(12,9)],"#b29a6d")
rect(d,(13,9,15,11),"#b95f46")
save("shrine_letter",im,"独立古信小纸片，可按奇遇状态展示")
# Wooden arched bridge: 96x64 side crossing, thick planks, horizontal walkable top and rail arches.
im=blank(96,64);d=ImageDraw.Draw(im);r=Random(26)
# stone underpasses at ends and central dark beam underside
for x in [6,87]:
    poly(d,[(x-5,38),(x+7,38),(x+9,55),(x+5,59),(x-5,58)],"#647c70")
    rect(d,(x-4,39,x+5,44),"#9daea0")
    line(d,[(x-4,48),(x+6,48)],"#536e62")
# curved deck and beams (bridge looks from above, pronounced arches)
upper=[(x,round(30-14*math.sin(math.pi*x/95))) for x in range(0,96,4)]
if upper[-1][0]!=95:upper.append((95,30))
lower=[(x,y+20) for x,y in reversed(upper)]
poly(d,upper+lower,"#61442e")
top=[(x,y-4) for x,y in upper];low=[(x,y+13) for x,y in reversed(upper)]
poly(d,top+low,"#bf9258","#765234")
for x in range(1,95,6):
    y=round(26-14*math.sin(math.pi*x/95))
    line(d,[(x,y),(x,y+16)],"#8d6337")
    line(d,[(x+1,y+1),(x+1,y+14)],"#d7b17a")
    for yy in range(y+5,y+13,5):rect(d,(x+3,yy,min(94,x+4),yy),"#a87643")
# Curved side beams, rail at both sides. Posts visually aligned along bridge arch.
for off in [0,19]:
    pts=[(x,y-3+off) for x,y in upper]
    line(d,pts,"#61452d",4);line(d,[(x,y-1) for x,y in pts],"#bf8d51",2)
    for x in [2,17,32,47,63,78,93]:
        y=round(27-14*math.sin(math.pi*x/95))+off
        rect(d,(x-2,y-10,x+2,y+3),"#5b3e29")
        rect(d,(x-1,y-9,x+1,y+1),"#b9854e")
        rect(d,(x-1,y-9,x+1,y-7),"#e1b575")
    rail=[(x,y-14+off) for x,y in upper]
    line(d,rail,"#64452c",4);line(d,[(x,y-1) for x,y in rail],"#b9864a",2)
# small edge moss in stone feet
rect(d,(5,54,9,56),"#729956");rect(d,(85,54,88,57),"#8bad62")
save("shrine_bridge",im,"东西向青石桥脚木拱桥，独立可通行桥面",collision=None)
# Shrine route post: stone slab, weathered wood arrow on top.
im=blank(36,48);d=ImageDraw.Draw(im);shadow(d,(2,40,34,47),75)
poly(d,[(4,40),(8,36),(28,36),(33,41),(30,46),(6,46)],"#6e8476")
rect(d,(8,39,29,42),"#b6c3ab")
rect(d,(15,7,21,41),"#5b4833");rect(d,(16,8,19,39),"#a17b4b");rect(d,(16,9,17,37),"#caa16b")
poly(d,[(3,13),(28,13),(34,20),(28,27),(3,27)],"#65462d")
poly(d,[(5,15),(27,15),(31,20),(26,25),(5,25)],"#be955b")
line(d,[(6,15),(27,15)],"#e0bd83")
# route icon small carved shrine roof and arrow
poly(d,[(7,18),(11,15),(15,18),(15,19),(7,19)],"#765337")
rect(d,(9,20,13,23),"#87673b")
line(d,[(17,20),(27,20)],"#695236",2);poly(d,[(24,17),(29,20),(24,23)],"#695236")
# faded cords and moss at base
line(d,[(17,9),(21,11)],"#b59a5d",2)
poly(d,[(11,41),(12,38),(16,38),(19,41),(17,43)],"#6b9a50")
save("shrine_post",im,"古渡祠石基木路牌、刻屋檐与方向箭头",collision=[-12,-7,24,6])
# Old trail gate: smaller wooden temple arch with aged slate and faded teal sign.
im=blank(80,64);d=ImageDraw.Draw(im);r=Random(22)
shadow(d,(0,55,24,63),68);shadow(d,(56,55,79,63),68)
for x in [7,64]:
    poly(d,[(x-5,58),(x+10,58),(x+13,62),(x-7,62)],"#748777")
    poly(d,[(x-2,32),(x+8,32),(x+8,57),(x+5,60),(x-1,60)],"#5b4430")
    rect(d,(x,33,x+6,56),"#986e44");rect(d,(x+1,33,x+2,56),"#c9a16d")
    for yy in [39,51]:rect(d,(x,yy,x+6,yy+1),"#6c5036")
    rect(d,(x-4,56,x+10,59),"#bbc7b1");rect(d,(x-5,60,x+11,62),"#6d8073")
poly(d,[(3,25),(76,25),(78,31),(75,36),(4,36),(1,31)],"#5f4931")
rect(d,(5,27,74,31),"#9d7744");line(d,[(6,27),(73,27)],"#cba56d")
for x in [10,18,60,68]:poly(d,[(x-3,33),(x+6,33),(x+3,39),(x-2,39)],"#81613d")
tiled_roof(d,1,78,4,26,r,True)
sign(d,21,26,38,13)
lantern(d,8,37);lantern(d,59,37)
save("shrine_gate",im,"古渡祠渡口木门楼、青瓦、旧匾红灯",collision=[[-38,-10,20,9],[20,-10,20,9]])
# Independent stone staircase: step edges and weathered moss; tile overlay can connect raised shrine platform.
im=blank(64,28);d=ImageDraw.Draw(im);r=Random(12)
shadow(d,(0,22,63,27),57)
for i,(x,y,w) in enumerate([(7,1,50),(5,8,54),(2,16,60)]):
    poly(d,[(x+3,y),(x+w-4,y),(x+w,y+4),(x+w-2,y+9),(x+2,y+9),(x,y+4)],"#788d7e")
    poly(d,[(x+3,y+1),(x+w-4,y+1),(x+w-2,y+4),(x+2,y+4)],"#c0cabb")
    line(d,[(x+4,y+2),(x+w-5,y+2)],"#dce0c6")
    for xx in range(x+7,x+w-3,12):line(d,[(xx,y+5),(xx,y+8)],"#879c8d")
    for cx in (x+4,x+w-7):
        rect(d,(cx,y+6,cx+3,y+7),"#86a168")
save("shrine_steps",im,"古祠青石台阶，三层明暗和青苔",collision=None)
# Stone lamp (no permanent glow), hollow lantern window and roof.
im=blank(24,40);d=ImageDraw.Draw(im);shadow(d,(1,32,23,39),70)
poly(d,[(3,33),(7,29),(17,29),(21,33),(20,38),(4,38)],"#738d7b")
poly(d,[(5,33),(8,30),(16,30),(19,33),(17,35),(7,35)],"#bbc6b0")
rect(d,(9,17,15,32),"#6f8e7f");rect(d,(10,17,13,30),"#a6b6a2")
rect(d,(6,15,18,24),"#667d73");rect(d,(8,16,16,22),"#b0c0a9")
rect(d,(10,17,14,21),"#43594e")
poly(d,[(3,12),(8,5),(16,5),(21,12),(19,16),(5,16)],"#657d77")
poly(d,[(5,11),(9,6),(15,6),(19,11),(17,13),(7,13)],"#a4b3a5")
rect(d,(10,2,14,6),"#829c89");rect(d,(11,1,13,2),"#c1cbb3")
rect(d,(8,13,16,14),"#768c70")
save("shrine_stone_lamp",im,"古祠石灯独立装饰")
# bronze incense vessel with pale wisps (static subtle transparent strands).
im=blank(20,28);d=ImageDraw.Draw(im);shadow(d,(1,22,19,27),66)
poly(d,[(4,13),(16,13),(17,20),(14,24),(6,24),(3,20)],"#5b6752")
poly(d,[(5,14),(15,14),(15,20),(13,22),(7,22),(5,20)],"#8e9871")
rect(d,(7,17,8,20),"#d0c68e");ell(d,(3,10,17,15),"#5a6751");ell(d,(5,11,15,13),"#b5ab77")
for x in [7,10,13]:line(d,[(x,12),(x,4)],"#80603a");rect(d,(x,4,x,4),"#e7a662")
for pts in [[(7,4),(5,2),(7,0)],[(11,4),(12,2),(11,1)]]:
    line(d,pts,(213,222,202,130))
save("shrine_incense",im,"古朴青铜香炉、暖香点与轻烟装饰")
# Water lotus: independent floating leaves, pale rose blossom, transparent no baked water.
im=blank(32,32);d=ImageDraw.Draw(im)
for cx,cy,rx,ry in [(9,23,8,5),(23,19,8,6),(22,27,6,3)]:
    ell(d,(cx-rx,cy-ry,cx+rx,cy+ry),"#477d4b")
    ell(d,(cx-rx+1,cy-ry+1,cx+rx-1,cy+ry-1),"#77a84e")
    poly(d,[(cx,cy),(cx+rx,cy-1),(cx+rx-2,cy+3)],(0,0,0,0))
    line(d,[(cx-rx+2,cy),(cx-1,cy),(cx+4,cy-2)],"#a5c96a")
# rose blossom
for p,c in [([(16,20),(10,14),(11,9),(15,12),(18,7),(21,12),(26,10),(24,17),(20,21)],"#c37695"),
            ([(16,20),(12,14),(13,11),(17,13),(18,9),(20,14),(24,12),(22,17),(20,20)],"#f0a9bc"),
            ([(18,20),(15,16),(16,13),(18,16),(21,13),(21,17),(20,20)],"#f7d0d2")]:
    poly(d,p,c)
rect(d,(17,17,19,18),"#f4dda0")
save("shrine_lotus",im,"溪水独立莲叶与粉白莲花")
# Fern, coarse rocky foothill plant
im=blank(40,32);d=ImageDraw.Draw(im);shadow(d,(2,24,38,31),60);r=Random(13)
poly(d,[(2,27),(6,16),(12,9),(21,15),(27,7),(34,17),(39,27),(33,31),(8,31)],"#315f37")
for x,y,dx,dy in [(20,28,-15,-17),(20,28,-7,-23),(20,28,3,-24),(20,28,12,-19),(20,28,17,-12)]:
    line(d,[(x,y),(x+dx//2,y+dy//2),(x+dx,y+dy)],"#8fb95b",2)
    for i in range(1,5):
        xx=x+dx*i//5;yy=y+dy*i//5;w=6-i//2
        for sign_ in [-1,1]:
            ex=xx+sign_*w;ey=yy-3
            poly(d,[(xx,yy),(ex,ey),(ex+sign_*2,ey+2),(xx+sign_,yy+2)],r.choice(["#4f853c","#689e45","#83ad4f"]))
            line(d,[(xx,yy),(ex,ey)],"#a8c56a")
for x,y in [(7,24),(34,25)]:rect(d,(x,y,x+2,y+1),"#efdec3")
save("shrine_fern",im,"古渡谷地阴生蕨草")
(OUT/"manifest.json").write_text(json.dumps({"source":"原创程序化像素绘制，以 A.png 国风色板和透视为灵感，未裁剪/重采样/合成参考图","generation":"Python3 + Pillow, deterministic native pixel art","tile_size":32,"sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
