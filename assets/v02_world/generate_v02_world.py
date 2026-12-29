"""Original procedural hand-painted pixel assets. Coordinates use native pixel grid."""
from PIL import Image, ImageDraw
from pathlib import Path
import math, json
from random import Random
OUT=Path(__file__).resolve().parent
M={}
def blank(w,h):return Image.new("RGBA",(w,h),(0,0,0,0))
def rect(d,xy,c):d.rectangle(xy,fill=c)
def poly(d,p,c,outline=None):d.polygon(p,fill=c,outline=outline)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def ell(d,xy,c,outline=None):d.ellipse(xy,fill=c,outline=outline)
def shadow(d,xy,a=74):ell(d,xy,(47,70,37,a))
def save(n,im,desc):
    im.save(OUT/(n+".png"))
    M[n]={"file":n+".png","size":[im.width,im.height],"anchor":"bottom-center","description":desc}
def leaf(d,x,y,dx,dy,col,shade,light,w=2):
    # Lanced leaf with serrated edges. Shadow, highlight cluster, midrib.
    ln=max(1,math.hypot(dx,dy));px=int(round(-dy/ln*w));py=int(round(dx/ln*w))
    mx=x+dx//2;my=y+dy//2
    pts=[(x,y),(x+dx//4+px,y+dy//4+py),(mx+px,my+py),(x+dx*3//4+px//2,y+dy*3//4+py//2),(x+dx,y+dy),(mx-px,my-py),(x+dx//4-px,y+dy//4-py)]
    poly(d,pts,shade)
    poly(d,[(x,y),(mx+px//2,my+py//2),(x+dx,y+dy),(mx-px,my-py)],col)
    line(d,[(x+dx//4,y+dy//4),(mx,my),(x+dx*3//4,y+dy*3//4)],light)
# HERB: medicinal serrated leaf cluster (purple flecks distinguish from ordinary foliage)
for depleted in (False,True):
    im=blank(36,38);d=ImageDraw.Draw(im);shadow(d,(2,27,33,37),60)
    poly(d,[(6,32),(12,29),(24,28),(30,32),(27,35),(10,35)],"#4f7937")
    if depleted:
        for x,y in [(10,31),(17,29),(23,32)]:
            line(d,[(x,y),(x,y-6)],"#557d38",2);rect(d,(x-1,y-7,x+1,y-6),"#a9be60")
            leaf(d,x,y-2,-5,-2,"#6e9b43","#3f7032","#a7c65b",2)
        poly(d,[(13,31),(18,27),(22,30),(19,34)],"#7da544")
    else:
        # Dense shaded basal rosette makes the plant readable against bright grass.
        poly(d,[(3,29),(4,23),(8,21),(10,16),(16,20),(20,13),(25,19),(29,17),(33,24),(34,30),(29,34),(9,34)],"#345f36")
        poly(d,[(6,29),(8,23),(13,24),(17,20),(23,22),(28,21),(31,27),(28,32),(11,32)],"#508c3c")
        for x,base,h in [(10,33,17),(17,34,26),(24,32,19),(28,33,13)] :
            line(d,[(x,base),(x-1,base-h)],"#3c6b31",2)
            line(d,[(x,base),(x,base-h)],"#90b84a")
            for i in range(3):
                y=base-5-i*5
                leaf(d,x,y,-(6+i%2*2),-4,"#5d9d38","#3d7332","#97c754",3)
                leaf(d,x,y+1,8,-4,"#6fa742","#366e32","#b8d96a",3)
        for x,y in [(9,15),(17,6),(24,13),(28,20)]:
            poly(d,[(x-3,y-1),(x-2,y-3),(x+1,y-4),(x+3,y-2),(x+4,y+1),(x+2,y+4),(x-1,y+4),(x-4,y+1)],"#764581")
            rect(d,(x-2,y-2,x+1,y+1),"#c895ce");rect(d,(x,y,x+1,y+1),"#ffe8bb")
            rect(d,(x-2,y-2,x-1,y-1),"#f3d0e6")
    save(("depleted_" if depleted else "")+"herb",im,"已采空药草根茎" if depleted else "紫花药草，叶片与茎分层")
# FIBER: blue-green grass/reed and bamboo shoots. Fibers fan, with a cuttable grassy cluster.
for depleted in (False,True):
    im=blank(40,48);d=ImageDraw.Draw(im);shadow(d,(1,36,38,47))
    poly(d,[(5,42),(10,38),(28,38),(35,43),(30,46),(10,46)],"#526f39")
    if depleted:
        for x in [11,16,22,27]:
            rect(d,(x-1,34,x+2,43),"#587348");rect(d,(x,34,x+1,41),"#a1c274")
            ell(d,(x-1,32,x+3,35),"#d3d493","#71914a")
        leaf(d,8,43,-4,-6,"#72993c","#3f763a","#9cbd55",2)
        leaf(d,25,43,10,-5,"#73a341","#497d31","#ade06a",2)
    else:
        for x,top,w in [(10,14,4),(15,6,4),(21,9,5),(26,4,5),(31,13,4)]:
            rect(d,(x,top,x+w,43),"#345a35")
            rect(d,(x+1,top+1,x+w-1,41),"#7ba64d")
            rect(d,(x+1,top+2,x+1,41),"#bed76f")
            for y in range(top+8,43,10):
                line(d,[(x,y),(x+w,y)],"#4d7040")
                line(d,[(x+1,y-1),(x+w-1,y-1)],"#b6cf69")
        for x,y,dx,dy in [(12,22,-10,-9),(17,13,-13,-5),(20,25,13,-8),(28,16,9,-6),(27,29,9,2),(12,32,-9,-2),(19,20,-9,3)]:
            leaf(d,x,y,dx,dy,"#699f45","#376d35","#acd05e",3)
        # New sharply folded bamboo shoot at front
        poly(d,[(9,42),(9,36),(13,24),(17,20),(20,27),(22,41),(18,45),(12,45)],"#5b6639")
        poly(d,[(11,41),(12,34),(16,23),(19,29),(20,41),(17,43),(13,43)],"#abbd69")
        line(d,[(12,36),(18,31)],"#738548",2);line(d,[(13,41),(20,36)],"#798a44",2)
        rect(d,(15,29,16,34),"#cdd58a")
        # fiber strands near base give collectible cue
        for i in range(4):line(d,[(24+i,38),(28+i,42)],"#c9b777")
    save(("depleted_" if depleted else "")+"fiber",im,"竹纤维采空残茬" if depleted else "青竹纤维丛与竹笋")
# BERRY: distinct red berries inside dense glossy leaf clumps
for depleted in (False,True):
    im=blank(44,42);d=ImageDraw.Draw(im);r=Random(614);shadow(d,(2,29,42,41))
    for pts in [[(22,37),(22,24),(12,16)],[(22,35),(27,24),(34,14)],[(22,31),(20,18),(22,8)]]:
        line(d,pts,"#5a462f",3)
    lobes=[(10,24,8),(14,15,8),(23,10,10),(33,15,9),(35,26,8),(22,28,10),(12,32,8),(31,32,9)]
    if depleted:lobes=[(10,28,6),(16,21,5),(26,23,6),(33,29,6),(23,30,8)]
    for cx,cy,rx in lobes:
        poly(d,[(cx+int(math.cos(i*math.tau/9)*rx),cy+int(math.sin(i*math.tau/9)*rx*.7)) for i in range(9)],"#2f6334")
        for i in range(6):
            a=r.uniform(-math.pi,math.pi);ln=r.randint(4,8)
            x=cx+r.randint(-3,3);y=cy+r.randint(-3,3)
            dx=int(math.cos(a)*ln);dy=int(math.sin(a)*ln)
            if 1<x+dx<43 and 1<y+dy<40:leaf(d,x,y,dx,dy,r.choice(["#568f3c","#69a544","#7eae4a"]),"#335f32","#a9cc65",2)
    if not depleted:
        for x,y in [(12,17),(19,12),(28,12),(32,22),(22,25),(14,28),(29,30),(35,28)]:
            for dx,dy in [(0,0),(3,1),(-1,3)]:
                x1=x+dx;y1=y+dy
                poly(d,[(x1-2,y1),(x1-1,y1-2),(x1+1,y1-2),(x1+2,y1),(x1+1,y1+2),(x1-1,y1+2)],"#9f3d39")
                rect(d,(x1-1,y1-1,x1,y1),"#e2644f");rect(d,(x1-1,y1-1,x1-1,y1-1),"#ffc08b")
    save(("depleted_" if depleted else "")+"berry",im,"野莓采空灌木" if depleted else "野莓灌木，朱红浆果簇")
# STONE: layered fractured stone ore. Salted gray rock with ochre-green moss patch.
for depleted in (False,True):
    im=blank(44,36);d=ImageDraw.Draw(im);r=Random(92);shadow(d,(2,24,42,35))
    chunks=[(7,22,12,9),(21,15,14,12),(32,23,10,8)] if not depleted else [(10,28,7,4),(23,26,9,6),(35,29,5,4)]
    for cx,cy,rx,ry in chunks:
        pts=[(cx-rx,cy+2),(cx-rx+2,cy-ry//2),(cx-rx//2,cy-ry),(cx+rx//2,cy-ry+1),(cx+rx,cy-3),(cx+rx-1,cy+3),(cx+rx//2,cy+ry//2),(cx-rx//2,cy+ry//2)]
        pts=[(max(1,min(42,x)),max(1,min(34,y))) for x,y in pts]
        poly(d,pts,"#4f5b58")
        poly(d,[(cx-rx+2,cy),(cx-rx//2,cy-ry+2),(cx+rx//2,cy-ry+3),(cx+rx-2,cy-3),(cx+rx//2,cy+ry//3),(cx-rx//2,cy+ry//3)],"#8c9486")
        poly(d,[(cx-rx+3,cy-2),(cx-rx//2,cy-ry+1),(cx+rx//3,cy-ry+1),(cx+rx//2,cy-3),(cx-2,cy+1)],"#c4c4af")
        poly(d,[(cx+rx//2,cy-3),(cx+rx-1,cy-2),(cx+rx-1,cy+3),(cx+rx//2,cy+ry//2),(cx+1,cy+2)],"#707c72")
        # broken angular mineral seam, not uniform outline
        if not depleted:line(d,[(cx-4,cy-ry+2),(cx-1,cy-3),(cx+3,cy-1),(cx+1,cy+3)],"#747e74",1)
        for _ in range(7):
            x=cx+r.randint(-max(1,rx//2),max(1,rx//2));y=cy+r.randint(-max(1,ry//2),max(1,ry//3))
            if 1<x<43 and 1<y<35 and im.getpixel((x,y))[3]==255:rect(d,(x,y,x+1,y),r.choice(["#acb19e","#626e62","#d8d4bd"]))
    for x,y in [(8,27),(18,29),(33,28)]:
        poly(d,[(x-3,y),(x-3,y-3),(x,y-4),(x+3,y-2),(x+4,y+1),(x+1,y+2)],"#688b3b")
        rect(d,(x-2,y-3,x+1,y-2),"#9fba52")
    save(("depleted_" if depleted else "")+"stone",im,"已采石碎片" if depleted else "可采石材，灰绿断面和苔藓")
# FISHING: short weathered landing platform, rope-tether post, blue foam ripples beyond dock. 
im=blank(48,36);d=ImageDraw.Draw(im);shadow(d,(1,24,46,35),46)
# water ripple decoration intentionally sparse translucent pixels (not a baked tile)
for p in [[(28,25),(32,24),(39,24),(43,25)],[(32,28),(38,29),(45,28)],[(23,31),(30,32),(38,32)]]:
    line(d,p,(136,209,199,210));line(d,p[:2],(202,233,217,225))
# platform covering shoreline footprint
poly(d,[(2,17),(8,12),(26,12),(32,17),(31,27),(26,31),(7,31),(2,27)],"#5b3e2a")
poly(d,[(4,16),(9,13),(26,13),(30,17),(28,25),(7,26),(4,23)],"#c39152")
for x in [8,14,20,26]:
    line(d,[(x,14),(x-1,25)],"#8a5c35");line(d,[(x+1,15),(x,24)],"#e4b875")
for x in [7,24]:rect(d,(x,25,x+4,32),"#65492f");rect(d,(x+1,26,x+2,31),"#ae7e49")
# sloping pole with gold lashings
poly(d,[(24,5),(28,3),(31,3),(32,7),(31,25),(25,25),(25,8)],"#5f4029")
poly(d,[(26,5),(29,4),(30,7),(29,24),(26,24)],"#ba8750")
line(d,[(26,5),(29,5),(30,7)],"#e1b874")
for y in (13,15):line(d,[(25,y),(31,y)],"#dbc18a",2)
line(d,[(31,15),(33,19),(30,23),(28,22)],"#bfa465")
# Small reed and old knot to suggest river edge
for p in [[(3,29),(3,21),(1,19)],[(4,29),(7,23),(8,18)]]:line(d,p,"#608b3c",2)
save("fishing",im,"河岸小木钓位、系绳柱、稀疏水纹")
# WORKBENCH: warm timber bench with work surface, carved legs, wood planks, hand tools.
im=blank(64,50);d=ImageDraw.Draw(im);shadow(d,(2,37,61,49),92)
# legs/back supports: dark top right light on left.
for x,y in [(10,29),(48,28),(17,27),(42,27)]:
    poly(d,[(x-2,y),(x+4,y),(x+3,46),(x-2,46)],"#583b2a")
    rect(d,(x-1,y+2,x+2,44),"#ad7846")
    rect(d,(x-1,y+2,x-1,44),"#d3a366")
# shelf and cross braces
poly(d,[(12,36),(52,36),(54,39),(51,42),(11,42),(8,39)],"#65452f")
rect(d,(11,36,52,39),"#b78750");line(d,[(12,36),(51,36)],"#d5a56c")
for x in range(14,49,9):line(d,[(x,37),(x+1,39)],"#906235")
# stacked plank and little waste box beneath 
rect(d,(18,31,35,35),"#835532");rect(d,(18,31,35,32),"#cf9856");rect(d,(24,33,40,36),"#a77543")
# tabletop : angled trapezoid, chipped planks
poly(d,[(3,14),(10,8),(54,8),(61,14),(61,26),(55,32),(7,32),(2,26)],"#533727")
poly(d,[(4,14),(11,9),(53,9),(59,15),(56,23),(8,23)],"#c89a60")
poly(d,[(7,24),(56,24),(59,26),(54,30),(8,30),(4,26)],"#946336")
line(d,[(8,24),(55,24)],"#e2b26d")
for y in [13,17,21]:
    line(d,[(9,y),(55,y)],"#9b6c40")
    line(d,[(10,y-1),(54,y-1)],"#deb174")
for x,y in [(8,26),(54,26),(19,25),(45,25)]:
    rect(d,(x,y,x+1,y+1),"#5e4931")
# tiny iron-headed mallet angled, handle on top; no external icon
line(d,[(15,20),(27,11)],"#563b2b",4);line(d,[(15,19),(26,11)],"#d2a06c",2)
poly(d,[(23,9),(30,6),(35,10),(34,14),(29,15),(23,12)],"#4e5757")
poly(d,[(24,9),(30,7),(33,10),(31,11),(26,11)],"#9da6a5")
rect(d,(30,12,33,13),"#687576")
# tiny carved wood pieces / saw-like blade & hand grip
poly(d,[(37,16),(53,14),(54,18),(51,20),(38,20)],"#754d32")
line(d,[(38,16),(52,16)],"#dab178")
poly(d,[(33,15),(48,11),(52,12),(49,16),(35,19)],"#606f73")
line(d,[(35,15),(48,12),(50,12)],"#c2c4b8")
for x,y in [(38,18),(41,17),(44,16),(47,15)]:rect(d,(x,y,x,y+1),"#d7d8cb")
poly(d,[(30,16),(34,15),(37,18),(33,21),(30,19)],"#9f713d","#604027")
# Basket and shavings at edge 
for x,y in [(11,14),(17,11),(27,19),(52,20),(45,21)]:line(d,[(x,y),(x+2,y-1)],"#e8c087")
# leg joinery studs
for x,y in [(11,31),(49,30),(13,40),(48,40)]:rect(d,(x,y,x+1,y+1),"#65442f")
save("workbench",im,"古风木工台：板面、木榔头、手锯、木屑、下层架")
# STOVE: old brick hearth, iron cauldron, small fire side opening with amber light.
im=blank(60,58);d=ImageDraw.Draw(im);shadow(d,(1,45,58,57),92)
# tiled masonry polygon silhouette
poly(d,[(5,24),(13,16),(46,16),(55,24),(56,48),(50,55),(9,55),(4,48)],"#55483d")
poly(d,[(7,25),(14,20),(45,20),(53,25),(53,47),(48,52),(11,52),(7,47)],"#a48a6e")
# brick mortar joints and random warm facets
for y in [31,39,47]:
    line(d,[(7,y),(12,y+2),(48,y+2),(53,y)],"#715b4a",2)
for y,offset in [(25,0),(33,5),(41,0)]:
    for x in range(11+offset,49,11):
        line(d,[(x,y),(x,y+7)],"#806a56")
        line(d,[(x+1,y),(x+1,y+2)],"#c3af92")
for x,y in [(10,28),(18,36),(45,36),(48,43),(13,49),(44,27)]:
    rect(d,(x,y,x+4,y+1),"#c3ad91")
# dark brick oven opening with roughly arched top
poly(d,[(17,45),(17,37),(21,32),(38,32),(43,37),(43,49),(17,49)],"#49392e")
poly(d,[(20,45),(20,37),(24,35),(36,35),(40,38),(40,47),(20,47)],"#272921")
# orange ember core
poly(d,[(22,46),(21,42),(25,36),(27,41),(30,34),(33,41),(37,37),(39,44),(36,47),(26,47)],"#b9552d")
poly(d,[(25,46),(25,42),(29,39),(30,44),(33,38),(36,43),(36,46)],"#ec913d")
poly(d,[(29,46),(31,41),(32,45),(34,44),(35,46)],"#ffe09a")
rect(d,(22,47,37,48),"#7d482e")
# wide top stone ledge; top dish iron pot and rim
poly(d,[(5,22),(13,15),(45,15),(55,22),(54,27),(7,27)],"#65594d")
poly(d,[(7,22),(15,16),(45,16),(52,22),(50,24),(10,24)],"#c2b7a0")
ell(d,(11,6,49,24),"#414b4a");ell(d,(13,7,47,22),"#737e7a")
poly(d,[(16,12),(44,12),(42,23),(38,27),(21,27),(17,22)],"#465352","#303b39")
poly(d,[(18,14),(42,14),(40,22),(37,25),(23,25),(19,22)],"#657372")
rect(d,(20,17,23,21),"#9aa7a0");rect(d,(21,18,24,19),"#b4bdb0")
ell(d,(12,6,48,18),"#2e3433");ell(d,(14,7,46,16),"#9ca69c");ell(d,(16,8,44,15),"#545e53")
# steaming soup with a lid slightly off-center
ell(d,(18,8,41,15),"#9d9565");ellipse_pts=[(21,10),(27,9),(34,10),(40,10)]
line(d,ellipse_pts,"#d9c98b")
poly(d,[(24,9),(25,3),(30,1),(35,3),(36,9),(32,11),(28,11)],"#6d756e")
poly(d,[(26,4),(30,2),(34,4),(34,8),(27,8)],"#a8b0a0")
rect(d,(29,0,32,2),"#5b6259")
# bowl handles with highlights
poly(d,[(11,11),(6,10),(4,13),(5,17),(13,18),(15,15),(12,14),(8,14),(8,12)],"#576460")
line(d,[(5,12),(10,11),(12,12)],"#a8b0a4")
poly(d,[(48,11),(53,10),(56,13),(55,17),(47,18),(45,15),(48,14),(52,14),(52,12)],"#52625d")
line(d,[(48,12),(53,11),(55,12)],"#9da99d")
# steam: restrained transparent warm wisps
for p in [[(19,7),(17,4),(18,1)],[(40,8),(42,5),(41,2)]]:
    line(d,p,(225,225,204,146))
save("stove",im,"砖石灶台，铸铁锅、炉火、石灰缝")
# aliases? workbench only, no duplicate texture.
(OUT/"manifest.json").write_text(json.dumps({"source":"原创程序化像素绘制，参考 A.png 色彩和透视；未使用或裁剪参考画面。","tile_size":32,"anchors":"bottom-center; pixel foot y is bottom edge; world code handles actual collision","generation":"Python3 + Pillow; deterministic source generate_v02_world.py","sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
