"""Original game art and sound. The running game uses the baked PNG and WAV files."""
from array import array
from math import sin, exp, pi
from pathlib import Path
import random
import sys
import wave
from PIL import Image, ImageDraw

OUT=Path(__file__).resolve().parents[1]/"assets"

def make_plates():
    img=Image.new("RGB",(100,220))
    for i in range(2):
        plate=Image.new("RGB",(100,110),"#18282c" if not i else "#262b2d")
        d=ImageDraw.Draw(plate);rand=random.Random(i+26)
        for y in range(110):
            d.line((0,y,99,y),fill=(18+y//9,34+y//8,39+y//8) if not i else (38+y//6,36+y//9,35+y//11))
        for k in range(120):
            x,y=rand.randrange(100),rand.randrange(110);d.point((x,y),fill="#475253")
        d.rectangle((3,8,96,95),outline="#586560");d.rectangle((7,12,92,89),fill="#283637",outline="#9c9273")
        if i==0:
            d.rectangle((12,20,87,51),fill="#152322",outline="#6b8978")
            for k in range(31):
                x=17+k*2;h=int(2+5*abs(sin(k*1.7))*abs(sin(k*.24)));d.line((x,35-h,x,35+h),fill="#82c6a7")
            d.rounded_rectangle((13,58,43,78),radius=5,fill="#161b1d",outline="#929a89")
            for k in range(6):d.line((17,63+k*2,39,63+k*2),fill="#485756")
            d.line([(42,70),(49,80),(54,79),(58,67),(65,62)],fill="#a79c76",width=2)
            d.rectangle((65,57,83,76),fill="#c4b68d");d.text((67,60),"04",fill="#333d3c")
        else:
            for x in (18,43,68):
                d.rectangle((x,19,x+13,59),fill="#1e292b",outline="#7c8a83")
                for y in range(25,55,4):d.line((x-2,y+3,x+15,y-2),fill="#bb8258",width=2)
                d.line((x+6,60,x+6,67),fill="#e6bb6b",width=2)
            d.line([(24,67),(24,73),(52,73),(52,83),(77,83),(77,68)],fill="#b29d6a",width=2)
            d.line((14,17,85,17),fill="#d1b18b")
        for x in (5,93):
            for y in (10,93):d.point((x,y),fill="#d0caa9")
        img.paste(plate,(0,i*110))
    img.save(OUT/"transmission_plates.png")

def make_shell():
    atlas=Image.new("RGBA",(64*4,72*4))
    for pose in range(4): # uncoiling, armoured, staggered, collapsing
      for frame in range(4):
        a=Image.new("RGBA",(64,72));d=ImageDraw.Draw(a)
        crouch=(1,0,7,13)[pose]+(0,1,0,-1)[frame];cy=32+crouch
        extent=(10+frame*3,22,16,20-frame*4)[pose];metal="#757f77";edge="#313b3d";paper="#c5c2a1";glow=("#e39578","#e3ad82","#74c6c6","#8cad9a")[pose]
        for sign in (-1,1):
            def pt(x,y):return (32+sign*x,y)
            d.line([pt(4,cy+20),pt(14,62),pt(20,65)],fill=edge,width=4)
            d.line([pt(4,cy+19),pt(15,60),pt(20,62)],fill=metal,width=2)
            for j in range(3):
                h=cy-18+j*5
                d.line([pt(6,cy+6+j*2),pt(extent-2,h+3),pt(extent+j+1,h-5+j)],fill="#222a2c",width=4)
                d.line([pt(6,cy+6+j*2),pt(extent-2,h+3),pt(extent+j+1,h-5+j)],fill=metal,width=2)
            d.polygon([pt(3,cy+5),pt(extent+4,cy-9),pt(extent-1,cy+4),pt(10,cy+14)],fill=edge)
            d.polygon([pt(5,cy+4),pt(extent+2,cy-9),pt(extent-3,cy+2),pt(10,cy+11)],fill=paper)
            for j in range(3):
                d.line([pt(8,cy+11+j*2),pt(19+j*2,cy+14+j*2),pt(24+j,cy+7)],fill=metal)
        d.polygon([(25,cy-2),(38,cy-2),(41,cy+15),(34,cy+25),(28,cy+23),(24,cy+14)],fill=edge)
        d.polygon([(28,cy-12),(36,cy-12),(39,cy-7),(36,cy+3),(29,cy+3),(25,cy-4)],fill=paper)
        d.rectangle((28,cy-5,35,cy-3),fill="#263034");d.point((34,cy-4),fill=glow)
        for j in range(3): d.line((29-j,cy+8+j*3,35+j,cy+8+j*3),fill=glow,width=2)
        if pose==3:d.line((31,cy-8,36,cy-1), fill=edge,width=2)
        atlas.paste(a,(frame*64,pose*72))
    atlas.save(OUT/"voss_carrier_shell.png")

def audio(name,length,fn):
    rate=22050
    samples=array("h",(round(32767*max(-.94,min(.94,fn(i/rate)))) for i in range(round(rate*length))))
    if sys.byteorder!="little":samples.byteswap()
    with wave.open(str(OUT/(name+".wav")),"wb") as out:
        out.setparams((1,2,rate,0,"NONE","not compressed"));out.writeframes(samples.tobytes())

def make_sound():
    for j,f in enumerate((146.83,220.0,329.63)):
        for preset in ("desk","motor"):
            def note(t):
                a=min(1,t/.014,max(0,(.48-t)/.07))*exp(-3*t)
                v=sin(2*pi*f*t)
                harmonics=.17*sin(4*pi*f*t) if preset=="desk" else .21*sin(6*pi*f*t)+.12*sin(2*pi*(f+2)*t)
                return a*(v+harmonics)*.46
            audio(f"transmission_{preset}{j+1}",.48,note)
    def bed(t):
        pulse=(.5-.5*sin(2*pi*t/8))
        return .22*sin(2*pi*55*t)+(.06+.08*pulse)*sin(2*pi*82.5*t)+.04*sin(2*pi*110.125*t)*sin(pi*t/16)**2
    audio("transmission_undertone",16,bed)
    noise=random.Random(17)
    audio("transmission_report",.17,lambda t:min(1,t/.003)*exp(-33*t)*(.42*noise.uniform(-1,1)+.35*sin(2*pi*67*t)))
    def taps(t):
        age=t if t<.28 else t-.28
        return .55*exp(-33*age)*min(1,age/.005)*sin(2*pi*530*age)
    audio("transmission_twotaps",.65,taps)

if __name__=="__main__":
    make_plates();make_shell();make_sound()

