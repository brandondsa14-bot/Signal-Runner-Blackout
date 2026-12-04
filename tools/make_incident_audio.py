"""Synthesize the low C-17 detection growl and the emergency supply locator."""
from math import exp, pi, sin
from pathlib import Path
import random
import struct
import wave
out = Path(__file__).resolve().parents[1] / 'assets'
def write(name, duration, waveform):
    rate = 22050
    with wave.open(str(out / (name + '.wav')), 'wb') as sample:
        sample.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
        data = bytearray()
        for i in range(int(rate * duration)):
            t = i/rate
            envelope = min(1, t/.035, (duration-t)/.075)
            data.extend(struct.pack('<h', int(24000*envelope*waveform(t))))
        sample.writeframes(data)
if __name__ == '__main__':
    noise = random.Random(217)
    write('stalker_growl', .78, lambda t: exp(-1.4*t)*(.36*sin(2*pi*(93*t-16*t*t)+.9*sin(15*t))+
          .17*sin(2*pi*174*t)+.09*noise.uniform(-1,1))*(.8+.2*sin(42*t)))
    write('emergency_locator', .14, lambda t: .4*exp(-13*t)*sin(2*pi*547*t))
