"""Synthesize the M-04 musical controls and feedback. Python standard library only."""
from array import array
from math import exp, pi, sin
from pathlib import Path
import sys
import wave

ASSETS = Path(__file__).resolve().parents[1] / "assets"
RATE = 22050

def tone(t, pitch):
    return sin(2*pi*pitch*t) + .15*sin(4*pi*pitch*t) + .06*sin(6*pi*pitch*t)

def render(name, length, events):
    samples = array("h")
    for index in range(round(length*RATE)):
        t = index/RATE
        v = 0
        for start, duration, pitch, gain in events:
            age = t-start
            if 0 <= age < duration:
                envelope = min(age/.014, 1, (duration-age)/.075) * exp(-3.4*age)
                v += gain*envelope*tone(age, pitch)
        samples.append(round(32767*max(-1,min(1,v))))
    if sys.byteorder != "little":
        samples.byteswap()
    with wave.open(str(ASSETS/(name+".wav")), "wb") as output:
        output.setparams((1,2,RATE,0,"NONE","not compressed"))
        output.writeframes(samples.tobytes())

if __name__ == "__main__":
    for key,pitch in (("a",146.83),("b",220.0),("c",329.63)):
        render("relay_note_"+key, .48, [(0,.47,pitch,.56)])
    render("relay_accept", .54, [(0,.24,440,.26),(.17,.34,659.26,.27)])
    render("relay_mismatch", .31, [(.035,.14,124,.26),(.15,.16,104,.24)])
