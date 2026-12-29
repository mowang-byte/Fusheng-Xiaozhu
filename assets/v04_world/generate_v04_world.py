"""Original layered pixel forest art for Fusheng V0.4. Pixels drawn natively, no reference pixels reused."""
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
def shadow(d,xy,a=90):ell(d,xy,(38,59,40,a))
def save(n,im,desc,anchor="bottom-center",collision=None):
    im.save(OUT/(n+".png"));M[n]={"file":n+".png","size":[im.width,im.height],"anchor":anchor,"description":desc,"collision_hint":collision}

# Native 32px tiles. Forest grass richer/deeper green with moss and gold fallen needles.
for k in range(4):
    im=blank(32,32,"#659643");d=ImageDraw.Draw(im);r=Random(851+k)
    for i in range(66):
        x,y=r.randrange(32),r.randrange(32);w=r.choice([2,3,4,5,6]);h=r.choice([1,2,3])
        rect(d,(x,y,min(31,x+w),min(31,y+h)),r.choice(["#5b893d","#62943e","#74a446","#7dab4d","#86b353","#4f7c38","#6b9c43","#567f3a"]))
    for i in range(16):
        x,y=r.randrange(2,30),r.randrange(4,31)
        line(d,[(x,y),(x,y-2),(x-1,y-3)],"#497932")
        if i%3==0:rect(d,(x+1,y-2,x+1,y-1),"#a2c065")
    for i in range(6):
        x,y=r.randrange(1,31),r.randrange(1,31)
        rect(d,(x,y,min(31,x+r.randint(1,2)),y),r.choice(["#95a35b","#b7ab6c","#9e9e62"]))
    save("forest_ground" if k==0 else f"forest_ground_{k}",im,"林地苔草与落松针地砖","top-left")
# Warm irregular dirt trail, fern-green flakes and small stones.
for k in range(4):
    im=blank(32,32,"#bfa06d");d=ImageDraw.Draw(im);r=Random(501+k)
    for _ in range(49):
        x,y=r.randrange(32),r.randrange(32)
        rect(d,(x,y,min(31,x+r.randrange(1,5)),min(31,y+r.choice([0,0,1,2]))),r.choice(["#b18e60","#d0b27d","#c8a978","#d3b985","#ac9066","#d9bc85","#a88b62"]))
    for _ in range(5):
        x,y=r.randrange(1,30),r.randrange(1,30)
        poly(d,[(x-1,y),(x+1,y-1),(x+3,y),(x+2,y+1),(x,y+1)],"#9f9a7e")
        rect(d,(x,y,x+1,y),"#c1b69a")
    save("forest_path" if k==0 else f"forest_path_{k}",im,"温黄山径，细碎石与落叶","top-left")
# Four cardinal dirt/grass edge overlays to soften map road silhouette.
for n,rot in [('n',0),('e',270),('s',180),('w',90)]:
    im=blank(32,32);d=ImageDraw.Draw(im);r=Random(721)
    poly(d,[(0,0),(31,0),(31,7),(27,5),(22,8),(17,5),(13,9),(7,6),(3,8),(0,5)],"#6a9946")
    for x in range(0,31,2):
        y=r.randint(3,7);rect(d,(x,y,x+1,y+1),r.choice(["#82ae51","#588537","#779b49"]))
        if x%4==0:line(d,[(x,y),(x-1,max(0,y-3))],"#4a7634")
    im=im.rotate(rot)
    save("forest_path_edge_"+n,im,"山径草边透明过渡","top-left")
# Deep cool creek with broad teal stones/reflections, 4 frame soft surface movement.
for f in range(4):
    im=blank(32,32,"#278a94");d=ImageDraw.Draw(im);r=Random(621)
    for _ in range(45):
        x,y=r.randrange(32),r.randrange(32)
        rect(d,(x,y,min(31,x+r.choice([3,4,6,8])),min(31,y+r.choice([0,1,2,3]))),r.choice(["#226f7f","#2d8799","#3698a1","#2c8d97","#409da3","#368895"]))
    for i,(x,y,w) in enumerate([(2,5,7),(18,12,8),(7,20,8),(25,28,5)]):
        yy=(y+f*2)%32
        line(d,[(x,yy),(min(31,x+w),yy)],"#62bcbc")
        if i%2==0:line(d,[(min(31,x+2),max(0,yy-1)),(min(31,x+w-2),max(0,yy-1))],"#9ad5ca")
    save("forest_water" if f==0 else f"forest_water_{f}",im,"阴凉溪水反光循环帧","top-left")
# Forest shoreline bank overlays, opaque grass/stone only on land side.
for side in ['left','right']:
    im=blank(32,32);d=ImageDraw.Draw(im);r=Random(61)
    poly(d,[(0,0),(18,0),(21,6),(16,10),(20,17),(18,23),(21,28),(18,31),(0,31)],"#526d45")
    poly(d,[(0,0),(14,0),(16,5),(12,10),(14,15),(12,20),(17,27),(14,31),(0,31)],"#659843")
    for x,y in [(15,3),(16,13),(18,23)]:
        poly(d,[(x-4,y+3),(x-1,y-2),(x+4,y-1),(x+8,y+3),(x+6,y+7),(x-2,y+6)],"#4c6257")
        poly(d,[(x-3,y+1),(x-1,y-2),(x+3,y),(x+6,y+3),(x+2,y+4),(x-2,y+3)],"#9a9f8d")
        line(d,[(x-1,y-1),(x+3,y)],"#cfd0b6")
    for y in range(2,31,5):
        x=r.randrange(4,11);line(d,[(x,y),(x-2,y-3)],"#4f7834",2)
    if side=="right":im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    save("forest_bank_"+side,im,"林溪石岸透明过渡","top-left")

# Pine: bent sturdy trunk, asymmetrical horizontal layered boughs with needle clusters on each branch.
im=blank(104,132);d=ImageDraw.Draw(im);r=Random(991)
shadow(d,(7,111,95,131),104)
# wide exposed roots and bark split at base
poly(d,[(32,128),(37,116),(43,111),(45,93),(43,78),(39,59),(42,38),(46,20),(50,8),(54,11),(54,28),(51,48),(53,64),(58,81),(58,108),(64,117),(72,123),(64,129),(56,124),(51,118),(46,126),(41,130)],"#45392b")
poly(d,[(39,126),(43,115),(48,108),(48,92),(45,79),(44,62),(46,42),(49,23),(52,20),(51,43),(49,62),(52,78),(54,91),(54,109),(61,119),(63,124),(57,123),(52,116),(49,115),(45,125)],"#8b6240")
poly(d,[(44,115),(48,105),(50,95),(48,85),(48,72),(48,57),(50,46),(51,64),(52,79),(52,97),(51,108),(55,118),(52,116),(49,113)],"#c08b55")
for pts in [[(42,118),(46,112),(46,107)],[(47,100),(46,93),(47,87)],[(54,105),(53,96),(54,91)],[(47,75),(46,63),(47,57)],[(50,40),(49,28),(52,18)]]:
    line(d,pts,"#684c35",2)
# long angular branching structure
for pts,w in [([(47,87),(36,77),(20,74),(10,68)],5), ([(51,80),(62,69),(76,67),(90,57)],5), ([(47,65),(33,54),(21,51),(8,46)],4), ([(50,57),(62,42),(75,39),(88,33)],4), ([(48,44),(38,33),(26,28),(19,23)],4), ([(49,38),(60,25),(72,18)],3)]:
    line(d,pts,"#463c2a",w+1);line(d,pts,"#926941",w-2)
# Draw layered crown lobes, airy negative spaces between fan edges.
# Each lobe is horizontal and jagged, dark pine branches deep below.
lobes=[(46,13,14,10),(60,20,19,10),(33,27,22,10),(79,34,18,10),(47,37,22,11),(17,46,16,9),(37,50,22,10),(66,51,22,11),(86,58,15,10),(49,65,25,11),(21,72,18,11),(68,75,21,12),(37,86,17,8)]
for i,(cx,cy,rx,ry) in enumerate(lobes):
    # irregular directional branch tuft
    pts=[]
    for j in range(16):
        a=j*math.tau/16;scale=r.uniform(.72,1.1)
        x=int(cx+math.cos(a)*rx*scale);y=int(cy+math.sin(a)*ry*scale)
        pts.append((max(1,min(102,x)),max(1,min(108,y))))
    poly(d,pts,"#284e35")
    pts2=[(max(1,min(102,cx+int(math.cos(j*math.tau/14)*(rx-2)*r.uniform(.7,1.0)))),max(1,min(108,cy-2+int(math.sin(j*math.tau/14)*(ry-2)*r.uniform(.75,1.02))))) for j in range(14)]
    poly(d,pts2,r.choice(["#416d3b","#49783e","#3c6a3a","#517e40"]))
    # Pine-needle radial clusters from little center nodes. Natural lance strokes rather than geometric circles.
    for z in range(43):
        x=cx+r.randint(-rx+3,rx-3);y=cy+r.randint(-ry+2,ry-2)
        if (x-cx)**2/rx**2+(y-cy)**2/ry**2>.9 or not(3<=x<=100 and 3<=y<=105):continue
        a=r.uniform(-math.pi,math.pi)
        dx=int(math.cos(a)*r.randint(3,6));dy=int(math.sin(a)*r.randint(2,4))
        c=r.choice(["#5c8e43","#649748","#78a94d","#8eb858","#315c37","#477a40","#466e39"])
        line(d,[(x,y),(x+dx,y+dy)],c,2 if z%7==0 else 1)
        if z%5==0:
            line(d,[(x,y),(x+dx//2-1,y+dy//2-2)],"#9ebc65")
            rect(d,(x,y,x+1,y),"#a7c86a")
# rim evergreen tips on some crown edges, broad clusters with clipped pixels
for cx,cy,rx,ry in lobes:
    for j in range(10):
        a=r.uniform(math.pi,2*math.pi)
        x=max(2,min(101,int(cx+math.cos(a)*(rx-2))));y=max(2,min(107,int(cy+math.sin(a)*(ry-1))))
        # Break the rounded crown silhouette with fan-like needle tips.
        poly(d,[(x-2,y+1),(x-3,y-2),(x,y-1),(x+1,y-4),(x+2,y-1),(x+4,y-2),(x+3,y+1)],"#5e9147")
        line(d,[(x,y),(x+2,y-1)],"#aace68")
        if j%2==0:rect(d,(x+1,y-3,x+1,y-2),"#b5c66c")
# trunk roots visible: green moss and small scattered needles.
for x,y in [(39,123),(48,126),(57,121),(65,125)]:
    poly(d,[(x-3,y),(x-2,y-3),(x+2,y-4),(x+4,y-1),(x+1,y+1)],"#6e9241")
    rect(d,(x-1,y-3,x+1,y-2),"#9eb661")
for x,y in [(14,119),(27,125),(74,121),(86,128),(6,126),(94,123)]:
    rect(d,(x,y,x+2,y),"#a9a96b");line(d,[(x,y),(x+1,y-1)],"#c8bd83")
save("forest_pine",im,"层叠扇状松针冠、曲干木皮、外露根和林地苔痕",collision=[-17,-13,34,11])
# Deep bamboo: close-spaced tall green stalks with segmented nodes and many pointed leaf fans.
im=blank(96,112);d=ImageDraw.Draw(im);r=Random(441)
shadow(d,(3,94,93,111),95)
for x,ht,w in [(12,77,5),(22,93,6),(33,100,6),(44,103,6),(56,90,5),(68,105,6),(80,87,5),(86,74,4)]:
    base=r.randint(99,109);top=base-ht
    poly(d,[(x-w//2,top+2),(x-w//2+1,top),(x+w//2,top),(x+w//2,base-2),(x+1,base),(x-w//2,base-2)],"#2d5237")
    rect(d,(x-w//2+1,top+2,x+w//2-1,base-3),"#58873e")
    rect(d,(x-w//2+1,top+2,x-w//2+2,base-3),"#a1bf5c")
    rect(d,(x+w//2-1,top+4,x+w//2-1,base-3),"#376c3a")
    for yy in range(top+13,base,12):
        rect(d,(x-w//2,yy,x+w//2,yy+1),"#3f6137");line(d,[(x-w//2+1,yy-1),(x+w//2-1,yy-1)],"#a5be64")
# blade of narrow lanceolate leaf.
def bamboo_leaf(d,cx,cy,dx,dy,c):
    mx=cx+dx//2;my=cy+dy//2
    le=max(1,math.hypot(dx,dy));px=int(-dy/le*2);py=int(dx/le*2)
    poly(d,[(cx,cy),(mx+px,my+py),(cx+dx,cy+dy),(mx-px,my-py)],c)
    if (dx+dy)%3==0:line(d,[(cx,cy),(mx,my)],"#a8bf66")
for cx,cy in [(12,27),(25,12),(37,25),(52,9),(71,19),(83,35),(58,42),(30,43),(13,51),(75,60),(45,62),(24,72),(82,78)]:
    for i in range(13):
        a=r.uniform(-math.pi,math.pi);ln=r.choice([8,11,13,17])
        dx=int(math.cos(a)*ln);dy=int(math.sin(a)*ln)
        if 1<cx+dx<95 and 1<cy+dy<103:bamboo_leaf(d,cx,cy,dx,dy,r.choice(["#315e37","#3f7538","#4d8a3d","#78a94b","#8ab65a","#9abc64"]))
# few thick emerging shoots to provide grounded base texture
for x,y in [(15,106),(38,109),(66,107),(82,106)]:
    poly(d,[(x-3,y),(x-2,y-6),(x+1,y-10),(x+4,y-5),(x+4,y)],"#4e6f3b")
    poly(d,[(x-2,y-1),(x,y-8),(x+3,y-1)],"#a0b966")
save("forest_bamboo",im,"深竹林：密集竹节与自然放射叶簇",collision=[-28,-12,56,11])
# Mountain boulder in angular three-plane layers, geological cracks, shaded moss and scattered pebbles.
im=blank(64,52);d=ImageDraw.Draw(im);r=Random(52);shadow(d,(2,36,62,51),90)
poly(d,[(3,35),(6,23),(13,11),(25,5),(40,5),(53,11),(61,25),(62,38),(55,47),(16,49),(5,42)],"#485850")
# bottom face shaded and base chipping
poly(d,[(6,34),(14,38),(45,36),(59,27),(59,39),(53,45),(18,47),(8,42)],"#687970")
poly(d,[(8,23),(15,12),(26,6),(39,6),(50,11),(56,22),(48,33),(19,36),(7,31)],"#9da69a")
poly(d,[(15,13),(26,7),(37,7),(44,11),(40,20),(27,25),(14,23),(10,24)],"#c3c5b1")
poly(d,[(45,11),(50,12),(55,21),(52,30),(46,36),(37,36),(40,21)],"#7c8981")
poly(d,[(14,24),(25,25),(23,33),(18,35),(9,30)],"#b0b5a3")
poly(d,[(27,25),(40,20),(38,35),(27,38),(24,33)],"#949d8f")
# smaller foreground rock, independent shadow and cracked plane
poly(d,[(2,34),(7,27),(17,26),(24,32),(24,42),(17,46),(6,44),(2,39)],"#51635a")
poly(d,[(4,34),(8,28),(16,28),(22,32),(19,37),(8,38)],"#a4aa97")
poly(d,[(7,29),(15,28),(18,30),(17,33),(10,34)],"#d0d0b8")
# Chips and vein patches from weathering: contour as stepped polygons.
poly(d,[(22,13),(26,10),(33,11),(34,15),(30,19),(24,18)],"#b7bda8")
poly(d,[(45,21),(49,18),(52,21),(50,27),(46,29),(43,27)],"#89988a")
poly(d,[(29,31),(32,28),(38,27),(36,34),(30,37),(28,35)],"#788b7e")
# geological seams
for p in [[(26,8),(27,13),(24,17),(27,24),(23,31)],[(45,13),(42,18),(44,22),(40,27)],[(54,28),(53,32),(50,34)],[(13,30),(12,34),(16,37)],[(28,41),(33,39),(37,39)]]:
    line(d,p,"#707f75")
for i in range(32):
    x=r.randint(6,58);y=r.randint(9,45)
    if im.getpixel((x,y))[3]==255 and im.getpixel((x,y))[:3] not in [(72,88,80)]:
        rect(d,(x,y,min(61,x+r.choice([0,1,2])),y),r.choice(["#c0c2b1","#849489","#9da89a","#6d7d73"]))
# creeping moss clumps on shaded underside with small bright tips
for cx,cy,w in [(10,40,7),(23,43,8),(45,43,11),(57,34,5),(16,31,5)]:
    poly(d,[(cx-w//2,cy),(cx-w//2,cy-3),(cx-1,cy-4),(cx+2,cy-3),(cx+w//2,cy-1),(cx+w//2,cy+1),(cx+1,cy+2)],"#577e3d")
    rect(d,(cx-w//2+1,cy-2,cx+1,cy-2),"#83a851")
    if cy%2==0:rect(d,(cx,cy-3,cx+1,cy-3),"#b5c766")
for x,y in [(2,48),(30,49),(60,46)]:
    poly(d,[(x,y),(x+1,y-2),(x+4,y-2),(x+6,y),(x+4,y+1)],"#758677")
    rect(d,(x+1,y-2,x+3,y-2),"#b8bba7")
save("forest_rock",im,"大型山岩，三面灰绿断面、矿斑裂隙、苔藓",collision=[-28,-15,56,12])
# Forest undergrowth: darker broad ferns, alternating frond branches, little cream flowers.
im=blank(48,36);d=ImageDraw.Draw(im);r=Random(634)
shadow(d,(3,26,45,35),65)
poly(d,[(2,30),(4,20),(9,18),(14,12),(21,15),(26,7),(32,11),(39,15),(46,27),(42,33),(9,34)],"#2c5634")
for x,y,dx,dy in [(24,31,-16,-20),(24,31,-10,-24),(24,31,1,-28),(24,31,11,-22),(24,31,18,-15),(17,30,-14,-8),(31,30,14,-6)]:
    line(d,[(x,y),(x+dx//2,y+dy//2),(x+dx,y+dy)],"#91ac59",2)
    for i in range(1,5):
        xx=x+dx*i//5;yy=y+dy*i//5;w=6-i//2
        for sign in [-1,1]:
            ex=xx+sign*w;ey=yy-3
            poly(d,[(xx,yy),(ex,ey),(ex+sign*2,ey+2),(xx+sign,yy+2)],r.choice(["#477a39","#568d3b","#69a044","#7eac4d"]))
            line(d,[(xx,yy),(ex,ey)],"#a1c366")
# tiny flowers and moss around base
for x,y in [(7,26),(40,24),(34,30)]:
    poly(d,[(x-1,y-2),(x+1,y-2),(x+1,y-1),(x+2,y),(x+1,y+1),(x,y+2),(x-1,y+1),(x-2,y)],"#e9ddad")
    rect(d,(x,y,x,y),"#e1b04d")
save("forest_shrub",im,"放射蕨叶丛，阴绿草叶与淡黄花")
# Trail gate: sturdy timber arch, slate roof mini, green carved directional plate. Open center.
im=blank(80,64);d=ImageDraw.Draw(im);r=Random(63)
shadow(d,(1,55,23,63),70);shadow(d,(57,55,79,63),70)
for x in [7,65]:
    poly(d,[(x-4,58),(x+9,58),(x+13,62),(x-7,62)],"#7d8474")
    poly(d,[(x-2,30),(x+7,30),(x+7,58),(x+4,60),(x-1,60)],"#513b29")
    rect(d,(x,31,x+5,56),"#a47846");rect(d,(x+1,31,x+2,56),"#c99960")
    for yy in [36,49]:rect(d,(x,yy,x+5,yy+1),"#785539")
    rect(d,(x-4,56,x+9,59),"#b0b2a0");rect(d,(x-5,60,x+10,62),"#626f63")
# timber crossbar and carved joinery
poly(d,[(4,22),(75,22),(79,28),(75,34),(4,34),(1,28)],"#4e3b2b")
rect(d,(6,24,73,28),"#a16f3d");line(d,[(6,24),(73,24)],"#cc9f63")
for x in [10,18,61,69]:poly(d,[(x-3,31),(x+5,31),(x+2,38),(x-2,38)],"#83603e")
# dark slate mossy roof and cap
poly(d,[(12,4),(68,4),(79,21),(78,27),(1,27),(0,21)],"#333d42")
poly(d,[(13,5),(67,5),(76,21),(3,21)],"#5c6563")
for y in [6,11,16,21]:
    left=max(2,12-(y-5)//2);right=min(77,68+(y-5)//2)
    for x in range(left,right-5,7):
        poly(d,[(x,y),(x+5,y),(x+6,min(24,y+4)),(x+1,min(24,y+4))],r.choice(["#5c6366","#6c7471","#465358","#71786f"]),"#35454b")
        line(d,[(x+1,y+1),(x+4,y+1)],"#9da096")
rect(d,(1,23,78,27),"#333c40")
for x in range(3,75,8):rect(d,(x,23,x+4,25),"#7d8983")
rect(d,(12,2,68,5),"#434c4a")
# green route sign centered under beam; painted simple directional arrow, no literal text baked.
poly(d,[(22,25),(58,25),(61,28),(58,39),(22,39),(19,28)],"#574631")
rect(d,(23,27,57,37),"#b89a5b");rect(d,(25,29,55,35),"#547343")
line(d,[(31,32),(48,32)],"#e7cd86",2)
poly(d,[(47,28),(53,32),(47,36)],"#e1c67e")
# small foliage and ivy at bases
for cx,cy in [(7,52),(72,54)]:
    poly(d,[(cx-4,cy),(cx-5,cy-4),(cx,cy-6),(cx+4,cy-4),(cx+5,cy)],"#597d3d")
    rect(d,(cx-2,cy-4,cx+1,cy-3),"#91b25d")
save("forest_gate",im,"林地木构路标牌楼：灰绿瓦、木柱、方向箭头、通行中庭",collision=[[-38,-10,19,9],[20,-10,19,9]])
# Loot bag: drawstring soft ochre cloth sack, red cord, bright 1px star highlights.
im=blank(28,30);d=ImageDraw.Draw(im);shadow(d,(2,23,26,29),75)
poly(d,[(8,7),(6,4),(8,1),(12,3),(16,1),(20,3),(20,7),(18,10),(23,14),(25,21),(23,26),(18,28),(9,28),(4,25),(2,20),(4,14),(9,10)],"#5a402a")
poly(d,[(10,8),(8,4),(11,5),(14,4),(18,4),(18,8),(16,10),(21,15),(23,21),(21,25),(17,26),(10,26),(6,24),(4,20),(6,15),(11,10)],"#c19353")
poly(d,[(10,12),(13,11),(14,14),(12,23),(9,25),(7,21),(8,16)],"#e0bd78")
line(d,[(11,12),(10,17),(11,21)],"#f3d695")
# bent folds, stitched seam and crimson knot
line(d,[(17,12),(19,16),(20,20),(18,24)],"#966a40",2)
line(d,[(8,23),(11,25),(18,24)],"#b58a51")
rect(d,(8,8,20,10),"#a74737");line(d,[(9,8),(19,8)],"#e2754c")
poly(d,[(15,9),(19,12),(23,11),(21,14),(18,13)],"#b75238")
for x,y in [(20,17),(20,2),(26,12)]:
    line(d,[(x-1,y),(x+1,y)],"#f1d77f");line(d,[(x,y-1),(x,y+1)],"#fff3b3")
save("loot_bag",im,"绑绳战利品袋，暖色布纹与小高光，透明可拾取")
# Fallen log: angled decayed hollow end, concentric broken rings, moss on upper face, roots and bark.
im=blank(60,40);d=ImageDraw.Draw(im);r=Random(18);shadow(d,(1,25,59,39),102)
poly(d,[(3,20),(11,9),(24,8),(50,16),(56,23),(58,30),(51,36),(39,37),(10,28)],"#4e3e2e")
poly(d,[(12,12),(24,11),(49,19),(55,25),(52,32),(40,34),(13,25)],"#795a3e")
poly(d,[(13,12),(24,11),(49,19),(52,23),(43,25),(20,20)],"#af8050")
poly(d,[(18,22),(42,28),(53,26),(52,31),(41,33),(14,26)],"#5a4431")
for p,w,c in [[[(16,14),(30,17),(43,20),(49,22)],2,"#c3925d"],[[(17,20),(30,22),(43,26)],2,"#5b4933"],[[(26,13),(30,15),(40,17)],1,"#d3a66e"],[[(12,23),(26,27),(37,29),(48,31)],1,"#97673f"]]:
    line(d,p,c,w)
# Splintered broken branch pointing up
poly(d,[(30,13),(30,7),(34,2),(39,3),(38,8),(37,10),(39,17)],"#594431")
poly(d,[(32,8),(34,4),(37,4),(35,8),(35,12),(37,15),(33,13)],"#af8050")
line(d,[(35,5),(33,8),(34,12)],"#c89b66")
# visible cut cross-section in left end: rough rings, small hollow and highlights
ell(d,(2,13,23,31),"#4d3c2d")
ell(d,(4,14,21,29),"#c29b67","#795a3e")
ell(d,(7,17,18,27),"#947047")
ell(d,(9,18,17,25),"#d3b07a")
ell(d,(11,20,16,24),"#665039")
line(d,[(6,16),(9,17),(11,20)],"#9b764b")
line(d,[(18,26),(16,24),(14,23)],"#7f633f")
# mossy upper clumps and fanned small mushrooms at side 
for cx,cy,w in [(18,14,7),(27,16,8),(40,19,10),(48,21,6),(32,12,5)]:
    poly(d,[(cx-w//2,cy),(cx-w//2,cy-3),(cx,cy-4),(cx+w//2,cy-2),(cx+w//2,cy+1),(cx+1,cy+2)],"#5f8440")
    rect(d,(cx-w//2+1,cy-3,cx+1,cy-2),"#8ea850")
    rect(d,(cx,cy-4,cx+1,cy-4),"#b2c36d")
for x,y in [(30,33),(35,35),(47,35)]:
    rect(d,(x,y-2,x+1,y+1),"#c1ad83")
    poly(d,[(x-2,y-2),(x-1,y-4),(x+2,y-4),(x+3,y-2)],"#ba885b","#775937")
    rect(d,(x,y-4,x+1,y-4),"#e0c296")
save("forest_log",im,"朽木、年轮、木皮、苔藓与小菌群",collision=[-25,-11,50,10])
(OUT/"manifest.json").write_text(json.dumps({"source":"原创程序化像素绘制，参考 A.png 构图与色板而非直接使用图像","generation":"Python3 + Pillow, deterministic original native pixels","tile_size":32,"sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
