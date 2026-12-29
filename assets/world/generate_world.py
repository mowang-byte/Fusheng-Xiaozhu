"""Original, deterministic pixel art for Fusheng V0.1. No external image sampled."""
from PIL import Image, ImageDraw
from pathlib import Path
from random import Random
import math, json
OUT=Path(__file__).resolve().parent
M={}
def canvas(w,h,bg=None):return Image.new("RGBA",(w,h),bg or (0,0,0,0))
def save(n,img,anchor="bottom-center",collision=None):
    img.save(OUT/f"{n}.png")
    M[n]={"file":f"{n}.png","size":[img.width,img.height],"anchor":anchor,"collision_hint":collision}
def poly(d,pts,c,outline=None):d.polygon(pts,fill=c,outline=outline)
def rect(d,xy,c):d.rectangle(xy,fill=c)
def line(d,xy,c,w=1):d.line(xy,fill=c,width=w)
def ellipse(d,xy,c,outline=None):d.ellipse(xy,fill=c,outline=outline)
def maskshade(img,rand,colors,spacing=1,amount=100,bbox=None):
    d=ImageDraw.Draw(img);x0,y0,x1,y1=bbox or (0,0,img.width-1,img.height-1)
    for _ in range(amount):
        x=rand.randint(x0,x1);y=rand.randint(y0,y1)
        if img.getpixel((x,y))[3]==255:
            c=rand.choice(colors); rect(d,(x,y,min(x+rand.randint(0,spacing),x1),y),c)
# Grass tiles use randomized clusters of differing size. No lines at tile boundaries.
green=["#6a9d36","#70a638","#77ad3d","#80b640","#93c64b","#a0cb50","#5b9535","#548934"]
for k in range(4):
    im=canvas(32,32,"#80b23e");d=ImageDraw.Draw(im);r=Random(800+k)
    for i in range(68):
        x=r.randrange(32);y=r.randrange(32);w=r.choice([2,3,4,5,6]);h=r.choice([1,2,3,4])
        col=r.choice(green);rect(d,(x,y,min(31,x+w),min(31,y+h)),col)
    for _ in range(22):
        x=r.randrange(2,30);y=r.randrange(4,32)
        line(d,[(x,y),(x,y-2),(x-1,y-3)],"#4b8a34")
        if r.random()<0.6:rect(d,(x+1,y-2,x+1,y-1),"#c0dd65")
    save(f"grass_{k}",im,"top-left")
# Sand: small ochre flecks, warm tan background, variation edges independent
for k in range(4):
    im=canvas(32,32,"#d5b177");d=ImageDraw.Draw(im);r=Random(601+k)
    for _ in range(45):
        x=r.randrange(32);y=r.randrange(32);w=r.randint(1,4)
        rect(d,(x,y,min(31,x+w),min(31,y+r.choice([0,0,1]))),r.choice(["#d9ba82","#cfa56b","#c7a26a","#dfc18c","#e3c58a","#bd9968"]))
    save(f"path_{k}",im,"top-left")
# Independent soft edge overlays sit atop path tile at boundary grass. Transparent toward path interior.
for name,rot in [("n",0),("e",270),("s",180),("w",90)]:
    im=canvas(32,32);d=ImageDraw.Draw(im);r=Random(997)
    poly(d,[(0,0),(31,0),(31,6),(27,4),(23,8),(20,5),(17,8),(14,6),(10,9),(6,5),(3,7),(0,5)],"#82b447")
    for x in range(0,31,2):
        y=r.randint(3,7)
        rect(d,(x,y,min(31,x+2),y+1),r.choice(["#70a03e","#91bf49","#b0d05b"]))
        if x%4==0:line(d,[(x,y),(x-1,max(0,y-3))],"#639334")
    im=im.rotate(rot,expand=False)
    save("path_edge_"+name,im,"top-left")
# River animated ripples, no edges around tiles.
for frame in range(4):
    im=canvas(32,32,"#3098a1");d=ImageDraw.Draw(im);r=Random(888)
    for _ in range(40):
        x=r.randrange(32);y=r.randrange(32);w=r.choice([3,4,5,7,9]);h=r.choice([0,1,2,3])
        rect(d,(x,y,min(31,x+w),min(31,y+h)),r.choice(["#287f92","#3296a4","#42a6b1","#49acb6","#309099","#52b3b8"]))
    for n,(x,y,w) in enumerate([(1,5,8),(19,12,5),(10,23,7),(26,28,5)]):
        y=(y+frame*2)%32
        line(d,[(x,y),(min(31,x+w),y)],"#68c5c4")
        if n%2==0:line(d,[(min(31,x+2),max(0,y-1)),(min(31,x+w-2),max(0,y-1))],"#9adecf")
        if n==1:rect(d,(x+1,(y+2)%32,x+2,(y+2)%32),"#81cfc9")
    save(f"water_{frame}",im,"top-left")
# Grass to water border, transparent water-side. Rocky bank shapes are irregular and seam-compatible.
for side in ("left","right"):
    im=canvas(32,32);d=ImageDraw.Draw(im);r=Random(9)
    pts=[(0,0),(19,0),(21,4),(15,9),(20,15),(17,20),(22,26),(19,31),(0,31)]
    poly(d,pts,"#536f3b")
    poly(d,[(0,0),(15,0),(16,5),(12,10),(15,15),(13,21),(19,26),(14,31),(0,31)],"#87b548")
    for y,x in [(1,16),(9,14),(18,16),(26,17)]:
        poly(d,[(x-4,y+4),(x-3,y),(x+3,y-1),(x+7,y+2),(x+7,y+6),(x+3,y+8),(x-3,y+7)],"#4c6259")
        poly(d,[(x-3,y+1),(x+2,y),(x+5,y+2),(x+5,y+4),(x+1,y+5),(x-4,y+4)],"#9b9d87")
        poly(d,[(x-2,y+1),(x+1,y),(x+3,y+1),(x+2,y+2),(x-2,y+2)],"#d6d3b5")
    for y in range(2,31,4):
        x=r.randrange(4,12);line(d,[(x,y),(x-1,y-2)],"#4f8935",2)
        line(d,[(x+2,y),(x+3,y-2)],"#b6d35b")
    if side=="right":im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    save(f"bank_{side}",im,"top-left")
# Field tiles: dirt perimeter, broken clods and raised furrows, wet version darkened.
for n,bg,soil,light,shade in [
    ("rough_soil","#9e6b45","#a87950","#b28457","#8b5d3f"),
    ("soil_dry","#70452f","#8e5a3e","#a47750","#563a29"),
    ("soil_wet","#4a4134","#66503c","#806043","#35342d")]:
    im=canvas(32,32,bg);d=ImageDraw.Draw(im);r=Random(45)
    if n!="rough_soil":
        rect(d,(1,1,30,30),soil)
        for row in [5,13,21,29]:
            line(d,[(2,row),(29,row)],shade,2);line(d,[(3,row-2),(28,row-2)],light)
    for _ in range(30):
        x=r.randrange(1,30);y=r.randrange(1,30)
        rect(d,(x,y,min(30,x+r.choice([1,2,3])),y),r.choice([soil,light,shade]))
    save(n,im,"top-left")
# Cabbage / sprouts / seed overlays. Ground-contact shadow is compact.
im=canvas(32,32);d=ImageDraw.Draw(im);ellipse(d,(9,25,24,28),"#4b6736")
for pts,c in [([(15,25),(5,22),(3,15),(7,8),(13,6),(17,11),(19,20)],"#254c2e"), ([(15,24),(6,20),(5,14),(9,9),(13,10),(15,18)],"#4d9639"),
([(18,26),(10,23),(7,16),(11,12),(17,14),(21,18),(24,12),(27,15),(29,23),(25,28)],"#326c34"),
([(18,25),(12,21),(10,15),(15,15),(21,22),(25,15),(27,20),(25,25)],"#72ad42"),
([(15,25),(12,20),(11,14),(13,7),(18,4),(22,7),(22,15),(20,24),(18,28)],"#c9d686"),
([(16,25),(15,20),(15,14),(17,9),(19,8),(20,13),(19,21),(18,27)],"#f2ebaf")]:
    poly(d,pts,c)
line(d,[(8,14),(10,18),(13,22)],"#a8cc66",2);line(d,[(26,18),(22,21),(20,24)],"#b9d478");line(d,[(13,8),(18,5),(22,7)],"#e5e6a7")
save("cabbage",im)
im=canvas(32,32);d=ImageDraw.Draw(im);ellipse(d,(8,25,24,29),"#5e7236");line(d,[(16,27),(15,16)],"#31552c",3);line(d,[(16,26),(16,16)],"#a7ce55")
poly(d,[(15,19),(9,18),(5,14),(6,9),(11,8),(16,14)],"#2b5c2e");poly(d,[(14,16),(9,16),(7,13),(8,10),(11,10),(15,14)],"#8ac44c")
poly(d,[(16,18),(17,12),(23,8),(27,9),(26,15),(20,18)],"#3e7634");poly(d,[(18,15),(20,11),(24,10),(25,12),(22,15)],"#b3d653");save("sapling",im)
im=canvas(32,32);d=ImageDraw.Draw(im);ellipse(d,(10,23,23,28),"#563926");ellipse(d,(13,24,18,27),"#ad7b3c","#593a23");ellipse(d,(18,21,23,25),"#c59651","#6a4c2c");rect(d,(19,21,20,22),"#e6b964");save("seed",im)
# Flower bunch -- green leaf silhouettes with individual petal clusters
im=canvas(32,32);d=ImageDraw.Draw(im);r=Random(123)
for x,y in [(5,25),(10,23),(15,25),(22,24),(27,27)]:
    poly(d,[(x-4,y),(x-6,y-6),(x-1,y-4),(x,y-10),(x+4,y-5),(x+6,y-6),(x+3,y)],"#3e763a");line(d,[(x,y),(x,y-5)],"#7daf40")
for x,y,col in [(6,14,"#f4de80"),(12,12,"#fff0cc"),(22,13,"#f5e2c0"),(26,20,"#ffe2dc"),(16,20,"#f3d46e"),(8,23,"#fff1c8")]:
    poly(d,[(x-1,y-3),(x+1,y-3),(x+1,y-1),(x+3,y-1),(x+3,y+1),(x+1,y+1),(x+1,y+3),(x-1,y+3),(x-1,y+1),(x-3,y+1),(x-3,y-1),(x-1,y-1)],col)
    rect(d,(x,y,x+1,y+1),"#d49b36")
save("flowers",im)
# Stone stepping patch
im=canvas(40,32);d=ImageDraw.Draw(im)
poly(d,[(2,22),(5,13),(12,7),(26,5),(35,11),(38,22),(31,28),(9,29)],"#555d55")
poly(d,[(5,18),(7,11),(15,6),(27,7),(34,12),(32,19),(25,23),(12,22)],"#aaa99a")
poly(d,[(7,13),(14,8),(24,8),(28,11),(22,16),(11,17)],"#c8c6ad")
poly(d,[(12,23),(25,23),(34,19),(37,21),(31,26),(10,27)],"#7b8179")
line(d,[(15,8),(19,11),(18,13)],"#96998b");save("rock",im,collision=[-14,-8,28,8])
# Peach tree: trunk bends and roots; branch structure before layered pixel-cluster crown.
im=canvas(104,120);d=ImageDraw.Draw(im);r=Random(41)
ellipse(d,(9,99,92,118),(55,76,38,85))
poly(d,[(34,114),(40,96),(43,77),(40,66),(26,52),(24,44),(39,56),(49,64),(58,45),(66,37),(71,41),(63,53),(55,76),(57,94),(65,113),(55,114),(49,104),(43,114)],"#432d25")
poly(d,[(39,109),(45,94),(47,77),(45,64),(52,67),(54,79),(51,96),(58,108),(52,109),(47,101),(44,112)],"#916043")
line(d,[(47,98),(49,85),(47,75)],"#c18a60",2)
line(d,[(47,79),(32,64),(23,50)],"#6d4632",5)
line(d,[(53,72),(65,53),(78,44)],"#5b382a",5)
line(d,[(51,67),(52,47),(45,32)],"#6d4632",4)
# Draw layered polygon lobes with angular silhouette. Each has deep rose shade, medium pink, light clusters.
lobes=[(20,48,17,13),(12,35,11,12),(24,21,15,15),(38,14,14,12),(56,12,16,12),(74,22,16,14),(89,37,13,13),(77,48,14,11),(59,43,13,11),(41,39,12,12),(32,56,14,10)]
for i,(cx,cy,rx,ry) in enumerate(lobes):
    pts=[(cx+int(math.cos(a*math.tau/12)*rx*r.uniform(.85,1.12)),cy+int(math.sin(a*math.tau/12)*ry*r.uniform(.8,1.08))) for a in range(12)]
    poly(d,pts,"#80364d")
    pts=[(cx+int(math.cos(a*math.tau/12)*(rx-2)),cy-2+int(math.sin(a*math.tau/12)*(ry-2))) for a in range(12)]
    poly(d,pts,r.choice(["#d75f87","#c95c83","#dd7295","#d06083"]))
    for j in range(46):
        x=cx+r.randrange(-rx+3,rx-2);y=cy+r.randrange(-ry+3,ry-2)
        if (x-cx)**2/(rx-2)**2+(y-cy)**2/(ry-2)**2>0.9:continue
        if not (0<=x<100 and 2<=y<95):continue
        w=r.choice([1,2,2,3,4]);h=r.choice([1,1,2,3]);c=r.choice(["#f492ad","#f6a9be","#eb819e","#ffd5d9","#ad4e70","#f1a0b7","#eb6d96","#ffe5df"])
        rect(d,(x,y,x+w,y+h),c)
    for j in range(7):
        x=cx+r.randrange(-rx//2,rx//2);y=cy+r.randrange(-ry//2,ry//2)-2
        if x<2 or y<2:continue
        rect(d,(x-1,y,x+1,y),"#ffe3df");rect(d,(x,y-1,x,y+1),"#fff0e3");rect(d,(x,y,x,y),"#ce6a85")
# Individual fringe blossom clusters break the large crown silhouette, with sparse shadow leaf bits.
for cx,cy,rx,ry in lobes:
    for j in range(11):
        angle=r.uniform(0,math.tau)
        x=round(cx+math.cos(angle)*(rx-1)); y=round(cy+math.sin(angle)*(ry-1))
        if not (2<x<101 and 2<y<75):continue
        c=r.choice(["#f0a2bd","#f5b5c7","#ffccda","#d57396","#eb8aa7"])
        poly(d,[(x-2,y),(x-1,y-2),(x+1,y-2),(x+2,y),(x+2,y+2),(x,y+3),(x-2,y+1)],c)
        rect(d,(x-1,y-1,x,y),"#ffd5d9")
# Dark branching seams and layered clusters on front-facing lower crown. Deliberately broken, not outline circles.
for pts in [[(12,47),(22,49),(29,55)],[(35,31),(44,37),(48,46)],[(59,24),(64,28),(69,34)],[(66,47),(75,45),(81,46)]]:
    line(d,pts,"#753b49",2)
for cx,cy in [(16,45),(30,48),(37,25),(51,18),(68,22),(83,42),(67,51),(38,58),(51,37),(28,21)]:
    for j in range(10):
        x=cx+r.randint(-5,5);y=cy+r.randint(-5,5)
        if not (3<=x<=100 and 3<=y<=77):continue
        c=r.choice(["#f7adbf","#ffb9c9","#f286a5","#d36188","#ffe0df"])
        rect(d,(x,y,x+2,y+1),c)
        if j%4==0:rect(d,(x,y-1,x,y),"#fff0e6")
# Bark nicks on visible trunk and roots.
for x,y in [(40,102),(45,92),(48,81),(52,91),(55,104),(36,109),(46,108),(50,72)]:
    line(d,[(x,y),(x-1,y+2)],"#754a34")
# petals under canopy lightly spaced around roots
for x,y in [(12,86),(22,100),(78,94),(68,109),(28,111),(7,112),(90,111)]:
    rect(d,(x,y,x+2,y+1),"#f5a4be");rect(d,(x+1,y-1,x+1,y),"#ffd9da")
save("peach_tree",im,collision=[-12,-17,24,14])
# Bamboo stands: 7 stalks, segmented green trunks; foliage leaves radiate instead of uniform circles.
im=canvas(96,112);d=ImageDraw.Draw(im);r=Random(15)
ellipse(d,(5,91,92,110),(44,70,37,78))
for x,h in [(17,81),(26,101),(36,94),(49,106),(58,82),(70,101),(81,87)]:
    base=r.randint(97,108);w=r.choice([5,6,7]);top=base-h
    poly(d,[(x-w//2,base-2),(x-w//2,top+2),(x-w//2+1,top),(x+w//2,top),(x+w//2,base-2),(x+1,base)],"#34552d")
    rect(d,(x-w//2+1,top+2,x+w//2-1,base-3),"#76a43d")
    rect(d,(x-w//2+1,top+2,x-w//2+2,base-3),"#a7c854")
    rect(d,(x+w//2-1,top+3,x+w//2-1,base-4),"#4b8338")
    for y in range(top+13,base,13):
        rect(d,(x-w//2,y,x+w//2,y+1),"#426536");line(d,[(x-w//2+1,y-1),(x+w//2-1,y-1)],"#b6c963")
    for y in [top+12,top+28,top+46]:
        s=r.choice([-1,1]);bx=x+s*r.randint(10,19);by=y-6
        line(d,[(x,y),(bx,by)],"#345f32",1)
        for j in range(3):
            a=bx+s*r.randint(0,7);b=by+j*5
            poly(d,[(bx,by),(a+s*r.randint(7,11),b-4),(a+s*10,b-2),(bx+1,by+3)],r.choice(["#427f37","#6d9d3d","#a0c347","#83b944"]))
# Layer short lanceolate leaf clusters at nodes. Deep foliage under bright new growth.
for cx,cy in [(13,30),(31,24),(42,35),(55,27),(64,41),(82,33),(29,50),(77,61),(47,55)]:
    for j in range(13):
        ang=r.uniform(-math.pi,math.pi)
        ln=r.choice([8,10,12,15,17]); dx=int(math.cos(ang)*ln);dy=int(math.sin(ang)*ln)
        px=-int(math.sin(ang)*2);py=int(math.cos(ang)*2)
        col=r.choice(["#3f7334","#4d8a35","#659c36","#87ad3d","#a1c34b","#66993c"])
        poly(d,[(cx,cy),(cx+dx//2+px,cy+dy//2+py),(cx+dx,cy+dy),(cx+dx//2-px,cy+dy//2-py)],col)
        if j%3==0:line(d,[(cx,cy),(cx+dx,cy+dy)],"#c3d760")
# Top crowns with sparse fronds
for cx,cy in [(23,15),(40,5),(61,13),(76,21),(15,33)]:
    for j in range(7):
        a=(j-3)*0.46;dx=int(math.sin(a)*r.randrange(8,23));dy=int(math.cos(a)*r.randrange(9,21))
        poly(d,[(cx,cy),(cx+dx//2-2,cy+dy//2),(cx+dx,cy+dy),(cx+dx//2+2,cy+dy//2-1)],r.choice(["#51943b","#7cad40","#a6c74a","#427735"]))
save("bamboo",im,collision=[-28,-13,56,12])
# Well: masonry base, concentric stone rim, blue water, beam and hanging rope
im=canvas(64,72);d=ImageDraw.Draw(im)
ellipse(d,(2,54,63,71),(59,66,46,110))
poly(d,[(6,36),(11,31),(54,31),(59,37),(59,61),(54,67),(10,67),(5,62)],"#424944")
poly(d,[(8,42),(13,46),(52,46),(57,42),(57,60),(52,64),(11,64),(8,60)],"#8b8f83")
for y in [48,56]:
    line(d,[(8,y),(16,y+2),(48,y+2),(57,y)],"#545955",2)
for x in [16,32,47]:
    line(d,[(x,46),(x,53)],"#535755",2);line(d,[(x-7,55),(x-7,63)],"#535755",2)
ellipse(d,(5,28,59,49),"#535a54")
ellipse(d,(7,28,57,45),"#bbbdb0")
ellipse(d,(15,31,50,42),"#3c5c63")
ellipse(d,(18,33,47,41),"#337e8d");line(d,[(24,35),(41,35)],"#71bbba",1)
for x,y in [(12,31),(20,29),(32,28),(44,29),(53,32),(55,37),(48,43),(36,45),(23,44),(11,41)]:
    line(d,[(x,y),(x+(1 if x<32 else -1),y+3)],"#767c71")
# Wooden uprights behind and beam
for x in [9,52]:
    rect(d,(x-2,5,x+4,39),"#503c29");rect(d,(x-1,6,x+2,37),"#a6713f");rect(d,(x-1,6,x,37),"#d8a15c")
rect(d,(5,4,60,12),"#4a3224");rect(d,(7,5,58,9),"#b1814b");line(d,[(7,5),(58,5)],"#e3b476",1)
line(d,[(32,8),(32,34)],"#b99a5c",2);line(d,[(32,8),(34,12),(32,14),(34,17)],"#dbc38a")
# bucket at rim
ellipse(d,(26,26,42,33),"#4b3325");ellipse(d,(27,27,41,31),"#74543a");poly(d,[(27,29),(41,29),(39,39),(29,39)],"#a07240","#583b28");line(d,[(29,32),(40,32)],"#e0b16a");line(d,[(30,35),(39,35)],"#513d30",2)
save("well",im,collision=[-27,-31,54,28])
# Bridge: horizontal crossing, arched deck, support rails. Horizontal end x & full arch footprint.
im=canvas(128,64);d=ImageDraw.Draw(im)
# deck underbody and shape
poly(d,[(1,32),(29,19),(60,14),(91,18),(127,30),(127,50),(96,39),(63,34),(33,39),(1,52)],"#573d2d")
poly(d,[(2,30),(30,17),(60,11),(90,16),(126,28),(126,42),(92,31),(63,26),(33,31),(2,44)],"#bc8952","#65442c")
for x in range(3,127,6):
    t=x/127; y=round(30-18*math.sin(math.pi*t));bottom=round(43-17*math.sin(math.pi*t))
    line(d,[(x,y),(x,bottom)],"#775134",1)
    line(d,[(x+1,y+1),(x+1,bottom-1)],"#d5af72",1)
    if x%3==0:line(d,[(x+3,y+4),(x+3,y+7)],"#a37041")
# side beams
for off in [0,15]:
    pts=[(1,28+off),(30,15+off),(60,10+off),(91,14+off),(127,26+off)]
    line(d,pts,"#5b3b27",4);line(d,[(x,y-1) for x,y in pts],"#986238",2)
for x in [2,18,39,63,87,109,125]:
    t=x/127;y=round(28-18*math.sin(math.pi*t))
    for off in (0,15):
        rect(d,(x-2,y+off-11,x+2,y+off+3),"#533526");rect(d,(x-1,y+off-10,x+1,y+off+1),"#c08a4c");rect(d,(x-1,y+off-10,x+1,y+off-8),"#e5b577")
# rails with curved pixel lines above posts
for off in [0,15]:
    pts=[(1,17+off),(30,4+off),(60,0+off),(91,4+off),(127,15+off)]
    line(d,pts,"#4d3325",4);line(d,[(x,y) for x,y in pts],"#b78248",2)
save("bridge",im,collision=None)
# Crate: rustic square sale box, visible opening and panels
im=canvas(40,40);d=ImageDraw.Draw(im)
ellipse(d,(2,29,38,39),(55,62,39,90))
poly(d,[(2,11),(8,5),(31,5),(38,11),(37,34),(31,38),(7,38),(2,32)],"#563b28")
poly(d,[(4,13),(9,8),(30,8),(35,13),(34,32),(29,35),(8,35),(4,31)],"#ab7542")
poly(d,[(5,11),(10,6),(30,6),(36,11),(31,16),(8,16)],"#d5a76a","#6f4b2e")
poly(d,[(10,10),(29,10),(31,12),(28,14),(11,14),(8,12)],"#4b3728")
for x in [9,15,22,29]:line(d,[(x,17),(x,34)],"#75502f");line(d,[(x+1,17),(x+1,34)],"#d6a062")
rect(d,(5,17,34,20),"#c28b48");rect(d,(5,31,34,34),"#684731")
for x in [8,31]:rect(d,(x,18,x+1,19),"#443c30");rect(d,(x,32,x+1,33),"#d29955")
save("crate",im,collision=[-16,-17,32,17])
# Wooden barrel
im=canvas(32,40);d=ImageDraw.Draw(im);ellipse(d,(2,29,30,39),(55,60,44,95))
poly(d,[(5,8),(26,8),(29,16),(28,30),(24,36),(7,36),(3,30),(3,16)],"#543a29")
poly(d,[(7,11),(24,11),(26,17),(25,30),(22,34),(9,34),(6,30),(5,17)],"#af7846")
for x in [9,15,21]:line(d,[(x,12),(x-1,33)],"#795337");line(d,[(x+1,13),(x,32)],"#d1a162")
for y in [17,29]:rect(d,(4,y,27,y+2),"#6b6659");rect(d,(5,y,26,y),"#a6a08b")
ellipse(d,(4,5,28,15),"#583d29");ellipse(d,(6,6,26,13),"#dfa86a");ellipse(d,(9,8,23,12),"#554431")
save("barrel",im,collision=[-12,-14,24,14])
# Earthenware jar orange cloth top with rope tied
im=canvas(32,40);d=ImageDraw.Draw(im);ellipse(d,(1,28,31,39),(49,56,43,90))
poly(d,[(8,10),(24,10),(28,14),(30,21),(28,31),(24,36),(8,36),(3,29),(2,21),(4,15)],"#533b2d")
poly(d,[(9,12),(23,12),(26,16),(28,22),(26,31),(22,34),(9,34),(5,28),(4,21),(6,15)],"#9d593b")
poly(d,[(8,16),(13,13),(15,15),(14,29),(12,33),(9,31),(7,26)],"#c98552")
ellipse(d,(5,5,27,15),"#70412c");poly(d,[(5,6),(9,2),(22,2),(27,5),(29,11),(22,12),(24,17),(19,14),(16,16),(12,13),(7,17),(8,12),(3,11)],"#b94e3a","#703129")
rect(d,(9,6,22,8),"#e87a4b");line(d,[(5,12),(27,12)],"#e1b46c",2)
save("jar",im,collision=[-11,-15,22,15])
# Log, broken twig: wood grain, rings at cut end
im=canvas(60,40);d=ImageDraw.Draw(im)
ellipse(d,(3,25,57,39),(50,68,43,85))
poly(d,[(4,19),(12,9),(22,9),(52,19),(57,26),(52,34),(40,35),(10,27)],"#513b2c")
poly(d,[(12,12),(22,12),(51,21),(53,26),(42,31),(14,23)],"#976442")
line(d,[(15,14),(43,22),(49,24)],"#cc9560",3);line(d,[(15,20),(37,26)],"#6d4c32",2)
poly(d,[(31,16),(29,8),(33,4),(38,3),(38,8),(36,10),(38,18)],"#5d402d")
poly(d,[(32,9),(33,5),(37,5),(35,9),(36,16),(33,15)],"#bd8651")
ellipse(d,(3,13,20,29),"#573d29");ellipse(d,(5,14,18,27),"#c79761");ellipse(d,(8,17,15,24),"#ab7447");ellipse(d,(9,18,14,23),"#ddb27b");rect(d,(11,20,12,22),"#93613d")
save("deadwood",im,collision=[-24,-10,48,10])
# Fence wooden rails; segment anchors align with placement
def post(d,x,y,h):
    rect(d,(x-3,y-h,x+3,y),"#5f3b27");rect(d,(x-2,y-h+1,x+1,y-1),"#b78146")
    rect(d,(x-2,y-h+1,x+1,y-h+3),"#e2b77a");line(d,[(x+2,y-h+2),(x+2,y-1)],"#73472a")
im=canvas(64,28);d=ImageDraw.Draw(im)
for y in [10,18]:
    rect(d,(1,y,62,y+4),"#67472c");rect(d,(2,y,61,y+1),"#c49454")
for x in [3,30,60]:post(d,x,26,24)
save("fence_h",im)
im=canvas(24,64);d=ImageDraw.Draw(im)
for x in [5,13]:
    rect(d,(x,4,x+3,58),"#6c492c");line(d,[(x,5),(x,58)],"#c99c5d")
for y in [15,36,62]:post(d,12,y,14)
save("fence_v",im)
# Lantern as hanging object separate from house geometry
im=canvas(20,32);d=ImageDraw.Draw(im)
line(d,[(10,0),(10,5)],"#705239",2);rect(d,(6,4,13,7),"#d1a64e")
poly(d,[(4,7),(15,7),(18,12),(18,20),(14,24),(5,24),(1,19),(1,12)],"#8a3426")
poly(d,[(5,8),(14,8),(16,12),(16,20),(13,22),(6,22),(3,19),(3,12)],"#dc5a2b")
poly(d,[(7,8),(12,8),(13,12),(13,20),(11,22),(8,22),(6,19),(6,12)],"#f28a39")
line(d,[(4,12),(4,19)],"#f2a548");line(d,[(15,12),(15,19)],"#a23d25")
rect(d,(5,23,14,25),"#c88d39");rect(d,(8,26,11,31),"#b73c29");line(d,[(8,26),(8,31)],"#e16f37")
save("lantern",im)
# House in straight-on, slightly raised view: deep eaves, dozens of roof tiles, white plaster.
im=canvas(192,160);d=ImageDraw.Draw(im);r=Random(88)
ellipse(d,(4,126,187,159),(53,76,39,83))
# foundation and steps
poly(d,[(9,130),(177,130),(187,140),(181,150),(12,150),(4,141)],"#55594e")
rect(d,(11,132,179,140),"#a7a89b")
for i in range(0,168,16):line(d,[(12+i,132),(12+i,140)],"#7d8174")
rect(d,(71,140,119,146),"#c4c4b5");rect(d,(68,146,122,151),"#8a8f88");line(d,[(69,146),(121,146)],"#d6d2bd")
# main walls and side partition
poly(d,[(16,59),(176,59),(176,133),(13,133),(13,69)],"#5e4934")
rect(d,(18,65,171,128),"#e6d7b8")
rect(d,(20,69,169,74),"#c4b296")
rect(d,(19,119,169,127),"#b8a994")
# plaster chips
for _ in range(150):
    x=r.randint(18,169);y=r.randint(75,124)
    c=r.choice(["#f1e1c3","#ddceb4","#eaddc0","#d4c1a7","#d6c3a6","#f4e5c9"])
    rect(d,(x,y,min(170,x+r.randint(1,5)),y+r.choice([0,0,1])),c)
# Aged dapple along wall bottom and edge under eaves; blocky hand-painted plaster shadows.
for x in range(18,171,7):
    y=r.randint(117,124)
    rect(d,(x,y,min(170,x+r.randint(2,6)),min(127,y+2)),r.choice(["#b9af9a","#c1b39c","#ccbca4"]))
for x in [20,57,124,166]:
    for y in range(77,118,6):
        rect(d,(x,y,x+2,y+3),"#cebca1")
# framing beams
for x in [13,62,122,171]:
    rect(d,(x,60,x+5,133),"#5c3927");rect(d,(x+1,61,x+3,131),"#946443");rect(d,(x+1,61,x+1,132),"#c39061")
rect(d,(14,63,177,68),"#6c432d");rect(d,(16,63,174,64),"#a77445")
# windows with lattice and recessed dark openings
for x in [26,139]:
    rect(d,(x-2,80,x+24,115),"#543a2b");rect(d,(x,82,x+22,113),"#b68453")
    rect(d,(x+2,84,x+20,111),"#4c3e31")
    for i in [4,10,16]:
        rect(d,(x+i,84,x+i+1,111),"#9d6b42")
    for y in [89,96,103]:
        rect(d,(x+2,y,x+20,y+1),"#ad7847")
    line(d,[(x,82),(x+22,82)],"#cf9c65")
    rect(d,(x-3,114,x+25,116),"#755139")
# entrance opening with visible wood flooring, table silhouette and hinged door
rect(d,(68,76,120,134),"#47352a")
rect(d,(74,81,114,132),"#2b271f")
rect(d,(75,82,113,87),"#483927")
rect(d,(76,104,112,132),"#98764e")
for y in range(108,132,5):line(d,[(76,y),(112,y)],"#735a40")
for x in range(77,113,7):line(d,[(x,106),(x,131)],"#ad8b59")
rect(d,(78,98,96,102),"#bd834b");rect(d,(80,102,82,117),"#725031");rect(d,(92,102,94,114),"#725031")
ellipse(d,(83,90,91,98),"#9b742f");line(d,[(87,88),(87,91)],"#d7c58d")
rect(d,(104,81,116,131),"#885d38");rect(d,(105,82,114,129),"#bd8751")
for y in [84,93,104,119]:line(d,[(105,y),(114,y)],"#925f35")
rect(d,(106,108,108,110),"#dfb857")
# front roof: horizontal ridge, sloped clay tile courses; eaves protrude
poly(d,[(10,9),(174,9),(191,58),(190,64),(1,64),(0,58)],"#343943")
poly(d,[(15,9),(170,9),(187,55),(185,59),(5,59),(3,55)],"#555761")
# tile rows rectangles staggered, slopes slightly flaring; draw each row in perspective
for row in range(10):
    y=9+row*5;left=max(3,15-row*2);right=min(188,170+row*2)
    for x in range(left-4,right,8):
        off=(row%2)*3; xx=x+off
        if xx<left or xx+7>right:continue
        col=r.choice(["#4a4c58","#545664","#656875","#454952","#60616d","#5e616b"])
        poly(d,[(xx,y),(xx+6,y),(xx+7,y+4),(xx+1,y+5)],col,"#30333c")
        line(d,[(xx+1,y+1),(xx+5,y+1)],"#898a91")
        line(d,[(xx+1,y+2),(xx+1,y+3)],"#71727d")
        line(d,[(xx+2,y+4),(xx+6,y+4)],"#30343c")
        if r.random()<.55: rect(d,(xx+2,y+2,xx+3,y+3),r.choice(["#73757b","#7a7b81","#51545e","#62616b"]))
    line(d,[(left,y+4),(right,y+4)],"#333641")
# ridge cap with curved end blocks
rect(d,(12,6,174,10),"#343942")
for x in range(14,174,8):
    rect(d,(x,5,x+6,8),"#747780");line(d,[(x,5),(x+6,5)],"#96989a")
poly(d,[(4,7),(12,7),(13,12),(8,13),(3,11)],"#444952");poly(d,[(172,6),(179,5),(182,8),(177,12),(171,12)],"#444952")
# exposed rafters and carved eave tips
rect(d,(0,59,191,65),"#2c3038");rect(d,(3,65,188,69),"#4f3629")
rect(d,(8,69,183,71),"#a07445")
rect(d,(15,72,176,73),"#674633")
for x in range(5,188,9):
    rect(d,(x,61,x+5,64),"#50525e");rect(d,(x+1,61,x+4,61),"#86858a")
    rect(d,(x,65,x+4,70),"#8d603e")
    rect(d,(x+1,65,x+3,66),"#d5a06a")
# attached red lanterns (independent asset also available for night overlay)
l=Image.open(OUT/"lantern.png")
im.alpha_composite(l,(49,67));im.alpha_composite(l,(118,67))
# bright wood pillars under roof
d=ImageDraw.Draw(im)
line(d,[(67,70),(67,130)],"#c28e58",2);line(d,[(122,70),(122,130)],"#bc8958",2)
save("house",im,collision=[-82,-42,164,36])

# Furniture and yard accents: wood stool, shelf, hay mat.
im=canvas(32,32);d=ImageDraw.Draw(im)
ellipse(d,(3,25,29,31),(56,64,39,80))
for x in [7,22]:rect(d,(x,12,x+3,26),"#62402b");rect(d,(x+1,12,x+2,24),"#a36d42")
poly(d,[(3,10),(10,4),(23,4),(29,10),(26,15),(6,15)],"#a6733d","#59402c")
poly(d,[(5,10),(11,5),(22,5),(27,10),(25,12),(7,12)],"#d6a56a")
line(d,[(10,6),(12,12)],"#895d36");line(d,[(19,6),(20,12)],"#895d36");save("stool",im)
im=canvas(40,56);d=ImageDraw.Draw(im)
for x in [5,32]:
    rect(d,(x,3,x+4,53),"#633d26");rect(d,(x+1,4,x+2,51),"#b98642")
for y in [10,29]:
    ellipse(d,(2,y,37,y+14),"#754c2b");ellipse(d,(4,y,35,y+10),"#cba258");ellipse(d,(7,y+2,32,y+8),"#e0bd70")
    for x in range(8,31,5):line(d,[(x,y+3),(x+3,y+7)],"#ae8645")
line(d,[(8,4),(33,4)],"#c99b5b",2);save("shelf",im)
# Optional warm lantern glow, transparent alpha (not terrain baked)
im=canvas(48,48);d=ImageDraw.Draw(im)
for rr in range(23,0,-1):
    a=int((1-rr/24)**2*125)
    ellipse(d,(24-rr,24-rr,24+rr,24+rr),(255,177,63,a))
save("lantern_glow",im,"center")
# scattered petals overlay, used for decoration
im=canvas(32,32);d=ImageDraw.Draw(im)
for x,y in [(6,11),(13,24),(24,5),(23,19),(5,28)]:
    rect(d,(x,y,x+2,y+1),"#ed9eb9");rect(d,(x+1,y-1,x+1,y),"#ffd5d9")
save("petals",im,"top-left")
# Compact decorative stone path
im=canvas(32,32);d=ImageDraw.Draw(im)
for x,y,w in [(2,5,13),(15,11,15),(6,20,16)]:
    poly(d,[(x,y+3),(x+3,y),(x+w-3,y),(x+w,y+3),(x+w-1,y+7),(x+3,y+8),(x,y+6)],"#6f786b")
    poly(d,[(x+1,y+3),(x+3,y+1),(x+w-3,y+1),(x+w-1,y+3),(x+w-2,y+5),(x+2,y+6)],"#aeb0a0")
    line(d,[(x+3,y+1),(x+w-3,y+1)],"#d2d0b9")
save("stepping_stones",im,"top-left")
(OUT/"manifest.json").write_text(json.dumps({"origin":"Original procedural pixel artwork generated for Fusheng; no reference image reused or sampled.","tile_size":32,"anchor_convention":"pixel bottom-center unless top-left specified","sprites":M},ensure_ascii=False,indent=2),encoding="utf-8")
