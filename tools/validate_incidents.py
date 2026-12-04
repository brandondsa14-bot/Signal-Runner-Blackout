"""Run independent map, frequency and audio checks on the playable package."""
from array import array
from pathlib import Path
import re
import sys
import wave

from validate_levels import ROOMS, flood
from validate_transmission import analyze, load_map

ROOT = Path(__file__).resolve().parents[1]


def check_pitch(name, target):
    with wave.open(str(ROOT / "assets" / name), "rb") as sound:
        assert sound.getnchannels() == 1 and sound.getsampwidth() == 2
        rate = sound.getframerate()
        samples = array("h", sound.readframes(sound.getnframes()))
        if sys.byteorder != "little":
            samples.byteswap()
    assert max(map(abs, samples)) < 32767
    crossings = [i for i in range(1, len(samples)) if samples[i-1] <= 0 < samples[i]]
    pitch = rate * (len(crossings)-1) / (crossings[-1] - crossings[0])
    assert abs(pitch-target) < 1, (name, pitch)
    return round(pitch, 2)


def main():
    route = analyze(load_map())
    assert route in (ROOT / "tests/playback.odin.in").read_text()
    arena = ROOMS["final_area"]
    start, = (e for e in arena if e["kind"] == "PLAYER")
    floor = flood("final_area", (start["x"], start["y"]))
    blocks = [(e["x"], e["y"], e["w"], e["h"]) for e in arena if e["kind"] == "BLOCKER"]
    assert sorted(blocks) == [(155,170,180,250), (410,275,280,100), (765,170,180,250)]
    for x,y in ((106,295),(373,295),(725,295),(980,295),(542,145),(542,472)):
        assert any((a+16-x)**2 + (b+20-y)**2 < 24**2 for a,b in floor)
    print("ARENA PASS | three solid cover pieces, both side aisles, inner lanes and crossovers")
    calls=[]
    for src in ("carrier_lock","c17_link"):
        for line in (ROOT / "src" / (src+".odin")).read_text().splitlines():
            if "PITCHES :=" in line or "LINK_HITS :=" in line: break
            for pattern in re.findall(r"\{((?:\.(?:RED|BLUE|YELLOW),?\s*){2,})\}",line):
                calls.append("".join({"RED":"1","BLUE":"2","YELLOW":"3"}[key] for key in re.findall("[A-Z]+",pattern)))
    assert len(calls) == len(set(calls)) == 12, calls
    print("MELODY PASS | twelve distinct calls across three stations and the boss",calls)
    for names in (["relay_note_"+k+".wav" for k in "abc"],
                  ["transmission_desk"+k+".wav" for k in "123"],
                  ["transmission_motor"+k+".wav" for k in "123"]):
        print("PITCH PASS |", names[0], [check_pitch(name,t) for name,t in zip(names,(146.83,220,329.63))])


if __name__=="__main__":
    main()

