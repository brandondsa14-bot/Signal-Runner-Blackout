"""Prove the shipped rover map using (column, row, frequency, credential) states."""
from collections import deque
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
DIRECTIONS = {"R": (1, 0), "D": (0, 1), "L": (-1, 0), "U": (0, -1)}


def load_map():
    text = (ROOT / "src/field_stations.odin").read_text()
    block = text.split("VENT_MAP :=", 1)[1].split("}", 1)[0]
    return re.findall(r'"([#.123OSXK@+]+)"', block)


def analyze(grid):
    w = len(grid[0])
    assert all(len(row) == w for row in grid)
    assert set(grid[0] + grid[-1]) == {"#"} and all(r[0] == r[-1] == "#" for r in grid)
    def locate(ch):
        cells = [(x,y) for y,row in enumerate(grid) for x,c in enumerate(row) if c == ch]
        assert len(cells) == 1
        return cells[0]
    start = (*locate("S"), 0, False)
    dock = locate("X")
    def moves(state):
        x,y,b,cargo = state
        tile = grid[y][x]
        if tile in "S@KX":
            for n in (1,2,3):
                if n != b:
                    yield str(n), (x,y,n,cargo)
        if tile == "K" and not cargo:
            yield "E", (x,y,b,True)
        for k,(dx,dy) in DIRECTIONS.items():
            xx,yy = x+dx,y+dy
            ch = grid[yy][xx]
            if ch == "#" or (ch == "O" and cargo) or (ch == "+" and not cargo): continue
            if ch in "123" and int(ch) != b: continue
            yield k, (xx,yy,b,cargo)
    def explore(forbid=None):
        q=deque([start]); previous={start:None}; back={}; goal=None
        while q:
            node=q.popleft()
            if node[:2] == dock and node[3] and goal is None: goal=node
            for key,nxt in moves(node):
                if key == forbid: continue
                back.setdefault(nxt,[]).append(node)
                if nxt not in previous:
                    previous[nxt]=(key,node);q.append(nxt)
        return goal,previous,back
    goal,path,back=explore()
    assert goal, "Extraction is unreachable"
    finish={s for s in path if s[:2]==dock and s[3]};q=deque(finish)
    while q:
        for parent in back.get(q.popleft(),[]):
            if parent not in finish: finish.add(parent);q.append(parent)
    assert finish == set(path), f"{len(path)-len(finish)} reachable states cannot recover"
    for band in "123": assert explore(band)[0] is None, f"band {band} is optional"
    steps=[]
    while path[goal]:
        key, goal=path[goal];steps.append(key)
    route="".join(reversed(steps))+"E"
    print(f"Rover proof: {len(path)} reachable position/band/cargo states, all can extract. All three bands necessary.")
    print("Shortest safe command sequence:",route)
    return route


if __name__ == "__main__":
    analyze(load_map())
