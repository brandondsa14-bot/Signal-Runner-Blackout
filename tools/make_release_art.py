"""Original, deterministic pixel plates and cast sheets. Optional art tooling only."""
from pathlib import Path
import random, math
from PIL import Image, ImageDraw
OUT=Path(__file__).resolve().parents[1]/"assets"
DARK="#111b22"; PLUM="#332931"; STEEL="#526977"; GOLD="#ecc581"; TEAL="#80bbb1"; RED="#c56757"; PALE="#d6d4bd"

def actor(who,phase):
    im=Image.new("RGBA",(32,44));d=ImageDraw.Draw(im)
    if who==5:
        # The guard's coat has grown around the conductors. Its shoulder carries a brass badge.
        lean=[0,1,2,1][phase];k=[0,2,0,-2][phase]
        d.polygon([(9,27),(21,26),(23,38-k),(26,40-k),(23,41-k),(17,39),(15,32),(12,41+k),(5,41+k),(8,37+k)],fill=DARK)
        d.polygon([(8,15),(20+lean,13),(25,19),(23,27),(28,34+k),(26,36+k),(21,31),(18,25),(20,33),(8,30),(10,23),(5,27),(4,36-k),(1,35-k),(2,24)],fill="#342e35")
        d.polygon([(9,15),(18+lean,14),(21,19),(17,26),(12,29),(7,24)],fill="#746c68")
        d.polygon([(11+lean,3),(20+lean,3),(23+lean,8),(20+lean,14),(14+lean,18),(8+lean,13),(8+lean,7)],fill="#ab9b87",outline="#4a4547")
        d.polygon([(10+lean,7),(17+lean,5),(18+lean,9),(14+lean,11),(10+lean,9)],fill="#28292d")
        d.rectangle((11+lean,8,13+lean,8),fill=GOLD);d.line((18+lean,7,19+lean,13),fill=RED)
        for k2 in range(3):d.line((10,18+k2*3,17,21+k2*2),fill="#34373c");d.point((21,18+k2*2),fill=TEAL)
        d.line((18,15,24,20,23,26,28,31+k),fill="#a8705b",width=1);d.rectangle((9,17,11,19),fill=GOLD)
        return im
    coats=["#975947","#ac7242","#667954","#417f86","#365774"];skins=["#c99975","#aa7957","#c29a76","#955f4e","#c39370"]
    c,skin=coats[who],skins[who];k=[0,1,0,-1][phase]
    d.ellipse((5,38,25,42),fill=(15,20,25,120))
    d.polygon([(9,25),(22,25),(21,38-k),(23,39-k),(22,41-k),(16,41-k),(15,31),(13,39+k),(14,40+k),(7,41+k),(7,39+k)],fill="#2d3740",outline=DARK)
    d.polygon([(10,16),(18,15),(22,18),(25,26-k),(23,29-k),(19,26),(19,30),(8,29),(10,23),(6,28+k),(4,27+k),(6,20)],fill=c,outline=DARK)
    d.rectangle((5,25+k,7,28+k),fill=skin);d.rectangle((22,25-k,24,28-k),fill=skin)
    d.rectangle((11,12,17,18),fill=skin);d.polygon([(10,6),(18,5),(21,8),(20,13),(17,16),(13,16),(10,13)],fill=skin,outline="#53423b")
    d.rectangle((10,5,18,7),fill="#443838");d.point((18,10),fill=DARK);d.line((15,14,17,14),fill="#835e53")
    d.line((10,18,14,21,17,17),fill="#d3bd90");d.line((14,21,14,28),fill="#53515a")
    if who==0:
        d.polygon([(8,6),(11,3),(18,4),(20,6),(12,7),(11,14),(8,17),(7,12)],fill="#48333c")
        d.ellipse((12,9,16,12),outline=DARK);d.ellipse((17,9,20,12),outline=DARK)
        d.line((9,18,20,26),fill="#40363a",width=2);d.rectangle((15,23,22,28),fill="#303b42");d.point((19,25),fill=PALE)
    elif who==1:
        d.pieslice((8,3,21,13),180,360,fill=GOLD);d.rectangle((7,8,23,9),fill="#b87b4a")
        d.rectangle((9,18,11,25),fill=GOLD);d.rectangle((18,18,20,25),fill=GOLD);d.line((8,25,20,25),fill=PALE)
    elif who==2:
        d.pieslice((8,3,20,12),180,360,fill="#626347");d.rectangle((7,8,22,9),fill="#444c3d")
        d.line((11,18,18,27),fill="#8f614c",width=2);d.rectangle((16,24,21,29),fill="#57473a")
    elif who==3:
        d.ellipse((7,4,17,10),fill="#412e33");d.ellipse((5,9,10,15),fill="#412e33")
        d.rectangle((7,21,10,23),fill=PALE);d.rectangle((19,19,21,23),fill=PALE);d.line((18,21,22,21),fill=PALE)
        d.line((10,27,20,27),fill=GOLD)
    else:
        d.rectangle((8,3,20,7),fill="#233545");d.rectangle((7,7,22,8),fill=DARK);d.point((16,5),fill=GOLD)
        d.rectangle((9,19,11,22),fill=GOLD);d.line((9,27,20,27),fill=DARK);d.rectangle((22,19,24,24),fill="#29313c");d.point((23,20),fill=TEAL)
    return im

def fixtures():
    im=Image.new("RGBA",(44,32*11))
    for j in range(11):
        tile=Image.new("RGBA",(44,32));d=ImageDraw.Draw(tile)
        d.rectangle((1,1,42,30),fill="#202c31",outline="#111d23");d.line((2,2,41,2),fill=STEEL)
        for x,y in [(3,4),(39,4),(3,27),(39,27)]:d.point((x,y),fill=PALE)
        if j in (0,3,10):
            for i in range(4):d.rectangle((5+i*8,7+(i%2)*2,10+i*8,23),fill=["#8d7160","#8f917b","#536c72","#a3936d"][i]);d.line((6+i*8,10,9+i*8,10),fill=PALE)
        elif j in (1,2,9):
            d.rounded_rectangle((5,5,29,24),2,fill="#142e32",outline=STEEL);d.line([(6+i,15+int(3*math.sin(i))) for i in range(21)],fill=TEAL)
            for i in range(3):d.rectangle((32,8+5*i,36,10+5*i),fill=[RED,GOLD,TEAL][i])
        elif j in (4,8):
            d.rounded_rectangle((7,4,28,24),3,fill="#396165",outline=PALE)
            d.line((11,15,16,15,18,10,20,19,23,14,26,14),fill=TEAL)
            d.line((29,24,35,24,35,12),fill="#b48e77")
        elif j==5:
            for i in range(5):d.rectangle((8+5*i,5,9+5*i,24),fill=STEEL)
            d.rectangle((27,13,36,20),fill=GOLD);d.line((31,15,31,18),fill=DARK)
        else:
            for i in range(3):
                d.line((6+i*9,5,7+i*9,13,13+i*9,18,14+i*9,25),fill=[RED,GOLD,TEAL][i],width=2)
                d.rectangle((5+i*9,6,10+i*9,9),fill=STEEL)
        im.alpha_composite(tile,(0,j*32))
    im.save(OUT/'annex_fixtures.png')

def plate(idx):
    rng=random.Random(4100+idx);w,h=275,100
    im=Image.new("RGB",(w,h));d=ImageDraw.Draw(im)
    for y in range(h):d.line((0,y,w,y),fill=(17+y//10,29+y//9,37+y//8))
    def city(rain=False):
        for layer,c in [(0,"#354951"),(1,"#273942"),(2,"#1b2c35")]:
            for i in range(28):
                x=rng.randrange(-10,275);yy=rng.randint(23,52)+layer*4;ww=rng.randint(7,24)
                d.rectangle((x,yy,x+ww,78),fill=c)
                if layer==1:
                    for q in range(2):d.rectangle((x+2+4*q,yy+3,x+3+4*q,yy+4),fill="#887b60")
        d.rectangle((0,73,275,99),fill="#16262f")
        for i in range(55):
            x=rng.randrange(275);y=rng.randrange(75,100);d.line((x,y,x+rng.randint(2,18),y),fill=rng.choice(["#314650","#414a48","#293d48"]))
    def tree(x,y,s):
        d.line((x,y,x+1,y-18*s,x-3*s,y-32*s),fill=DARK,width=2*s)
        for sign in (-1,1):
            d.line((x,y-10*s,x+sign*7*s,y-17*s,x+sign*11*s,y-25*s),fill=DARK,width=s)
            d.line((x+sign*7*s,y-17*s,x+sign*14*s,y-18*s),fill=DARK,width=s)
    if idx==0:
        d.rectangle((16,7,173,65),fill="#715b48",outline="#30404a",width=3)
        for i in range(4):
            x=24+36*i;d.rectangle((x,15,x+26,54),fill=PALE);d.rectangle((x+2,17,x+24,42),fill="#40525a")
            im.paste(actor(i,0).resize((21,29),Image.Resampling.NEAREST),(x+3,17),actor(i,0).resize((21,29),Image.Resampling.NEAREST).getchannel('A'))
            d.line((x+4,49,x+20,49),fill="#706a61");d.point((x+12,14),fill=GOLD)
        d.rectangle((0,73,275,100),fill="#4a3e3c");d.polygon([(16,74),(62,68),(88,87),(39,97)],fill="#ad9470")
        d.rectangle((203,19,244,50),fill="#203b40",outline=STEEL,width=2)
        d.rectangle((196,56,244,77),fill=DARK);d.line((201,59,235,59),fill=TEAL)
        d.polygon([(151,1),(182,1),(203,12),(141,12)],fill=DARK);d.line((147,12,196,12),fill=GOLD)
    elif idx in (1,9):
        d.polygon([(0,76),(275,55),(275,100),(0,100)],fill="#4e4843")
        d.rounded_rectangle((51,16,230,80),5,fill="#36464b",outline="#0e1b22",width=4)
        d.rectangle((62,25,139,63),fill="#182b30",outline=STEEL,width=2)
        for i in range(16):d.line((66+i*4,29,66+i*4,33+i%3),fill=TEAL)
        d.line((89,29,89,51),fill=GOLD)
        for i in range(3):d.ellipse((67+23*i,54,76+23*i,63),fill="#8a8370",outline=DARK)
        for j in range(6):d.line((153,29+j*4,214,29+j*4),fill="#17292f",width=2)
        d.line((60,17,43,3),fill=STEEL,width=2);d.rectangle((157,58,207,66),fill="#13282c");d.point((209,61),fill=RED)
        for i in range(35):d.point((rng.randrange(55,225),rng.randrange(68,76)),fill=STEEL)
    elif idx in (2,3,8):
        city();d.ellipse((196,9,207,20),fill="#9da9a0");d.rectangle((175,14,210,15),fill="#53616a")
        if idx==2:
            d.polygon([(55,70),(85,66),(110,49),(153,48),(181,62),(204,66),(208,78),(53,80)],fill="#94a2a0",outline=DARK,width=2)
            d.polygon([(95,64),(113,52),(130,51),(130,64)],fill="#293f4a");d.polygon([(135,52),(151,52),(169,62),(135,64)],fill="#344b55")
            d.rectangle((61,69,192,73),fill="#36515d");d.rectangle((120,46,140,49),fill=RED);d.rectangle((130,46,140,49),fill="#70a9ba")
            for x in (76,172):d.ellipse((x,70,x+16,86),fill=DARK);d.ellipse((x+4,74,x+12,82),outline=STEEL)
            d.polygon([(200,66),(275,59),(275,76),(200,71)],fill="#767d70");d.rectangle((198,66,206,69),fill=GOLD)
        else:
            for i in range(16):d.rectangle((8+i*17,53,9+i*17,75),fill=DARK);d.point((8+i*17,52),fill=STEEL)
            d.line((0,59,275,59),fill=STEEL)
            for x,y in ((27,77),(59,66),(184,70),(227,78)):
                d.rounded_rectangle((x,y-16,x+12,y),4,fill="#536369",outline=DARK);d.line((x+6,y-11,x+6,y-5),fill="#83918b")
            tree(17,77,2);tree(250,78,2)
            d.rectangle((93,49,99,77),fill="#766f60");d.rectangle((161,49,168,77),fill="#766f60");d.arc((90,24,172,78),180,360,fill=STEEL,width=3)
            d.polygon([(110,74),(150,74),(180,99),(80,99)],fill="#4b5a5d")
    elif idx in (4,5,7):
        d.polygon([(0,0),(275,0),(170,42),(111,42)],fill="#33434a")
        d.polygon([(0,100),(275,100),(167,53),(109,53)],fill="#424c4d")
        for a in (0,35,72,201,241,274):d.line((a,99,140,46),fill="#26353b")
        for y in (63,78,94):d.line((0,y,275,y),fill="#374447")
        for i in range(5):
            left=i*18;yy=4+i*8;d.line((left,yy,left,95-i*8),fill=STEEL,width=2)
            d.line((274-left,yy,274-left,95-i*8),fill=STEEL,width=2)
            d.rectangle((80+11*i,3+i*7,193-11*i,5+i*7),fill=GOLD if idx!=7 else RED)
        d.rectangle((121,36,157,58),fill=DARK,outline=STEEL);d.point((151,50),fill=RED)
        for j in range(3):d.line((0,20+4*j,112,41+j),fill="#72695b")
        d.rectangle((3,4,9,9),outline=RED)
    else:
        for x in (24,74,178,235):
            d.rectangle((x,8,x+16,79),fill="#36484b",outline=STEEL)
            for j in range(9):d.line((x+2,14+6*j,x+7,14+6*j),fill=TEAL)
        d.rounded_rectangle((95,6,168,86),9,fill="#425b60",outline=DARK,width=3)
        d.rounded_rectangle((101,12,161,72),7,fill="#295456",outline=TEAL,width=2)
        im.paste(actor(5,2),(115,24),actor(5,2));d.line((109,20,109,59),fill="#82a7a0",width=2)
        d.rectangle((94,80,170,89),fill="#182b32");d.line((8,90,266,90),fill=STEEL,width=2)
    for i in range(240):
        x,y=rng.randrange(275),rng.randrange(100);c=im.getpixel((x,y));d.point((x,y),fill=tuple(max(0,v-5) for v in c))
    return im

if __name__=="__main__":
    sheet=Image.new("RGBA",(128,44*6))
    for row in range(6):
        for ph in range(4):sheet.alpha_composite(actor(row,ph),(32*ph,44*row))
    sheet.save(OUT/'case_cast.png');fixtures()
    reel=Image.new("RGB",(275,1000))
    for i in range(10):reel.paste(plate(i),(0,100*i))
    reel.save(OUT/'case_reel.png')

def make_floors():
    """Small material marks share a two-screen-pixel grid with the fixture art."""
    rooms=['gate','reception','security','archive','lab','detention','maintenance','processing','containment','mirror','storage']
    bases=[(46,52,54),(59,68,69),(42,49,55),(74,55,45),(150,163,158),(57,65,66),(57,60,56),(53,68,65),(47,56,61),(42,54,58),(70,66,56)]
    atlas=Image.new('RGB',(500,240*len(rooms)))
    for n,(room,base) in enumerate(zip(rooms,bases)):
        rng=random.Random(781+n);img=Image.new('RGB',(500,240),base);d=ImageDraw.Draw(img)
        tone=lambda a:tuple(max(0,min(255,k+a)) for k in base)
        if room in ('archive','storage'):
            for y in range(0,240,12):
                d.line((0,y,499,y),fill=tone(-12));d.line((0,y+1,499,y+1),fill=tone(4))
                for x in range(rng.randrange(-49,0),500,53):
                    d.line((x,y,x,y+12),fill=tone(-9));d.point((x+2,y+4),fill=tone(-12))
                for _ in range(17):
                    x=rng.randrange(500);yy=y+rng.randrange(3,11);d.line((x,yy,x+rng.randrange(3,16),yy),fill=tone(rng.choice([-4,4,7])))
        else:
            step={'lab':21,'security':37,'mirror':29,'processing':45,'maintenance':45}.get(room,26)
            for y in range(0,240,step):
                for x in range(0,500,step):
                    d.rectangle((x,y,x+step-1,y+step-1),fill=tone(rng.randint(-3,3)))
                    d.line((x,y+step-1,x+step-1,y+step-1),fill=tone(-9));d.line((x,y,x,y+step-1),fill=tone(-7))
                    if room in ('security','mirror','maintenance','processing','containment'):
                        d.point((x+2,y+2),fill=tone(13));d.point((x+step-3,y+step-3),fill=tone(-13))
                    if room in ('maintenance','processing'):
                        for xx in range(x+4,x+step-3,8):
                            for yy in range(y+4,y+step-3,8):
                                d.line((xx,yy,xx+1,yy+1),fill=tone(6))
        for _ in range(1250):
            x,y=rng.randrange(500),rng.randrange(240);d.point((x,y),fill=tone(rng.choice([-5,5,3])))
        if room in ('detention','lab','processing'):
            for x in (90,344):
                d.rectangle((x,204,x+19,209),fill=tone(-16))
                for i in range(2,19,3):d.line((x+i,205,x+i,208),fill=tone(4))
        atlas.paste(img,(0,n*240))
    atlas.save(OUT/'annex_materials.png')
if __name__=="__main__":make_floors()
