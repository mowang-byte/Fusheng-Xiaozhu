"""Original Fusheng V0.8 estate artwork, native integer pixel grid, no external image pixels."""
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
def shadow(d,xy,a=82):ell(d,xy,(47,64,37,a))
def save(n,im,desc,anchor="bottom-center",collision=None):
    im.save(OUT/(n+".png"));M[n]={"file":n+".png","size":[im.width,im.height],"anchor":anchor,"description":desc,"collision_hint":collision}

# estate terrain, spring green and irregular old stone paths. Independent tile variants.
for i in range(4):
    r=Random(711+i);im=blank(32,32,"#80ad45");d=ImageDraw.Draw(im)
    for _ in range(66):
        x,y=r.randrange(32),r.randrange(32)
        rect(d,(x,y,min(31,x+r.choice([2,3,4,5,6])),min(31,y+r.choice([1,2,3]))),r.choice(["#709b3d","#75a641","#89b94c","#94bf50","#669439","#5e8d38","#a3c85a"]))
    for _ in range(16):
        x,y=r.randrange(2,30),r.randrange(4,31)
        line(d,[(x,y),(x,y-2),(x-1,y-3)],"#568b35")
        if r.random()<.6:rect(d,(x+1,y-1,x+1,y-1),"#b8d269")
    save("estate_ground" if i==0 else f"estate_ground_{i}",im,"山庄草地32像素变体","top-left")
# Stone paving over light clay joints, large old pavers with chipped mineral pixels.
for i in range(4):
    r=Random(824+i);im=blank(32,32,"#a5a68e");d=ImageDraw.Draw(im)
    for row in range(4):
        yy=row*8;off=(row%2)*8
        for x in range(-off,32,16):
            pts=[(x+1,yy+2),(x+3,yy+1),(x+12,yy+1),(x+15,yy+3),(x+14,yy+6),(x+3,yy+7),(x+1,yy+5)]
            poly(d,pts,r.choice(["#bdc1ad","#b2baa6","#c7c8b4","#aeb7a4"]),"#8c9989")
            line(d,[(x+3,yy+2),(x+11,yy+2)],"#d9dbc6")
            if r.random()<.45:line(d,[(x+5,yy+4),(x+7,yy+3),(x+8,yy+5)],"#a0ab98")
            for j in range(3):
                xx=x+r.randint(3,12);y=yy+r.randint(3,5)
                if 0<=xx<32:rect(d,(xx,y,min(31,xx+1),y),r.choice(["#9da694","#d0cdb5","#b8beaa"]))
    save("estate_path" if i==0 else f"estate_path_{i}",im,"老青石板路铺装","top-left")
# canal cool blue water (four ripple frames)
for f in range(4):
    r=Random(821);im=blank(32,32,"#3196a2");d=ImageDraw.Draw(im)
    for _ in range(37):
        x,y=r.randrange(32),r.randrange(32)
        rect(d,(x,y,min(31,x+r.choice([3,5,7,9])),min(31,y+r.choice([0,1,2,3]))),r.choice(["#267c8c","#30909a","#43a5af","#4caeb5","#329aa8"]))
    for i,(x,y,w) in enumerate([(2,5,8),(19,11,7),(11,22,9),(24,27,6)]):
        y=(y+2*f)%32;line(d,[(x,y),(min(31,x+w),y)],"#75c6c4")
        if i%2==0:line(d,[(x+2,max(0,y-1)),(min(31,x+w-2),max(0,y-1))],"#c1e6d7")
    save("estate_water" if f==0 else f"estate_water_{f}",im,"山庄水道清波四帧","top-left")
for n,flip in [("estate_canal_bank",False),("estate_canal_bank_right",True)]:
    im=blank(32,32);d=ImageDraw.Draw(im);r=Random(17)
    poly(d,[(0,0),(18,0),(21,5),(16,9),(20,15),(17,22),(22,27),(18,31),(0,31)],"#677954")
    poly(d,[(0,0),(14,0),(16,5),(12,9),(15,15),(12,21),(17,27),(14,31),(0,31)],"#82ad48")
    for x,y in [(14,3),(13,13),(17,24)]:
        poly(d,[(x-3,y+3),(x-1,y-2),(x+4,y-1),(x+8,y+3),(x+6,y+7),(x-2,y+6)],"#67756b")
        poly(d,[(x-2,y+1),(x-1,y-2),(x+3,y),(x+6,y+3),(x+2,y+4),(x-2,y+3)],"#a9b2a0")
        line(d,[(x-1,y-1),(x+3,y)],"#d3d7be")
    for y in range(3,31,5):
        x=r.randrange(3,11);line(d,[(x,y),(x-2,y-3)],"#547f36",2)
    if flip:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    save(n,im,"山庄水岸石苔透明过渡","top-left")

# Building helpers: stone foundations, textured plaster, thick timber, detailed gray slate roofs.
def foundation(d,x,y,w,h=12):
    poly(d,[(x+5,y),(x+w-6,y),(x+w-1,y+5),(x+w-3,y+h),(x+2,y+h),(x,y+5)],"#646e62")
    rect(d,(x+4,y+2,x+w-4,y+6),"#aeb4a4")
    for xx in range(x+8,x+w-4,13):line(d,[(xx,y+2),(xx,y+6)],"#879383")
    rect(d,(x+4,y+7,x+w-5,y+h-1),"#879184")
def pillar(d,x,y,b,w=6,col="#a27244"):
    rect(d,(x,y,x+w,b),"#5a3b2a")
    rect(d,(x+1,y+1,x+w-2,b-1),col)
    line(d,[(x+1,y+1),(x+1,b-2)],"#d4a269")
    for yy in [y+3,b-4]:rect(d,(x,yy,x+w,yy+1),"#755135")
def wall(d,l,t,r,b,rng):
    rect(d,(l,t,r,b),"#5e4432")
    rect(d,(l+3,t+3,r-3,b-3),"#e6d7b9")
    rect(d,(l+3,t+3,r-3,t+7),"#c1b298");rect(d,(l+3,b-10,r-3,b-3),"#bdb29e")
    for _ in range(max(1,int((r-l)*(b-t)*.026))):
        x=rng.randint(l+4,r-4);y=rng.randint(t+8,b-3)
        rect(d,(x,y,min(r-4,x+rng.randint(1,4)),min(b-3,y+rng.randint(0,1))),rng.choice(["#ecdfc4","#d8c9ae","#e9d8ba","#cbb99f","#eee0c1"]))
    pillar(d,l,t,b);pillar(d,r-6,t,b)
def lattice(d,x,y,w,h,trim="#a87447"):
    rect(d,(x,y,x+w,y+h),"#60422e")
    rect(d,(x+2,y+2,x+w-2,y+h-2),"#c0925c")
    rect(d,(x+4,y+4,x+w-4,y+h-4),"#493f31")
    for xx in range(x+5,x+w-4,5):rect(d,(xx,y+4,xx+1,y+h-4),trim)
    for yy in range(y+6,y+h-4,5):rect(d,(x+4,yy,x+w-4,yy+1),"#b98751")
    line(d,[(x+2,y+2),(x+w-2,y+2)],"#d9b076")
    rect(d,(x-1,y+h,x+w+1,y+h+2),"#7b5637")
def door(d,x,y,w,b,open_=False):
    rect(d,(x,y,x+w,b),"#5a3c27");rect(d,(x+3,y+3,x+w-3,b-1),"#332b23" if open_ else "#94633b")
    if open_:
        rect(d,(x+4,b-12,x+w-4,b-1),"#99784d")
        for yy in range(b-10,b,4):line(d,[(x+4,yy),(x+w-4,yy)],"#715b3b")
    else:
        for xx in range(x+5,x+w-3,5):line(d,[(xx,y+4),(xx,b-1)],"#6b482c")
        line(d,[(x+w//2,y+4),(x+w//2,b-2)],"#553824",2)
        for xx in (x+w//2-4,x+w//2+2):rect(d,(xx,b-17,xx+1,b-15),"#dcad60")
    for xx in [x,x+w-4]:rect(d,(xx,y+1,xx+2,b),"#ad7b47")
def roof(d,l,r,t,b,rng,rich=False):
    rl=l+max(8,(r-l)//12);rr=r-max(8,(r-l)//12)
    poly(d,[(rl,t),(rr,t),(r,b-6),(r,b),(l,b),(l,b-6)],"#343c45")
    poly(d,[(rl+1,t+3),(rr-1,t+3),(r-3,b-6),(l+3,b-6)],"#555d67")
    rows=max(4,(b-t)//5)
    for row in range(rows):
        y=t+3+row*5
        if y+4>=b:break
        q=(y-t)/(b-t);xmin=int(rl+(l+2-rl)*q);xmax=int(rr+(r-2-rr)*q);off=(row%2)*3
        for x in range(xmin,xmax-6,8):
            xx=x+off
            if xx+7>xmax:continue
            poly(d,[(xx,y),(xx+6,y),(xx+7,y+4),(xx+1,y+5)],rng.choice(["#515866","#5f6671","#6c727c","#4d5560","#626975"]),"#343b44")
            line(d,[(xx+1,y+1),(xx+5,y+1)],"#8c9299")
            if rng.random()<.6:rect(d,(xx+2,y+2,xx+3,y+3),rng.choice(["#767b85","#4c5460","#666d78"]))
            line(d,[(xx+2,y+4),(xx+6,y+4)],"#333943")
    rect(d,(rl-3,t-1,rr+3,t+3),"#404752")
    for x in range(rl-2,rr+1,7):
        rect(d,(x,t-2,min(rr+3,x+5),t+1),"#6d737f");line(d,[(x,t-2),(min(rr+3,x+5),t-2)],"#9d9e9f")
    for x,s in [(rl,-1),(rr,1)]:
        poly(d,[(x+6*s,t),(x+7*s,t-4),(x+3*s,t-2),(x-s,t+3),(x+4*s,t+5)],"#555a65")
    rect(d,(l,b-5,r,b),"#30353d")
    for x in range(l+1,r-3,8):
        rect(d,(x,b-4,x+5,b-1),"#565e6b");rect(d,(x+1,b-4,x+4,b-4),"#9a9b9d")
    rect(d,(l+5,b+1,r-5,b+5),"#63422d");rect(d,(l+7,b+1,r-7,b+1),"#b37e48")
    for x in range(l+7,r-6,8):
        rect(d,(x,b+2,x+3,b+5),"#98643d")
        if rich:rect(d,(x+1,b+2,x+2,b+2),"#e1ae69")
def lantern(d,x,y,rich=False):
    line(d,[(x+7,y),(x+7,y+4)],"#755038",2)
    poly(d,[(x+3,y+4),(x+11,y+4),(x+14,y+9),(x+13,y+17),(x+10,y+20),(x+4,y+20),(x+1,y+16),(x,y+9)],"#913b29")
    poly(d,[(x+3,y+6),(x+11,y+6),(x+12,y+10),(x+11,y+16),(x+9,y+18),(x+5,y+18),(x+2,y+15),(x+2,y+10)],"#de6331")
    rect(d,(x+5,y+6,x+9,y+17),"#f49b43")
    rect(d,(x+4,y+20,x+10,y+22),"#d3a34d");rect(d,(x+6,y+22,x+8,y+25),"#ac392e")
    if rich:poly(d,[(x+7,y+8),(x+10,y+12),(x+7,y+16),(x+4,y+12)],"#fee096")
def plaque(d,x,y,w,h,rich=True):
    poly(d,[(x,y+2),(x+3,y),(x+w-3,y),(x+w,y+2),(x+w-2,y+h),(x+2,y+h)],"#553a2a")
    rect(d,(x+3,y+2,x+w-3,y+h-2),"#b0864f")
    rect(d,(x+5,y+4,x+w-5,y+h-4),"#426a64" if rich else "#805c36")
    for cx in [x+9,x+w-9]:
        poly(d,[(cx-2,y+h//2),(cx,y+h//2-2),(cx+2,y+h//2),(cx,y+h//2+2)],"#e0bb76")
# Estate halls: equal frame and anchor, 1 rustic small homestead; 2 expanded residence; 3 prestigious double-eave compound.
for level in [1,2,3]:
    im=blank(200,132);d=ImageDraw.Draw(im);r=Random(176+level)
    if level==1:
        shadow(d,(19,111,181,131),89)
        foundation(d,25,112,150,12)
        wall(d,32,60,167,114,r)
        lattice(d,43,76,22,25);lattice(d,135,76,22,25)
        door(d,80,74,40,114,False)
        rect(d,(78,109,122,115),"#bbbca7");rect(d,(74,115,126,120),"#878f83")
        roof(d,24,176,18,63,r)
        plaque(d,83,63,35,10,False)
        lantern(d,66,68);lantern(d,121,68)
        # modest side storage barrel under porch on left, wood grain
        poly(d,[(40,101),(49,101),(52,108),(51,116),(41,116),(38,110)],"#7c5437")
        ell(d,(39,99,51,104),"#b78b55","#6b4930");rect(d,(40,109,51,111),"#535348")
    elif level==2:
        shadow(d,(9,110,192,131),94)
        foundation(d,12,112,176,12)
        # inset side wings and main entrance
        wall(d,17,62,183,114,r)
        lattice(d,29,73,25,27);lattice(d,145,73,25,27)
        door(d,76,70,48,114,True)
        pillar(d,64,64,115,6);pillar(d,128,64,115,6)
        # split central porch, side wing roofs
        roof(d,10,66,35,65,r);roof(d,134,190,35,65,r)
        roof(d,51,149,9,53,r,True)
        # central facade richly trimmed turquoise sign and gold side rails
        rect(d,(53,58,147,63),"#6b4430");rect(d,(56,58,144,59),"#c28f52")
        plaque(d,75,56,50,13,True)
        lantern(d,56,66,True);lantern(d,132,66,True)
        # blue-gray stone apron across widened hall and two-step stair
        rect(d,(69,112,131,117),"#c1c6b7");rect(d,(66,117,134,123),"#879586");line(d,[(67,117),(133,117)],"#d1d5bf")
        # tiny stone lion plinth-like lantern bases, no actors
        for x in [31,161]:
            poly(d,[(x-4,111),(x+6,111),(x+8,119),(x-5,119)],"#89998a");rect(d,(x-2,111,x+4,114),"#c3cbb3")
    else:
        shadow(d,(1,109,198,131),104)
        foundation(d,4,111,192,15)
        # wide central main building and balanced side wings
        wall(d,8,68,192,113,r)
        lattice(d,20,80,27,23);lattice(d,154,80,27,23)
        lattice(d,51,80,18,23);lattice(d,130,80,18,23)
        door(d,77,72,46,113,True)
        for x in [47,70,123,146]:pillar(d,x,67,114,6,"#9b6840")
        # lower roof of side wings
        roof(d,1,60,39,68,r,True);roof(d,140,198,39,68,r,True)
        # broad front lower eave and upper pavilion double roof
        roof(d,42,158,32,62,r,True)
        wall(d,66,16,134,47,r);lattice(d,82,23,35,18)
        roof(d,58,142,5,29,r,True)
        # Upper gallery curb and tiny carved balcony balusters add visibly distinct tier.
        rect(d,(65,38,135,40),"#65472e");rect(d,(66,38,134,38),"#d0a263")
        rect(d,(65,44,135,46),"#735034");line(d,[(67,44),(133,44)],"#c8995a")
        for xx in range(68,135,8):
            rect(d,(xx,39,xx+2,44),"#9b6c40");rect(d,(xx,39,xx+1,40),"#d5ac70")
        # ceremonial ornamental gold rails, decorative ridge finials
        for x in [70,129]:
            poly(d,[(x-3,7),(x,3),(x+3,7),(x+5,8),(x+2,11),(x-2,11)],"#b18648")
            rect(d,(x-1,5,x+1,6),"#e4bd74")
        # dark carved bracket & central plaque
        rect(d,(44,64,156,68),"#51392b");line(d,[(46,64),(154,64)],"#ca9857")
        for x in range(50,155,9):
            poly(d,[(x,65),(x+6,65),(x+4,71),(x+1,71)],"#966038")
            rect(d,(x+2,65,x+3,66),"#d5aa6e")
        plaque(d,70,61,60,14,True)
        for x in [14,48,138,174]: lantern(d,x,72,True)
        # prominent stair and stone decorative flank caps
        rect(d,(66,110,134,116),"#c7cabc");rect(d,(63,116,137,121),"#a2ad9e")
        rect(d,(59,122,141,126),"#7d8e7f");line(d,[(60,122),(140,122)],"#d4d7c1")
        for cx in [24,176]:
            poly(d,[(cx-5,109),(cx+6,109),(cx+8,115),(cx+3,120),(cx-6,120)],"#8b9e8c")
            rect(d,(cx-4,109,cx+4,111),"#c3ceb8")
        # low terracotta urn accents
        for cx in (57,143):
            ell(d,(cx-4,104,cx+6,113),"#9c654a","#6a4233")
            rect(d,(cx-2,103,cx+4,105),"#b98458")
    save(f"estate_hall_{level}",im,["","一级山庄朴素小堂与单檐","二级主堂扩建，双侧厢房和青匾","三级双层重檐正厅、翼屋、金色装饰"][level],collision=[-73 if level==1 else -87 if level==2 else -96,-23,146 if level==1 else 174 if level==2 else 192,20])

# Estate gate: centered tall ceremonial archway, slate eaves and stone pillar feet, no baked road.
im=blank(96,78);d=ImageDraw.Draw(im);r=Random(39)
shadow(d,(0,69,26,77),78);shadow(d,(70,69,95,77),78)
for x in [9,78]:
    poly(d,[(x-6,70),(x+9,70),(x+13,74),(x+10,77),(x-8,77)],"#758575")
    poly(d,[(x-3,38),(x+9,38),(x+9,70),(x+5,72),(x-1,72)],"#563b28")
    rect(d,(x,39,x+7,67),"#a97642");rect(d,(x+1,40,x+2,67),"#dbad6d")
    for y in [45,64]:rect(d,(x,y,x+7,y+2),"#755137")
    rect(d,(x-5,68,x+12,71),"#c4cab4");rect(d,(x-6,72,x+13,75),"#7a8b7d")
poly(d,[(4,26),(91,26),(95,32),(91,41),(4,41),(0,32)],"#553a29")
rect(d,(5,29,90,35),"#ad7444");rect(d,(7,29,88,30),"#dcb077")
for x in [11,21,72,82]:
    poly(d,[(x-3,37),(x+6,37),(x+3,45),(x-2,45)],"#865737")
    rect(d,(x-1,38,x+3,39),"#bc8e60")
roof(d,1,94,4,29,r,True)
plaque(d,26,31,44,15,True)
for x in [11,73]:lantern(d,x,41,True)
save("estate_gate",im,"山庄入口雕花木牌楼，灰瓦正檐、青匾金纹、红灯",collision=[[-46,-11,24,10],[23,-11,24,10]])
# White plaster perimeter wall capped with gray slate tile module.
im=blank(64,32);d=ImageDraw.Draw(im);r=Random(11)
shadow(d,(0,24,63,31),54)
rect(d,(1,9,62,28),"#5c523e");rect(d,(3,11,60,26),"#e2d5b8")
rect(d,(3,12,60,15),"#cab89c");rect(d,(3,23,60,26),"#b6ad98")
for _ in range(31):
    x,y=r.randint(4,59),r.randint(16,24);rect(d,(x,y,min(60,x+r.randint(1,4)),y),r.choice(["#efe0c4","#d5c5aa","#e7d6b3"]))
poly(d,[(0,4),(63,4),(63,9),(60,12),(3,12),(0,9)],"#3b444d")
for x in range(0,64,7):
    rect(d,(x,5,min(63,x+5),8),"#747b82");line(d,[(x,5),(min(63,x+4),5)],"#a4a7a5")
line(d,[(0,10),(63,10)],"#353e45",2)
rect(d,(0,26,63,29),"#7c887b");rect(d,(0,26,63,27),"#b6bca7")
save("estate_wall",im,"青砖灰瓦白粉院墙横向段",collision=[-32,-9,64,8])
im=blank(28,64);d=ImageDraw.Draw(im);shadow(d,(4,53,24,63),58)
# side-facing vertical wall runs upward.
poly(d,[(8,6),(21,3),(24,7),(24,55),(20,60),(7,63),(4,59),(4,12)],"#5e5848")
poly(d,[(6,13),(19,10),(19,56),(6,59)],"#e2d6b9")
poly(d,[(19,10),(22,8),(22,54),(19,56)],"#ada58e")
for y in range(15,54,4):rect(d,(8,y,10,y+1),"#d0bfa6")
poly(d,[(4,7),(20,2),(25,5),(24,11),(6,16),(2,13)],"#454d56")
for y in [6,9,12]:line(d,[(5,y+1),(19,y-3)],"#91989c")
rect(d,(6,59,22,62),"#838f80")
save("estate_wall_v",im,"青砖灰瓦白粉院墙纵向段",collision=[-10,-57,20,56])
# Deed post: stone foundation, carved wooden pedestal, paper/map plaque.
im=blank(36,48);d=ImageDraw.Draw(im);shadow(d,(2,41,34,47),78)
poly(d,[(5,41),(8,37),(28,37),(32,42),(29,46),(7,46)],"#6e7c6f")
rect(d,(8,39,29,42),"#b9c1ab")
for x in [7,26]:
    rect(d,(x,16,x+4,42),"#60432c");rect(d,(x+1,17,x+2,40),"#b48249")
poly(d,[(3,9),(33,9),(35,14),(33,33),(4,33),(2,29)],"#5b3c2b")
rect(d,(5,12,31,31),"#bd8d51")
poly(d,[(8,14),(27,13),(29,27),(9,29)],"#ebd8b0","#856641")
# schematic parcel boundary and red seal, not text
line(d,[(11,18),(19,17),(24,19),(23,24),(13,26),(11,18)],"#916e48")
line(d,[(15,17),(15,25)],"#b5a17b");line(d,[(19,18),(19,24)],"#b5a17b")
rect(d,(24,24,27,27),"#b24c3d");rect(d,(25,25,26,26),"#df936a")
poly(d,[(2,7),(6,2),(30,2),(34,7),(33,11),(3,11)],"#434c55")
for x in range(5,30,6): rect(d,(x,4,x+4,8),"#747d84");line(d,[(x,4),(x+3,4)],"#a8aba8")
line(d,[(2,10),(34,10)],"#333c42",2)
save("estate_post",im,"山庄地契公告台，木架、旧契纸和朱红印章",collision=[-12,-8,24,7])
# Unbuilt plot marker: translucent/transparent around chalk perimeter and wood boundary stakes.
im=blank(64,48);d=ImageDraw.Draw(im);r=Random(83)
poly(d,[(5,13),(56,13),(62,21),(59,43),(8,45),(2,38)],(187,158,102,155))
poly(d,[(8,15),(54,15),(58,22),(55,40),(11,42),(6,36)],(212,181,118,175))
for i in range(24):
    x,y=r.randint(9,55),r.randint(18,39)
    rect(d,(x,y,x+2,y),(155,122,75,170))
# dashed layout lines with boundary pegs
for x in range(9,56,8):line(d,[(x,21),(x+3,21)],"#e9d8a1")
for y in range(23,39,5):line(d,[(9,y),(11,y+2)],"#e7d29a");line(d,[(53,y),(55,y+2)],"#e7d29a")
for x in range(12,53,8):line(d,[(x,38),(x+3,38)],"#e8d5a1")
for x,y in [(6,15),(56,15),(8,42),(56,42)]:
    rect(d,(x-2,y-7,x+2,y),"#775236");rect(d,(x-1,y-6,x+1,y-2),"#d3a468")
# center outline of future property with gold ring (no label)
ell(d,(28,25,36,32),None,"#f0dca6")
save("estate_plot",im,"未建设施预留地，木桩和透明划线",collision=None)
# Farm facility 104×72 with dark furrows + low timber fence, corner seed sack. Actual planted variant independent.
for planted in [False,True]:
    im=blank(104,72);d=ImageDraw.Draw(im);r=Random(15);shadow(d,(1,59,102,71),70)
    poly(d,[(7,14),(92,14),(101,24),(99,61),(92,67),(9,67),(2,61),(2,23)],"#65452f")
    poly(d,[(8,17),(91,17),(98,24),(96,59),(89,64),(10,64),(5,59),(5,25)],"#976640")
    # tilled rows
    for y in [23,34,45,56]:
        line(d,[(8,y),(95,y)],"#68452e",2)
        line(d,[(8,y-2),(94,y-2)],"#b78954")
        for _ in range(13):
            x=r.randint(10,93);rect(d,(x,y+3,min(96,x+2),y+3),r.choice(["#885d3b","#b27c48","#a67240"]))
    if planted:
        for y in [28,39,50,60]:
            for x in [15,29,43,58,73,87]:
                line(d,[(x,y),(x,y-5)],"#416e31",2)
                poly(d,[(x,y-3),(x-5,y-7),(x-4,y-10),(x,y-7)],"#629b3c","#3e6e31")
                poly(d,[(x,y-4),(x+4,y-9),(x+7,y-8),(x+4,y-5)],"#8fc24e","#467c34")
                line(d,[(x,y),(x+1,y-5)],"#c3d972")
    # accent fencing along back and side
    for y in [9,16]:
        rect(d,(4,y,100,y+3),"#795334");rect(d,(5,y,99,y+1),"#c19454")
    for x in [5,36,68,99]:
        rect(d,(x-2,4,x+2,23),"#65452c");rect(d,(x-1,5,x+1,21),"#b48649");rect(d,(x-1,5,x+1,6),"#e1b774")
    for y in [30,58]:
        rect(d,(2,y-7,5,y+2),"#755030");rect(d,(3,y-6,4,y),"#bd8f53")
        rect(d,(98,y-7,101,y+2),"#755030");rect(d,(99,y-6,100,y),"#bd8f53")
    # seed sack and water basin near corner; small fixed implements not inventory
    ell(d,(6,55,18,68),"#8b7751");ell(d,(8,56,16,65),"#c0a875");line(d,[(10,54),(15,54)],"#bd6747")
    save("estate_farm_planted" if planted else "estate_farm",im,"山庄农田固定设施，木篱、耕作纹、已播种幼苗" if planted else "山庄农田固定设施，木篱与空耕地",collision=[-46,-13,92,12])
# Lumber facility: rustic open kiln/shed canopy and log piles, stump with tool.
im=blank(100,80);d=ImageDraw.Draw(im);r=Random(53);shadow(d,(2,66,98,79),87)
# wooden open shed posts, planks at rear
rect(d,(9,23,90,58),"#584432")
for x in range(10,91,8):rect(d,(x,24,x+5,57),"#87603d");line(d,[(x+1,25),(x+1,55)],"#b18a55")
for y in [32,46]:rect(d,(8,y,91,y+3),"#69462d")
for x in [5,89]:pillar(d,x,24,70,5)
# grouped stacked logs across floor, layered rings at visible ends
for y in [51,61,70]:
    for x in [13,34,55,75]:
        poly(d,[(x-4,y-4),(x+12,y-4),(x+14,y),(x+12,y+4),(x-2,y+4),(x-5,y)],"#715033")
        rect(d,(x,y-3,x+11,y-1),"#a97645");line(d,[(x+1,y-2),(x+11,y-2)],"#c79a5e")
        ell(d,(x-5,y-4,x+5,y+4),"#5c432e");ell(d,(x-4,y-3,x+4,y+3),"#c7a36c")
        ell(d,(x-2,y-2,x+2,y+2),"#9d7146");rect(d,(x,y,x,y+1),"#dec08d")
# roof of rough timber canopy, dark slate detail
roof(d,2,97,4,29,r)
# chopping block and blunt-headed axe symbol (only stylized game prop)
ell(d,(75,59,94,76),"#6f4d31");ell(d,(77,59,92,66),"#c79a5c")
ell(d,(81,60,89,64),"#a77243")
line(d,[(83,62),(78,46)],"#765036",3);line(d,[(83,62),(78,46)],"#c79760")
poly(d,[(75,42),(82,43),(85,47),(81,49),(75,47)],"#77847e","#4e5a58")
line(d,[(76,43),(81,44)],"#c4c9b6")
save("estate_lumber",im,"山庄采伐工棚：木柱、灰瓦、横堆原木与砍伐台",collision=[-43,-16,86,14])
# Estate coop: wider chicken shelter with open attached run and nest box, no live actors baked.
im=blank(90,76);d=ImageDraw.Draw(im);r=Random(3);shadow(d,(1,62,88,75),91)
foundation(d,6,58,77,9)
wall(d,9,29,62,61,r)
# coop differs from residence: timber faceted slat walls, window, pop door
rect(d,(13,33,58,60),"#b2814c")
for x in range(14,58,5):line(d,[(x,34),(x,59)],"#865a35");line(d,[(x+1,35),(x+1,56)],"#d0a066")
lattice(d,15,37,17,18)
poly(d,[(37,59),(37,44),(40,40),(49,40),(52,44),(52,61),(37,61)],"#56392a")
poly(d,[(39,59),(39,45),(42,42),(48,42),(50,45),(50,60)],"#322a20")
roof(d,4,67,4,32,r)
# attached fenced run right, plank floor edge
for y in [38,46]:
    rect(d,(61,y,88,y+3),"#815638");rect(d,(62,y,87,y+1),"#c79a5d")
for x in [62,85]:
    rect(d,(x,32,x+3,62),"#68452e");rect(d,(x+1,33,x+2,60),"#bd8b50")
# sloped ramp from pophole, step marks
poly(d,[(37,59),(50,59),(61,72),(47,74),(36,63)],"#65452e")
poly(d,[(39,60),(49,60),(58,71),(48,72),(38,63)],"#b8884e")
for x1,x2,y in [(39,51,63),(42,54,67),(47,58,70)]:line(d,[(x1,y),(x2,y)],"#805631",2);line(d,[(x1,y-1),(x2,y-1)],"#dcac6d")
# straw nest and feeding trough in run
poly(d,[(67,57),(84,57),(88,62),(85,67),(70,67),(65,63)],"#6f5034")
poly(d,[(68,58),(83,58),(85,61),(83,65),(70,65),(67,61)],"#cfab69")
for x,y in [(70,60),(77,59),(80,63),(74,64)]:line(d,[(x,y),(x+2,y-1)],"#ead58e")
# wood sign with carved egg emblem independent from live animal sprites
rect(d,(28,30,37,36),"#715136");ell(d,(31,30,35,35),"#e6d2a8","#b68a53")
save("estate_coop",im,"山庄养殖鸡舍：瓦棚、鸡口、斜坡、附属围栏与谷槽",collision=[-41,-15,82,13])
# Mill: old timber workshop, water wheel with spokes and pale wet edge; independent building no entire landscape.
im=blank(104,92);d=ImageDraw.Draw(im);r=Random(34);shadow(d,(1,76,101,91),97)
foundation(d,4,74,73,12)
wall(d,8,35,70,77,r)
lattice(d,17,49,18,23)
door(d,42,48,22,77,True)
roof(d,2,75,5,38,r,True)
# side timber wheel structure: dark wood ring and axle with radial spokes (static sprite, no animation claim)
cx,cy,R=79,60,23
# support bracket, axle beam
rect(d,(66,42,72,80),"#63432c");rect(d,(67,43,69,77),"#b48048")
rect(d,(68,55,95,61),"#65472e");rect(d,(70,55,94,56),"#c08e54")
wheel=blank(104,92);dw=ImageDraw.Draw(wheel);d=dw
ell(d,(cx-R,cy-R,cx+R,cy+R),"#4d3e2c")
ell(d,(cx-R+2,cy-R+2,cx+R-2,cy+R-2),"#b1814b")
ell(d,(cx-R+5,cy-R+5,cx+R-5,cy+R-5),(0,0,0,0))
# spokes with rough wet highlight; waterwheel center differs from solid disc
for k in range(12):
    a=k*math.tau/12;rx=cx+int(math.cos(a)*(R-4));ry=cy+int(math.sin(a)*(R-4))
    line(d,[(cx,cy),(rx,ry)],"#5c442d",4)
    line(d,[(cx-1,cy-1),(rx-1,ry-1)],"#c29658",2)
# ring inner/outer plate and wood paddles
ell(d,(cx-6,cy-6,cx+6,cy+6),"#5e4933");ell(d,(cx-4,cy-4,cx+4,cy+4),"#c0a174")
for k in range(12):
    a=k*math.tau/12;x=cx+int(math.cos(a)*(R-1));y=cy+int(math.sin(a)*(R-1))
    if 1<=x<=101 and 1<=y<=89:
        rect(d,(max(1,x-2),max(1,y-2),min(102,x+2),min(90,y+2)),"#896039")
        rect(d,(max(1,x-1),max(1,y-1),min(102,x+2),max(1,y-1)),"#d2a96c")
im.alpha_composite(wheel);d=ImageDraw.Draw(im)
# stone water trough below wheel; localized transparent foam, not terrain baked.
poly(d,[(60,79),(99,79),(103,84),(99,89),(62,89),(57,84)],"#697e70")
poly(d,[(63,80),(97,80),(100,83),(96,87),(64,87),(60,83)],"#3e929c")
line(d,[(66,81),(78,81),(84,82)],"#8acac3")
line(d,[(88,85),(97,85)],"#b7e0ce")
for x,y in [(65,77),(95,78),(99,83)]:rect(d,(x,y,x+2,y+1),"#c8e8d6")
# workshop wall side ornamental brass signs and stored wooden planks outside
rect(d,(33,40,58,45),"#8f683b")
for x,y in [(12,80),(24,83)]:
    rect(d,(x,y,x+20,y+3),"#8b5d37");rect(d,(x+1,y,x+19,y),"#d5a66a")
save("estate_mill",im,"山庄加工水磨坊：灰瓦木屋、木制辐条水轮与小水槽",collision=[-47,-21,94,18])
# Independent garden stone and flowering shrub ornaments for edges.
im=blank(40,32);d=ImageDraw.Draw(im);r=Random(21);shadow(d,(1,23,38,31),73)
poly(d,[(2,22),(5,12),(12,5),(25,4),(35,10),(38,20),(32,27),(9,28)],"#687970")
poly(d,[(5,17),(7,11),(13,5),(25,6),(32,10),(29,17),(22,21),(11,20)],"#a8b2a1")
poly(d,[(8,12),(14,6),(23,7),(26,11),(19,16),(11,16)],"#c9ceba")
poly(d,[(25,17),(34,12),(36,20),(31,26),(21,26)],"#7e9282")
for p in [[(14,7),(16,11),(14,15)],[(26,13),(23,19),(25,22)]]:line(d,p,"#8b9a8e")
for x,y in [(6,25),(31,24),(15,27)]:
    poly(d,[(x-2,y),(x-3,y-3),(x+1,y-4),(x+4,y-2),(x+2,y+1)],"#6e9840");rect(d,(x,y-3,x+1,y-3),"#b1c66a")
save("estate_stone",im,"园林青石，灰绿断面与苔痕",collision=[-15,-8,30,7])
im=blank(40,32);d=ImageDraw.Draw(im);r=Random(28);shadow(d,(1,24,39,31),64)
poly(d,[(2,26),(4,16),(10,11),(15,6),(24,10),(30,8),(36,15),(39,25),(35,30),(8,31)],"#3e7439")
for i in range(36):
    x=r.randint(4,35);y=r.randint(10,26)
    if im.getpixel((x,y))[3]==255:poly(d,[(x-2,y),(x-1,y-2),(x+2,y-2),(x+3,y),(x+1,y+2)],r.choice(["#598d3b","#77a846","#8eb64d","#477e39"]))
for cx,cy in [(8,13),(15,9),(23,14),(30,11),(33,21),(16,22)]:
    c=r.choice(["#eca2b7","#f2dfb5","#f5c7cf"])
    poly(d,[(cx-2,cy-1),(cx-1,cy-3),(cx+1,cy-3),(cx+3,cy-1),(cx+2,cy+2),(cx,cy+3),(cx-2,cy+1)],c)
    rect(d,(cx,cy,cx+1,cy),"#f5d98c")
save("estate_bush",im,"园林独立花灌木，桃粉与暖白花簇")
(OUT/"manifest.json").write_text(json.dumps({"source":"原创程序化像素绘制，参考 A.png 国风色彩与透视，不裁剪/重采样/合成 A图","generation":"Python3 + Pillow; deterministic original native pixel grid","tile_size":32,"sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
