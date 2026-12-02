"""Bake tiled rooms, fixtures, light pools and contact shadows from the playable JSON.
Run with Pillow and NumPy when editing the art. The game loads the finished atlas once.
Coordinates in the drawing helpers use the same 1100 by 640 world as the Odin code.
"""
from pathlib import Path
import json
import math
import random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[1]
NAMES = "entrance reception security archive laboratory detention maintenance processing containment final_area storage bathroom".split()
# Floor material, ambient colour, light source positions, and architecture ID on the wall.
DESIGN = {
    "entrance": ("stone",(62,70,73),(224,622),"ST. MERCY"),
    "reception": ("tile",(86,80,77),(254,835),"RECEPTION"),
    "security": ("rubber",(52,65,73),(222,870),"CAMERA CONTROL"),
    "archive": ("wood",(94,74,56),(230,867),"RECORDS"),
    "laboratory": ("porcelain",(99,119,117),(298,838),"MEDICAL"),
    "detention": ("stone",(65,70,72),(198,897),"BLOCK D"),
    "maintenance": ("plate",(72,75,71),(240,855),"RELAY SERVICE"),
    "processing": ("plate",(66,79,72),(225,874),"WASTE TREATMENT"),
    "containment": ("rubber",(56,70,74),(240,835),"CONTAINMENT"),
    "final_area": ("tile",(66,76,83),(219,864),"EVIDENCE MIRROR"),
    "storage": ("concrete",(82,79,66),(222,849),"SUPPLY"),
    "bathroom": ("ceramic",(89,107,104),(274,877),"WASHROOM"),
}
BLOCKS = {
 "reception":["counter","bench","bench"],"security":["surveillance","surveillance","surveillance","router"],
 "archive":["shelves","shelves","shelves","shelves","clerks"],"laboratory":["gurney","lab","lab","gurney","steel"],
 "detention":["cell","cell","cell","cell","witness"],"maintenance":["workbench","pump","distribution","pump","service"],
 "processing":["water","water","vat","pump"],"containment":["reactor","panel","panel"],
 "final_area":["server","server","mirror"],"storage":["crates","crates","crates","crates","clerks"],
 "bathroom":["stall","stall","stall","basin","bench"],"entrance":[],
}
MASTER = Image.open(Path(__file__).parent/"art/fixture_masters.png").convert("RGBA")
SPRITES = []
for i in range(16):
    x,y=i%4*128,i//4*128
    tile=MASTER.crop((x,y,x+128,y+128));SPRITES.append(tile.crop(tile.getchannel("A").getbbox()))
FONT = ImageFont.truetype(str(ROOT/"assets/DejaVuSans.ttf"),7)
FACE = (58,64,63); EDGE = (24,32,35); GILT = (181,148,95)

def tint(c, d):
    return tuple(max(0,min(255,int(v+d))) for v in c)

def box(e):
    return tuple(e[k] for k in ("x","y","w","h"))

class Room:
    def __init__(self, name, blackout=False):
        self.name=name;self.blackout=blackout
        self.spawns=json.loads((ROOT/"data/levels"/(name+".json")).read_text())["spawns"]
        self.mat,self.col,self.lights,self.label=DESIGN[name]
        self.seed=116+NAMES.index(name)
        self.r=random.Random(self.seed);self.gen=np.random.default_rng(self.seed)
        self.im=Image.new("RGB",(550,320),(12,16,18));self.d=ImageDraw.Draw(self.im)

    def rect(self,x,y,w,h,c,border=None):
        if w<=0 or h<=0:return
        self.d.rectangle((round(x/2),round(y/2),max(round(x/2),round((x+w)/2)-1),max(round(y/2),round((y+h)/2)-1)),fill=c,outline=border)

    def line(self,points,c,width=2):
        self.d.line([(round(x/2),round(y/2)) for x,y in points],fill=c,width=max(1,round(width/2)))

    def oval(self,x,y,w,h,c,border=None):
        self.d.ellipse((round(x/2),round(y/2),round((x+w)/2),round((y+h)/2)),fill=c,outline=border)

    def label_plate(self,x,y,text):
        w=self.d.textbbox((0,0),text,font=FONT)[2]+8
        self.rect(x,y,w*2,19,(28,42,43),(81,93,85))
        self.d.text((round(x/2)+4,round(y/2)+2),text,font=FONT,fill=(210,206,176),stroke_width=0)

    def sprite(self,index,x,y,w,h):
        spr=SPRITES[index].resize((max(1,round(w/2)),max(1,round(h/2))),Image.Resampling.LANCZOS)
        self.im.paste(spr,(round(x/2),round(y/2)),spr)

    def floor(self):
        left,top,right,bottom=(70,110,1060,548) if self.name=="entrance" else (50,85,1050,565)
        self.rect(left,top,right-left,bottom-top,self.col)
        tw,th={"tile":(38,36),"ceramic":(23,22),"porcelain":(46,44),"wood":(110,14),"plate":(108,64),"rubber":(52,43),"stone":(65,34),"concrete":(112,74)}[self.mat]
        for row,y in enumerate(range(top,bottom,th)):
            offset=0
            if self.mat in ("wood","stone"):offset=(row%3)*tw//3
            for x in range(left-offset,right,tw):
                a=max(left,x); b=min(right,x+tw); h=min(th,bottom-y)
                v=self.r.choice([-4,-2,0,0,2,4]); col=tint(self.col,v)
                self.rect(a,y,b-a,h,col)
                self.line([(a,y),(b-2,y)],tint(col,-12))
                if a==x:self.line([(a,y),(a,y+h-2)],tint(col,-13))
                self.line([(a+2,y+2),(b-3,y+2)],tint(col,7))
                if self.mat=="wood":
                    for _ in range(4):
                        px=self.r.randrange(a,max(a+1,b-10));py=y+self.r.choice([4,8,10])
                        self.line([(px,py),(min(b-2,px+self.r.randint(8,32)),py)],tint(col,self.r.choice([-6,4])))
                if self.mat=="plate":
                    for xx in (a+5,b-7):
                        self.rect(xx,y+5,3,3,tint(col,-25));self.rect(xx,y+5,2,1,tint(col,20))
                    for xx in range(a+12,b-8,13):
                        for yy in range(y+12,y+h-7,12):
                            self.line([(xx,yy+2),(xx+3,yy)],tint(col,5))
                if self.mat in ("porcelain","ceramic") and self.r.random()<.07:
                    self.line([(a+12,y+2),(a+10,y+7),(a+13,y+12),(a+8,y+16)],tint(col,-20))
        # Low-frequency mottling, fine speckle and a worn centre lane. Keep seams legible.
        arr=np.asarray(self.im).astype(float)
        grain=self.gen.normal(0,1.45,(320,550))
        cloud=np.array(Image.fromarray(self.gen.integers(0,255,(14,22),dtype=np.uint8)).resize((550,320),Image.Resampling.BICUBIC),dtype=float)
        ink=(arr[:,:,0]>18)
        arr+=(grain+(cloud-124)*.069)[:,:,None]*ink[:,:,None]
        self.im=Image.fromarray(np.clip(arr,0,255).astype(np.uint8));self.d=ImageDraw.Draw(self.im)
        for _ in range(43):
            x=self.r.randint(87,994);y=self.r.randint(122,523)
            if self.name=="entrance" and x>712:continue
            length=self.r.randint(4,16)
            self.line([(x,y),(x+length,y-2)],tint(self.col,-10))
        if self.name=="entrance":self.garden()

    def garden(self):
        self.rect(720,110,340,438,(45,62,54))
        for _ in range(1700):
            x=self.r.randint(722,1055);y=self.r.randint(112,543);c=self.r.choice([(48,69,57),(62,77,60),(32,49,44),(54,68,55)])
            self.line([(x,y+2),(x+2,y-1)],c)
        # Pebbles stay flush with the walking surface.
        for step in range(13):
            x=724+19*step;y=376-9*step
            self.oval(x,y,20,9,(81,84,72),(57,68,59))
        for x in range(732,1054,17):
            self.line([(x,119),(x,153)],(24,38,40),3);self.rect(x-1,119,3,4,(118,123,103))
        self.line([(726,135),(1052,135)],(104,109,95),3)
        for x,y in [(764,200),(875,179),(811,370),(936,399),(960,235)]:
            self.oval(x-5,y+30,53,15,(38,49,44))
            self.oval(x,y-3,38,32,(103,110,102),(48,58,56))
            self.rect(x,y+13,40,29,(101,108,101))
            self.line([(x+2,y+14),(x+2,y+37),(x+36,y+37)],(125,130,119))
            self.rect(x-4,y+38,48,6,(69,78,73))
            self.rect(x+17,y+11,4,16,(65,77,73));self.rect(x+12,y+16,14,3,(65,77,73))
        self.label_plate(765,149,"ST. MERCY")
        self.sprite(11,808,405,44,36)

    def walls(self):
        wallcol={"wood":(90,78,64),"porcelain":(106,126,122),"ceramic":(100,123,116),"rubber":(65,77,79)}.get(self.mat,tint(self.col,-2))
        for e in self.spawns:
            if e["kind"]!="WALL":continue
            x,y,w,h=box(e)
            self.rect(x,y,w,h,wallcol,EDGE)
            if w>h:
                self.rect(x+2,y+2,w-4,5,tint(wallcol,13))
                for j in range(2):
                    sy=y+8+j*7
                    self.line([(x+2,sy),(x+w-3,sy)],tint(wallcol,-14))
                    for dx in range(x+12+j*17,x+w-3,37):
                        self.line([(dx,sy),(dx,sy+5)],tint(wallcol,-18))
                self.rect(x,y+h-6,w,6,tint(wallcol,-32))
                self.line([(x+1,y+h-6),(x+w-2,y+h-6)],tint(wallcol,7))
            else:
                self.rect(x+3,y+1,5,h-2,tint(wallcol,15));self.rect(x+w-7,y+2,5,h-2,tint(wallcol,-25))
                for yy in range(y+9,y+h-3,28):
                    self.line([(x+2,yy),(x+w-4,yy)],tint(wallcol,-18))
        if self.name=="entrance":return
        # Low wiring along actual wall sections; never crosses an opening.
        for e in self.spawns:
            if e["kind"]=="WALL" and e["y"]==85 and e["w"]>150:
                x,y,w,_=box(e)
                self.line([(x+9,y+9),(x+w-10,y+9)],(35,42,41))
                for xx in range(x+21,x+w-10,60):
                    self.rect(xx,y+6,3,6,(87,92,84))
        # Fixtures are part of the wall, positioned above the playable surface.
        for x in self.lights:
            self.rect(x-17,94,34,13,(26,35,36),EDGE);self.rect(x-13,95,26,9,(103,105,89))
            colour=self.lamp_colour()
            self.rect(x-10,96,20,6,colour); self.rect(x-8,96,16,2,tint(colour,33))
            for xx in (x-8,x,x+8):self.rect(xx,95,2,7,(93,89,77))
        if self.name in ("maintenance","processing","bathroom","detention","containment"):
            for y in (116,124):
                for a,b in [(82,421),(670,1015)]:
                    self.line([(a,y+3),(b,y+3)],(39,44,43),4);self.line([(a,y),(b,y)],(99,99,86),4)
                    self.line([(a,y-1),(b,y-1)],(125,127,111))
                    for x in range(a+32,b-10,80):self.rect(x,y-3,5,8,(78,84,77))
        self.label_plate(88,94,self.label)

    def lamp_colour(self):
        if self.blackout or self.name in ("containment","detention"):return (222,97,75)
        if self.name in ("bathroom","laboratory","security","final_area"):return (160,206,193)
        return (222,184,121)

    def plank(self,x,y,w,h,metal=False):
        c=(84,93,89) if metal else (115,87,60)
        self.rect(x,y,w,h,tint(c,-22),EDGE)
        face=max(10,round(h*.32))
        self.rect(x+3,y+2,w-6,h-face,c);self.line([(x+4,y+3),(x+w-5,y+3)],tint(c,27))
        for _ in range(max(3,int(w/8))):
            a=self.r.randint(x+5,max(x+5,x+w-18));b=self.r.randint(y+4,max(y+4,y+h-face-3))
            self.line([(a,b),(min(x+w-4,a+self.r.randint(3,21)),b)],tint(c,self.r.choice([-8,6])))
        for a in range(x+5,x+w-12,40):
            self.rect(a,y+h-face+3,min(35,x+w-a-5),face-6,tint(c,-20),tint(c,-34))
            self.rect(a+9,y+h-face+5,10,3,tint(c,10))
        self.rect(x+2,y+h-4,w-4,3,tint(c,-43))

    def furniture(self,kind,e):
        x,y,w,h=box(e);n=self.name
        if kind in ("counter","clerks","workbench","witness","service"):
            self.plank(x,y,w,h,kind in ("workbench","service"))
            if kind=="counter":
                self.sprite(7,x+8,y-h*.05,105,h*.76)
                # A CRT at the centre and a stamped OUT tray at the far end.
                self.monitor(x+163,y+6,56,44,self.blackout)
                for j in range(3):self.paper(x+w-83+j*5,y+17+j*3,32,19)
            elif kind=="clerks":
                self.paper(x+13,y+7,33,23);self.paper(x+w-50,y+10,32,21)
            elif kind=="workbench":
                for j in range(4):self.line([(x+13+j*19,y+15),(x+22+j*19,y+37)],(152,151,122),3)
            else:self.sprite(7,x+6,y+4,w*.57,h*.75)
        elif kind in ("shelves","server"):
            idx=3 if kind=="shelves" else 15
            self.rect(x,y,w,h,(52,42,37) if idx==3 else (45,53,52),EDGE)
            mid=h//2
            self.sprite(idx,x+2,y+1,w-4,mid-1);self.sprite(idx,x+2,y+mid,w-4,h-mid-2)
        elif kind in ("router","mirror"):
            self.plank(x,y,w,h,True)
            self.rect(x+12,y+12,w-24,h*.50,(29,44,44),(97,112,101))
            for j in range(9):self.rect(x+21+j*7,y+h*.65,5,3,(173,165,137))
        elif kind=="water":
            self.rect(x,y,w,h,(46,74,65),(102,110,85))
            for j in range(40):
                a=self.r.randrange(x+5,x+w-18);b=self.r.randrange(y+5,y+h-4)
                self.line([(a,b),(a+9,b-1)],self.r.choice([(56,97,79),(39,61,62),(65,95,79)]))
            for sx in (x+3,x+w-7):
                self.rect(sx,y,5,h,(90,91,72))
        elif kind=="distribution":
            self.plank(x,y,w,h,True);self.sprite(11,x+9,y+3,53,h-7);self.sprite(15,x+w-53,y+3,46,h-7)
        else:
            index={"bench":2,"surveillance":6,"gurney":9,"lab":8,"steel":8,"cell":12,
                   "pump":10,"vat":14,"panel":11,"reactor":14,"crates":13,"stall":5,"basin":4}[kind]
            # A plinth makes the outer collision edges visible, including under table legs.
            self.rect(x,y+h-9,w,9,tint(self.col,-20),EDGE)
            if kind=="reactor":
                self.rect(x,y,w,h,(54,68,68),(95,107,102))
                for a in range(x+7,x+w-3,14):
                    self.rect(a,y+7,3,h-15,(74,85,80))
                self.sprite(index,x+w*.18,y-3,w*.64,h+3)
            else:self.sprite(index,x,y,w,h)
            if kind=="cell":self.label_plate(x+7,y+h-20,"D-%02d"%(1+(x>200)+(x>500)+(x>800)))

    def monitor(self,x,y,w,h,off=False):
        self.rect(x+8,y+h-5,w-16,6,(55,58,54));self.rect(x,y,w,h-5,(81,84,74),EDGE)
        c=(45,51,47) if off else (64,102,94)
        self.rect(x+6,y+5,w-12,h-17,c,EDGE)
        if not off:self.line([(x+9,y+12),(x+w-13,y+12)],(118,155,132))
        self.rect(x+w-9,y+h-11,3,2,(197,173,120))

    def paper(self,x,y,w,h):
        self.rect(x+2,y+2,w,h,(54,54,46))
        self.rect(x,y,w,h,(178,170,141),(112,108,91))
        for j in range(2):self.rect(x+4,y+5+j*5,max(4,w-11-j*4),2,(108,109,93))

    def objects(self):
        solids=[e for e in self.spawns if e["kind"] in ("BLOCKER","SEARCHABLE_CONTAINER","HIDE_SPOT","SCANNER_BENCH")]
        shadows=Image.new("L",self.im.size);sd=ImageDraw.Draw(shadows)
        for e in solids:
            x,y,w,h=box(e)
            sd.rounded_rectangle(((x+5)//2,(y+6)//2,(x+w+7)//2,(y+h+10)//2),radius=3,fill=95)
        self.im=Image.composite(Image.new("RGB",self.im.size,(16,22,25)),self.im,shadows.filter(ImageFilter.GaussianBlur(2.3)))
        self.d=ImageDraw.Draw(self.im)
        blockers=[e for e in self.spawns if e["kind"]=="BLOCKER"]
        assert len(blockers)==len(BLOCKS[self.name]), self.name
        for kind,e in zip(BLOCKS[self.name],blockers):self.furniture(kind,e)
        for e in self.spawns:
            x,y,w,h=box(e); k=e["kind"]; sub=e.get("container","")
            if k=="HIDE_SPOT":self.sprite(1,x,y,w,h)
            if k!="SEARCHABLE_CONTAINER":continue
            if sub=="MIRROR_CABINET":
                self.sprite(4,x,y,w,h)
                self.line([(x+w*.6,y+8),(x+w*.5,y+21),(x+w*.66,y+28),(x+w*.59,y+36)],(53,74,73))
                self.label_plate(x+6,y+h+3,"LOST PROPERTY")
            elif sub=="RECEPTION_DESK":
                self.rect(x+5,y+h-10,w-10,8,(88,65,44),(51,44,36));self.rect(x+24,y+h-8,17,4,(190,150,93))
            elif sub=="SECURITY_DESK":self.sprite(7,x,y,w,h)
            else:self.sprite(13 if sub=="STORAGE_PERSONAL_LOCKER" else 1,x,y,w,h)
        if self.name=="bathroom":
            for x in (465,510,555):
                self.rect(x,378,30,29,(63,78,76),(107,118,107))
                for j in range(4):self.rect(x+4+j*6,381,2,22,(38,55,55))
            for x,y in [(720,340),(745,352),(786,372),(818,392)]:
                self.oval(x,y,22,6,(112,130,119))
        if self.name=="archive":self.label_plate(654,521,"M-04  /  SERVICE")
        if self.name=="reception":
            self.sprite(11,875,445,64,72)
            self.label_plate(316,113,"VISITORS")
        if self.name=="processing":self.label_plate(434,179,"RUNOFF")
        if self.name=="final_area":
            self.rect(408,145,284,55,(102,89,70),EDGE)
            for j in range(4):self.paper(422+j*65,151,42,35)
            self.line([(425,168),(479,181),(551,158),(618,179)],(135,73,62))
        for e in self.spawns:
            if e['kind']=='DOOR_TRIGGER':self.portal(*box(e))

    def portal(self,x,y,w,h):
        # Deep frame, runner, door leaves and louvres all sit on the door's actual footprint.
        self.rect(x,y,w,h,(26,34,37),(75,85,83))
        if w>h:
            self.rect(x+3,y+2,w-6,4,(127,132,116))
            for side in range(2):
                sx=x+6+side*(w-12)/2; sw=(w-12)/2-2
                self.rect(sx,y+6,sw,h-11,(65,77,76),(48,57,57))
                self.rect(sx+4,y+8,sw-9,5,(90,100,93))
                for k in range(3):self.rect(sx+6+k*7,y+16,4,3,(44,56,55))
            self.rect(x+6,y+h-4,w-12,2,(119,124,105))
        else:
            self.rect(x+2,y+2,4,h-4,(122,127,112))
            for side in range(2):
                sy=y+6+side*(h-12)/2; sh=(h-12)/2-2
                self.rect(x+6,sy,w-11,sh,(66,79,78),(47,57,58))
                self.rect(x+9,sy+4,4,sh-8,(99,107,97))

    def illuminate(self):
        arr=np.array(self.im).astype(float); yy,xx=np.mgrid[:320,:550];inside=arr.max(axis=2)>25
        edge=np.minimum.reduce([xx-24,526-xx,yy-40,284-yy]);interior=np.clip(edge/52,0,1)
        factor=.73+.20*interior
        if self.blackout:factor-=.18
        if self.name=="laboratory":factor+=.05
        energy=np.zeros_like(arr)
        for x in self.lights:
            lamp=np.exp(-((xx-x/2)/67)**2-((yy-59)/56)**2)
            colour=np.array(self.lamp_colour())/255
            energy+=lamp[:,:,None]*colour*(60 if self.blackout else 37)
        if self.name in ("archive","bathroom","security","containment","final_area"):
            hot={"archive":(530,365),"bathroom":(862,211),"security":(550,345),"containment":(545,299),"final_area":(550,317)}[self.name]
            lamp=np.exp(-((xx-hot[0]/2)/74)**2-((yy-hot[1]/2)/55)**2)
            energy+=lamp[:,:,None]*np.array([7,14,13])
        arr=np.where(inside[:,:,None],arr*factor[:,:,None]+energy,arr)
        self.im=Image.fromarray(np.uint8(np.clip(arr,0,255)))
        # Keep the matte outside the floor free of colour spill.
        return self.im

    def build(self):
        self.floor();self.walls();self.objects()
        return self.illuminate()

if __name__=="__main__":
    # An extra state shares Reception geometry with the powered version.
    atlas=Image.new("RGB",(550*3,320*5),(12,16,18))
    for index,name in enumerate(NAMES+["reception"]):
        img=Room(name,blackout=index==len(NAMES)).build()
        atlas.paste(img,(index%3*550,index//3*320))
    atlas.save(ROOT/"assets/annex_rooms.png",optimize=True)
