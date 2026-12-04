"""Reproduce the Last Call cues. NumPy is needed only for rebuilding the WAVs."""
import pathlib, wave
import numpy as np
R=22050
root=pathlib.Path(__file__).resolve().parents[1]/"assets"
rng=np.random.default_rng(417)
tau=2*np.pi
def save(name,a):
    with wave.open(str(root/("lastcall_"+name+".wav")),"wb") as f:
        f.setparams((1,2,R,len(a),"NONE","NONE"))
        a=np.tanh(a*1.2)
        f.writeframes((a*26500/max(.1,max(abs(a)))).astype("<i2").tobytes())

def tone(n,d,kind):
    t=np.arange(int(d*R))/R
    f=440*2**((n-69)/12)
    w=tau*f*t
    if kind=="fog":
        a=(np.sin(w)+.55*np.sin(w*1.004)+.15*np.sin(w*3.006))*np.sin(np.pi*t/d)**2
    elif kind=="knock":
        a=np.sin(w+14*(1-np.exp(-50*t)))*np.exp(-16*t)+.17*rng.normal(size=t.size)*np.exp(-95*t)
    elif kind=="dust":
        a=np.diff(rng.normal(size=t.size+1))*np.exp(-38*t)
    else:
        a=(np.sin(w+.75*np.sin(2.002*w)*np.exp(-4*t))+.26*np.sin(2.008*w)+.09*np.sin(4.03*w))*np.exp(-5*t/d)
    return a*np.minimum(1,t*220)*np.minimum(1,(d-t)*70)

# Four-bar phrases. Tails cross the seam, including the last bar's answer.
def compose(name,bpm,roots,tune,drive):
    beat=60/bpm
    a=np.zeros(round(R*beat*len(roots)*4))
    def put(b,n,d,v,voice="bell"):
        p=tone(n,d*beat,voice)*v
        i=(round(R*beat*b)+np.arange(len(p)))%len(a)
        a[i]+=p
    for i,n in enumerate(roots):
        b=i*4
        for k in (0,7,12):
            put(b-1.25,n+k,6.5,.15 if k!=7 else .085,"fog")
        for j,p in enumerate(tune[i]):
            if p: put(b+j*.5,p,3.8 if not drive else 1.65,.24 if not drive else .16)
        if drive:
            for j in range(8):
                put(b+j/2,n+[0,12,7,12,0,7,13,7][j],1.2,.17 if j%2==0 else .08)
                put(b+j/2+.25,63,.33,.023*drive,"dust")
            for j in ([0,1.5,2,3.5] if drive>1 else [0,2]):
                put(b+j,34,1.25,.34,"knock")
            if drive>=2: put(b+3,45,.8,.15,"knock")
            if drive==3:
                for j in (0,1,2,3):put(b+j+.5,n+24,.45,.095)
        if i%2==1:
            for j in (3,3.375):put(b+j,56,.5,.18,"knock")
    save(name,a)

compose("dispatch",66,[38,34,41,33],[[69,0,62,0,0,65],[64,0,0,0,60],[69,0,72,69,65],[64,0,0,61]],0)
compose("hunt",144,[38,38,39,33],[[69,0,62,0,0,63,62],[57,0,0,60,0,58],[63,62,0,0,69],[61,0,0,64,0,61,58]],2)
compose("mirror",126,[38,32,39,33,38,32,34,33],[[62,0,69,0,65],[68,0,62,0,0,56],[63,70,0,63],[64,61,0,0,69],[74,0,0,69,0,65],[68,62,0,0,56],[65,0,70,0,0,74],[73,0,69,0,61,0,58]],2)
compose("lift",80,[38,34,36,33],[[57,0,62,0,65],[58,0,0,0,65,64],[60,0,67,0,72],[69,0,0,64]],1)
compose("flight",160,[38,34,41,33,38,34,36,33],[[69,0,62,65,69,0,74],[70,0,65,0,62,0,65],[72,0,69,0,65,64,65],[64,0,61,0,69],[74,0,69,65,62,0,65],[70,0,65,0,74],[72,67,64,0,67,0,72],[73,0,69,0,64,61,57]],3)
compose("dawn",64,[38,34,41,36],[[69,0,62,0,0,65],[70,0,0,69,65],[72,0,0,69,0,65],[67,0,64,0,60]],0)
compose("credits",87,[41,36,38,34],[[65,69,72,0,0,69],[67,0,64,0,60,64],[62,0,65,69,74],[70,0,65,0,62,0,60]],0)
compose("residue",56,[38,39,38,32],[[69,0,0,0,62],[63],[0,0,57,0,58],[56,0,0,0,62]],0)
for name,n,d,hiss in [("impact",45,.34,.34),("shutter",74,.87,.7),("bell",78,2.3,.025),("arc",47,1.32,.58),("tick",76,.135,.04),("rupture",32,1.8,.32)]:
    t=np.arange(int(d*R))/R
    a=tone(n,d,"bell" if name in ("tick","bell") else "knock")
    a+=hiss*tone(60,d,"dust")
    if name=="shutter": a+=.85*np.roll(a,int(R*.128))
    if name in ("arc","rupture","bell","shutter"):
        a+=.42*tone(n+1,d,"fog")+.25*tone(n+6,d,"bell")
    if name in ("arc","rupture"):
        a+=hiss*rng.normal(size=t.size)*np.exp(-4*t/d)*(.55+.42*np.sin(139*t))
    save(name,a*np.minimum(1,(d-t)*100))

