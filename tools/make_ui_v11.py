"""Original ink-and-paper UI components, no third-party game art."""
from pathlib import Path
from PIL import Image,ImageDraw
BASE=Path(__file__).resolve().parent.parent/'assets'/'v11_ui'
BASE.mkdir(exist_ok=True,parents=True)
PAPER='#f6f0dc'; LIGHT='#fff9e9'; INK='#293d35'; JADE='#376c5e'; MIST='#94ac94'; RED='#a74334'; PINE='#1e4439'
def save(img,name):
    img.save(BASE/(name+'.png'))
def panel():
    img=Image.new('RGBA',(64,64),(0,0,0,0)); d=ImageDraw.Draw(img)
    # Narrow silk binding with chamfered paper corners, original ninepatch art.
    d.polygon([(4,0),(59,0),(63,4),(63,59),(59,63),(4,63),(0,59),(0,4)],fill=INK)
    d.polygon([(5,2),(58,2),(61,5),(61,58),(58,61),(5,61),(2,58),(2,5)],fill=JADE)
    d.rectangle((5,5,58,58),fill=PAPER)
    d.line((7,7,56,7),fill=LIGHT,width=1); d.line((7,56,56,56),fill='#c7c8af',width=1)
    d.line((3,10,3,53),fill=MIST,width=1);d.line((60,10,60,53),fill=MIST,width=1)
    # Cinnabar stitch in each corner, deliberately compact for small panels.
    for x,y in [(5,5),(56,5),(5,56),(56,56)]:
        d.rectangle((x,y,x+2,y+2),fill=RED)
    save(img,'paper_panel')
def slot(selected):
    img=Image.new('RGBA',(40,40),(0,0,0,0));d=ImageDraw.Draw(img)
    edge=RED if selected else PINE
    d.polygon([(3,0),(36,0),(39,3),(39,36),(36,39),(3,39),(0,36),(0,3)],fill=edge)
    d.rectangle((3,3,36,36),fill='#e7edce' if selected else '#b5c9b4')
    d.rectangle((5,5,34,34),fill=LIGHT if selected else '#e5e6d5')
    d.line((5,5,34,5),fill='#ffffff',width=1)
    d.line((5,34,34,34),fill='#809786',width=1)
    if selected:
        for x,y in [(3,3),(33,3),(3,33),(33,33)]:
            d.rectangle((x,y,x+3,y+3),fill=RED)
    save(img,'slot_selected' if selected else 'slot')
def seal():
    img=Image.new('RGBA',(24,24),(0,0,0,0));d=ImageDraw.Draw(img)
    d.polygon([(3,0),(20,0),(23,3),(23,20),(20,23),(3,23),(0,20),(0,3)],fill=RED)
    d.rectangle((3,3,20,20),outline=LIGHT,width=1)
    # stylized geometric seal marks, not text pretending to be calligraphy
    for points in [[(6,6),(10,6),(10,10),(6,10),(6,14),(10,14),(10,18)],[(14,6),(18,6),(18,18),(14,18),(14,12),(18,12)]]:
        d.line(points,fill=LIGHT,width=1)
    save(img,'seal')
panel();slot(False);slot(True);seal()
