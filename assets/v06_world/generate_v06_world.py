"""Fusheng V0.6 original native-pixel shop assets. Python/Pillow, no external image pixels."""
from PIL import Image,ImageDraw
from pathlib import Path
from random import Random
import json, math
OUT=Path(__file__).resolve().parent
M={}
def blank(w,h,bg=None):return Image.new("RGBA",(w,h),bg or (0,0,0,0))
def rect(d,xy,c):d.rectangle(xy,fill=c)
def poly(d,p,c,o=None):d.polygon(p,fill=c,outline=o)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def ell(d,xy,c,o=None):d.ellipse(xy,fill=c,outline=o)
def shadow(d,xy,a=79):ell(d,xy,(60,43,32,a))
def save(n,im,desc,anchor="bottom-center",collision=None):
    im.save(OUT/(n+".png"));M[n]={"file":n+".png","size":[im.width,im.height],"anchor":anchor,"description":desc,"collision_hint":collision}
def alias(n,dest):
    (OUT/f"{dest}.png").write_bytes((OUT/f"{n}.png").read_bytes())
    M[dest]={**M[n],"file":dest+".png","alias_of":n}

# Rich honey-wood shop floor, planks and staggered dowels. Tile variants preserve seamless row boundaries.
for k in range(4):
    r=Random(171+k);im=blank(32,32,"#966a46");d=ImageDraw.Draw(im)
    for row in range(4):
        y=row*8;offset=(row%2)*16
        for x in range(-offset,32,32):
            c=r.choice(["#b78b56","#bc935f","#b8915e","#b48753"])
            rect(d,(x,y+1,x+30,y+6),c)
            line(d,[(x+1,y+1),(x+29,y+1)],"#cfab78")
            line(d,[(x+1,y+6),(x+30,y+6)],"#a07547")
            for _ in range(3):
                xx=x+r.randint(3,27);yy=y+r.randint(2,5)
                line(d,[(xx,yy),(xx+r.randint(2,6),yy)],r.choice(["#ad8052","#c8a06d","#c29b65","#a6794a"]))
            for xx in (x+2,x+28):
                if 0<=xx<32:
                    rect(d,(xx,y+3,xx,y+3),"#967248")
                    rect(d,(xx,y+4,xx,y+4),"#d4b17c")
    save("shop_floor" if k==0 else f"shop_floor_{k}",im,"室内暖木铺地砖，可连续拼接","top-left")
# North wall warm ivory plaster. Variants with optional thin timber separations.
for k in range(3):
    r=Random(611+k);im=blank(32,32,"#e3d3b3");d=ImageDraw.Draw(im)
    rect(d,(0,0,31,4),"#c5b69a")
    rect(d,(0,28,31,31),"#b9a589")
    for _ in range(42):
        x=r.randrange(32);y=r.randrange(5,28);w=r.randint(1,5)
        rect(d,(x,y,min(31,x+w),min(27,y+r.choice([0,1]))),r.choice(["#ecddc3","#d7c8ac","#d9c4a4","#f0dfbf","#e6d4b2"]))
    if k==2:
        rect(d,(0,0,4,31),"#765036");rect(d,(1,0,2,31),"#b3824c")
        line(d,[(1,2),(1,31)],"#d2a36c")
    save("shop_wall" if k==0 else f"shop_wall_{k}",im,"白灰粉墙与木梁细纹 32 tile","top-left")
# Optional baseboard wall trim, transparent independent panel trim.
im=blank(32,16);d=ImageDraw.Draw(im)
rect(d,(0,5,31,14),"#63442d");rect(d,(0,6,31,12),"#a27344");rect(d,(0,6,31,7),"#d4a466");rect(d,(1,13,30,14),"#4a3526")
save("shop_baseboard",im,"木踢脚线独立壁面装饰","top-left")
# Window lattice, slightly blue green daylight behind wooden mullion pattern.
im=blank(48,52);d=ImageDraw.Draw(im);r=Random(6)
poly(d,[(3,4),(45,4),(47,8),(47,46),(44,50),(4,50),(1,46),(1,8)],"#5a3a29")
rect(d,(4,6,43,46),"#a87343")
rect(d,(6,8,41,44),"#d5a56a")
rect(d,(8,10,39,42),"#799e8c")
# subdued visible foliage silhouettes / sky, no scenery baked outside actual window frame.
for i in range(35):
    x,y=r.randint(9,38),r.randint(20,41)
    rect(d,(x,y,min(x+r.randrange(1,4),39),min(41,y+r.randint(1,3))),r.choice(["#638f79","#8db59c","#aac3ae","#698b71","#6b9b6c"]))
rect(d,(9,10,38,18),"#aac4b5")
# warm square lattice separated by ornate double cross.
for x in [10,16,22,28,34,39]:
    rect(d,(x,10,x+1,42),"#a57546");line(d,[(x,10),(x,42)],"#dfb27a")
for y in [14,22,30,38]:
    rect(d,(8,y,39,y+1),"#94663c");line(d,[(9,y),(38,y)],"#cfa16a")
# corner accent squares
for x in [9,34]:
    for y in [13,35]:
        rect(d,(x,y,x+4,y+4),"#946439");rect(d,(x+1,y+1,x+3,y+3),"#d4ae77")
rect(d,(2,45,46,49),"#65452d");rect(d,(4,45,43,46),"#e0b47b")
save("shop_window",im,"室内窗格，木格纹与青绿色天光",collision=None)
# Interior lamp: red tassel and golden band, standalone at wall.
im=blank(20,32);d=ImageDraw.Draw(im)
line(d,[(10,0),(10,5)],"#765238",2);rect(d,(6,4,13,7),"#d4aa55")
poly(d,[(4,7),(15,7),(18,12),(18,20),(14,24),(5,24),(1,19),(1,12)],"#973d2c")
poly(d,[(5,8),(14,8),(16,12),(16,19),(13,22),(6,22),(3,19),(3,12)],"#d85b31")
poly(d,[(7,8),(12,8),(13,12),(13,19),(11,21),(8,21),(6,19),(6,12)],"#f08642")
line(d,[(4,12),(4,19)],"#f4ad54");rect(d,(5,23,14,25),"#d4a143")
rect(d,(8,26,11,31),"#ad3a2b");line(d,[(8,26),(8,30)],"#ee7c43")
save("shop_lantern",im,"独立店内红灯笼")
# Counter: old solid wood sales counter. Broad carved panel front with solid top; open ledger/abacus are fixed non-inventory props.
im=blank(160,64);d=ImageDraw.Draw(im);r=Random(7);shadow(d,(2,47,157,63),94)
# undercounter base & feet
poly(d,[(6,23),(154,23),(153,57),(147,61),(13,61),(7,57)],"#5c3f2a")
rect(d,(9,25,150,56),"#a06d41")
rect(d,(10,52,149,56),"#775035")
for x in [12,143]:
    rect(d,(x,55,x+5,61),"#523824");rect(d,(x+1,55,x+2,60),"#bc8750")
# carved framed panels
for x in [12,40,68,96,124]:
    rect(d,(x,29,x+22,51),"#70492d")
    rect(d,(x+1,30,x+21,50),"#c39258")
    rect(d,(x+3,32,x+19,48),"#936035")
    rect(d,(x+4,33,x+18,47),"#b67e47")
    line(d,[(x+4,33),(x+18,33)],"#daa66c")
    line(d,[(x+4,47),(x+18,47)],"#784b32")
    for y in [37,41,45]:
        line(d,[(x+6,y),(x+16+r.choice([-1,0,1]),y)],"#a66f3c")
    # small ornamental inlay at center 
    poly(d,[(x+11,36),(x+15,40),(x+11,44),(x+7,40)],"#835938")
    poly(d,[(x+11,37),(x+13,40),(x+11,42),(x+9,40)],"#c89c65")
# projecting top angled to camera, thick board and edge lip.
poly(d,[(2,12),(12,5),(148,5),(158,12),(159,24),(152,30),(8,30),(1,24)],"#66432d")
poly(d,[(4,13),(13,6),(147,6),(156,13),(153,21),(7,21)],"#c99a5c")
line(d,[(11,7),(149,7)],"#e4c08b")
for y in [11,15,19]:
    line(d,[(10,y),(148,y)],"#a47644");line(d,[(11,y-1),(146,y-1)],"#dfb479")
for i in range(42):
    x=r.randint(12,145);y=r.randint(9,20)
    line(d,[(x,y),(min(150,x+r.randint(2,6)),y)],r.choice(["#d8ad72","#c2864d","#b88248","#e4be82"]))
rect(d,(7,23,153,25),"#e0b479");rect(d,(7,26,152,29),"#865b36")
for x in range(11,153,13):
    rect(d,(x,26,x+2,27),"#68482e")
# closed ledger book (small neutral countertop props, no real sales baked)
poly(d,[(22,9),(34,8),(43,12),(39,18),(27,18),(19,14)],"#72533a","#4e392a")
poly(d,[(22,9),(34,9),(41,12),(38,16),(27,16),(20,13)],"#a9814c")
line(d,[(27,10),(38,13)],"#e1c78c")
# mini abacus on counter right (wood rails and bead dots)
poly(d,[(88,8),(111,8),(115,13),(110,18),(88,18),(84,13)],"#66482f")
poly(d,[(89,9),(109,9),(112,13),(108,16),(89,16),(87,13)],"#b6874f")
for x in [90,94,98,102,106]:
    line(d,[(x,10),(x,15)],"#70533b")
    ell(d,(x-1,11+(x%3),x+1,13+(x%3)),"#5a4630")
save("shop_counter",im,"宽长收银木柜台：厚台面、五面嵌板、账册和小算盘",collision=[-73,-26,146,22])
# Tall merchandise shelf, empty shelves ready for dynamic stock overlay. Small fixed wicker baskets distinguish actual storage.
im=blank(90,76);d=ImageDraw.Draw(im);r=Random(15);shadow(d,(1,62,88,75),83)
poly(d,[(6,9),(84,9),(85,66),(79,72),(9,72),(5,66)],"#60422d")
rect(d,(8,11,82,66),"#9b6b42")
rect(d,(11,14,79,63),"#644b37")
for x in range(13,79,8):
    line(d,[(x,15),(x,63)],"#795638");line(d,[(x+1,16),(x+1,63)],"#9d6e44")
# horizontal shelf plank depths
for y in [26,45,63]:
    poly(d,[(6,y),(83,y),(86,y+4),(81,y+8),(8,y+8),(3,y+4)],"#5a402d")
    poly(d,[(8,y),(81,y),(83,y+4),(79,y+5),(9,y+5),(6,y+4)],"#c99759")
    line(d,[(9,y+1),(79,y+1)],"#e1b577")
    rect(d,(8,y+6,81,y+7),"#8c5d38")
# decorative carved vertical posts, top crown 
for x in [5,43,83]:
    rect(d,(x,10,x+4,69),"#6c492e")
    rect(d,(x+1,11,x+3,67),"#b37d44")
    rect(d,(x+1,11,x+1,65),"#d69f64")
    for y in [18,38,58]:rect(d,(x+1,y,x+2,y+1),"#72502e")
poly(d,[(4,5),(11,2),(79,2),(86,6),(88,11),(2,11)],"#5c412d")
rect(d,(7,6,82,8),"#aa7744");line(d,[(10,4),(79,4)],"#dfad70")
# two small empty storage bins at lower base, shelves otherwise empty for real inventory graphics.
for x in [17,57]:
    poly(d,[(x,58),(x+15,58),(x+17,62),(x+15,67),(x+1,67),(x-1,62)],"#7a5434")
    rect(d,(x+1,60,x+14,62),"#c08b51")
    line(d,[(x+1,66),(x+14,66)],"#c89a61")
    for xx in range(x+3,x+14,4):line(d,[(xx,62),(xx,65)],"#a87845")
save("shop_shelf",im,"三层深木货架，预留真实库存独立显示位",collision=[-38,-16,76,13])
alias("shop_shelf","shelf")
# Production worktable: rustic long hardwood top with visible planks, vice and tools.
im=blank(96,64);d=ImageDraw.Draw(im);shadow(d,(2,48,94,63),89)
for x in [11,78]:
    rect(d,(x,24,x+7,58),"#60422b");rect(d,(x+1,25,x+5,57),"#af7b44")
    rect(d,(x+1,25,x+2,54),"#d6a66b")
# lower shelf with a wooden blank and tool tray
poly(d,[(13,42),(83,42),(85,46),(82,50),(13,50),(10,46)],"#674831")
rect(d,(14,43,81,46),"#b9894e")
line(d,[(14,43),(80,43)],"#d8aa6c")
for y,x,w in [(37,17,28),(40,24,24),(37,63,13)]:
    rect(d,(x,y,x+w,y+3),"#96653b");rect(d,(x+1,y,x+w-1,y),"#d5a66c")
# top angled
poly(d,[(3,15),(12,6),(83,6),(93,14),(95,24),(89,30),(7,30),(1,24)],"#674831")
poly(d,[(4,15),(13,8),(82,8),(91,15),(89,22),(7,22)],"#c79757")
for y in [12,16,20]:
    line(d,[(11,y),(86,y)],"#9e6b3c")
    line(d,[(11,y-1),(83,y-1)],"#e0b57a")
rect(d,(6,24,90,26),"#dab174");rect(d,(7,27,89,29),"#986a3d")
# two crossing tools and production tabletop workpiece.
# hammer handle
line(d,[(19,19),(31,9)],"#64432e",5);line(d,[(19,18),(31,9)],"#c69862",2)
poly(d,[(28,7),(36,4),(42,8),(41,12),(34,14),(28,11)],"#4b5858")
poly(d,[(29,7),(36,5),(40,8),(38,10),(31,9)],"#a9b4ac")
# long iron saw with handle 
poly(d,[(45,16),(64,10),(70,10),(73,13),(67,18),(47,20)],"#667678","#3f4b4c")
line(d,[(47,16),(66,11),(70,11)],"#c8d0bc")
for x,y in [(50,19),(54,18),(58,17),(62,16),(66,15)]:rect(d,(x,y,x,y+1),"#dcd9c8")
poly(d,[(41,15),(45,14),(49,17),(46,21),(41,20)],"#a6743f","#5b432d")
# wood blank & shavings
poly(d,[(55,19),(77,17),(83,19),(80,22),(56,22)],"#865c36")
line(d,[(58,20),(79,19)],"#e4b775")
for x,y in [(15,12),(33,20),(43,10),(77,11),(82,18)]:line(d,[(x,y),(x+3,y-1)],"#f0c680")
# old clamp hanging right
rect(d,(82,28,93,34),"#604b37");rect(d,(84,29,91,31),"#a58a62")
line(d,[(88,33),(95,33)],"#a1a69a",2);rect(d,(94,31,95,35),"#573f2c")
save("shop_worktable",im,"产线木案台：金棕台面、木坯、铁锤手锯夹具",collision=[-42,-26,84,22])
alias("shop_worktable","worktable")
# Cashbox: gilded corners, lock plate, carved trim. No literal coins baked except decorative gold fixture.
im=blank(28,32);d=ImageDraw.Draw(im);shadow(d,(2,23,26,31),72)
poly(d,[(2,12),(6,6),(22,6),(26,12),(25,27),(22,29),(6,29),(3,27)],"#573a29")
poly(d,[(4,13),(7,8),(21,8),(24,13),(22,17),(6,17)],"#c28c52")
poly(d,[(5,18),(23,18),(23,26),(21,27),(7,27),(5,25)],"#a37042")
line(d,[(6,10),(21,10)],"#e2b579")
for y in [13,15,22,25]:
    line(d,[(7,y),(21,y)],"#795438")
# brass vertical corner fittings
for x in [5,22]:
    rect(d,(x,15,x+1,27),"#ccad6b");rect(d,(x,15,x+1,16),"#efd29a")
    rect(d,(x,25,x+1,25),"#7f6845")
poly(d,[(10,15),(18,15),(20,19),(18,24),(10,24),(8,19)],"#b38d52","#6b5134")
poly(d,[(11,16),(17,16),(18,19),(17,22),(11,22),(10,19)],"#e3bc73")
rect(d,(13,18,15,20),"#564437");rect(d,(14,20,14,22),"#594631")
# slot in top side
rect(d,(10,11,18,12),"#473628")
save("shop_cashbox",im,"古式钱箱，黄铜包角与锁扣")
alias("shop_cashbox","cashbox")
# Staff ledger announcement board: warm timber frame, folded pinned sheets, stable base. Text rendered by HUD.
im=blank(40,48);d=ImageDraw.Draw(im);shadow(d,(4,40,36,47),75)
for x in [7,29]:
    rect(d,(x,14,x+4,44),"#6a472e");rect(d,(x+1,15,x+2,43),"#b7824a")
poly(d,[(3,8),(36,8),(38,12),(37,35),(5,35),(2,31)],"#5b3d2b")
rect(d,(5,11,34,32),"#a77242")
for y in [15,22,29]:line(d,[(5,y),(34,y)],"#805436")
# left pale posted sheet and right small ledger note
poly(d,[(8,13),(22,12),(24,29),(9,30)],"#eddbb0","#81613d")
rect(d,(15,13,16,14),"#a24e3d")
for y,x2 in [(17,19),(20,21),(23,18),(26,20)]:
    line(d,[(11,y),(x2,y)],"#ad9265")
poly(d,[(23,16),(31,15),(32,28),(24,29)],"#e0c594","#876940")
for y in [19,23,26]:line(d,[(25,y),(29,y)],"#b09873")
# scalloped roof over board
poly(d,[(1,7),(7,1),(33,1),(39,7),(37,11),(3,11)],"#424852")
for x in range(5,34,5):rect(d,(x,3,x+3,8),"#747981");rect(d,(x,3,x+2,3),"#a6a39c")
line(d,[(3,10),(37,10)],"#2e353b",2)
rect(d,(10,36,31,38),"#98683e")
save("shop_ledger",im,"招工公告与账本墙面架，纸页和木框，无烘焙文本",collision=[-14,-8,28,7])
alias("shop_ledger","ledger_board")
# Exterior sign: small commercial awning icon & arrow, route interaction.
im=blank(36,48);d=ImageDraw.Draw(im);shadow(d,(4,40,34,47),70)
for x in [6,26]:
    rect(d,(x,20,x+4,44),"#65442a");rect(d,(x+1,21,x+2,43),"#b8854b")
poly(d,[(3,10),(33,10),(34,14),(33,33),(4,33),(2,29)],"#5c3c29")
rect(d,(5,12,31,31),"#ce9c59")
# stylized small awning icon on plaque 
rect(d,(10,21,27,28),"#8f673c");rect(d,(12,23,25,27),"#705537")
poly(d,[(11,14),(26,14),(30,21),(7,21)],"#d8c0a5","#a06143")
for i in range(4):
    x=9+i*5;poly(d,[(12+i*4,15),(15+i*4,15),(x+4,20),(x,20)],"#b95a41")
line(d,[(9,21),(28,21)],"#9d6441")
# lower route arrow
poly(d,[(8,32),(27,32),(32,35),(27,38),(8,38)],"#c79a5e","#6c492e")
line(d,[(12,35),(25,35)],"#694b31",2)
poly(d,[(23,32),(29,35),(23,38)],"#674830")
# mini slate cap and warm wood accents
poly(d,[(1,8),(6,2),(30,2),(35,8),(33,11),(3,11)],"#414752")
for x in range(5,30,6):
    rect(d,(x,4,x+4,8),"#6c757a");line(d,[(x,4),(x+3,4)],"#a0a4a0")
line(d,[(2,10),(34,10)],"#30353b",2)
save("shop_sign",im,"村庄店门路线牌，彩篷柜台纹样与箭头",collision=[-12,-6,24,5])
# Indoor exit gateway: framed open wooden door plus broad threshold. Clear dark doorway; central open.
im=blank(80,64);d=ImageDraw.Draw(im);r=Random(68);shadow(d,(2,52,77,63),65)
poly(d,[(6,51),(74,51),(79,57),(76,62),(4,62),(1,57)],"#696b5e")
rect(d,(5,54,74,57),"#afaf99")
for x in range(13,74,12):line(d,[(x,54),(x,57)],"#7d8274")
rect(d,(7,58,72,61),"#8d9989")
# actual portal recess, dark doorway with slight light at bottom
poly(d,[(18,19),(61,19),(65,53),(15,53)],"#4d3c2c")
rect(d,(22,22,57,53),"#312d27")
rect(d,(23,48,56,52),"#77634a")
line(d,[(24,49),(55,49)],"#b7a07b")
# carved posts with stone feet
for x in [8,63]:
    poly(d,[(x-2,18),(x+7,18),(x+7,55),(x+3,57),(x-2,55)],"#593a28")
    rect(d,(x,20,x+5,54),"#a17041");rect(d,(x+1,20,x+2,53),"#d4a465")
    rect(d,(x-4,52,x+9,56),"#9a9f8f");rect(d,(x-4,56,x+9,58),"#777e72")
# lintel, top decorative slate mini-eaves
poly(d,[(6,9),(73,9),(78,15),(76,24),(4,24),(1,15)],"#5e3d29")
rect(d,(7,12,72,17),"#b88449");line(d,[(8,12),(71,12)],"#e0b173")
for x in range(7,74,8):
    rect(d,(x,18,x+3,23),"#976538");rect(d,(x+1,18,x+2,18),"#d9a668")
# top tile crest and plaque
poly(d,[(10,4),(69,4),(78,12),(76,15),(3,15),(1,12)],"#414952")
for x in range(7,70,7):poly(d,[(x,6),(x+5,6),(x+6,11),(x+1,11)],r.choice(["#67717b","#7a8084","#575f68"]),"#3d464d")
line(d,[(10,5),(69,5)],"#999e9a")
rect(d,(25,17,54,27),"#674b32")
rect(d,(27,19,52,25),"#bc945b")
line(d,[(32,22),(46,22)],"#795e3a",2)
poly(d,[(44,19),(49,22),(44,25)],"#795e3a")
save("shop_exit",im,"店内返村木构门洞和石槛，独立通行入口",collision=[[-38,-10,18,8],[21,-10,17,8]])
# Decorative long ornate Chinese woven mat with teal and cream medallion.
im=blank(64,40);d=ImageDraw.Draw(im);r=Random(42)
# fringe edges
for x in range(4,62,3):
    line(d,[(x,1),(x,4)],"#bca375");line(d,[(x,35),(x,38)],"#c9ab7c")
rect(d,(1,4,62,35),"#573f35");rect(d,(2,5,61,34),"#ad6d49");rect(d,(4,7,59,32),"#d6b77c")
rect(d,(6,9,57,30),"#517c74");rect(d,(7,10,56,29),"#6d9483")
# continuous vine border
for x in range(8,57,6):
    poly(d,[(x,8),(x+2,7),(x+4,8),(x+2,9)],"#a36148")
    poly(d,[(x,31),(x+2,30),(x+4,31),(x+2,32)],"#a36148")
for y in range(12,29,5):
    poly(d,[(5,y),(7,y+2),(5,y+3),(4,y+1)],"#986148");poly(d,[(58,y),(59,y+2),(58,y+3),(56,y+1)],"#986148")
for cx in (17,32,47):
    poly(d,[(cx,11),(cx+7,19),(cx,28),(cx-7,19)],"#466b62")
    poly(d,[(cx,13),(cx+5,19),(cx,26),(cx-5,19)],"#cfb473")
    poly(d,[(cx,16),(cx+3,19),(cx,23),(cx-3,19)],"#ac674b")
    rect(d,(cx-1,18,cx+1,20),"#f2d7a0")
for x,y in [(10,12),(10,27),(53,12),(53,27)]:
    poly(d,[(x-1,y),(x,y-1),(x+1,y),(x,y+1)],"#d8bd7e")
for _ in range(40):
    x=r.randint(8,55);y=r.randint(10,29)
    if im.getpixel((x,y))[:3] == (109,148,131):rect(d,(x,y,x,y),"#94b09a")
save("shop_mat",im,"店铺长织毯：青釉绿、暖金边、三朵菱形纹，不挡路")
# Generic stock overlays: parcels, produce, timber, dry herb & egg basket. Only displayed when actual inventory says so.
# Goods parcel with bag and stacked small boxes, no label.
im=blank(32,24);d=ImageDraw.Draw(im);shadow(d,(1,19,31,23),60)
poly(d,[(2,10),(7,6),(17,6),(21,10),(20,20),(3,20)],"#654630")
poly(d,[(3,10),(8,7),(16,7),(19,10),(17,12),(5,12)],"#d5ac71")
rect(d,(4,13,18,19),"#b5844e");line(d,[(9,13),(9,19)],"#775035");line(d,[(15,13),(15,19)],"#775035")
poly(d,[(18,10),(17,7),(19,3),(23,5),(26,3),(28,7),(26,10),(30,16),(29,20),(20,22),(16,19)],"#655035")
poly(d,[(19,10),(19,7),(23,6),(26,7),(25,10),(28,16),(27,20),(20,20),(18,18)],"#c19d62")
line(d,[(21,11),(20,17),(21,19)],"#e6cb8d")
rect(d,(18,9,27,10),"#a66b40")
save("shop_goods",im,"独立通用库存木包裹/布袋（店内有货时叠加）")
# Produce basket overlay
im=blank(32,24);d=ImageDraw.Draw(im);shadow(d,(1,18,31,23),51)
for cx,cy,col in [(8,12,"#87b54b"),(15,9,"#c4d182"),(23,13,"#7ca64a")]:
    poly(d,[(cx-5,cy+4),(cx-6,cy-1),(cx-3,cy-5),(cx+2,cy-5),(cx+6,cy-1),(cx+5,cy+4)],col,"#527a3c")
    line(d,[(cx,cy-3),(cx,cy+2)],"#d7e49a")
poly(d,[(3,16),(29,16),(27,22),(5,22)],"#8e633b")
rect(d,(4,16,28,17),"#d0a369")
for x in range(6,28,5):line(d,[(x,18),(x,21)],"#be8e51")
save("shop_goods_produce",im,"独立生鲜篮货物层")
# Timber inventory overlay
im=blank(32,24);d=ImageDraw.Draw(im)
for y,x in [(16,2),(11,5),(6,8)]:
    poly(d,[(x,y-3),(x+20,y-3),(x+23,y),(x+21,y+4),(x+1,y+4),(x-1,y)],"#765135")
    rect(d,(x+2,y-2,x+20,y),"#b9854d");line(d,[(x+3,y-2),(x+18,y-2)],"#dcad72")
    ell(d,(x-1,y-2,x+5,y+4),"#ceac75","#6c4d35");ell(d,(x+1,y,x+3,y+2),"#9b7146")
save("shop_goods_timber",im,"独立木料/木板存货层")
# Cured herb parcel / egg basket
im=blank(32,24);d=ImageDraw.Draw(im)
for x,y in [(8,15),(13,12),(19,15),(23,11)]:
    ell(d,(x-4,y-6,x+4,y+4),"#eee0c2","#a9966e")
    rect(d,(x-2,y-4,x-1,y-2),"#fff2d4")
poly(d,[(4,16),(28,16),(26,22),(6,22)],"#9a7044")
rect(d,(5,16,27,17),"#d7aa69")
for x in range(7,26,4):line(d,[(x,18),(x,21)],"#c7a065")
save("shop_goods_eggs",im,"独立蛋篮库存层")
(OUT/"manifest.json").write_text(json.dumps({"source":"原创程序化像素绘制，以 A.png 配色、透视与木作风格为参考，未复用参考图像素","generation":"Python3 + Pillow; native deterministic pixel grid","tile_size":32,"sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
