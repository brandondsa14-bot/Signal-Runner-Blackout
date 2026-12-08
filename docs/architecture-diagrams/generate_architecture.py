"""Generate the repository's architecture.svg using Python 3 (standard library only)."""
from pathlib import Path
from html import escape

W,H=1440,1120
P=['<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="1120" viewBox="0 0 1440 1120" role="img" aria-labelledby="title desc">', '<title id="title">Signal Runner: Blackout — software architecture</title>', '<desc id="desc">Runtime initialization, frame update, shared game state, gameplay modules, audio, rendering, external data and offline validation. Arrows summarize responsibilities, not an exhaustive call graph.</desc>', '<defs><marker id="arrow" markerWidth="9" markerHeight="9" refX="7" refY="4.5" orient="auto"><path d="M0 0 L8 4.5 L0 9 Z" fill="#546a76"/></marker></defs>']
def rect(x,y,w,h,fill,stroke='none',r=9): P.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="1.4"/>')
def txt(x,y,s,size=18,fill='#243b48',weight=400,anchor='start',mono=False): P.append(f'<text x="{x}" y="{y}" fill="{fill}" font-family="'+('DejaVu Sans Mono, monospace' if mono else 'DejaVu Sans, Arial, sans-serif')+f'" font-size="{size}" font-weight="{weight}" text-anchor="{anchor}">{escape(s)}</text>')
def arrow(d,dash=False): P.append(f'<path d="{d}" fill="none" stroke="#546a76" stroke-width="2.2"'+(' stroke-dasharray="7 5"' if dash else '')+' marker-end="url(#arrow)"/>')
def card(x,y,w,h,title,files,lines,accent='#347a77',fill='#fff'):
    rect(x,y,w,h,fill,'#c8d4d9');rect(x,y,5,h,accent,r=2)
    txt(x+18,y+29,title,20,accent,700)
    for i,f in enumerate(files): txt(x+18,y+53+18*i,f,14,'#3b5561',400,mono=True)
    start=y+53+18*len(files)+8
    for i,line in enumerate(lines): txt(x+18,start+21*i,line,15)
def section(y,n,title,sub):
    txt(40,y,n,17,'#347a77',700);txt(85,y,title,22,'#243b48',700);txt(420,y,sub,15,'#526773')
rect(0,0,W,H,'#f2f5f6',r=0);rect(0,0,W,104,'#354750',r=0)
txt(40,45,'SIGNAL RUNNER: BLACKOUT',29,'#ffffff',700);txt(40,77,'Software architecture  /  Odin + raylib  /  final player-experience build',18,'#d1e1e1')
section(138,'01','Startup & external data','Initialize once; room data is loaded on transitions.')
card(40,154,432,110,'Configuration','data/levels/*.json|data/tuning*.json'.split('|'),['load_tuning() / load_level_file()'], '#347a77')
card(504,154,432,110,'Application entry',['src/main.odin'],['Window, audio, frame texture, new_game()'], '#3a647c')
card(968,154,432,110,'Shared resources',['src/resources.odin  •  assets/'],['Load once; textures, fonts, sounds, music'], '#826327')
arrow('M472 209 H504');arrow('M968 209 H936');arrow('M720 264 V291')
section(310,'02','Frame loop','Input + clamped frame time → update → audio mix → render.')
# actual runtime row
for x,title,sub,accent in [(40,'Input + dt','raylib polling / GetFrameTime()','#3a647c'),(390,'update_game()','game state, world, dispatch','#347a77'),(740,'update_sound_mix()','cue selection / volume','#826327'),(1090,'render_game()','world + UI → frame texture','#735e8b')]:
    rect(x,328,310,76,'#ffffff','#c8d4d9');txt(x+15,356,title,20,accent,700);txt(x+15,381,sub,14)
for x in [350,700,1050]: arrow(f'M{x} 366 H{x+40}')
# loop back from render to input, lower boundary
arrow('M1245 404 V425 H195 V404',True)
arrow('M545 404 V450 H720 V462')
rect(40,463,1360,84,'#e1ebef','#adc4ce');txt(60,491,'03   Shared Game state — src/game.odin',23,'#294d60',700);txt(60,519,'Room_ID · Game_State · fixed entity array · inventory/evidence flags · Enemy_AI · Mirror_Link · Tuning · Dispatch · Resources',16)
# six modules arranged in 3 columns with fan-out via short connectors
for x in [260,720,1180]: arrow(f'M{x} 547 V568')
card(40,568,432,150,'World & movement',['game.odin  /  entities.odin','data.odin  /  navigation.odin'],['AABB collision, axis-separated motion','Room transitions, spawn and path checks'])
card(504,568,432,150,'Scanner & progression',['puzzles.odin  /  items.odin','carrier_lock.odin  /  field_stations.odin'],['Red / blue / yellow, item gates','Musical calls, calibration, rover'])
card(968,568,432,150,'Stalker AI',['ai.odin  /  states.odin','navigation.odin  /  balance.odin'],['Eight-state FSM; sight, noise, last seen','Dijkstra around visible obstacle corners'],'#a45050')
# lower row relationships through shared state (not direct calls)
for x in [260,720,1180]: arrow(f'M{x} 718 V739',True)
card(40,739,432,150,'Investigation & guidance',['case_leads.odin  /  dispatch_guidance.odin','field_notes.odin  /  adaptive_marker.odin'],['Lead dependencies and gated room graph','Guidance modes, notes, route markers'],'#3a647c')
card(504,739,432,150,'Boss & recovery',['c17_link.odin  /  mirror_waves.odin','game.odin  /  last_call.odin'],['Warning → exposed → down → reply','Five hearts; checkpoint / evacuation'],'#a45050')
card(968,739,432,150,'Presentation & audio',['ui.odin  /  facility_art.odin / annex_art.odin','room_presentation.odin  /  score.odin'],['Textures, lighting, HUD and prompts','State-driven music and horror feedback'],'#735e8b')
section(925,'04','Verification & iteration','Offline tools are not required by the runtime.')
card(40,943,660,106,'Telemetry',['src/telemetry.odin  →  telemetry/*.csv'],['Captures, escapes, hints, retries and session timing'],'#826327')
card(740,943,660,106,'Validation / balance evidence',['tools/validate_*.py  /  tools/run_qa.py'],['Room reachability, puzzle/encounter checks and playback'],'#826327')
arrow('M700 995 H740',True)
txt(40,1083,'Solid arrows: runtime or input flow   ·   Dashed arrows: loop / conceptual state or testing relationship',14,'#526773')
txt(1400,1083,'Subsystem view — not a literal call graph',14,'#526773',400,'end')
P.append('</svg>')
Path(__file__).resolve().parent.parent.joinpath('architecture.svg').write_text('\n'.join(P)+'\n',encoding='utf-8')
