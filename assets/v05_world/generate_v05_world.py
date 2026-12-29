"""Original native-pixel courtyard construction furniture for Fusheng V0.5."""
from PIL import Image,ImageDraw
from pathlib import Path
from random import Random
import math,json
OUT=Path(__file__).resolve().parent
M={}
def blank(w,h,bg=None):return Image.new("RGBA",(w,h),bg or (0,0,0,0))
def rect(d,xy,c):d.rectangle(xy,fill=c)
def poly(d,p,c,outline=None):d.polygon(p,fill=c,outline=outline)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def ell(d,xy,c,outline=None):d.ellipse(xy,fill=c,outline=outline)
def shadow(d,xy,a=80):ell(d,xy,(48,67,41,a))
def save(n,im,desc,anchor="bottom-center",footprint=None):
    im.save(OUT/(n+".png"));M[n]={"file":n+".png","size":[im.width,im.height],"anchor":anchor,"description":desc,"footprint_cells":footprint}

# Deck and garden: four varied spring greens, wooden planks align to 32px. Horizontal seam offset modulo 32.
for k in range(4):
    im=blank(32,32,"#88b548");d=ImageDraw.Draw(im);r=Random(513+k)
    for i in range(61):
        x=r.randrange(32);y=r.randrange(32)
        rect(d,(x,y,min(31,x+r.choice([2,3,4,5])),min(31,y+r.choice([0,1,2,3]))),r.choice(["#73a33d","#7dae44","#8fbd4a","#a3c654","#618d36","#82b147","#6f9c3a"]))
    for _ in range(15):
        x=r.randrange(2,30);y=r.randrange(4,31)
        line(d,[(x,y),(x,y-2),(x-1,y-3)],"#639639")
        if r.random()<.55:rect(d,(x+1,y-1,x+1,y-1),"#c1d969")
    save("yard_ground" if k==0 else f"yard_ground_{k}",im,"后院暖春草地","top-left")
for k in range(3):
    im=blank(32,32,"#926137");d=ImageDraw.Draw(im);r=Random(821+k)
    # staggered natural joints; light top lip, darker lower face.
    for j in range(4):
        y=j*8;off=(j%2)*16
        for x in range(-off,32,32):
            c=r.choice(["#c4985f","#cda16b","#bb8d54","#d3aa72"])
            rect(d,(x,y+1,x+30,y+6),c)
            line(d,[(x+1,y+1),(x+29,y+1)],"#e7c58e")
            line(d,[(x+1,y+6),(x+30,y+6)],"#a77341")
            for i in range(5):
                xx=x+r.randrange(2,27);yy=y+r.randrange(2,6)
                line(d,[(xx,yy),(xx+r.randrange(2,6),yy)],r.choice(["#ac7d4b","#e0b879","#cfab70","#b68955"]))
            for xx in [x+2,x+28]:
                if 0<=xx<32:
                    rect(d,(xx,y+3,xx,y+3),"#755136")
                    rect(d,(xx,y+4,xx,y+4),"#e4c091")
    save("yard_board" if k==0 else f"yard_board_{k}",im,"露台暖木板地砖","top-left")
# Entrance sign: compact wooden gateway, grey slate top, pink-green leaf emblem and direction arrow.
im=blank(80,64);d=ImageDraw.Draw(im);r=Random(3)
shadow(d,(0,55,24,63),82);shadow(d,(57,55,79,63),82)
for x in [7,64]:
    poly(d,[(x-5,58),(x+10,58),(x+13,61),(x+11,63),(x-7,63)],"#727c6b")
    poly(d,[(x-2,31),(x+8,31),(x+8,57),(x+5,60),(x-1,60)],"#5d3d27")
    rect(d,(x,32,x+6,56),"#b28046");rect(d,(x+1,32,x+2,56),"#d9a968")
    for y in [37,52]:rect(d,(x,y,x+6,y+1),"#805737")
    rect(d,(x-4,56,x+11,59),"#b8b8a3");rect(d,(x-5,60,x+11,62),"#7c8878")
poly(d,[(3,25),(76,25),(78,30),(75,35),(4,35),(1,29)],"#513526")
rect(d,(5,26,74,31),"#a97642");line(d,[(6,27),(73,27)],"#d9a86c")
for x in [9,17,61,69]:poly(d,[(x-3,32),(x+5,32),(x+2,38),(x-2,38)],"#815638")
# slate roof, slight upturned tips and individual tiles
poly(d,[(12,5),(68,5),(79,21),(78,26),(1,26),(0,21)],"#353b43")
poly(d,[(13,6),(67,6),(76,20),(3,20)],"#5a6068")
for y in [6,11,16,21]:
    left=max(2,12-(y-5)//2);right=min(77,68+(y-5)//2)
    for x in range(left,right-5,7):
        poly(d,[(x,y),(x+5,y),(x+6,min(24,y+4)),(x+1,min(24,y+4))],r.choice(["#535963","#696e77","#46515a","#626871"]),"#343c46")
        line(d,[(x+1,y+1),(x+4,y+1)],"#909397")
rect(d,(1,23,78,26),"#31353d")
for x in range(3,75,8):rect(d,(x,23,x+4,25),"#777d81")
rect(d,(12,3,68,6),"#424852")
# sign for rear garden with blossom motif, gold arrow (no UI text baked).
poly(d,[(19,24),(61,24),(64,29),(61,40),(19,40),(17,29)],"#553c2b")
rect(d,(20,26,60,38),"#be9359");rect(d,(22,28,58,36),"#668651")
line(d,[(32,32),(48,32)],"#f0d18b",2)
poly(d,[(47,29),(52,32),(47,35)],"#f0d18b")
for cx in [26,55]:
    poly(d,[(cx-3,31),(cx-1,29),(cx+1,29),(cx+3,31),(cx+1,34),(cx-1,34)],"#d999a9");rect(d,(cx,31,cx,32),"#f9dea2")
save("yard_gate",im,"后院入口木构牌楼，双柱、灰瓦、花纹箭头",footprint=None)
# Wooden fence modules. Horizontal rails reach both x edges to visually link adjacent cells.
def post(d,x,y,h=22):
    rect(d,(x-3,y-h,x+3,y),"#5c3b28")
    rect(d,(x-2,y-h+1,x+1,y-1),"#a97142")
    rect(d,(x-2,y-h+1,x+1,y-h+3),"#e1b379")
    line(d,[(x+2,y-h+2),(x+2,y-1)],"#805331")
    for yy in [y-h+7,y-h+14]:
        rect(d,(x-1,yy,x,yy+1),"#4c3d2c")
im=blank(32,28);d=ImageDraw.Draw(im);shadow(d,(0,22,31,27),49)
for y in (9,17):
    rect(d,(0,y,31,y+4),"#70492d")
    rect(d,(0,y,31,y+1),"#c89454")
    line(d,[(5,y+2),(11,y+2)],"#a56c3c")
    line(d,[(20,y+2),(28,y+2)],"#9c6738")
for x in [3,28]:post(d,x,26,24)
save("build_fence_h",im,"横向木栅栏，榫卯和两道横杆",footprint=[1,1])
im=blank(24,32);d=ImageDraw.Draw(im);shadow(d,(4,26,19,31),47)
# vertical fence foreshortened rails along north-south axis.
for x in [6,14]:
    rect(d,(x,2,x+3,29),"#64462c");line(d,[(x,3),(x,28)],"#c89b59")
    line(d,[(x+2,5),(x+2,22)],"#986a3d")
for y in [15,30]:post(d,12,y,14)
save("build_fence_v",im,"纵向木栅栏，独立视角",footprint=[1,1])
# Stone stepping path: independently placed within a tile, mossy corners; slight transparency.
im=blank(32,32);d=ImageDraw.Draw(im);r=Random(84)
for x,y,w,h in [(1,3,14,11),(16,3,15,12),(5,16,14,14),(20,17,10,12)]:
    poly(d,[(x,y+3),(x+3,y),(x+w-3,y),(x+w,y+2),(x+w-1,y+h-2),(x+w-4,y+h),(x+2,y+h),(x,y+h-3)],"#68796c")
    poly(d,[(x+1,y+3),(x+3,y+1),(x+w-3,y+1),(x+w-1,y+3),(x+w-2,y+h-3),(x+3,y+h-2),(x+1,y+h-4)],r.choice(["#a5ad9e","#b1b3a2","#b8b8a6"]))
    line(d,[(x+3,y+1),(x+w-3,y+1)],"#d6d7bd")
    if w>12:line(d,[(x+4,y+5),(x+6,y+6),(x+8,y+5)],"#98a596")
for x,y in [(2,15),(17,15),(26,30),(1,27)]:rect(d,(x,y,x+2,y+1),"#86a64a")
save("build_stone_path",im,"独立青石踏步与苔痕，铺装不挡路",footprint=[1,1])
# Lamp: small stone base, wooden stand, scalloped grey cap and warm red-orange lantern body.
im=blank(24,48);d=ImageDraw.Draw(im);shadow(d,(1,40,23,47),84)
poly(d,[(4,39),(8,36),(16,36),(20,39),(21,44),(18,47),(5,47),(3,44)],"#616c60")
poly(d,[(5,39),(9,37),(16,37),(19,39),(17,42),(7,42)],"#b0b3a1")
rect(d,(9,16,15,40),"#67462d");rect(d,(10,17,13,37),"#b17d46");rect(d,(10,17,11,37),"#d4a56a")
rect(d,(6,13,18,18),"#60412b")
# lantern and roof cap, front window mullions
poly(d,[(5,8),(8,4),(16,4),(19,8),(21,12),(3,12)],"#434952")
poly(d,[(7,6),(17,6),(19,9),(5,9)],"#777986")
for x in (8,12,16):line(d,[(x,6),(x+1,9)],"#a6a69c")
rect(d,(4,11,20,13),"#333e42")
poly(d,[(6,13),(18,13),(19,17),(18,27),(15,30),(9,30),(6,27),(5,17)],"#733f2f")
poly(d,[(7,14),(17,14),(17,26),(15,28),(9,28),(7,25)],"#db7f37")
rect(d,(9,15,15,25),"#f3b95d")
rect(d,(10,17,13,23),"#ffe097")
for x in [8,16]:line(d,[(x,14),(x,27)],"#ac5938")
rect(d,(11,14,12,28),"#b36e38")
rect(d,(6,28,18,31),"#715031");rect(d,(8,28,16,29),"#d8a65c")
save("build_lamp",im,"独立石座木柱庭院灯，暖色灯芯与灰瓦帽",footprint=[1,1])
# Horizontal handcrafted bench with higher rear rails, front seat plank and short feet.
im=blank(32,28);d=ImageDraw.Draw(im);shadow(d,(1,22,31,27),65)
for x in [3,25]:
    rect(d,(x,8,x+4,25),"#67452c");rect(d,(x+1,9,x+2,24),"#b27d45")
for y in [5,10]:
    rect(d,(2,y,29,y+4),"#704b2f");rect(d,(3,y,28,y+1),"#ca9b61")
# deep seat
poly(d,[(2,15),(7,11),(28,11),(31,16),(30,20),(3,20)],"#6d492e")
poly(d,[(4,15),(8,12),(27,12),(29,15),(27,17),(5,17)],"#d0a36a")
line(d,[(8,14),(27,14)],"#986f3d");line(d,[(5,16),(28,16)],"#e9c78a")
rect(d,(5,19,28,21),"#ad7844");rect(d,(6,19,27,19),"#d4a66c")
for x in [5,25]:
    rect(d,(x,22,x+2,25),"#5b3d2a");rect(d,(x+1,22,x+1,24),"#be8b51")
line(d,[(4,20),(28,20)],"#714829")
save("build_bench_h",im,"横向长凳：双背栏、木板座、低支脚",footprint=[1,1])
# Vertical bench in alternate perspective, projecting length into the scene.
im=blank(28,32);d=ImageDraw.Draw(im);shadow(d,(4,23,25,31),60)
# legs and back support on right
for x,y in [(5,13),(17,11),(6,27),(18,25)]:
    rect(d,(x,y-5,x+3,y+3),"#6e4b2f");rect(d,(x+1,y-4,x+2,y+1),"#b48348")
poly(d,[(7,4),(22,2),(24,7),(24,23),(20,28),(5,30),(3,26),(4,8)],"#65452d")
poly(d,[(6,8),(18,5),(20,23),(7,27),(5,24)],"#c79a5b")
for y in [10,15,20,25]:
    line(d,[(6,y),(18,y-3)],"#9a6b3c")
    line(d,[(7,y-1),(17,y-4)],"#e7c182")
poly(d,[(19,2),(24,1),(26,4),(26,24),(22,27),(19,24)],"#8b5f37")
line(d,[(20,3),(24,2),(25,4),(25,23)],"#d5a469")
line(d,[(21,9),(25,8)],"#62442c");line(d,[(21,17),(25,16)],"#68482e")
rect(d,(6,27,8,30),"#5f412b");rect(d,(20,25,22,29),"#67462e")
save("build_bench_v",im,"纵向靠背木凳，独立斜俯视纹理",footprint=[1,1])
# Porcelain flower pot: rounded blue-green glazed pot, pink spring blossom, green serrated leaves.
im=blank(32,34);d=ImageDraw.Draw(im);r=Random(12);shadow(d,(4,26,28,33),68)
poly(d,[(5,17),(27,17),(26,27),(23,31),(9,31),(6,27)],"#4d6d59")
poly(d,[(7,18),(25,18),(24,27),(22,29),(10,29),(8,27)],"#8cae8e")
poly(d,[(9,20),(13,20),(13,27),(11,29),(9,26)],"#c3d1ad")
line(d,[(20,21),(23,24),(22,28)],"#5c8b75",2)
ell(d,(4,14,28,20),"#52745e")
ell(d,(6,15,26,18),"#c7ba84")
ell(d,(8,15,24,17),"#766345")
# branch stems and angular foliage clusters
for x,y,dx,dy in [(15,17,-9,-10),(17,17,0,-14),(18,17,10,-9),(13,17,-6,-5),(20,17,6,-3)]:
    line(d,[(x,y),(x+dx,y+dy)],"#427a38",2)
    poly(d,[(x,y),(x+dx//2-2,y+dy//2),(x+dx,y+dy),(x+dx//2+2,y+dy//2)],"#7cab4a","#3c7037")
for cx,cy,c in [(7,8,"#e897b3"),(17,4,"#f6b1c4"),(25,8,"#eaa1b9"),(14,13,"#f5c7cf"),(23,13,"#ed91ad")]:
    poly(d,[(cx-3,cy-1),(cx-1,cy-3),(cx+1,cy-3),(cx+3,cy-1),(cx+3,cy+1),(cx+1,cy+3),(cx-1,cy+3),(cx-3,cy+1)],c,"#b45c77")
    rect(d,(cx-1,cy-1,cx+1,cy+1),"#f8dfb4")
    rect(d,(cx-1,cy-2,cx,cy-2),"#ffe3d5")
save("build_flower_pot",im,"青釉陶盆、粉桃色春花与绿色叶片",footprint=[1,1])
# Square woven rug with richly patterned rust red, teal, gold motif + little fringe; ground decorative.
im=blank(32,32);d=ImageDraw.Draw(im);r=Random(46)
# fringes at top and bottom, woven warp
for x in range(3,30,3):
    line(d,[(x,0),(x,3)],"#bda478");line(d,[(x,28),(x,31)],"#c9ad7b")
rect(d,(1,3,30,28),"#744e40")
rect(d,(2,4,29,27),"#ac654a")
rect(d,(3,5,28,26),"#d6b77c")
rect(d,(5,7,26,24),"#607f72")
rect(d,(6,8,25,23),"#6c8a79")
# border repeating floral diamonds
for x in range(6,27,4):
    poly(d,[(x,6),(x+1,5),(x+2,6)],"#86513f")
    poly(d,[(x,25),(x+1,26),(x+2,25)],"#86513f")
for y in range(9,24,5):
    poly(d,[(4,y),(3,y+1),(4,y+2),(5,y+1)],"#a85d47")
    poly(d,[(27,y),(26,y+1),(27,y+2),(28,y+1)],"#a85d47")
# central eightfold angular medallion
poly(d,[(15,8),(19,12),(23,15),(19,19),(15,23),(11,19),(7,15),(11,12)],"#4d615e")
poly(d,[(15,10),(18,13),(21,15),(18,18),(15,21),(12,18),(9,15),(12,13)],"#d7bc79")
poly(d,[(15,12),(18,15),(15,18),(12,15)],"#b45f47")
rect(d,(14,14,16,16),"#f0d5a1")
for x,y in [(9,9),(22,9),(9,22),(22,22)]:
    poly(d,[(x-1,y),(x,y-1),(x+1,y),(x,y+1)],"#d5b97a")
# weave sparse pixel texture
for _ in range(22):
    x=r.randint(6,25);y=r.randint(8,23)
    if im.getpixel((x,y))[:3] in [(108,138,121),(96,127,114)]:rect(d,(x,y,x,y),"#91a38a")
save("build_rug",im,"暖棕金边、青绿底、菱形中纹的织毯",footprint=[1,1])
# Chicken coop 2x2: miniature rustic timber shed with gray tiled gable, open lattice, straw nest, ramp.
im=blank(64,72);d=ImageDraw.Draw(im);r=Random(71);shadow(d,(1,58,62,71),94)
# masonry footing and low feet
poly(d,[(4,54),(8,50),(56,50),(61,54),(58,62),(7,62),(3,59)],"#656b5f")
poly(d,[(8,53),(56,53),(57,57),(54,59),(9,59),(6,56)],"#a9ac9a")
for x in [8,49]:rect(d,(x,53,x+5,66),"#725037");rect(d,(x+1,55,x+3,64),"#b6854e")
# wood slat rear and front walls
poly(d,[(7,27),(55,27),(55,54),(8,54)],"#5d3f2b")
rect(d,(9,29,53,53),"#b3844f")
for x in range(10,54,5):
    line(d,[(x,30),(x,52)],"#865936");line(d,[(x+1,30),(x+1,51)],"#d3a368")
    if x%3==0:line(d,[(x+2,35),(x+2,40)],"#aa7647")
for y in [30,50]:rect(d,(9,y,53,y+2),"#805333")
# actual open lattice window and airy chicken compartment
rect(d,(11,35,28,50),"#4c392b");rect(d,(12,36,27,49),"#765937")
for x in [14,19,24]:rect(d,(x,36,x+1,49),"#d0a36c")
for y in [39,44,48]:rect(d,(12,y,27,y+1),"#c7945b")
# main dark arched hen pophole
poly(d,[(34,51),(34,35),(37,32),(47,32),(50,35),(50,53),(34,53)],"#5b3a29")
poly(d,[(36,52),(36,36),(39,34),(46,34),(48,36),(48,52)],"#332b21")
rect(d,(39,45,46,51),"#8f6a3a")
# front straw nesting tray / hay
poly(d,[(10,49),(29,49),(32,52),(29,56),(9,56),(7,53)],"#7a5736")
poly(d,[(10,49),(29,49),(30,52),(28,54),(10,54),(8,52)],"#d5b271")
for x,y in [(10,51),(16,50),(21,52),(25,50),(27,53)]:line(d,[(x,y),(x+2,y-1)],"#e8ca90")
# hinged side hatch and nail marks
rect(d,(30,34,32,51),"#875939");rect(d,(31,39,32,40),"#5f442e")
# timber structure front corner studs
for x in [7,53]:
    rect(d,(x,26,x+4,55),"#62432e");rect(d,(x+1,27,x+2,54),"#c18d52")
# tiled gray coop roof: broad face, detailed layered smaller rows
poly(d,[(12,4),(50,4),(63,24),(62,29),(1,29),(0,24)],"#383e46")
poly(d,[(13,5),(49,5),(59,23),(5,23)],"#59616a")
for y in [6,11,16,21]:
    left=max(3,12-(y-5)//2);right=min(60,50+(y-5)//2)
    for x in range(left,right-5,7):
        poly(d,[(x,y),(x+5,y),(x+6,min(25,y+4)),(x+1,min(25,y+4))],r.choice(["#535a66","#656d75","#4c5660","#737980"]),"#343e46")
        line(d,[(x+1,y+1),(x+4,y+1)],"#92979b")
rect(d,(1,25,62,29),"#343a42")
for x in range(3,60,7):rect(d,(x,25,x+4,28),"#737881")
rect(d,(4,29,60,32),"#926039")
for x in range(5,60,7):rect(d,(x,30,x+3,32),"#bb8a50")
rect(d,(12,2,50,6),"#454b54");line(d,[(13,3),(49,3)],"#83868c")
# pophole ramp projecting down to ground (step bars visible)
poly(d,[(35,52),(48,52),(55,67),(40,69),(33,57)],"#5e402a")
poly(d,[(36,53),(47,53),(53,66),(41,67),(35,57)],"#bd8e50")
for y,x1,x2 in [(56,36,48),(60,38,50),(64,40,52),(66,41,53)]:
    line(d,[(x1,y),(x2,y)],"#855a36",2);line(d,[(x1,y-1),(x2,y-1)],"#e1b982")
# Small egg-shaped wooden painted emblem on coop lintel; no live actor drawn into structure.
rect(d,(22,30,31,35),"#68472e")
ell(d,(25,30,29,34),"#eed4a4","#b78d56")
# extra straw fragments near nesting tray
for x,y in [(8,58),(14,57),(26,58),(29,55)]:line(d,[(x,y),(x+2,y-1)],"#d4b575")
# tiny feed trough at lower left
poly(d,[(7,62),(22,62),(24,65),(21,69),(8,69),(5,65)],"#63452c")
poly(d,[(7,63),(22,63),(22,65),(20,67),(8,67),(7,65)],"#c29457")
for x in range(9,21,3):rect(d,(x,64,x+1,65),"#e6cb88")
# tiny slanted roof edge highlight and wooden bark nicks
for x,y in [(13,32),(24,32),(41,33),(51,38)]:rect(d,(x,y,x+1,y),"#d0a265")
save("build_coop",im,"2×2木鸡舍：灰瓦屋顶、木格窗、鸡口与斜坡、草窝和谷槽",footprint=[2,2])
# Optional stepping accent / garden standalone plant for use at scene borders.
im=blank(32,32);d=ImageDraw.Draw(im);shadow(d,(2,25,30,31),44)
for x,y in [(5,20),(13,16),(20,21),(26,17)]:
    poly(d,[(x-3,y+6),(x-4,y),(x,y-3),(x+2,y),(x+4,y+5)],"#558c40")
    line(d,[(x,y+4),(x,y-1)],"#a5c65d")
    ell(d,(x-3,y-3,x+3,y+2),"#eb9eb5");rect(d,(x,y-1,x+1,y),"#f8e1ab")
save("yard_flowers",im,"边缘装饰桃粉花丛")
(OUT/"manifest.json").write_text(json.dumps({"source":"原创程序化像素绘制，参照 A.png 色板，未裁剪/重采样/合成参考画面","generation":"Python3 + Pillow, deterministic native pixel art","tile_size":32,"sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
