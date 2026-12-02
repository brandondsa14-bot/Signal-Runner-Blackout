"""Rebuild the original field recordings and dispatch chime. Python standard library."""
from array import array
from math import exp, pi, sin
from pathlib import Path
import random
import sys
import wave

RATE = 22050
ASSETS = Path(__file__).resolve().parents[1] / "assets"

def render(name, length, sample):
    out = array("h")
    for i in range(round(length * RATE)):
        t = i / RATE
        taper = max(0, min(t / .008, (length - t) / .035, 1))
        out.append(round(32767 * taper * max(-.95, min(.95, sample(t)))))
    if sys.byteorder != "little":
        out.byteswap()
    with wave.open(str(ASSETS / (name + ".wav")), "wb") as wav:
        wav.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        wav.writeframes(out.tobytes())

def drop(t):
    return sum(.34 * gain * exp(-12 * (t-start)) *
               sin(2*pi*(1120*(t-start) - 55*exp(-18*(t-start))/18))
               for start,gain in ((0,1),(.19,.38),(.38,.16)) if t>=start)

def relay(t):
    return sum(gain*exp(-26*(t-a))*(sin(2*pi*145*(t-a)) + .33*sin(2*pi*947*(t-a)))
               for a,gain in ((0,.3),(.14,.18),(.32,.1)) if t>=a)

def chime(t):
    return sum(gain*exp(-17*(t-a))*sin(2*pi*hz*(t-a))
               for a,gain,hz in ((0,.29,622),(.09,.26,932)) if t>=a)

if __name__ == "__main__":
    rng=random.Random(214)
    render("field_drip",.84,drop)
    render("field_contactor",.62,relay)
    render("field_vent",1.65,lambda t: (.14*sin(2*pi*81*t)+.055*sin(2*pi*164*t)
           +.038*rng.uniform(-1,1))*(sin(pi*t/1.65)**2))
    render("dispatch_filed",.42,chime)
    render("dispatch_checkpoint",.63,lambda t: chime(t)*.72 +
           (.24*exp(-14*(t-.24))*sin(2*pi*466*(t-.24)) if t>=.24 else 0))
