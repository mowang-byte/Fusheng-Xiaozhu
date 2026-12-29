"""Fusheng V0.7 seasonal art, derived only from prior original project sprites plus original new pixels."""
from PIL import Image,ImageDraw
from pathlib import Path
from random import Random
import math,json
OUT=Path(__file__).resolve().parent
ASSETS=OUT.parent
M={}
def blank(w,h):return Image.new("RGBA",(w,h),(0,0,0,0))
def rect(d,p,c):d.rectangle(p,fill=c)
def poly(d,p,c,o=None):d.polygon(p,fill=c,outline=o)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def ell(d,p,c,o=None):d.ellipse(p,fill=c,outline=o)
def save(n,im,desc,anchor="bottom-center",replaces=None):
    im.save(OUT/(n+".png"));M[n]={"file":n+".png","size":[im.width,im.height],"anchor":anchor,"description":desc,"replaces":replaces}
def load(path):return Image.open(ASSETS/path).convert("RGBA")
def lerp(a,b,t):return tuple(round(a[i]+(b[i]-a[i])*t) for i in range(3))
def palette(c, stops):
    # map source luminance to a perceptual seasonal palette, preserving shading.
    l=(c[0]*30+c[1]*59+c[2]*11)/100
    for i in range(1,len(stops)):
        v,col=stops[i]
        if l<=v:
            u,c0=stops[i-1];return lerp(c0,col,max(0,min(1,(l-u)/(v-u))))
    return stops[-1][1]
def pink(c,x,y):
    r,g,b,a=c
    return a==255 and ((r>g+10 and b>=g and r>110) or (y<80 and r>=210 and g>=160 and b>=150) or (r>100 and b>g and y<82))
def foliage(c):
    r,g,b,a=c
    return a==255 and g>r*.98 and g>b*1.18 and g>57
# Peach season: same 104×120 base, same alpha silhouette except removed spring petals at base.
peach_path="world/peach_tree.png"
src=load(peach_path)
summer_stops=[(0,(38,77,38)),(70,(42,87,37)),(115,(66,125,41)),(155,(92,153,49)),(198,(125,178,65)),(242,(187,210,99)),(255,(220,229,137))]
autumn_stops=[(0,(108,61,36)),(70,(116,66,37)),(115,(164,93,39)),(155,(199,120,43)),(198,(224,164,62)),(242,(246,209,107)),(255,(255,227,151))]
for season,stops in [("summer",summer_stops),("autumn",autumn_stops)]:
    im=src.copy();pix=im.load();r=Random(14 if season=="summer" else 32)
    for y in range(im.height):
        for x in range(im.width):
            c=pix[x,y]
            if pink(c,x,y):
                if y>82:
                    # Spring petals disappear in summer; autumn leaf fragments replace them.
                    pix[x,y]=(0,0,0,0) if season=="summer" else (*palette(c,stops),255)
                else:pix[x,y]=(*palette(c,stops),255)
    d=ImageDraw.Draw(im)
    # Add tapering leaf clusters inside crown only. Dark branch spaces do not get overpainted.
    for _ in range(435):
        x=r.randint(2,101);y=r.randint(3,77)
        if not pink(src.getpixel((x,y)),x,y):continue
        color=r.choice(["#4c8539","#75a948","#95c35a","#bdce6d","#3b7437"]) if season=="summer" else r.choice(["#b76a35","#d78f43","#e9b654","#f5d483","#cf7e39","#a86436"])
        dx=r.choice([-2,-1,1,2]);dy=r.choice([-2,-1,0,1])
        for xx,yy in [(x,y),(x+dx,y+dy),(x+dx//2,y+dy//2)]:
            if 1<=xx<103 and 1<=yy<78 and pink(src.getpixel((xx,yy)),xx,yy):rect(d,(xx,yy,xx,yy),color)
    if season=="autumn":
        for x,y in [(12,86),(22,100),(78,94),(68,109),(28,111),(7,112),(90,111),(19,108),(81,112)]:
            poly(d,[(x-1,y),(x+1,y-2),(x+3,y-1),(x+2,y+1),(x,y+2)],"#d89e4b")
            rect(d,(x+1,y-1,x+1,y),"#f0d477")
    save("peach_"+season,im,"桃树夏日浓绿荫叶" if season=="summer" else "桃树秋季橙黄叶簇与落叶",replaces=peach_path)

# Winter peach: same root footprint and trunk geometry, handmade bare branches with snow clumps.
im=blank(104,120);d=ImageDraw.Draw(im)
ell(d,(9,99,92,118),(55,76,38,70))
poly(d,[(34,114),(40,96),(43,77),(40,66),(26,52),(24,44),(39,56),(49,64),(58,45),(66,37),(71,41),(63,53),(55,76),(57,94),(65,113),(55,114),(49,104),(43,114)],"#42382f")
poly(d,[(39,109),(45,94),(47,77),(45,64),(52,67),(54,79),(51,96),(58,108),(52,109),(47,101),(44,112)],"#80654c")
line(d,[(47,98),(49,85),(47,75)],"#b99a70",2)
# larger structural branches sharing original branching points
branches=[
([(47,79),(33,64),(23,50),(14,37),(9,34)],6),
([(52,72),(65,53),(78,44),(87,31),(96,27)],6),
([(51,65),(52,47),(45,32),(38,20),(32,10)],5),
([(32,63),(22,63),(12,57),(5,53)],4),
([(27,54),(29,43),(22,31),(17,22)],4),
([(43,45),(34,38),(26,28),(22,16)],4),
([(49,45),(59,34),(63,21),(73,9)],4),
([(65,52),(79,54),(91,47),(100,43)],4),
([(75,45),(75,32),(83,20),(87,9)],4),
([(51,49),(53,31),(51,17),(55,7)],3)
]
for pts,w in branches:
    line(d,pts,"#473c33",w)
    line(d,[(x-1,y-1) for x,y in pts],"#967b5c",max(1,w-3))
# fine natural twig splits, no leaf blob silhouettes
for pts in [
[(14,37),(14,24),(9,16)],[(14,37),(5,28),(3,18)],[(22,31),(25,19),(29,13)],[(32,10),(25,7),(20,3)],[(38,20),(45,10),(46,3)],[(51,17),(45,9),(42,5)],
[(63,21),(62,10),(64,5)],[(73,9),(79,4)],[(83,20),(94,17),(100,10)],[(87,31),(97,34),(102,30)],[(91,47),(95,54),(103,57)],[(12,57),(4,65)],[(28,43),(36,38)],[(58,34),(68,29),(70,21)],[(78,44),(86,39),(88,36)]
]:
    line(d,pts,"#5b4c3b",2)
    line(d,[(x,y-1) for x,y in pts],"#947b5c",1)
# snow follows selected major branch top surfaces; irregular pale drifts, cool shaded sides
for pts in [[(8,33),(16,36),(24,47)],[(24,43),(28,44),(30,52)],[(31,62),(41,69),(45,71)],[(40,24),(46,31)],[(58,31),(64,22),(67,17)],[(76,39),(84,31),(88,29)],[(80,50),(90,46),(97,42)],[(12,55),(20,60),(29,59)],[(48,17),(51,11),(55,8)]]:
    line(d,[(x,y+1) for x,y in pts],"#abbfc3",3)
    line(d,pts,"#e9f0ea",2)
    for x,y in pts[::2]:rect(d,(max(1,x-1),max(1,y-1),min(102,x+2),y),"#faf8ef")
# snow drifts around roots, same footprint, no opaque background
for pts in [[(9,113),(13,107),(20,106),(27,108),(33,107),(39,110),(38,114),(31,118),(14,118)],[(64,112),(71,108),(82,109),(88,113),(90,116),(80,119),(67,118)]]:
    poly(d,pts,"#aebfc3")
    poly(d,[(x,y-1) for x,y in pts[:-1]],"#e8eeea")
for x,y in [(16,110),(23,109),(31,110),(72,111),(82,111)]:rect(d,(x,y,x+3,y),"#fff9ef")
# root crevices, remaining bark nicks
for x,y in [(40,102),(45,92),(48,81),(52,91),(55,104),(36,109),(46,108),(50,72)]:
    line(d,[(x,y),(x-1,y+2)],"#64523f")
save("peach_winter",im,"桃树落叶后裸枝、枝桠积雪与根部小雪簇",replaces=peach_path)

# Evergreen vegetation: seasonal recolor of original project assets, same alpha/geometry.
# Snow clusters are painted only onto existing foliage and branch top surfaces, preserving feet.
summer_green=[(0,(35,63,40)),(60,(34,72,40)),(100,(45,108,42)),(140,(65,142,48)),(180,(98,171,62)),(220,(157,199,87)),(255,(200,219,123))]
autumn_green=[(0,(45,70,39)),(60,(53,78,36)),(100,(77,106,38)),(140,(114,143,47)),(180,(166,172,58)),(220,(208,195,86)),(255,(235,218,126))]
winter_green=[(0,(35,62,51)),(60,(40,75,54)),(100,(50,101,66)),(140,(66,123,79)),(180,(92,151,100)),(220,(148,181,132)),(255,(194,210,164))]
families=[("forest_pine","v04_world/forest_pine.png"),("bamboo","world/bamboo.png"),("forest_bamboo","v04_world/forest_bamboo.png"),("forest_shrub","v04_world/forest_shrub.png")]
for name,path in families:
    src=load(path);w,h=src.size
    for season,stops in [("summer",summer_green),("autumn",autumn_green),("winter",winter_green)]:
        r=Random(533+len(name));im=src.copy();px=im.load()
        for y in range(h):
            for x in range(w):
                c=px[x,y]
                if foliage(c):px[x,y]=(*palette(c,stops),255)
        if season=="winter":
            d=ImageDraw.Draw(im)
            # Find exposed foliage top boundaries along upper part, with 1–4px snowcaps.
            # Layer the snow on the exact sprite alpha, so base collision and silhouette remain familiar.
            for y in range(1,int(h*.82)):
                if y%2==1:continue
                for x in range(2,w-3):
                    c=src.getpixel((x,y))
                    if not foliage(c):continue
                    above=src.getpixel((x,y-1));above2=src.getpixel((x,y-2)) if y>1 else (0,0,0,0)
                    # Existing dark inner crown boundaries also catch snow.
                    top=above[3]==0 or above2[3]==0 or (above[1]<c[1]-36 and c[1]>110)
                    if not top or r.random()>.36:continue
                    for ox in range(r.randint(2,5)):
                        for oy in range(r.choice([1,2,2,3])):
                            xx=x+ox;yy=y+oy
                            if xx>=w or yy>=h or not foliage(src.getpixel((xx,yy))):continue
                            col=("#f5f6ec" if oy==0 else "#dce9e4" if oy==1 else "#a9c1c2")
                            rect(d,(xx,yy,xx,yy),col)
            # root snow, branch/build foot remains consistent. Small snow accents inside lower alpha where original ground tuft existed.
            for _ in range(60 if h>60 else 18):
                x=r.randrange(2,w-3);y=r.randrange(max(1,h-10),h-1)
                if src.getpixel((x,y))[3]==255 and foliage(src.getpixel((x,y))):
                    rect(d,(x,y,x,y),r.choice(["#e4ede6","#b7cdcc","#f1f4ed"]))
        save(name+"_"+season,im,f"{name} {season} 季相，同尺寸原脚锚；冬季针叶积雪",replaces=path)

# Individual seasonal/weather particles. Alpha sprite sheets not needed: animation controlled via World position.
im=blank(12,12);d=ImageDraw.Draw(im)
poly(d,[(3,4),(5,2),(8,3),(10,6),(8,9),(5,10),(2,7)],"#d97392")
poly(d,[(4,4),(6,3),(8,4),(9,6),(7,8),(5,9),(3,7)],"#f6aec1")
line(d,[(5,4),(7,5),(7,7)],"#ffe1d8");rect(d,(4,6,5,7),"#e78caa")
save("spring_petal",im,"独立春日桃花瓣","center")
im=blank(12,12);d=ImageDraw.Draw(im)
poly(d,[(2,7),(3,4),(6,3),(9,1),(9,5),(10,7),(7,10),(4,9)],"#a76736")
poly(d,[(3,7),(4,4),(7,3),(8,2),(8,5),(9,7),(7,9),(4,8)],"#e6a34b")
poly(d,[(4,6),(5,5),(7,4),(8,4),(8,6),(6,8)],"#f1c66e")
line(d,[(3,9),(5,7),(7,5),(9,3)],"#a9773e")
save("autumn_leaf",im,"独立秋季暖金叶片","center")
im=blank(8,16);d=ImageDraw.Draw(im)
line(d,[(6,1),(4,8),(2,14)],(94,172,196,144),2)
line(d,[(6,1),(5,4),(4,8)],(187,230,228,200))
rect(d,(2,13,3,14),(105,190,211,174))
save("rain_drop",im,"轻透明斜雨丝","center")
im=blank(12,12);d=ImageDraw.Draw(im)
for p in [[(6,1),(6,11)],[(1,6),(11,6)],[(2,2),(10,10)],[(10,2),(2,10)]]:
    line(d,p,(210,235,232,187))
line(d,[(6,3),(6,9)],(248,249,239,255));line(d,[(3,6),(9,6)],(248,249,239,255))
rect(d,(5,5,7,7),(255,252,244,255))
for x,y in [(2,3),(9,3),(2,9),(9,9)]:rect(d,(x,y,x,y),(232,244,240,222))
save("snowflake",im,"独立雪花粒子","center")
# snow clusters: low-relief ground drifts, transparent large irregular shapes not baked terrain.
for k in range(4):
    im=blank(32,32);d=ImageDraw.Draw(im);r=Random(752+k)
    centers=[(8,10,r.randint(5,7),r.randint(3,5)),(23,19,r.randint(5,7),r.randint(3,5)),(13,26,r.randint(3,5),r.randint(2,4))]
    for cx,cy,rx,ry in centers:
        pts=[]
        for i in range(10):
            a=i*math.tau/10
            pts.append((max(0,min(31,cx+int(math.cos(a)*rx*r.uniform(.8,1.1)))),max(0,min(31,cy+int(math.sin(a)*ry*r.uniform(.8,1.15))))))
        poly(d,pts,"#afc6c7")
        poly(d,[(x,max(0,y-1)) for x,y in pts],"#e3ede6")
        for i in range(4):
            x=cx+r.randint(-rx//2,rx//2);y=cy+r.randint(-ry//2,0)
            rect(d,(x,y,min(31,x+2),y),"#fcfaf0")
    save("snow_patch" if k==0 else f"snow_patch_{k}",im,"独立透明地表小簇积雪","top-left")
# Festival banner: suspended rope with red, gold, jade flags and center medallion. No baked UI text.
im=blank(80,28);d=ImageDraw.Draw(im)
# sagging rope, with strong knot highlights
rope=[(0,1),(13,4),(27,6),(40,7),(53,6),(67,4),(79,1)]
line(d,rope,"#744a2d",2);line(d,[(x,y-1 if y>0 else y) for x,y in rope],"#d5a468")
for x,y,col,edge,lit in [(7,3,"#bf4437","#782e28","#e27855"),(20,5,"#d9a447","#8c6534","#f0cd75"),(33,6,"#548e7b","#315f56","#82b99d"),(47,6,"#bd4d3b","#82392d","#ec855d"),(60,5,"#d5a449","#91693a","#f0c873"),(73,3,"#4d8775","#315c52","#83b99e")]:
    poly(d,[(x-5,y+1),(x+5,y+1),(x+4,y+15),(x,y+11),(x-4,y+15)],edge)
    poly(d,[(x-4,y+2),(x+4,y+2),(x+3,y+12),(x,y+9),(x-3,y+12)],col)
    line(d,[(x-3,y+2),(x+3,y+2)],lit)
    poly(d,[(x,y+4),(x+2,y+6),(x,y+8),(x-2,y+6)],"#e5c37c")
    rect(d,(x-1,y,x+1,y+1),"#b78c54")
# center hanging red/gold round knot & silk tail; decorative motif distinctly festive
line(d,[(40,7),(40,10)],"#d5ac69",1)
ell(d,(35,10,45,20),"#a4382b");ell(d,(37,11,43,18),"#e7ac53")
poly(d,[(40,12),(42,15),(40,18),(38,15)],"#b84430")
line(d,[(39,19),(39,26)],"#c14b32",2);line(d,[(41,19),(42,26)],"#e37c4a")
save("festival_banner",im,"节庆彩旗串、铜金朱红结与下挂丝绳","top-center")
# Festive lantern brighter than normal household red: golden seam/ornamental diamond.
im=blank(20,32);d=ImageDraw.Draw(im)
line(d,[(10,0),(10,5)],"#805238",2);rect(d,(6,4,13,7),"#e3b94e")
poly(d,[(4,7),(15,7),(18,12),(18,20),(14,24),(5,24),(1,19),(1,12)],"#923326")
poly(d,[(5,8),(14,8),(16,12),(16,20),(13,22),(6,22),(3,19),(3,12)],"#df542c")
poly(d,[(7,8),(12,8),(13,12),(13,20),(11,22),(8,22),(6,19),(6,12)],"#ff9d43")
line(d,[(4,12),(4,19)],"#ffb64b");line(d,[(15,12),(15,19)],"#ae4329")
poly(d,[(10,10),(13,15),(10,21),(7,15)],"#ffe59a")
poly(d,[(10,12),(12,15),(10,18),(8,15)],"#c76232")
rect(d,(5,23,14,25),"#e1b34f")
rect(d,(8,26,11,31),"#b1392a");line(d,[(8,26),(8,30)],"#ee7445")
rect(d,(7,26,12,27),"#d7a64c")
save("festival_lantern",im,"节庆红灯笼，金色菱纹与朱红流苏")
(OUT/"manifest.json").write_text(json.dumps({"source":"原创既有项目像素素材的季相再创作（替换组明确标记），及 Python/Pillow 原创新天气/节庆素材。A.png仅为风格参考，不裁切/重采样/合成。","generation":"Python3 + Pillow; deterministic, native integer pixel art","tile_size":32,"sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
