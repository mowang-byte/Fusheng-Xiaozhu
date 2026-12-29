"""Original hand-placed native-pixel farming and garden art for Fusheng V1.2."""
from PIL import Image, ImageDraw
from pathlib import Path
from random import Random
import math,json
P=Path(__file__).resolve().parent; A=P.parent; UI=A/'v12_ui'
M={}
def cv(w=32,h=None):return Image.new('RGBA',(w,h or w))
def p(d,pts,c,o=None):d.polygon(pts,fill=c,outline=o)
def l(d,pts,c,w=1):d.line(pts,fill=c,width=w)
def r(d,b,c):d.rectangle(b,fill=c)
def e(d,b,c,o=None):d.ellipse(b,fill=c,outline=o)
def save(n,i,path=P,anchor='bottom-center'):
    i.save(path/(n+'.png'));M[str((path/(n+'.png')).relative_to(A))]={'size':list(i.size),'anchor':anchor,'alpha':list(i.getchannel('A').getextrema()),'source':'Original V1.2 native-pixel painting'}
def shadow(d,b=(6,26,26,30)):e(d,b,(56,48,33,95))
def leaf(d,base,tip,width,c1='#326b3c',c2='#76ac4c',vein='#b2d36c'):
    x,y=base;tx,ty=tip;dx=tx-x;dy=ty-y;ln=math.hypot(dx,dy) or 1
    px=-dy/ln*width;py=dx/ln*width
    a=(round(x+dx*.46+px),round(y+dy*.46+py));b=(round(x+dx*.48-px),round(y+dy*.48-py))
    p(d,[base,a,tip,b],c1,'#30583a')
    p(d,[base,(round(a[0]*.75+base[0]*.25),round(a[1]*.75+base[1]*.25)),tip],c2)
    l(d,[base,(round(x+dx*.65),round(y+dy*.65))],vein)
def bud(d,x,y,c='#df9cb0',hi='#ffe2dc'):
    p(d,[(x,y-5),(x+2,y-2),(x+4,y-3),(x+4,y+1),(x+1,y+4),(x-2,y+4),(x-4,y+1),(x-3,y-3),(x-1,y-2)],c,'#8b546b')
    p(d,[(x,y-4),(x+1,y),(x+3,y-1),(x+1,y+3),(x-1,y+3),(x-3,y)],hi)
    r(d,(x-1,y+1,x+1,y+2),'#d2a454')
def seed_crop(n):
    i=cv();d=ImageDraw.Draw(i);shadow(d,(8,24,23,29))
    if n=='rice':
        for x,y in [(10,25),(16,23),(20,27)]:p(d,[(x-2,y),(x,y-3),(x+2,y-1),(x+1,y+2)],'#d9b86b','#806039');r(d,(x,y-1,x,y),'#f5d993')
    elif n=='lotus_root':
        for x,y in [(12,25),(19,26)]:e(d,(x-2,y-3,x+3,y+2),'#6b6342','#4d4b36');r(d,(x,y-2,x+1,y-1),'#b5b177')
    elif n=='sweet_potato':
        p(d,[(9,24),(14,22),(20,24),(22,27),(17,29),(11,28)],'#975e61','#593b42');l(d,[(11,24),(15,23),(18,24)],'#c78b80')
        l(d,[(16,24),(17,21)],'#6c9b49')
    elif n=='tea_leaf':
        for x,y in [(12,24),(17,27),(21,24)]:e(d,(x-2,y-2,x+2,y+2),'#9e7950','#5b493b');r(d,(x-1,y-1,x,y),'#cfb275')
    else:
        for x,y in [(11,25),(15,23),(20,26)]:e(d,(x-1,y-1,x+2,y+2),'#b98862','#6b4b35');r(d,(x,y-1,x,y),'#e1b77e')
    return i
def radish(seedling):
    i=cv();d=ImageDraw.Draw(i);shadow(d)
    if seedling:
        l(d,[(16,27),(16,18)],'#4b743a',2)
        leaf(d,(16,21),(8,12),3);leaf(d,(16,21),(25,13),3)
        leaf(d,(16,20),(16,10),2,'#477d3b','#96bf55')
    else:
        # white daikon shoulder emerging above soil, rose shadow at tip
        p(d,[(8,18),(12,14),(20,15),(24,19),(23,24),(19,29),(16,31),(12,26),(9,23)],'#d5d2af','#6b6650')
        p(d,[(10,18),(14,16),(19,16),(21,20),(19,25),(16,29),(13,24)],'#f7ecd1')
        l(d,[(20,23),(19,26),(16,30)],'#c9a9a0')
        for base,tip,w in [((16,17),(2,9),4),((16,17),(9,2),4),((16,16),(18,1),4),((17,17),(28,4),4),((17,19),(30,14),3)]:
            leaf(d,base,tip,w)
        l(d,[(15,19),(15,14)],'#c2d783',2)
    return i
def rice(seedling):
    i=cv();d=ImageDraw.Draw(i);shadow(d,(4,26,29,31))
    # shallow paddy surface only in mature/seedling cell, not an entire map
    p(d,[(4,27),(8,25),(23,25),(29,28),(26,31),(7,31)],'#528a75')
    l(d,[(8,26),(13,26)],'#82b6a0')
    for x,h,tip in [(11,17,5),(15,22,12),(20,19,28),(23,14,29)]:
        if seedling:h=h//2;tip=(x+tip)//2
        y=28-h
        l(d,[(x,27),(x-1,19),(tip,y)],'#487d3f',2)
        l(d,[(x+1,27),(x,19),(tip+1,y)],'#b4cf61')
        leaf(d,(x,23),(max(1,x-6),y+4),1,'#538b3d','#8eb34c')
        if not seedling:
            # drooping distinct gold panicles, individually painted grains
            l(d,[(tip,y),(tip+3,y-1),(tip+6,y+4)],'#ad8741')
            for j in range(4):
                xx=tip+2+j;yy=y+j
                if xx<30:p(d,[(xx,yy-1),(xx+1,yy),(xx+1,yy+2),(xx,yy+1)],'#e4bb5e','#aa8240')
            r(d,(tip+1,y-1,tip+2,y),'#f5d583')
            # Hanging ripe clusters cast little dark grain shadows.
            for j in range(3):
                xx=tip+j+2;yy=y+j+3
                if xx<30:
                    p(d,[(xx,yy-2),(xx+2,yy-1),(xx+1,yy+2),(xx-1,yy)],'#d7aa4f','#92733c')
                    r(d,(xx,yy-1,xx,yy),'#fbe093')
    return i
def lotus(seedling):
    i=cv();d=ImageDraw.Draw(i)
    # Native tile small paddy/cultivation basin, transparency at corners.
    p(d,[(3,22),(8,19),(25,19),(30,24),(28,29),(23,31),(7,31),(2,27)],'#496d63','#3f5d50')
    p(d,[(5,23),(10,21),(24,21),(28,24),(25,28),(8,29),(4,26)],'#69a79c')
    l(d,[(7,24),(13,23)],'#9dd5c4');l(d,[(19,27),(25,26)],'#94c8b6')
    for x,y,s in ([(11,20,4),(21,18,4)] if seedling else [(10,13,7),(23,16,7),(15,22,5)]):
        l(d,[(16,27),(x,y)],'#4f7a3d',2)
        p(d,[(x-s,y),(x-s+2,y-3),(x,y-4),(x+s-1,y-2),(x+s,y+2),(x+2,y+4),(x+1,y),(x-1,y+4),(x-s+1,y+3)],'#46834f','#315e40')
        l(d,[(x-s+2,y-2),(x,y-3),(x+s-2,y-1)],'#90bf6c')
        l(d,[(x,y),(x-3,y+2)],'#b8d38a')
    if not seedling:
        l(d,[(17,26),(18,10)],'#457344',2);bud(d,19,7)
        # small rooted pale rhizome visible at water rim
        p(d,[(7,26),(11,24),(16,25),(18,27),(14,30),(9,29)],'#cbb28b','#7b725c')
        l(d,[(9,25),(13,25),(16,27)],'#f1e0b4')
    return i
def sweet(seedling):
    i=cv();d=ImageDraw.Draw(i);shadow(d,(3,26,29,31))
    if not seedling:
        for x,y,w,h in [(5,24,9,5),(17,25,10,5),(12,28,7,3)]:
            p(d,[(x,y),(x+3,y-2),(x+w-1,y-1),(x+w,y+2),(x+w-3,y+h),(x+2,y+h)],'#995462','#603d45')
            l(d,[(x+2,y-1),(x+w-3,y),(x+w-2,y+2)],'#c48b92')
        pts=[(4,18),(9,14),(15,18),(20,12),(27,17),(27,23)]
    else:pts=[(11,25),(16,20),(22,22)]
    l(d,pts,'#52763b',2)
    for x,y in pts:
        if seedling and x==11:continue
        p(d,[(x,y+3),(x-4,y),(x-5,y-3),(x-3,y-5),(x,y-4),(x+2,y-6),(x+5,y-3),(x+4,y),(x,y+3)],'#4a8a48','#315d38')
        p(d,[(x,y+2),(x-3,y-1),(x-3,y-4),(x,y-2),(x+3,y-4),(x+4,y-2)],'#8fbf60')
        l(d,[(x,y+2),(x,y-3)],'#bbd88c')
    return i
def tea(seedling):
    i=cv();d=ImageDraw.Draw(i);shadow(d)
    for x,y in ([(16,18),(20,23),(12,23)] if seedling else [(6,18),(10,11),(16,7),(23,11),(27,18),(19,18),(12,18),(16,23)]):
        l(d,[(16,28),(x,y)],'#5e5940',2)
    for x,y in ([(15,17),(10,20),(21,21)] if seedling else [(6,18),(10,11),(16,7),(23,11),(27,18),(19,18),(12,18),(16,23)]):
        for tip in [(x-6,y-4),(x+4,y-6),(x+5,y+2)]:
            leaf(d,(x,y),tip,2,'#316945','#669b48','#9ac968')
        if not seedling:
            leaf(d,(x,y),(x+1,y-7),2,'#559345','#a5cb69','#d4e399')
    return i
crops={'radish':radish,'rice':rice,'lotus_root':lotus,'sweet_potato':sweet,'tea_leaf':tea}
for n,f in crops.items():
    for stage,i in [('seed',seed_crop(n)),('seedling',f(True)),('mature',f(False))]:
        save('crop_'+n+'_'+stage,i)
# Individual item icons: actual harvested objects isolated from plant stages.
def icon_daikon():
    i=cv();d=ImageDraw.Draw(i)
    p(d,[(6,10),(11,7),(20,11),(25,17),(25,22),(21,29),(17,25),(12,20),(8,15)],'#d8d6b8','#655d4b')
    p(d,[(9,10),(13,9),(20,13),(23,19),(21,25),(17,23),(12,17)],'#faf0d4')
    l(d,[(21,18),(22,22),(20,25)],'#c8b8a4')
    leaf(d,(11,11),(4,2),3);leaf(d,(11,10),(15,1),3);leaf(d,(11,11),(23,5),3)
    return i
def icon_rice():
    i=cv();d=ImageDraw.Draw(i)
    for x,y in [(7,19),(13,17),(21,18),(10,25),(19,25),(25,23),(17,11)]:
        p(d,[(x-3,y+1),(x,y-4),(x+4,y-2),(x+3,y+2),(x,y+4)],'#e3c080','#84633b');l(d,[(x-1,y),(x+1,y-2)],'#fff0bd')
    return i
def icon_lotus():
    i=cv();d=ImageDraw.Draw(i)
    p(d,[(5,14),(10,9),(22,10),(27,17),(24,24),(12,25),(4,20)],'#ae8b62','#665541')
    p(d,[(6,13),(11,10),(21,11),(25,16),(21,19),(11,19),(5,17)],'#e2c595')
    e(d,(13,12,28,27),'#c5a57b','#725e49');e(d,(14,12,27,25),'#f0dcb4','#9e835e')
    for x,y in [(18,16),(23,16),(17,21),(23,22),(21,19)]:e(d,(x-1,y-1,x+1,y+1),'#977b54')
    return i
def tuber(roast=False):
    i=cv();d=ImageDraw.Draw(i)
    p(d,[(3,18),(6,11),(14,7),(25,10),(29,17),(25,24),(18,28),(9,25)],'#8e5060','#623a48')
    p(d,[(6,16),(10,11),(15,9),(23,12),(25,17),(20,22),(11,22)],'#b36e79')
    l(d,[(9,11),(15,9),(21,11)],'#dba29b')
    for x,y in [(7,18),(18,13),(23,20),(14,24)]:l(d,[(x,y),(x+2,y+1)],'#744353')
    if roast:
        p(d,[(17,9),(25,10),(28,14),(26,20),(21,23),(16,19),(14,14)],'#f2bd60','#8b5445')
        p(d,[(18,11),(24,12),(26,15),(23,19),(20,20),(17,16)],'#ffdc85')
    return i
def tea_icon():
    i=cv();d=ImageDraw.Draw(i)
    for base,tip,w in [((12,26),(3,7),4),((13,26),(16,2),5),((16,27),(28,9),5),((15,26),(29,22),3)]:leaf(d,base,tip,w,'#326b42','#80b15c','#d0de89')
    return i
for n,f in [('radish',icon_daikon),('rice',icon_rice),('lotus_root',icon_lotus),('sweet_potato',tuber),('tea_leaf',tea_icon)]:save('item_'+n,f(),UI,'center')
# Distinct seed sachets use real seed illustrations, colored tied labels
for n,crop,lab in [('radish_seed','radish','#bc6c8b'),('rice_seed','rice','#cfa34f'),('lotus_seed','lotus_root','#6baba5'),('sweet_potato_seed','sweet_potato','#a45e70'),('tea_seed','tea_leaf','#78a565')]:
    i=cv();d=ImageDraw.Draw(i)
    p(d,[(8,4),(23,4),(20,10),(26,14),(28,23),(25,29),(7,29),(4,23),(6,14),(11,10)],'#b28b57','#684f37')
    p(d,[(10,5),(21,5),(18,10),(23,14),(25,22),(23,26),(8,27),(6,23),(8,15),(13,10)],'#dfbe83')
    l(d,[(10,9),(22,9)],'#82553b',2);l(d,[(7,15),(7,22),(9,25)],'#f0d399')
    r(d,(10,15,21,24),lab);l(d,[(11,16),(20,16)],'#edd7ad')
    # Actual seed from growth seed art, crop to tiny visible grains
    icon=seed_crop(crop).crop((8,20,24,30)).resize((12,8),Image.Resampling.NEAREST)
    i.alpha_composite(icon,(10,16))
    save('item_'+n,i,UI,'center')
# recipes: bowl, packet, mortar, lacquer plate, preserved jar all individually painted
def bowl(d,fill='#c6ad72'):
    e(d,(2,13,29,24),'#456d70','#334b4a')
    p(d,[(3,18),(28,18),(25,26),(21,29),(10,29),(6,25)],'#5f9c99','#354f50')
    l(d,[(5,21),(8,26),(12,27)],'#a9cec2')
    e(d,(3,12,28,22),'#c0d9c7','#416469');e(d,(6,14,25,20),fill,'#789f95')
def plate(d):
    e(d,(2,10,29,28),'#416c6d','#2e4e4d');e(d,(4,10,27,24),'#b3d3c1','#64928c')
    e(d,(6,12,25,22),'#dce0bd','#7ea89a')
for n in ['rice_flour','rice_cake','pickled_radish','lotus_soup','roasted_sweet_potato','tea_packet','tea_drink']:
    i=cv();d=ImageDraw.Draw(i)
    if n=='rice_flour':
        bowl(d,'#ece4c4')
        p(d,[(7,17),(10,11),(15,7),(19,8),(25,16),(22,19),(10,20)],'#f0e5c8','#b5b497')
        l(d,[(11,12),(15,9),(18,10)],'#fffae2')
        for x,y in [(13,15),(18,15),(20,17),(10,17)]:r(d,(x,y,x+1,y),'#c8c6ac')
    elif n=='rice_cake':
        plate(d)
        for x,y in [(8,15),(15,10),(20,17)]:
            p(d,[(x-5,y),(x,y-3),(x+5,y),(x+5,y+5),(x,y+7),(x-5,y+4)],'#c4d4a1','#758b65')
            p(d,[(x-4,y),(x,y-2),(x+4,y),(x,y+3)],'#f4edcd')
            l(d,[(x-3,y+1),(x-2,y+4)],'#f3e9c5')
        leaf(d,(17,22),(24,18),2)
    elif n=='pickled_radish':
        p(d,[(9,7),(23,7),(24,11),(26,15),(25,26),(20,30),(10,29),(6,25),(6,15)],'#a8784f','#63442f')
        p(d,[(9,12),(23,12),(24,16),(23,25),(20,27),(11,27),(8,24),(8,16)],'#cda679')
        r(d,(10,16,21,24),'#eee2bf');r(d,(12,18,19,22),'#ad6759')
        p(d,[(5,7),(9,3),(23,3),(27,7),(25,12),(7,12)],'#c05449','#6a3e37')
        l(d,[(10,4),(21,4),(24,7)],'#e58e69',2);l(d,[(7,10),(25,10)],'#e4bd74',2)
    elif n=='lotus_soup':
        bowl(d,'#a57853')
        for x,y,s in [(10,16,4),(19,15,4),(15,19,4)]:
            e(d,(x-s,y-s,x+s,y+s),'#e5c89d','#9d8059')
            for dx,dy in [(0,0),(-2,-1),(2,1)]:r(d,(x+dx,y+dy,x+dx,y+dy),'#ab855b')
        for x,y in [(8,10),(14,6),(22,8)]:l(d,[(x,y),(x+1,y-3),(x,y-5)],(237,231,205,185))
    elif n=='roasted_sweet_potato':i=tuber(True)
    elif n=='tea_packet':
        p(d,[(5,8),(23,5),(27,10),(26,27),(9,29),(5,24)],'#b79d64','#5b583a')
        p(d,[(8,9),(22,7),(24,11),(24,25),(10,27),(8,23)],'#d7c68e')
        l(d,[(8,10),(22,9),(23,11)],'#f4e2ad')
        p(d,[(10,15),(21,13),(22,22),(12,24)],'#6c9250','#506f43')
        leaf(d,(14,22),(19,15),2,'#47763c','#b3d68a','#e3e8ad')
        l(d,[(8,12),(23,10)],'#8d6a4b',2)
    elif n=='tea_drink':
        e(d,(3,23,29,29),'#719c92','#456963')
        e(d,(21,12,30,22),'#75a69c','#496e67');e(d,(23,14,28,19),'#d7cfab')
        p(d,[(5,12),(24,12),(22,23),(18,26),(10,26),(6,22)],'#7bad9b','#456c65')
        l(d,[(7,15),(9,22),(12,24)],'#c1dcc4',2)
        e(d,(4,9,25,16),'#c6d9bc','#4f8075');e(d,(7,10,22,14),'#8e9e54')
        l(d,[(9,11),(14,11)],'#c7cf83')
        for x,y in [(12,6),(19,5)]:l(d,[(x,y+2),(x+1,y),(x,y-3)],(240,241,220,190))
    save('item_'+n,i,UI,'center')
# Ornamental moon gate: white masonry arch with transparent real opening,
# grey-blue curved tiled cap, aged moss at base, double-foot pillar anchors.
i=cv(64,72);d=ImageDraw.Draw(i);shadow(d,(1,59,62,71))
# Wall polygon, circular cutout made exactly transparent except ground shadow
p(d,[(3,63),(3,31),(9,17),(21,9),(43,9),(56,17),(61,31),(61,65),(55,69),(9,69)],'#625c4e')
p(d,[(6,62),(6,31),(12,18),(23,12),(41,12),(53,18),(58,31),(58,63),(53,66),(11,66)],'#e5ddc7')
# carve opening native round arch, preserve lower ground transparency.
d.ellipse((13,20,50,60),fill=(0,0,0,0));r(d,(13,43,50,69),(0,0,0,0))
# Radial stone courses at inner arch, shaded on right. Opening remains clear.
for j in range(11):
    a=math.pi+j*math.pi/10
    x=round(31.5+19*math.cos(a));y=round(40+20*math.sin(a))
    X=round(31.5+25*math.cos(a));Y=round(40+26*math.sin(a))
    l(d,[(x,y),(X,Y)],'#bcb49f')
for y in range(42,65,7):
    l(d,[(12,y),(7,y)],'#b7ac96')
    l(d,[(51,y),(56,y)],'#a69e8c')
l(d,[(12,42),(12,64)],'#a59e8b')
l(d,[(51,42),(51,64)],'#938d7c')
for x,y in [(8,51),(8,57),(53,47),(53,54),(7,61),(55,63)]:r(d,(x,y,x+3,y+1),'#b7b89a')
for y in range(32,66,8):
    l(d,[(7,y),(12,y+1)],'#c2b7a1');l(d,[(51,y),(57,y+1)],'#b5ab99')
# cap double sloped gray tile courses, corners projecting
p(d,[(1,24),(10,13),(22,5),(41,5),(54,13),(63,25),(60,28),(51,24),(42,16),(22,16),(12,24),(4,28)],'#3a444b')
for x,y in [(5,23),(11,17),(17,12),(23,8),(29,8),(35,8),(41,8),(47,12),(53,17),(58,23)]:
    p(d,[(x-3,y-2),(x+3,y-2),(x+4,y+3),(x+1,y+4),(x-3,y+2)],'#6f7879','#363e43')
    l(d,[(x-2,y-1),(x+2,y-1)],'#a3a8a0')
for x in [8,54]:
    r(d,(x-4,64,x+4,67),'#9c9f91');l(d,[(x-3,64),(x+3,64)],'#d8d7bf')
    p(d,[(x-3,63),(x-5,58),(x-2,59),(x,55),(x+2,60),(x+4,59),(x+3,64)],'#789a54')
save('build_moon_gate',i)
# Bamboo screen woven handwork: visible slatted openings and feet, warm trim.
i=cv(32,44);d=ImageDraw.Draw(i);shadow(d,(2,36,30,43))
for x in [3,28]:
    r(d,(x-2,4,x+2,41),'#4f6640');r(d,(x-1,5,x,40),'#9caf62');r(d,(x-1,5,x-1,39),'#d2cf8a')
    for y in [13,25,36]:l(d,[(x-2,y),(x+2,y)],'#5a6a40',2)
p(d,[(6,8),(25,8),(25,35),(6,35)],'#6d7750','#4e6040')
for x in range(7,26,3):
    r(d,(x,9,x+1,34),'#c6b578');l(d,[(x,9),(x,34)],'#e0c98c')
for y in range(10,35,5):
    l(d,[(6,y),(25,y)],'#718650',2)
    for x in range(8,25,6):r(d,(x,y,x+2,y),'#adbc73')
for y in [6,35]:r(d,(3,y,28,y+2),'#8a744c');l(d,[(4,y),(27,y)],'#dbc58b')
save('build_bamboo_screen',i)
# Stone lantern: pagoda-style roof, luminous paper aperture, segmented pillar.
i=cv(24,46);d=ImageDraw.Draw(i);shadow(d,(2,39,22,45))
p(d,[(3,39),(8,36),(16,36),(21,39),(19,44),(5,44)],'#556560')
p(d,[(5,39),(9,37),(15,37),(19,39),(17,41),(7,41)],'#a5ac9a')
p(d,[(8,22),(16,22),(17,37),(15,40),(9,40),(7,37)],'#79877a','#4e5f59')
r(d,(9,25,11,36),'#abae9b');l(d,[(9,29),(15,29)],'#65766d')
p(d,[(5,15),(19,15),(19,25),(16,28),(7,28),(5,25)],'#6c7c72','#425750')
r(d,(8,17,16,24),'#5b5140');r(d,(9,17,15,23),'#f4cb75');r(d,(10,18,13,22),'#ffe2a0');r(d,(12,16,12,25),'#857959')
p(d,[(1,15),(6,11),(10,3),(12,1),(14,3),(18,11),(23,15),(21,18),(3,18)],'#455c59')
p(d,[(3,14),(8,11),(11,5),(13,5),(16,11),(21,14),(19,15),(5,15)],'#88988a')
l(d,[(7,12),(11,5),(13,5)],'#c2c7ad');l(d,[(3,15),(21,15)],'#a1ada0')
save('build_stone_lantern',i)
# Lotus basin (2x2 footprint): stone round lip, water and flowering foliage.
i=cv(64,56);d=ImageDraw.Draw(i);shadow(d,(2,43,61,55))
p(d,[(3,27),(8,17),(54,17),(61,27),(59,43),(48,51),(15,51),(5,43)],'#566863')
p(d,[(6,30),(13,34),(51,34),(58,30),(56,42),(47,48),(16,48),(8,42)],'#8e9c90')
for x in range(10,56,10):l(d,[(x,35),(x+1,46)],'#52675e');l(d,[(x+1,36),(x+1,44)],'#b7bdad')
e(d,(3,15,61,37),'#52665f');e(d,(5,15,59,34),'#bdc4b2')
e(d,(11,18,52,31),'#365f64');e(d,(13,19,50,30),'#5ca8a4')
for x,y in [(12,22),(20,18),(31,17),(44,18),(53,22),(52,29),(40,33),(25,34),(13,29)]:l(d,[(x,y),(x+2,y+2)],'#6c8176')
for x,y,s in [(20,26,8),(43,24,8),(30,29,6)]:
    p(d,[(x-s,y-1),(x-s+3,y-4),(x,y-5),(x+s-2,y-3),(x+s,y+1),(x+3,y+4),(x+1,y),(x-1,y+4),(x-s+1,y+2)],'#528b53','#376c49')
    l(d,[(x-s+3,y-3),(x,y-4),(x+s-2,y-2)],'#a5c879')
l(d,[(33,26),(35,10)],'#5d8a4d',2);bud(d,35,7)
l(d,[(22,27),(23,15)],'#63874d',2);bud(d,23,12,'#cf91a9','#f6cdd1')
l(d,[(43,27),(45,14)],'#568b4a');bud(d,45,11,'#de9fae','#fce1da')
save('build_lotus_basin',i)
# UI garden objects cropped tightly; exact independent icons with alpha.
for n in ['moon_gate','bamboo_screen','stone_lantern','lotus_basin']:
    im=Image.open(P/('build_'+n+'.png')).convert('RGBA')
    art=im.crop(im.getbbox());art.thumbnail((28,28),Image.Resampling.NEAREST)
    i=cv();i.alpha_composite(art,((32-art.width)//2,29-art.height))
    save('build_'+n,i,UI,'center')
    save('item_'+n,i,UI,'center')
# Market goods independent, filled sacks, baskets and packet crates; art
# only (not actual resource state), intended decorative display on stalls.
i=cv(32,36);d=ImageDraw.Draw(i);shadow(d,(3,28,30,35))
p(d,[(9,3),(24,3),(22,9),(27,15),(29,26),(25,32),(7,32),(3,25),(5,15),(11,9)],'#92744f','#5c4b35')
p(d,[(10,5),(22,5),(20,10),(24,15),(26,25),(24,29),(8,29),(5,25),(7,16),(13,10)],'#c9aa71')
e(d,(9,3,24,12),'#735d40','#5c4d39');e(d,(10,4,23,10),'#d9bf80')
for x,y in [(12,5),(15,7),(19,5),(21,7)]:l(d,[(x,y),(x+2,y-1)],'#fff0c0')
l(d,[(8,11),(23,11)],'#956e47',2);l(d,[(7,15),(6,24),(9,28)],'#e1c48d',2)
r(d,(12,17,22,25),'#cfae68');l(d,[(12,18),(22,18)],'#f5d995')
save('market_rice_sack',i)
i=cv(32,30);d=ImageDraw.Draw(i);shadow(d,(2,23,30,29))
e(d,(2,6,29,20),'#af8250','#665039');e(d,(5,8,26,17),'#5d4f35')
for x,y in [(9,10),(16,9),(23,10),(12,15),(20,14)]:
    p(d,[(x-4,y),(x,y-3),(x+4,y-1),(x+3,y+4),(x-2,y+4)],'#a15f69','#69454a');l(d,[(x-2,y-1),(x+1,y-2)],'#d39d96')
p(d,[(3,17),(28,17),(26,25),(21,28),(10,28),(5,24)],'#bc945e','#705538')
for x in range(6,28,4):l(d,[(x,19),(x+1,26)],'#896a43');l(d,[(x+1,19),(x+2,23)],'#dfba7e')
l(d,[(4,19),(27,19)],'#f1d29a');l(d,[(7,24),(25,24)],'#8d6a42',2)
save('market_basket',i)
i=cv(40,30);d=ImageDraw.Draw(i);shadow(d,(2,24,38,29))
p(d,[(2,9),(9,4),(32,4),(38,10),(36,25),(30,28),(8,28),(2,23)],'#694c34')
p(d,[(4,10),(10,6),(30,6),(35,10),(31,15),(8,15)],'#d7b379','#86623e')
p(d,[(7,10),(11,7),(29,7),(33,10),(29,13),(10,13)],'#4e4734')
for x in [10,20,28]:
    p(d,[(x-3,7),(x+4,5),(x+6,11),(x+3,14),(x-2,12)],'#a7b478','#566941')
    l(d,[(x-2,8),(x+4,7)],'#dce2a7')
p(d,[(4,15),(36,15),(35,24),(30,26),(8,26),(4,23)],'#ad7c49')
for x in range(8,35,6):l(d,[(x,16),(x,24)],'#755333');l(d,[(x+1,17),(x+1,23)],'#cc9b66')
r(d,(5,15,35,17),'#c59b62');r(d,(6,23,34,25),'#79583c')
save('market_tea_crate',i)
# Extra ground overlays for richer active farming; use transparent top-left
# native overlays independent of actual soil status, not a replacement tile.
for n in ['farm_rice_water','farm_lotus_water']:
    i=cv();d=ImageDraw.Draw(i)
    p(d,[(1,4),(6,1),(26,1),(30,5),(31,25),(27,30),(6,30),(1,26)],(50,115,110,150))
    for x,y in [(5,7),(17,5),(8,17),(21,14),(13,25)]:l(d,[(x,y),(x+6,y)],(148,207,191,170))
    save(n,i,P,'top-left')
# Optional decorative traditional processing displays, independent sprites.
# No actual stock amount or process state represented.
# Tea drying tray: low bamboo trestle, shallow rim, bed of green leaves.
i=cv(48,36);d=ImageDraw.Draw(i);shadow(d,(3,27,45,35))
for x,y in [(6,20),(36,20),(17,27),(42,27)]:
    p(d,[(x-2,y),(x+2,y),(x+1,34),(x-2,34)],'#755638','#4d4230')
    l(d,[(x-1,y+2),(x-1,33)],'#c49b58')
l(d,[(9,24),(42,29)],'#735d39',3);l(d,[(10,23),(41,28)],'#c29c60')
e(d,(1,5,46,27),'#84653d','#4a4730');e(d,(2,4,45,22),'#d8bd81','#8c7148');e(d,(6,7,42,20),'#9c9d58','#746742')
# woven rim strands, tea buds distributed individually
for x,y in [(5,10),(9,7),(16,5),(24,5),(32,6),(40,9),(43,15),(39,20),(31,22),(22,22),(13,21),(7,18)]:
    l(d,[(x,y),(x+2,y+2)],'#a0814b')
for x,y in [(10,11),(15,9),(21,12),(28,9),(34,12),(37,16),(29,16),(20,16),(12,16)]:
    p(d,[(x-4,y+1),(x,y-2),(x+4,y-1),(x+2,y+2)],'#608748','#426238')
    l(d,[(x-2,y),(x+2,y-1)],'#bbcc70')
save('market_tea_drying',i)
# Grain mill: worn circular stone grinding assembly, timber crank and a
# small flour chute. Foot shadow stays centered for sorting.
i=cv(48,42);d=ImageDraw.Draw(i);shadow(d,(3,31,45,41))
p(d,[(9,25),(39,25),(40,34),(34,39),(14,39),(8,34)],'#756b52','#534f40')
l(d,[(11,32),(13,37),(34,37)],'#bdab81')
p(d,[(6,16),(42,16),(42,29),(37,35),(10,34),(6,29)],'#747e74','#435951')
p(d,[(9,23),(39,23),(39,30),(35,32),(12,32),(9,29)],'#9fa99a')
e(d,(5,9,43,25),'#5e7168');e(d,(7,8,41,21),'#bbc1ad');e(d,(10,10,38,19),'#a3ad9d')
for x,y in [(14,12),(22,10),(33,13),(30,17),(16,18)]:l(d,[(x,y),(x+3,y+1)],'#6f8577')
e(d,(21,12,28,17),'#555e50','#414a40');l(d,[(24,13),(36,4),(42,4)],'#4e4230',4);l(d,[(24,12),(36,3),(42,3)],'#c49a64',2)
p(d,[(8,25),(19,25),(18,36),(12,36)],'#9d8f6a','#555741');r(d,(13,26,16,31),'#f2e5bd')
save('market_grain_mill',i)
# Crate of covered pickle crocks. No count conveys current order stock.
i=cv(42,36);d=ImageDraw.Draw(i);shadow(d,(2,27,40,35))
p(d,[(2,16),(9,10),(33,10),(40,17),(37,31),(6,32)],'#6f5038')
p(d,[(5,16),(10,12),(32,12),(37,16),(32,21),(8,21)],'#bc965f','#725339')
for x,y in [(11,12),(25,8),(26,18)]:
    p(d,[(x-6,y+1),(x+6,y+1),(x+8,y+6),(x+7,y+13),(x+4,y+17),(x-4,y+17),(x-7,y+13),(x-8,y+6)],'#9f7350','#564435')
    p(d,[(x-4,y+4),(x+4,y+4),(x+6,y+8),(x+4,y+14),(x-4,y+14),(x-6,y+8)],'#c69a71')
    e(d,(x-8,y-2,x+8,y+5),'#ac554a','#654238');l(d,[(x-4,y-1),(x+4,y-1)],'#e39a79');l(d,[(x-6,y+4),(x+6,y+4)],'#d3b179')
p(d,[(3,22),(39,22),(37,31),(6,32)],'#aa7749','#6d4e34')
for x in range(7,37,6):l(d,[(x,23),(x+1,30)],'#775333');l(d,[(x+1,23),(x+2,29)],'#cf9e68')
r(d,(4,22,38,24),'#c99c67');l(d,[(6,30),(37,30)],'#604631',2)
save('market_pickle_crate',i)
# Hanging bamboo sign: hand-painted stylized leaf and grain motif, not text
# (avoid pretending a readable Chinese price or merchant name at 32px).
i=cv(32,46);d=ImageDraw.Draw(i);shadow(d,(6,39,25,45))
r(d,(12,4,17,42),'#625037');r(d,(13,5,14,40),'#b8975e')
p(d,[(7,39),(23,39),(26,42),(6,44)],'#85785b','#5c5b49')
r(d,(2,4,29,8),'#6b5e3d');l(d,[(3,4),(28,4)],'#d0b27b')
l(d,[(5,7),(5,13)],'#856b41',2);l(d,[(26,7),(26,13)],'#856b41',2)
p(d,[(3,12),(28,12),(28,31),(25,34),(6,34),(3,31)],'#a6ab68','#556744')
for y in [14,19,24,29]:
    l(d,[(5,y),(26,y)],'#c9c88c');l(d,[(5,y+2),(26,y+2)],'#889752')
for x in [5,26]:l(d,[(x,12),(x,32)],'#6f7546',2)
leaf(d,(15,28),(10,17),3,'#496e44','#80a653','#d3da8c');leaf(d,(15,28),(23,16),3,'#4a7346','#8caf5c','#e1dd90')
save('market_bamboo_sign',i)
(P/'manifest.json').write_text(json.dumps({'origin':'Original native-pixel assets for Fusheng, no external source or sampled reference','assets':M},ensure_ascii=False,indent=2))
