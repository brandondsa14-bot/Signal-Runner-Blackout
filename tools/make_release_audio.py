"""Regenerate the original release sounds with Python and NumPy. No samples."""
from pathlib import Path
import wave
import numpy as np
out=Path(__file__).resolve().parents[1]/'assets'
hz=22050
rng=np.random.default_rng(214)
def write(name,s):
    with wave.open(str(out/(name+'.wav')),'wb') as f:
        f.setparams((1,2,hz,0,'NONE','not compressed'))
        f.writeframes(np.rint(np.clip(s,-1,1)*32767).astype('<i2').tobytes())
def t(sec):return np.arange(round(sec*hz))/hz
def sin(t,f):return np.sin(2*np.pi*t*f)
a=t(8);noise=rng.normal(0,1,len(a));low=np.convolve(noise,np.ones(48)/48,'same')
write('annex_tone',0.09*sin(a,55)+0.026*sin(a,110)*(1+.3*sin(a,.25))+.029*low)
write('rain_line',.16*low+.028*noise+.055*sin(a,41)*np.power((1+sin(a,.125))/2,9))
for name,f in [('carrier_red',196),('carrier_blue',392),('carrier_yellow',294),('evidence_click',587),('radio_tick',790)]:
    a=t(.38);env=(1-np.exp(-80*a))*np.exp(-12*a);tone=sin(a,f)+.28*sin(a,f*1.5)
    if name=='radio_tick':tone=.6*tone+.18*rng.normal(0,1,len(a))
    write(name,.26*tone*env)
a=t(.18);write('boot',(.21*sin(a,71)+.052*rng.normal(0,1,len(a)))*(1-np.exp(-270*a))*np.exp(-26*a))
a=t(.65);write('locker_beat',.23*(np.exp(-25*a)*sin(a,57)+np.where(a>.21,np.exp(-24*np.maximum(0,a-.21))*sin(a,66),0)))
a=t(.42);write('relay_door',(.15*sin(a,94)+.065*rng.normal(0,1,len(a)))*np.exp(-17*a)+.06*sin(a,39)*np.sin(np.pi*a/.42)**2)
a=t(.33);write('heavy_step',(.26*sin(a,49)+.08*rng.normal(0,1,len(a)))*(1-np.exp(-100*a))*np.exp(-15*a))
a=t(6);coda=np.zeros_like(a)
for beat,note in ((0,146.83),(.65,220),(1.4,246.94),(2.6,196),(3.2,146.83)):
    age=np.maximum(a-beat,0);coda+=(a>beat)*.16*(1-np.exp(-9*age))*np.exp(-1.4*age)*(sin(age,note)+.18*sin(age,note*2))
write('case_coda',coda)
