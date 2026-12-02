"""Check all shipping rooms against their configured floor plan and entry data."""
import json
import re
from collections import deque
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
ACTIVE='entrance reception security archive laboratory detention maintenance processing containment final_area storage bathroom'.split()
ROOMS={n:json.loads((ROOT/'data/levels'/f'{n}.json').read_text())['spawns'] for n in ACTIVE}
SOLID={'WALL','BLOCKER','HIDE_SPOT','DOOR_TRIGGER','SEARCHABLE_CONTAINER','SCANNER_BENCH'}
SKIP={'PLAYER','WALL','BLOCKER','MONSTER_ENTRY','MONSTER_SPAWN','PROCESSING_BRIDGE_LOCK','SIGNAL_BARRIER','LASER_BARRIER'}

def collides(room,pos,enemy=False,closed=False):
    x,y=pos
    x,y,w,h=(x+5,y+12,32,40) if enemy else (x+4,y+10,24,30)
    l,t,r,b=(76,110,1052,547) if room=='entrance' else (45,85,1055,565)
    if x<l or y<t or x+w>r or y+h>b:return True
    solids=SOLID|({'PROCESSING_BRIDGE_LOCK','SIGNAL_BARRIER','LASER_BARRIER','CEMETERY_DOOR'} if closed else set())
    return any(e['kind'] in solids and x<e['x']+e['w'] and x+w>e['x'] and y<e['y']+e['h'] and y+h>e['y'] for e in ROOMS[room])

def distance(p,e):
    x,y=p[0]+16,p[1]+20
    return max(e['x']-x,0,x-e['x']-e['w'])**2+max(e['y']-y,0,y-e['y']-e['h'])**2

def flood(room,start):
    pending=deque([start]);seen={start};floor=[]
    while pending:
        x,y=pending.popleft();floor.append((x,y))
        for dx,dy in ((12,0),(-12,0),(0,12),(0,-12)):
            p=x+dx,y+dy
            if p in seen:continue
            seen.add(p)
            if not collides(room,p):pending.append(p)
    return floor

def validate():
    tested=markers=entry_count=0;edges=set();arrivals=[]
    interaction_radius=json.loads((ROOT/'data/tuning_active.json').read_text())['interact_distance']
    for name,entities in ROOMS.items():
        players=[e for e in entities if e['kind']=='PLAYER']
        assert len(players)==1,name
        start=players[0]['x'],players[0]['y']
        assert not collides(name,start),('checkpoint',name,start)
        floor=flood(name,start)
        for e in entities:
            k=e['kind']
            if k=='DOOR_TRIGGER':
                dest=e['target'].lower();assert dest in ROOMS
                arrivals.append((name,dest,(e['target_x'],e['target_y'])))
                edges.add((name,dest))
            if k.startswith('MONSTER_'):
                assert not collides(name,(e['x'],e['y']),True,True),(name,k,e)
                markers+=1
            if k not in SKIP:
                assert min(distance(p,e) for p in floor)<=interaction_radius**2,(name,k,e)
                tested+=1
        for source,dest,point in [a for a in arrivals if a[1]==name]:
            assert not collides(dest,point),(source,dest,point)
    # The surface connection is a manually uncovered gravestone.
    edges.add(('entrance','reception'));arrivals.append(('entrance','reception',(505,465)))
    for source,dest,p in arrivals:
        assert not collides(dest,p),(source,dest,p)
        assert (dest,source) in edges,(source,dest)
        entry_count+=1
    case=(ROOT/'src/case_leads.odin').read_text().split('PASSAGES :=',1)[1].split('next_passage ::',1)[0]
    mapped={(a.lower(),b.lower()) for a,b in re.findall(r'\{\.(\w+),\.(\w+),',case)}
    assert edges==mapped|{(b,a) for a,b in mapped}
    print(f'MAP PASS | {len(ROOMS)} rooms | {entry_count} directed arrivals | {tested} reachable interactions | {markers} clear Stalker markers')

if __name__=='__main__':validate()
