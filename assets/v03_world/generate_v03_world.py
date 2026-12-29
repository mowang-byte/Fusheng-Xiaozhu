"""Original Fusheng V0.3 village assets. All artwork designed on native pixel grid."""
from PIL import Image,ImageDraw
from pathlib import Path
from random import Random
import json,math
OUT=Path(__file__).resolve().parent
M={}
def blank(w,h,bg=None):return Image.new("RGBA",(w,h),bg or (0,0,0,0))
def drect(d,xy,c):d.rectangle(xy,fill=c)
def poly(d,p,c,outline=None):d.polygon(p,fill=c,outline=outline)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def ell(d,xy,c,outline=None):d.ellipse(xy,fill=c,outline=outline)
def shade(d,xy,a=85):ell(d,xy,(45,65,39,a))
def save(n,im,desc,anchor="bottom-center",collision=None):
    im.save(OUT/(n+".png"));M[n]={"file":n+".png","size":[im.width,im.height],"anchor":anchor,"description":desc,"collision_hint":collision}

# Village grass/packed earth tile. Warm green earth clusters, small grass blades, no outline seam.
r=Random(52);im=blank(32,32,"#83b444");d=ImageDraw.Draw(im)
for _ in range(62):
    x,y=r.randrange(32),r.randrange(32);w=r.randrange(2,6);h=r.randrange(1,4)
    drect(d,(x,y,min(31,x+w),min(31,y+h)),r.choice(["#6a9b36","#75aa3a","#94bc4b","#8fbd4b","#619339","#a6c754","#7baf40"]))
for _ in range(12):
    x,y=r.randrange(2,30),r.randrange(3,32)
    line(d,[(x,y),(x,y-2),(x-1,y-3)],"#568d36")
    if r.random()<.7:drect(d,(x+1,y-2,x+1,y-1),"#c1d965")
save("village_ground",im,"村庄绿色地砖","top-left")
# Green-gray old stone pavers, dark joints, sunlit faces; seams line up left-right, top-bottom.
for k in range(3):
    r=Random(411+k);im=blank(32,32,"#727c6d");d=ImageDraw.Draw(im)
    for row in range(4):
        y=row*8;offset=(row%2)*8
        for x in range(-offset,32,16):
            xx=x;yy=y
            if xx>=32:continue
            pts=[(xx+1,yy+1),(xx+13,yy+1),(xx+15,yy+3),(xx+14,yy+6),(xx+2,yy+6),(xx+1,yy+5)]
            poly(d,pts,r.choice(["#a6ac97","#a8ae9b","#afb09c","#9fa894","#b5b6a4"]))
            line(d,[(xx+2,yy+1),(xx+12,yy+1)],"#d0d2bc")
            line(d,[(xx+2,yy+6),(xx+13,yy+6)],"#7d8779")
            for j in range(4):
                tx=xx+r.randint(3,12);ty=yy+r.randint(2,5)
                if 0<=tx<32:drect(d,(tx,ty,min(31,tx+1),ty),r.choice(["#bcc0ad","#909a89","#b6bca7"]))
            if r.random()<.34:
                tx=xx+r.randint(4,10);ty=yy+3
                if 0<=tx<31:line(d,[(tx,ty),(tx+1,ty+1)],"#7d8b7a")
            if r.random()<.18 and 0<=xx+4<30:
                drect(d,(xx+3,yy+5,min(31,xx+5),yy+6),"#929e83")
    save("ground_stone" if k==0 else f"ground_stone_{k}",im,"青石砖路，独立32px可平铺","top-left")
# Edge grass detail as separate addition where map can use.
im=blank(32,32);d=ImageDraw.Draw(im);r=Random(129)
for x,y in [(3,6),(10,15),(23,23),(27,4),(4,27)]:
    poly(d,[(x-2,y),(x-2,y-4),(x,y-2),(x+1,y-6),(x+3,y-3),(x+2,y)],"#6b963a")
    line(d,[(x,y),(x-1,y-3)],"#a7c853")
save("stone_moss",im,"石路边零散草苔","top-left")

# helper: deeply textured Chinese tiled roof; tile ridges run diagonally down slope, horizontal eaves.
def roof(d,w,left,right,top,bottom,r,cap=True):
    ridge_l=left+12;ridge_r=right-12
    poly(d,[(ridge_l,top),(ridge_r,top),(right,bottom-6),(right,bottom),(left,bottom),(left,bottom-6)],"#343842")
    poly(d,[(ridge_l+1,top+3),(ridge_r-1,top+3),(right-3,bottom-6),(left+3,bottom-6)],"#5a5e68")
    rows=max(5,(bottom-top)//5)
    for row in range(rows):
        y=top+3+row*5
        if y+5>=bottom:break
        q=(y-top)/(bottom-top)
        xmin=int(ridge_l+(left+2-ridge_l)*q);xmax=int(ridge_r+(right-2-ridge_r)*q)
        offset=(row%2)*3
        for x in range(xmin,xmax-6,8):
            xx=x+offset
            if xx+7>xmax:continue
            c=r.choice(["#4c505a","#5a5d68","#626572","#555866","#71737b","#505360"])
            poly(d,[(xx,y),(xx+6,y),(xx+7,y+4),(xx+1,y+5)],c,"#353944")
            line(d,[(xx+1,y+1),(xx+5,y+1)],"#83858b")
            if r.random()<.63:drect(d,(xx+2,y+2,xx+3,y+3),r.choice(["#70737b","#454a56","#606470"]))
            line(d,[(xx+2,y+4),(xx+6,y+4)],"#363943")
    if cap:
        drect(d,(ridge_l-3,top-1,ridge_r+3,top+3),"#3e424b")
        for x in range(ridge_l-2,ridge_r+1,7):
            drect(d,(x,top-2,x+5,top+1),"#686c76");line(d,[(x,top-2),(x+5,top-2)],"#96979b")
        poly(d,[(ridge_l-6,top),(ridge_l-7,top-4),(ridge_l-3,top-2),(ridge_l+1,top+3),(ridge_l-4,top+5)],"#4b4f57")
        poly(d,[(ridge_r+6,top),(ridge_r+7,top-4),(ridge_r+3,top-2),(ridge_r-1,top+3),(ridge_r+4,top+5)],"#494e57")
    drect(d,(left,bottom-5,right,bottom),"#292e34")
    for x in range(left+1,right-3,8):
        drect(d,(x,bottom-4,x+5,bottom-1),"#555967")
        drect(d,(x+1,bottom-4,x+4,bottom-4),"#91939a")
    drect(d,(left+5,bottom+1,right-5,bottom+5),"#68472f")
    drect(d,(left+7,bottom+1,right-7,bottom+1),"#a87546")
    for x in range(left+7,right-6,8):
        drect(d,(x,bottom+2,x+3,bottom+5),"#8c603e")

def wall(d,left,top,right,base,r):
    poly(d,[(left,top),(right,top),(right,base),(left,base)],"#66513b")
    drect(d,(left+3,top+3,right-3,base-3),"#e6d6b6")
    drect(d,(left+3,top+3,right-3,top+7),"#c6b598")
    drect(d,(left+3,base-11,right-3,base-3),"#c1b4a0")
    for _ in range(int((right-left)*(base-top)*.023)):
        x=r.randint(left+4,right-4);y=r.randint(top+8,base-3)
        drect(d,(x,y,min(right-3,x+r.randint(1,4)),min(base-3,y+r.randint(0,1))),r.choice(["#eaddc4","#d9c9ae","#f1e3c6","#cbbc9f","#e1cfaf"]))
    for x in [left,right-5]:pillar(d,x,top,base)
def pillar(d,x,y,b):
    drect(d,(x,y,x+5,b),"#573b29");drect(d,(x+1,y+1,x+3,b-1),"#986840");drect(d,(x+1,y+1,x+1,b-1),"#cf9b62")
    for yy in [y+4,b-5]:drect(d,(x,yy,x+5,yy+1),"#69482e")
def lattice(d,x,y,w,h):
    drect(d,(x,y,x+w,y+h),"#5e402d")
    drect(d,(x+2,y+2,x+w-2,y+h-2),"#b48454")
    drect(d,(x+4,y+4,x+w-4,y+h-4),"#41392c")
    for xx in range(x+5,x+w-4,5):drect(d,(xx,y+4,xx+1,y+h-4),"#a77247")
    for yy in range(y+6,y+h-4,5):drect(d,(x+4,yy,x+w-4,yy+1),"#b37c4b")
    line(d,[(x+2,y+2),(x+w-2,y+2)],"#d6a66b")
    drect(d,(x-1,y+h,x+w+1,y+h+2),"#735033")
def stonebase(d,x,y,w,h=12):
    poly(d,[(x+5,y),(x+w-6,y),(x+w-1,y+5),(x+w-3,y+h),(x+2,y+h),(x,y+5)],"#5c6359")
    drect(d,(x+3,y+2,x+w-4,y+6),"#a6aa98")
    for xx in range(x+9,x+w-4,12):line(d,[(xx,y+2),(xx, y+6)],"#7d887a")
    drect(d,(x+4,y+7,x+w-5,y+h-1),"#828c80")
def lantern(d,x,y):
    # face of lantern (20x32 separate also generated).
    line(d,[(x+10,y),(x+10,y+5)],"#745139",2)
    drect(d,(x+6,y+4,x+13,y+7),"#d1a64e")
    poly(d,[(x+4,y+7),(x+15,y+7),(x+18,y+12),(x+18,y+20),(x+14,y+24),(x+5,y+24),(x+1,y+19),(x+1,y+12)],"#893725")
    poly(d,[(x+5,y+8),(x+14,y+8),(x+16,y+12),(x+16,y+20),(x+13,y+22),(x+6,y+22),(x+3,y+19),(x+3,y+12)],"#d9562c")
    poly(d,[(x+7,y+8),(x+12,y+8),(x+13,y+12),(x+13,y+20),(x+11,y+22),(x+8,y+22),(x+6,y+19),(x+6,y+12)],"#f28935")
    line(d,[(x+4,y+12),(x+4,y+19)],"#f5b64b")
    drect(d,(x+5,y+23,x+14,y+25),"#c9923e")
    drect(d,(x+8,y+26,x+11,y+31),"#ab3526");line(d,[(x+8,y+26),(x+8,y+30)],"#ea7440")
# Independent village lantern, same visual scale as house decoration.
im=blank(20,32);d=ImageDraw.Draw(im);lantern(d,0,0)
save("village_lantern",im,"独立红灯笼，可叠夜灯光晕")
# Small resident house, stone apron, white wall, warm wood entrance.
im=blank(126,108);d=ImageDraw.Draw(im);r=Random(24);shade(d,(3,86,122,107))
stonebase(d,9,89,108,11)
wall(d,12,43,114,92,r)
lattice(d,25,56,24,25);lattice(d,79,56,23,25)
drect(d,(54,54,74,92),"#4f3a29");drect(d,(56,56,72,91),"#94613c")
for x in [59,65,70]:line(d,[(x,56),(x,91)],"#704a2e")
drect(d,(59,59,69,71),"#ba8b54");drect(d,(61,61,67,69),"#513b2e")
drect(d,(67,78,69,80),"#e0b266")
drect(d,(50,89,78,94),"#c2bda8");drect(d,(48,95,80,98),"#888f83")
roof(d,126,3,123,7,48,r)
lantern(d,38,49)
save("village_house",im,"白墙灰瓦民居，木格窗、深色木门、石阶",collision=[-52,-23,104,20])
# Store: deeper facade + striped fabric awning, shelves and baskets with distinct produce.
im=blank(170,126);d=ImageDraw.Draw(im);r=Random(62);shade(d,(2,106,166,125),96)
stonebase(d,8,105,153,13)
wall(d,12,41,157,108,r)
# wood-lined open shop front, rear shelving and discrete products
drect(d,(21,57,149,106),"#3f3228")
drect(d,(24,61,146,102),"#745235")
drect(d,(26,64,144,69),"#4d3b2c")
drect(d,(26,81,144,84),"#47392d")
for x in [26,64,105,144]:drect(d,(x,61,x+3,105),"#513722")
for x,y in [(32,72),(47,72),(73,72),(90,72),(115,72),(129,72)]:
    poly(d,[(x,y+6),(x-1,y-2),(x+2,y-5),(x+7,y-5),(x+10,y-1),(x+9,y+6)],"#895939","#593a2b")
    drect(d,(x+2,y-4,x+7,y-3),"#d4a05a")
    drect(d,(x+2,y,x+4,y+3),"#bd7d47")
# store's wood counters and striped fabric canopy
drect(d,(20,96,151,111),"#563c28")
poly(d,[(20,94),(150,94),(154,99),(150,103),(20,103),(17,99)],"#c99a60","#70492e")
drect(d,(22,104,149,108),"#9f6a3d")
for x in range(26,145,13):
    line(d,[(x,104),(x,109)],"#724d31")
    drect(d,(x+1,103,x+2,105),"#cf9c61")
# baskets and sacks arranged on counter, lightly shaded
for cx,cy,col in [(31,96,"#85a748"),(53,95,"#d5b66e"),(78,95,"#b9694b"),(106,95,"#7ba752"),(132,96,"#dac88e")]:
    ell(d,(cx-9,cy-3,cx+9,cy+3),"#684731")
    ell(d,(cx-7,cy-4,cx+7,cy+1),"#d1a465")
    for k in range(5):
        xx=cx-5+(k%3)*4;yy=cy-5+(k//3)*3
        ell(d,(xx,yy,xx+4,yy+3),col,"#655e34")
        drect(d,(xx+1,yy,xx+2,yy),"#e0cb83" if col!="#b9694b" else "#f7af73")
# facade timber posts and top awning (warm teal + muted cream, decorative fringes)
for x in [12,157]:
    pillar(d,x,52,113)
roof(d,170,4,165,5,46,r)
# horizontal awning rail neatly under tiled roof; alternate cloth panels in muted vermilion & cream 
poly(d,[(14,51),(155,51),(164,70),(165,77),(3,77),(4,70)],"#674334")
panel=13
for i,x in enumerate(range(13,155,panel)):
    end=min(155,x+panel)
    left=int((x-13)*1.11+5)
    right=int((end-13)*1.11+5)
    col="#b95542" if i%2==0 else "#dfc58c"
    shadowc="#964735" if i%2==0 else "#bda06b"
    light="#e68d67" if i%2==0 else "#f1ddb0"
    poly(d,[(x,53),(end,53),(right,70),(left,70)],col)
    poly(d,[(left,70),(right,70),(right,73),(right-2,76),(left+2,76),(left,73)],shadowc)
    line(d,[(x+1,54),(end-1,54)],light)
    if right-left>5:line(d,[(left+2,69),(right-2,69)],light)
# support poles over the front, side hanging red lantern, merchant sign board (blank for runtime text)
pillar(d,6,74,112);pillar(d,158,74,112)
lantern(d,12,45)
drect(d,(63,39,108,55),"#543829")
drect(d,(65,41,106,53),"#926139")
drect(d,(66,42,105,51),"#bf945c")
line(d,[(71,46),(100,46)],"#e6c182")
# engravings / gold border decor, no literal text
for x in [67,103]:drect(d,(x,44,x+1,49),"#775136")
save("village_shop",im,"林婶杂货铺：灰瓦、朱红米色彩篷、商品筐、木柜台",collision=[-75,-26,150,22])
# Carpenter: gray roof, broad opening, workbench, plank bundles and tools.
im=blank(170,126);d=ImageDraw.Draw(im);r=Random(143);shade(d,(4,105,166,125),94)
stonebase(d,7,105,156,13)
wall(d,12,41,158,108,r)
# side lattice and workshop interior
lattice(d,24,61,25,28)
drect(d,(57,57,148,107),"#48382b")
drect(d,(60,60,145,104),"#675036")
# wall racks/back shelves, stacked oak planks on right
drect(d,(61,80,143,84),"#4e3526")
for x,y in [(120,67),(126,70),(132,73),(118,78)]:
    drect(d,(x,y,x+18,y+3),"#ad7a43")
    line(d,[(x+1,y),(x+17,y)],"#dfb374")
for y in range(85,105,5):
    drect(d,(116,y,143,y+3),"#99673d");drect(d,(117,y,142,y),"#d5a466")
# saw and mallet hanging from back wall hooks
line(d,[(64,65),(70,80)],"#b78348",3)
poly(d,[(61,62),(69,62),(73,66),(68,69),(62,67)],"#a9a99b","#575c53")
poly(d,[(80,63),(102,68),(102,71),(80,67)],"#8f9d99","#4a5b54")
line(d,[(81,64),(100,69)],"#c1d0c4")
for x in range(82,101,3):drect(d,(x,67+(x-82)//4,x,68+(x-82)//4),"#d9d8bb")
# carpenter workbench with front vice and shavings
for x in [66,107]:
    drect(d,(x,93,x+4,113),"#6c462c");drect(d,(x+1,94,x+2,112),"#b78751")
poly(d,[(61,86),(110,86),(116,92),(111,96),(60,96),(56,92)],"#66452d")
poly(d,[(60,87),(109,87),(113,91),(109,93),(61,93),(58,91)],"#c79556")
line(d,[(65,88),(107,88)],"#e0b579")
drect(d,(67,94,107,96),"#9f6b3f")
for x in [72,86,97]:
    line(d,[(x,90),(x+3,90)],"#6b4930")
drect(d,(104,95,116,100),"#836141");drect(d,(109,96,113,99),"#c99d67")
line(d,[(112,97),(119,97)],"#aaa89c",2);drect(d,(119,95,120,99),"#604832")
# large upright timber bundle to left of entrance, cross cut grain
for x,y in [(25,91),(34,91),(44,92)]:
    poly(d,[(x-4,y),(x+3,y-10),(x+10,y-8),(x+10,y+16),(x+6,y+20),(x-3,y+17)],"#63422b")
    poly(d,[(x-1,y),(x+4,y-8),(x+8,y-6),(x+8,y+15),(x+4,y+17),(x,y+15)],"#ae7846")
    line(d,[(x+3,y-4),(x+2,y+12)],"#d1a46a",2)
    ell(d,(x-3,y-1,x+8,y+3),"#c69758","#6a482f");ell(d,(x,y,x+5,y+2),"#94613b")
# stacked firewood under eave to right side
for yy in [105,113]:
    for xx in [121,132,143]:
        ell(d,(xx,yy,xx+11,yy+7),"#68472e")
        ell(d,(xx+1,yy+1,xx+9,yy+6),"#cba26b")
        ell(d,(xx+3,yy+2,xx+7,yy+5),"#9c6c43")
# roof and carved wood lintel
roof(d,170,4,165,5,46,r)
for x in [12,56,150]:pillar(d,x,50,112)
# workshop narrow blue green banner with no text, embroidered gold edging and crossed tools motif
poly(d,[(15,51),(43,51),(43,66),(29,70),(15,66)],"#416b64","#4f382a")
line(d,[(16,53),(41,53)],"#c7a86d")
line(d,[(16,65),(29,68),(41,65)],"#c7a86d")
line(d,[(23,62),(34,55)],"#dab978",2);line(d,[(24,55),(35,63)],"#d7bc83",2)
# small roof hanging lantern on right
lantern(d,131,44)
save("village_carpenter",im,"陆木匠工坊：灰瓦、木料堆、工具背景、工作台与青布帘",collision=[-75,-26,150,22])

# Village gate: traditional wooden pai lou, open central passage; no scene background.
im=blank(80,64);d=ImageDraw.Draw(im);r=Random(512)
shade(d,(0,55,23,63),78);shade(d,(58,55,79,63),78)
for x in [7,64]:
    poly(d,[(x-4,58),(x+10,58),(x+14,62),(x-7,62)],"#788174")
    poly(d,[(x-2,33),(x+8,33),(x+8,58),(x+5,60),(x-1,60)],"#4f3625")
    drect(d,(x,34,x+6,57),"#ac7442")
    drect(d,(x+1,34,x+2,57),"#d4a064")
    for yy in [36,52]:drect(d,(x,yy,x+6,yy+2),"#704c31")
    drect(d,(x-4,56,x+10,59),"#aaa99a");drect(d,(x-5,60,x+11,62),"#626e65")
# cross beam with recessed wood brackets
poly(d,[(3,25),(76,25),(78,31),(75,36),(4,36),(1,31)],"#4c3425")
drect(d,(5,27,74,31),"#a97543");line(d,[(6,27),(73,27)],"#d8a76a")
for x in [10,18,60,68]:
    poly(d,[(x-3,33),(x+6,33),(x+3,39),(x-2,39)],"#785137")
    line(d,[(x,34),(x+4,34)],"#c8965f")
# gate roof decorative dark blue slate
roof(d,80,1,78,4,25,r)
# center plaque with classical border, empty center on purpose (direction text UI)
poly(d,[(21,25),(59,25),(61,29),(59,39),(21,39),(19,29)],"#51402b")
drect(d,(22,27,58,37),"#b08a4e");drect(d,(24,29,56,35),"#624936")
for x in [24,54]:
    drect(d,(x,29,x+2,30),"#e4c080");drect(d,(x,34,x+2,35),"#e4c080")
# gold central symbol – simple ornamental chevrons, not literal characters
for x in [33,45]:
    poly(d,[(x-3,32),(x,29),(x+3,32),(x,35)],"#dbb77a")
# hanging lanterns from the lower crossbeam at sides, small custom scale
for x in [10,69]:
    line(d,[(x,36),(x,40)],"#936338")
    ell(d,(x-4,40,x+4,49),"#9f402e")
    ell(d,(x-2,41,x+2,48),"#f0803b");line(d,[(x,42),(x,48)],"#f8b34c")
    drect(d,(x-2,49,x+2,50),"#c69745")
save("village_gate",im,"村口木构牌楼，中央通行、双柱基座",collision=[[-38,-10,20,9],[20,-10,20,9]])
# Public village notice: wooden roof cap, pinned paper and route marker, stable post foot.
im=blank(36,48);d=ImageDraw.Draw(im);shade(d,(1,40,34,47),75)
for x in [6,27]:
    drect(d,(x,15,x+4,45),"#5e3d28");drect(d,(x+1,16,x+2,44),"#b47c48")
# broad board with rough planks and pinned poster
poly(d,[(3,9),(32,9),(34,13),(33,36),(4,36),(2,32)],"#563a29")
drect(d,(5,12,30,33),"#ab7847")
for y in (16,23,30):line(d,[(5,y),(30,y)],"#8e603a")
poly(d,[(8,15),(25,14),(27,30),(9,31)],"#e3ceb0","#8b754f")
line(d,[(11,17),(22,17)],"#b69e78")
for yy in [21,24,27]:line(d,[(12,yy),(22,yy)],"#9b8466")
drect(d,(16,15,17,16),"#935044")
# small direction arrow overlay attached at bottom
poly(d,[(10,33),(26,33),(30,36),(26,39),(10,39)],"#c79a5b","#6b492c")
line(d,[(13,35),(23,35),(25,36),(23,37)],"#674a34")
# whimsical little dark slate cap
poly(d,[(2,8),(6,2),(30,2),(34,8),(33,12),(2,12)],"#3d444e")
for x in range(5,30,5):
    drect(d,(x,4,x+3,8),"#69717a");drect(d,(x,4,x+2,4),"#9c9c98")
line(d,[(3,10),(33,10)],"#252f34",2)
save("village_notice",im,"公告栏/路线牌：木构、瓦帽、纸示、方向箭头",collision=[-12,-6,24,5])
# Wooden produce crate: contains jars/vegetables, separate decorative asset.
im=blank(44,36);d=ImageDraw.Draw(im);shade(d,(1,26,43,35))
poly(d,[(2,12),(8,7),(36,7),(42,12),(40,29),(35,33),(8,33),(3,29)],"#5b422d")
poly(d,[(5,13),(10,9),(34,9),(39,13),(35,17),(9,17)],"#c49a5a")
ell(d,(8,5,22,18),"#809747","#476832");line(d,[(10,8),(19,14)],"#abc561",2)
ell(d,(21,4,34,17),"#a66243","#74452f");ell(d,(23,3,32,8),"#d79c59","#87573a")
poly(d,[(7,18),(37,18),(36,29),(33,31),(10,31),(7,28)],"#ad7845")
for x in [11,17,23,29,35]:line(d,[(x,19),(x,29)],"#714b2e")
drect(d,(7,18,37,20),"#d2a46c");drect(d,(8,28,36,30),"#725136")
save("village_goods",im,"商铺外独立商品木箱",collision=[-16,-10,32,9])
# Stone-edged flower bed, pink and creamy blossoms in dark leaf clusters.
im=blank(48,30);d=ImageDraw.Draw(im);r=Random(12);shade(d,(1,21,46,29),65)
poly(d,[(2,15),(8,7),(39,7),(46,15),(44,24),(5,26)],"#647365")
poly(d,[(5,14),(10,9),(38,9),(43,15),(40,22),(8,22)],"#487b39")
for x in [7,15,23,31,40]:drect(d,(x,23,x+6,25),"#b6b7a5")
for x,y in [(8,13),(14,8),(23,10),(31,6),(38,13),(16,17),(29,17)]:
    poly(d,[(x-3,y+3),(x-4,y),(x-1,y+1),(x,y-4),(x+3,y-2),(x+4,y+3)],"#6ba33e")
    col=r.choice(["#efb5c4","#f4d6a3","#fff0cc","#ec8da8"])
    poly(d,[(x-1,y-3),(x+1,y-3),(x+1,y-1),(x+3,y-1),(x+3,y+1),(x+1,y+1),(x+1,y+3),(x-1,y+3),(x-1,y+1),(x-3,y+1),(x-3,y-1),(x-1,y-1)],col)
    drect(d,(x,y,x+1,y+1),"#deab54")
save("village_flowerbed",im,"石边花坛：粉花与淡黄春花",collision=[-19,-7,38,6])
(OUT/"manifest.json").write_text(json.dumps({"source":"原创程序化像素绘制，以 A.png 风格为参考，不裁剪/重采样/合成 A.png","generation":"Python3 + Pillow; deterministic native pixel grid","tile_size":32,"sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
