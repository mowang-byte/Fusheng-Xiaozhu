"""Original deterministic hand-placed pixel art, based solely on our V1.0 assets."""
from pathlib import Path
from PIL import Image,ImageDraw
from random import Random
import math,json
P=Path(__file__).resolve().parent; A=P.parent; S=P/'source'; M={}
def source(n):return Image.open(S/(n+'.png')).convert('RGBA')
def cv(size):return Image.new('RGBA',size)
def save(n,im,where=A/'world',anchor='bottom-center'):
    im.save(where/(n+'.png'));M[str((where/(n+'.png')).relative_to(A))]={'size':list(im.size),'anchor':anchor,'alpha':list(im.getchannel('A').getextrema()),'origin':'V1.1 original pixel painting, V1.0 source snapshots where relevant'}
def p(d,pts,c,o=None):d.polygon(pts,fill=c,outline=o)
def l(d,pts,c,w=1):d.line(pts,fill=c,width=w)
def rect(d,b,c): d.rectangle(b,fill=c)
def el(d,b,c,o=None):d.ellipse(b,fill=c,outline=o)
def rgb(c):return tuple(bytes.fromhex(c.strip('#')))
# House: asymmetrical stepped roof pitch, actual projecting gable with wall
# side and shadow. Retain building body and exact bounding size and foundation.
im=source('house');d=ImageDraw.Draw(im);r=Random(3958)
# add lower stone foundation and individual masonry courses in existing base
for y,off in [(132,0),(138,6),(145,2)]:
    for x in range(13+off,177,15):
        if 67<x<121 and y>138: continue
        rect(d,(x,y,min(178,x+13),y+4),r.choice(['#868b80','#92998c','#a4a99a','#b1b4a2']))
        l(d,[(x+1,y),(min(177,x+11),y)],'#c7c8b3')
        l(d,[(x,y+4),(min(178,x+13),y+4)],'#5e665e')
# plane on right side of right panel, keeps existing footprint
p(d,[(166,73),(177,68),(177,129),(166,133)],'#bdb19c','#625244')
l(d,[(168,77),(168,128)],'#a49a85',2)
# Add recessed dark trim and grain to existing wood, no new collision
for x in [14,63,122,171]:
    for y in range(78,128,8):
        rect(d,(x+1,y,x+1,y+3),'#c98a5c')
        rect(d,(x+3,y+4,x+3,y+6),'#765039')
# Plaster is cooler and mostly cream, sunlit on left, shadow on right
for y in range(75,128):
    for x in range(18,167):
        R,G,B,a=im.getpixel((x,y))
        if a==255 and R>185 and G>165 and B>125 and R-G<35 and G-B<45:
            t=(x/192)*.08+(y-75)/54*.08
            im.putpixel((x,y),(round(R*(1-t)+234*t),round(G*(1-t)+230*t),round(B*(1-t)+214*t),a))
# remove current roof from y<60, redraw within 192x160, with asymmetrical
# roof ridge across front slope and tiled side slope. Left eave projects.
for y in range(61):
    for x in range(192): im.putpixel((x,y),(0,0,0,0))
d=ImageDraw.Draw(im)
# right roof section is receding gabled wing, left main plane sunlit
p(d,[(111,16),(146,3),(179,19),(190,52),(174,62),(118,53)],'#303b43')
p(d,[(146,6),(175,20),(187,50),(174,56),(145,32)],'#48525a')
# side wing tiles as diagonal clipped texture
mask=cv(im.size);md=ImageDraw.Draw(mask);p(md,[(146,6),(175,20),(187,50),(174,56),(145,32)],'white')
wing=cv(im.size);wd=ImageDraw.Draw(wing)
for y in range(7,60,6):
    for x in range(139,193,7):
        p(wd,[(x,y),(x+5,y+2),(x+7,y+7),(x+2,y+5)],r.choice(['#59646b','#626c70','#4b575e','#737b7b']),'#303a41')
        l(wd,[(x+1,y+1),(x+4,y+2)],'#899090')
im.paste(wing,(0,0),mask.getchannel('A'));d=ImageDraw.Draw(im)
p(d,[(7,5),(134,5),(170,55),(166,64),(0,64),(0,53)],'#25323d')
p(d,[(11,9),(132,9),(166,53),(162,58),(3,58)],'#58636e')
# ceramic rows and channels fan down toward eave in perspective, each tile
# polygon has individually colored highlight, face, and dark curved end
for row in range(8):
    y=9+row*6; ax=11-row; bx=132+row*4
    nx=11-row-1; nb=132+(row+1)*4
    for col in range(21):
        x=round(ax+(bx-ax)*col/21); x2=round(ax+(bx-ax)*(col+1)/21)-1
        xx=round(nx+(nb-nx)*col/21); xx2=round(nx+(nb-nx)*(col+1)/21)-1
        c=r.choice(['#657078','#737b81','#626b74','#55616b','#788184'])
        p(d,[(x,y),(x2,y),(xx2,y+5),(xx,y+5)],c)
        l(d,[(x,y),(x2,y)],'#939a9a')
        l(d,[(x+1,y+1),(xx+1,y+3)],'#858f91')
        l(d,[(x2,y+1),(xx2,y+4)],'#3b4651')
        l(d,[(xx,y+5),(xx2,y+5)],'#303b43')
        if (row+col)%5==0:rect(d,(xx+2,y+2,xx+3,y+3),'#627374')
# curved tile tips and timber eaves, ridge embossed
for x in range(3,166,8):
    p(d,[(x,56),(x+6,56),(x+7,60),(x+4,62),(x+1,61)],'#46515b','#2e3941')
    l(d,[(x+1,57),(x+5,57)],'#929a98')
    rect(d,(x+1,63,x+5,66),'#83583f')
    l(d,[(x+1,63),(x+4,63)],'#b58a64')
l(d,[(6,6),(133,6)],'#303b43',5)
for x in range(9,133,8):
    rect(d,(x,3,x+6,6),'#737d83');l(d,[(x,3),(x+5,3)],'#aaa99d')
p(d,[(2,8),(7,2),(14,4),(11,9),(6,11)],'#65727a','#303b43')
p(d,[(129,4),(137,2),(140,7),(134,11),(130,10)],'#68747b','#303b43')
# projecting right gable corner with small white fascia
p(d,[(165,50),(190,50),(188,57),(170,65),(165,63)],'#3c342b')
l(d,[(170,59),(187,53)],'#a57950',2)
save('house',im)
# Stone and wood items: layered planar highlights and broken material edges.
im=source('well');d=ImageDraw.Draw(im);r=Random(88)
for y in [48,56]:
    for x in range(9,57,15):
        if x>51:continue
        l(d,[(x+1,y+1),(x+10,y+2)],'#aab09e')
        l(d,[(x+2,y+5),(x+10,y+5)],'#646d64')
for x in (10,53):
    for y in range(10,35,5):rect(d,(x,y,x,y+2),'#e2b77b')
for x,y in [(11,32),(21,29),(33,28),(45,30),(53,34),(13,43),(26,46),(44,44)]:
    l(d,[(x,y),(x+3,y+1)],'#e0ddc8')
    l(d,[(x+1,y+1),(x+2,y+2)],'#929b8c')
save('well',im)
im=source('bridge');d=ImageDraw.Draw(im)
for x in range(5,125,6):
    y=round(30-18*math.sin(math.pi*x/127))
    l(d,[(x+2,y+3),(x+2,y+9)],'#e3b77b')
    if x%4==1:l(d,[(x+3,y+5),(x+4,y+8)],'#946039')
    rect(d,(x+1,y+9,x+2,y+9),'#594334')
# actual riveted rail cap highlight
for x in (3,18,39,63,87,109,124):
    y=round(28-18*math.sin(math.pi*x/127))
    for off in (0,15):
        rect(d,(x-1,y+off-10,x+1,y+off-9),'#f0c589')
        rect(d,(x,y+off-6,x,y+off-5),'#503b2d')
save('bridge',im)
# Rock richer angular weathered facets, irregular moss islands
im=cv((40,32));d=ImageDraw.Draw(im)
el(d,(1,23,39,31),(45,64,43,85))
p(d,[(2,22),(5,12),(13,6),(26,4),(35,11),(39,22),(31,29),(9,29)],'#455650')
p(d,[(5,13),(13,7),(26,5),(35,12),(29,19),(15,20),(6,18)],'#b4b6a8')
p(d,[(6,12),(14,8),(23,7),(26,10),(18,14),(10,15)],'#d2d2b8')
p(d,[(28,8),(34,12),(32,16),(25,17),(19,14)],'#a0a594')
p(d,[(5,18),(15,20),(29,19),(35,15),(38,22),(32,27),(17,28),(8,25)],'#747e75')
p(d,[(14,20),(22,19),(20,25),(16,27),(9,24)],'#8c9690')
p(d,[(24,20),(31,20),(34,25),(28,27),(24,25)],'#535e5c')
for pts,c in [([(9,8),(15,6),(18,7),(16,9),(11,11),(8,10)],'#6b8b45'), ([(5,21),(10,20),(13,22),(11,24),(7,24)],'#76994f')]:p(d,pts,c)
l(d,[(14,8),(17,7),(19,8)],'#aac36b')
save('rock',im)
# Independent vegetation with more deeply overlapping blossoms rather than
# flat pink noise; branch-shaded crown and individual flower stars.
im=source('peach_tree');d=ImageDraw.Draw(im);r=Random(41)
for x,y,w in [(40,36,2),(38,41,2),(34,45,2),(26,48,2),(48,47,3),(52,52,3),(63,42,2),(68,38,2),(77,39,2),(46,29,2)]:
    if im.getpixel((x,y))[3]==255:l(d,[(x,y),(x+3,y+3)],'#6e4147',w)
for cy,cx in [(20,28),(19,46),(17,66),(32,78),(35,23),(47,34),(40,58),(48,80),(53,51)]:
    for j in range(6):
        x=cx+r.randrange(-7,8);y=cy+r.randrange(-5,6)
        if not(2<=x<102 and 2<=y<77) or im.getpixel((x,y))[3]<255:continue
        c=r.choice(['#fae1dc','#ffd3da','#eba3b7','#f6b8ce'])
        p(d,[(x,y-2),(x+1,y-1),(x+3,y-1),(x+2,y+1),(x+1,y+2),(x,y+1),(x-2,y+2),(x-2,y),(x-1,y-1)],c)
        rect(d,(x,y,x,y),'#b96278')
save('peach_tree',im)
# Bamboo frond clusters with controlled light/dark depth, retain exact base.
im=source('bamboo');d=ImageDraw.Draw(im);r=Random(54)
for cx,cy in [(16,23),(36,28),(56,33),(75,39),(31,51),(65,55)]:
    for j in range(5):
        a=r.uniform(0,math.tau);dx=round(math.cos(a)*r.randint(7,14));dy=round(math.sin(a)*r.randint(4,11))
        p(d,[(cx,cy),(cx+dx//2-1,cy+dy//2-2),(cx+dx,cy+dy),(cx+dx//2+2,cy+dy//2+1)],r.choice(['#487b3b','#79a247','#b0c864','#619344']))
        if j%3==0:l(d,[(cx,cy),(cx+dx-1,cy+dy)],'#97bb59')
save('bamboo',im)
# Crop shapes from ground cover distinguish cabbage and seedlings by more
# raised translucent midribs and leaf veins, still independent.
im=source('cabbage');d=ImageDraw.Draw(im)
for points,c in [([(11,11),(13,15),(14,21)],'#d6df8d'), ([(8,13),(9,17),(12,20)],'#a9ce69'), ([(18,8),(18,15),(17,21),(18,26)],'#fff4c7'), ([(22,16),(21,20),(20,23)],'#d8e8a0'), ([(26,18),(24,22)],'#9ac65b')]:l(d,points,c)
save('cabbage',im)
im=source('sapling');d=ImageDraw.Draw(im);l(d,[(8,11),(12,13),(15,16)],'#c2e389');l(d,[(24,11),(20,14),(18,16)],'#d7ed9d');save('sapling',im)
# flower patch has green leaf foundations, brighter individual blooms
im=source('flowers');d=ImageDraw.Draw(im)
for x,y in [(6,14),(12,12),(22,13),(26,20),(16,20),(8,23)]:
    rect(d,(x,y-2,x+1,y-1),'#fff8e0');rect(d,(x,y,x,y),'#e6a93b')
    l(d,[(x,y+4),(x+2,y+6)],'#9ebd53')
save('flowers',im)
# Sharpen wood grain/bands and handle bevels on existing props.
for n,cols in [('crate',[8,15,22,29]),('barrel',[9,15,21]),('jar',[12,19])]:
    im=source(n);d=ImageDraw.Draw(im);r=Random(152)
    for x in cols:
        for y in range(17,min(im.height-5,31),4):
            R,G,B,a=im.getpixel((x,y))
            if a==255 and R>G>B: l(d,[(x,y),(x,y+1)],'#dbac72' if n!='jar' else '#ad7960')
    save(n,im)
# Tile design: organically interlocking clusters, deliberately not high
# contrast random pixel noise. Fine midtones add volume without hiding actor.
for k in range(4):
    r=Random(988+k);im=Image.new('RGBA',(32,32),'#7faf45');d=ImageDraw.Draw(im)
    for i in range(19):
        x,y=r.randrange(-3,32),r.randrange(-3,32);w,h=r.randrange(5,12),r.randrange(3,8)
        p(d,[(x,y+2),(x+2,y),(x+w-2,y),(x+w,y+2),(x+w-1,y+h),(x+2,y+h),(x,y+h-2)],r.choice(['#83b348','#88b84b','#75a541','#90bf51','#7eac46']))
    for i in range(11):
        x,y=r.randrange(2,30),r.randrange(3,31)
        l(d,[(x-1,y-3),(x,y-1),(x,y)],'#62933b')
        l(d,[(x+1,y-1),(x+2,y-3)],'#a4cc59')
        if i%4==0:rect(d,(x,y+1,x+2,y+1),'#6b9b3d')
    save('grass_'+str(k),im,anchor='top-left')
    # sandy path with subtle warm pebbles, compact surface and irregular flecks
    im=Image.new('RGBA',(32,32),'#d5b37b');d=ImageDraw.Draw(im)
    for i in range(32):
        x,y=r.randrange(32),r.randrange(32);w=r.randrange(1,6)
        rect(d,(x,y,x+w,y+r.choice([0,0,1])),r.choice(['#dfc18a','#cba76d','#d0ad76','#e3c58b','#c7a16d']))
    for i in range(4):
        x,y=r.randrange(2,30),r.randrange(2,30)
        rect(d,(x,y,x+1,y),'#be9967');rect(d,(x,y-1,x+1,y-1),'#e6c68b')
    save('path_'+str(k),im,anchor='top-left')
# water: alternating broad translucent color areas with flowing curved
# bands, tiny sparkles and ripples that advance in phase.
for k in range(4):
    r=Random(478);im=Image.new('RGBA',(32,32),'#328f98');d=ImageDraw.Draw(im)
    for i in range(23):
        x,y=r.randrange(32),r.randrange(32);w,h=r.randrange(4,12),r.randrange(1,4)
        p(d,[(x,y),(x+w-2,y),(x+w,y+1),(x+w-2,y+h),(x+1,y+h),(x-1,y+1)],r.choice(['#3d9ba0','#429da5','#2d838f','#4aa7ab','#36929a']))
    for i,(x,y,w) in enumerate([(2,3,9),(20,12,7),(7,22,8),(24,28,6)]):
        y=(y+2*k)%32
        l(d,[(x,y),(x+2,y-1),(x+w-2,y-1),(x+w,y)],'#76c5c5')
        l(d,[(x+2,y-2),(x+w-3,y-2)],'#a1ded0')
        if i%2==0:l(d,[(x+2,y+1),(x+w-2,y+1)],'#58b6b9')
    save('water_'+str(k),im,anchor='top-left')
# Wind frames: shear rows on native pixel grid, amplitudes ≤2px, feet
# remain pixel-identical. Variant 0 is exactly static art. No overall bob.
for n,h,cut in [('peach_tree',120,78),('bamboo',112,91),('forest_pine',132,100)]:
    base=Image.open((A/'world'/f'{n}.png') if n!='forest_pine' else (S/'forest_pine.png')).convert('RGBA')
    for k in range(4):
        im=cv(base.size)
        for y in range(h):
            shift=round(math.sin(k*math.tau/4)*2.7*max(0,1-y/cut))
            im.paste(base.crop((0,y,base.width,y+1)),(shift,y))
        save(n+'_wind_'+str(k),im,P)
# Repaint original actor sheet with independent silhouette motion, retaining
# fixed grid, direction rows and action columns, no new collision geometry.
# Feet are recrafted as distinct poses in each direction; upper body has
# shoulder thrust, scarf and wrist action. Original frame art retained for face.
for name,cols,rows,sz in [('player',9,4,64),('cat',6,2,32),('chicken',4,2,32)]:
    original=source(name);sheet=cv(original.size)
    for row in range(rows):
        for col in range(cols):
            fr=original.crop((col*sz,row*sz,(col+1)*sz,(row+1)*sz))
            if name=='player':
                walk=2<=col<=5; use=col>=6
                if walk:
                    # erase old legs below robe hem and replant different stride;
                    # this preserves y59 contact while making swing foot visible.
                    for yy in range(54,60):
                        for xx in range(15,51):fr.putpixel((xx,yy),(0,0,0,0))
                    d=ImageDraw.Draw(fr);el(d,(16,55,48,61),(46,39,35,63))
                    step=[-1,0,1,0][col-2]
                    if row in (1,2):
                        a,b=(19,36) if step else (25,32)
                        if row==2:a,b=63-b-9,63-a-9
                    else:a,b=(20,36) if row==0 else (22,34)
                    for j,x in enumerate((a,b)):
                        lifted=4 if ((j==0 and step==-1) or (j==1 and step==1)) else 0
                        if step==0 and j==(col==5):lifted=2
                        dy=59-lifted
                        p(d,[(x,52),(x+8,52),(x+9,dy-4),(x+11,dy-2),(x+10,dy),(x,dy),(x-1,dy-2)],'#27212a')
                        p(d,[(x+1,53),(x+6,53),(x+7,dy-4),(x+9,dy-2),(x+8,dy-1),(x+1,dy-1)],'#765343')
                        l(d,[(x+1,dy-4),(x+6,dy-4)],'#c18e64')
                    # torso garment pleat and strap highlights
                d=ImageDraw.Draw(fr)
                if row==0:
                    l(d,[(26,46),(25,50)],'#8ed0b6');l(d,[(36,47),(35,51)],'#216168')
                elif row==3:l(d,[(28,47),(27,51)],'#62aaa0')
                # tool swing direction and pull phases visibly change hand/head
                if use and col==8:
                    # dust glints only near impact, not inherited in idle/walk
                    for x,y in ([(9,50),(5,53),(13,57)] if row in (0,1) else [(53,50),(57,54),(48,57)]):
                        rect(d,(x,y,x+1,y),'#dcc09b')
            elif name=='cat':
                # Visible tail and bob already animate; add stripes and whiskers
                d=ImageDraw.Draw(fr)
                if row==0:l(d,[(22,20),(25,19)],'#fff0d2')
                else:l(d,[(9,20),(6,19)],'#fff0d2')
            elif name=='chicken':
                d=ImageDraw.Draw(fr)
                if row==0:l(d,[(10,19),(14,20),(16,20)],'#d9c5a2')
                else:l(d,[(21,19),(17,20),(15,20)],'#d9c5a2')
            sheet.paste(fr,(col*sz,row*sz))
    save(name,sheet,A/'actors','frame foot (32,59)' if name=='player' else 'frame foot (16,29)')
# Rocky mountain waterfall, distinct animated sheets. Four frames share
# boulders, moss and anchor; moving vertical bands and splash arcs only.
for k in range(4):
    im=cv((96,96));d=ImageDraw.Draw(im);r=Random(247)
    el(d,(2,72,94,94),(35,72,58,80))
    p(d,[(1,78),(5,36),(17,17),(34,15),(41,6),(63,7),(78,17),(90,39),(95,76),(80,89),(16,90)],'#394f4b')
    for x,y,w,h in [(4,44,25,34),(8,27,26,31),(24,14,20,23),(58,11,20,32),(72,23,20,32),(70,51,24,31),(5,66,29,18),(75,72,18,16)]:
        p(d,[(x,y+h-4),(x+2,y+7),(x+w//3,y),(x+w-4,y+3),(x+w,y+h//2),(x+w-3,y+h),(x+5,y+h)],'#65766d','#394f4b')
        p(d,[(x+3,y+8),(x+w//3,y+1),(x+w-5,y+4),(x+w-7,y+13),(x+5,y+15)],'#a2aa98')
        p(d,[(x+6,y+14),(x+w-7,y+13),(x+w-2,y+h-5),(x+5,y+h-3)],'#78887b')
        p(d,[(x+2,y+7),(x+w//3,y),(x+w//2,y+2),(x+w//2,y+5),(x+4,y+9)],'#70934e')
        l(d,[(x+5,y+4),(x+w//3,y+2),(x+w//2,y+3)],'#aec267')
    p(d,[(35,15),(49,12),(64,17),(63,31),(69,69),(78,81),(57,91),(34,89),(19,80),(34,62)],'#2b7d88')
    p(d,[(38,16),(48,14),(61,18),(59,34),(63,66),(71,78),(60,85),(33,85),(26,78),(38,62)],'#53b7bd')
    for x in range(37,63,4):
        top=18+(x%3)+k*3;end=70-(x%5)
        l(d,[(x,top),(x-1,top+12),(x+1,end-8),(x+3,end)],r.choice(['#80d3ce','#adf0db','#389ba7']),2)
        for y in range(top+4,64,17):l(d,[(x,y),(x,y+7)],'#beefdd')
    for i in range(12):
        x=24+r.randrange(48);y=75+(r.randrange(12)+k*2)%12
        l(d,[(x,y),(x+3,y)],r.choice(['#bce8d5','#d6f3df','#80d6cc']))
    save('waterfall_'+str(k),im,P)
# Ruin: fallen gray masonry, cracked arch and moss against grass.
im=cv((96,76));d=ImageDraw.Draw(im);r=Random(201)
el(d,(4,58,93,75),(52,69,45,86))
for x,y,w,h in [(5,57,32,12),(59,55,29,15),(36,61,22,11),(3,31,19,37),(73,30,19,38)]:
    p(d,[(x,y+4),(x+w-4,y),(x+w,y+6),(x+w-2,y+h),(x+2,y+h)],'#727d73','#48584f')
    p(d,[(x+2,y+4),(x+w-4,y+1),(x+w-2,y+5),(x+3,y+8)],'#afb4a4')
    l(d,[(x+3,y+8),(x+w-3,y+8)],'#59675d')
# freestanding broken arch
p(d,[(16,62),(16,24),(25,11),(42,3),(60,6),(73,18),(79,30),(73,62),(61,62),(62,31),(57,22),(48,18),(36,19),(29,30),(29,62)],'#53645c')
p(d,[(19,61),(19,25),(28,13),(42,6),(58,8),(70,20),(75,31),(70,60),(64,60),(65,31),(58,19),(48,15),(36,16),(26,29),(26,60)],'#9da89b')
for x,y,dx,dy in [(20,27,8,4),(20,41,7,0),(20,53,7,0),(29,15,6,8),(42,7,1,10),(57,9,-3,9),(69,21,-8,6),(65,34,10,2),(64,47,8,3)]:
    l(d,[(x,y),(x+dx,y+dy)],'#637269',2);l(d,[(x,y-1),(x+dx,y+dy-1)],'#bdc2aa')
for x,y in [(18,9),(24,13),(37,8),(51,5),(66,18),(9,54),(26,63),(77,60),(66,48)]:
    p(d,[(x-4,y+4),(x-2,y),(x+4,y),(x+6,y+3),(x+2,y+6)],r.choice(['#648648','#86a355','#4d7040']))
    rect(d,(x,y+1,x+2,y+2),'#acc46d')
save('mossy_ruin',im,P)
# Quiet lookout: plank deck, stone supports and railing with corner posts.
im=cv((80,56));d=ImageDraw.Draw(im)
el(d,(4,36,77,55),(45,65,44,80))
p(d,[(6,28),(25,19),(65,19),(77,28),(73,49),(12,49)],'#5a4838')
p(d,[(6,28),(25,17),(65,17),(77,27),(61,40),(18,40)],'#b58a55','#664b35')
for x in range(15,69,7):
    l(d,[(x,27),(x+6,38)],'#775635');l(d,[(x+2,27),(x+8,37)],'#d3ad71')
for x,y in [(8,27),(25,19),(65,19),(75,27)]:
    rect(d,(x-2,y-18,x+2,y+4),'#61432e');rect(d,(x-1,y-17,x,y+2),'#d4a16a');rect(d,(x-1,y-18,x+1,y-17),'#f0cf95')
l(d,[(8,12),(25,3),(65,3),(75,12)],'#6e4a31',4);l(d,[(8,11),(25,2),(65,2),(75,11)],'#d0a26a',2)
l(d,[(8,20),(25,11),(65,11),(75,20)],'#987047',2)
save('rustic_viewpoint',im,P)
# Market canopy with a striped faded cloth roof, suspended tassels and wares.
im=cv((96,88));d=ImageDraw.Draw(im);r=Random(5)
el(d,(3,71,92,87),(55,61,41,95))
for x in (10,84):rect(d,(x-3,20,x+3,80),'#59412f');rect(d,(x-1,22,x+1,78),'#bf8d57')
p(d,[(9,45),(87,45),(90,52),(90,74),(6,74),(6,52)],'#63472f')
p(d,[(10,48),(85,48),(87,53),(84,59),(9,59),(7,53)],'#c69c62')
for x in range(12,86,10):rect(d,(x,59,x+7,71),'#99673b');l(d,[(x,59),(x,70)],'#deb279')
for x,y,c in [(17,47,'#a0b85c'),(31,47,'#e7b46b'),(44,47,'#b76c47'),(59,47,'#d8c790'),(73,47,'#859c4d')]:
    el(d,(x-5,y-8,x+5,y+1),'#5d5038');el(d,(x-4,y-8,x+4,y-1),c);rect(d,(x-2,y-7,x+1,y-6),'#f1dfaa')
p(d,[(5,3),(90,3),(95,27),(91,35),(5,35),(0,27)],'#583d32')
for i in range(8):
    x=5+i*10.7;x2=5+(i+1)*10.7
    c='#ad5545' if i%2==0 else '#e5c996';hi='#cc7761' if i%2==0 else '#f2dcae'
    p(d,[(round(x),5),(round(x2),5),(round(x2+(i-4)*0.6),26),(round(x+(i-4)*0.6),26)],c)
    l(d,[(round(x)+1,6),(round(x+(i-4)*0.6)+1,24)],hi,2)
for i in range(0,95,10):
    p(d,[(i,26),(i+9,26),(i+9,31),(i+6,34),(i+2,33),(i,30)],'#bd7052' if i//10%2==0 else '#d9b982')
    l(d,[(i+1,31),(i+5,33),(i+8,31)],'#82513c')
save('market_canopy',im,P)
# Reed bank plant and meadow stones.
im=cv((40,44));d=ImageDraw.Draw(im);r=Random(17)
el(d,(3,36,37,43),(56,74,44,95))
for x,h in [(9,24),(14,35),(19,29),(24,40),(30,29),(34,21)]:
    y=40-h
    l(d,[(x,40),(x-1,y+3)],'#466b3c',2)
    p(d,[(x,39),(x-7,25),(x-5,24),(x-1,30)],'#88ac55')
    p(d,[(x,38),(x+8,25),(x+6,24),(x+2,30)],'#6c9948')
    if h>25:rect(d,(x-2,y,x,y+8),'#9c7051');rect(d,(x-1,y,x,y+5),'#cb9e6b')
save('reed_water',im,P)
im=cv((48,36));d=ImageDraw.Draw(im)
for x,y,w,h in [(2,18,23,16),(23,11,24,20),(12,23,15,12)]:
    p(d,[(x,y+h-3),(x+3,y+5),(x+w//2,y),(x+w-3,y+4),(x+w-1,y+h-4),(x+w-5,y+h),(x+5,y+h)],'#53645b')
    p(d,[(x+4,y+5),(x+w//2,y+1),(x+w-4,y+5),(x+w-7,y+10),(x+7,y+11)],'#aeb4a4')
    p(d,[(x+5,y+7),(x+w//2,y+1),(x+w//2+2,y+4),(x+w//2-2,y+8)],'#d0d0b8')
    l(d,[(x+4,y+h-3),(x+w-5,y+h-3)],'#779c53',2)
save('meadow_rocks',im,P)
# Home progression: physically visible missing roof ceramic, broken shutters,
# patched boards, weeds; repairs restore shutters/roof before final whole home.
for n,damage in [('house_ruined',True),('house_repaired',False)]:
    im=Image.open(A/'world/house.png').convert('RGBA');d=ImageDraw.Draw(im);r=Random(78)
    if damage:
        # missing chunks remain structurally readable, show broken rafters
        for x,y,w,h in [(25,18,20,16),(89,30,17,15),(129,9,13,12),(149,43,16,13)]:
            p(d,[(x,y+2),(x+4,y),(x+w-5,y+2),(x+w,y+6),(x+w-3,y+h),(x+7,y+h-2),(x,y+h-4)],'#423c34')
            for xx in range(x+3,x+w-3,5):
                l(d,[(xx,y+2),(xx-1,y+h-2)],'#8b664a',2)
            l(d,[(x,y+2),(x+4,y),(x+w-5,y+2)],'#a8ada3')
        # uneven broken wooden window panes, torn shutters, nailed planks
        p(d,[(24,84),(44,84),(42,92),(34,105),(31,94),(24,108)],'#3c332a')
        p(d,[(24,86),(43,90),(43,96),(24,92)],'#896647','#503d2d')
        l(d,[(25,87),(42,91)],'#b3946b')
        p(d,[(140,87),(160,94),(158,100),(139,93)],'#936d4c','#503d2d')
        # partially boarded entrance and cracked plaster
        p(d,[(70,79),(104,83),(105,91),(70,86)],'#99734d','#4e392c')
        l(d,[(72,80),(103,84)],'#c5a579')
        p(d,[(74,110),(110,104),(111,111),(74,117)],'#8d6647','#4b392e')
        for pts in [[(54,79),(52,86),(55,92),(52,99)],[(128,95),(132,103),(129,109),(131,117)],[(19,106),(23,113),(22,119)]]:l(d,pts,'#9a8c72')
        for x in [17,25,45,147,162,177]:
            for j in range(4):
                dx=r.randrange(-4,5);h=r.randrange(5,14);y=145-r.randrange(4)
                l(d,[(x+dx,y),(x+dx-2,y-h)],'#4e743a',2)
                l(d,[(x+dx,y-1),(x+dx+3,y-h+2)],'#9ab45d')
        # extinguished lantern patches, subdued rusty red lantern surfaces
        for xx in [55,123]:
            for yy in range(76,95):
                for x in range(xx,xx+11):
                    R,G,B,a=im.getpixel((x,yy))
                    if a==255 and R>G*1.45:
                        im.putpixel((x,yy),(round(R*.64),round(G*.75),round(B*.75),a))
    else:
        # visibly repaired stage: some temporary replacement slate panels
        for x,y,w in [(29,20,18),(99,32,15),(149,44,15)]:
            p(d,[(x,y),(x+w,y),(x+w+2,y+4),(x+2,y+4)],'#89928d','#4d5b5b')
            l(d,[(x+1,y),(x+w-1,y)],'#adb7ac')
        # newly fitted wooden shutters but rough finish
        for x in [26,139]:
            rect(d,(x,82,x+3,111),'#aa8154');rect(d,(x+19,82,x+22,111),'#8d633d')
    save(n,im,P)
# Intermediate improved house: repaired floor and walls, one lighter slate
# patch still visible, new solid door trim, flowers at the stone foundation.
im=Image.open(A/'world/house.png').convert('RGBA');d=ImageDraw.Draw(im)
p(d,[(29,20),(47,20),(49,24),(31,24)],'#89928d','#4d5b5b')
l(d,[(30,20),(46,20)],'#adb7ac')
for x in [20,160]:
    p(d,[(x,137),(x+13,137),(x+12,148),(x+2,148)],'#a8754b','#604732')
    rect(d,(x+1,137,x+12,139),'#cda06c')
    for j in range(4):
        xx=x+3+j*2;y=137-(j%2)*4
        l(d,[(xx,138),(xx,y-4)],'#5c863e')
        el(d,(xx-1,y-5,xx+2,y-2),'#e9cf83')
save('house_improved',im,P)
# Optional real-action-specific sheets. Same grid and foot anchor as player.
# Prepare actual axe swing and watering can tilt, not recolored hoe heads.
base=Image.open(A/'actors/player.png').convert('RGBA')
for n in ['player_axe','player_watering']:
    sheet=base.copy()
    for row in range(4):
        for phase in range(3):
            fr=base.crop((0,row*64,64,(row+1)*64)).copy();d=ImageDraw.Draw(fr)
            mirrored=row==2
            if n=='player_axe':
                pairs=[((41,43),(14,50)),((42,31),(52,11)),((42,42),(10,51))]
                if row in (1,2):pairs=[((39,40),(14,49)),((40,29),(7,13)),((40,43),(6,51))]
                if row==3:pairs=[((40,43),(53,29)),((40,31),(54,10)),((40,43),(56,37))]
                a,b=pairs[phase]
                if mirrored:a=(63-a[0],a[1]);b=(63-b[0],b[1])
                l(d,[a,b],'#2f2427',5);l(d,[a,b],'#97623e',3)
                l(d,[(a[0],a[1]-1),(b[0],b[1]-1)],'#e5ac70')
                x,y=b
                p(d,[(x-4,y-3),(x+2,y-5),(x+5,y-3),(x+4,y+2),(x+1,y+6),(x-3,y+5)],'#36434a','#2b2628')
                p(d,[(x+1,y-4),(x+5,y-3),(x+7,y+1),(x+4,y+7),(x+1,y+5)],'#84999a','#2d4248')
                l(d,[(x+5,y-2),(x+6,y+1),(x+4,y+6)],'#cbd5cc')
            else:
                # Blue-green pottery watering can, tipped only at pour phase
                x,y=(13,39) if row==1 else (39,38)
                if row==2:x=42
                if row==3:x=39;y=30
                dy=(0,-4,1)[phase];y+=dy
                sign=-1 if row in (0,1) else 1
                # handle, reservoir, spout
                el(d,(x+2,y-5,x+11,y+4),'#34555b');el(d,(x+4,y-3,x+9,y+2),'#d6c191')
                p(d,[(x,y),(x+11,y),(x+14,y+4),(x+12,y+12),(x+2,y+13),(x-1,y+9)],'#28515a','#28343d')
                p(d,[(x+1,y+1),(x+10,y+1),(x+12,y+5),(x+10,y+11),(x+2,y+11),(x,y+8)],'#479b9c')
                l(d,[(x+2,y+2),(x+1,y+8),(x+3,y+10)],'#a0d8ca',2)
                sx=x if sign<0 else x+13;sy=y+4
                ex=sx+sign*8;ey=sy+(-4 if phase==0 else 5 if phase==1 else 0)
                l(d,[(sx,sy+2),(ex,ey)],'#263e48',4);l(d,[(sx,sy+1),(ex,ey)],'#78bfc2',2)
                l(d,[(ex,ey-2),(ex,ey+2)],'#435c61',3)
                if phase==1:
                    for i in range(4):
                        xx=ex+sign*(i*2); yy=ey+3+i*2
                        if 1<xx<62 and yy<61: l(d,[(xx,yy),(xx+sign,yy+2)],'#a9e4df')
            sheet.paste(fr,((6+phase)*64,row*64))
    save(n,sheet,A/'actors','frame foot (32,59)')
# Final restoration reward: ornate lintel, fuller planters and gold rim
# lanterns. Draw AFTER the three intermediate images so early states retain
# the plain work-in-progress front.
im=Image.open(A/'world/house.png').convert('RGBA');d=ImageDraw.Draw(im)
for x in [18,157]:
    p(d,[(x,135),(x+16,135),(x+14,149),(x+2,149)],'#915c3e','#4e392c')
    rect(d,(x+1,135,x+15,137),'#d5a16b')
    l(d,[(x+2,146),(x+14,146)],'#ac7850')
    for j in range(5):
        xx=x+3+j*2;y=135-j%3*3
        l(d,[(xx,137),(xx,y-5)],'#4f783c',2)
        p(d,[(xx,y-6),(xx-3,y-7),(xx-2,y-9),(xx,y-8),(xx+2,y-9),(xx+3,y-6),(xx+1,y-5)],'#eec8a0')
        rect(d,(xx,y-7,xx,y-7),'#c57c5e')
rect(d,(77,71,112,76),'#49362b')
rect(d,(79,72,110,75),'#a87848')
for x in range(82,109,7):
    p(d,[(x,72),(x+2,73),(x,75),(x-2,73)],'#d7b879')
for x in [55,124]:
    l(d,[(x,77),(x+7,77)],'#edb76c');l(d,[(x,91),(x+7,91)],'#c39357')
save('house',im)
(P/'manifest.json').write_text(json.dumps({'origin':'Original V1.1 refinement of project-original art; no external sampled image','assets':M},ensure_ascii=False,indent=2))
