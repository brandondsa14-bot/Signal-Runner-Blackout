// field_notes.odin — Pocket notebook: presents discovered records, scanner hints and evidence-related guidance. Notes depend on investigation progress.

package main

import rl "vendor:raylib"

Note :: enum {GATE,POWER,BENCH,ROUTER,SHELF,HATCH,LAB,DETENTION,RELAY,BRIDGE,NODES,MIRROR}
Note_Entry :: struct {title,record,source:cstring}
FIELD_NOTES := [Note]Note_Entry{
 .GATE={"Visitor barrier","1 RED opens the lower partition. Use the visitor key at the iron gate.","Check the green visitor terminal."},
 .POWER={"Reception supply","20A ceramic fuse. Fit it at the southeast panel with E.","Search the southeast in Reception or check its electrical memo."},
 .BENCH={"Scanner commissioning","E opens the line. Echo its numbered lamps. Red powers, blue reads, yellow opens.","Examine the west test bench. Each socket is labelled."},
 .ROUTER={"Security handover","1 RED  >  2 BLUE  >  3 YELLOW  >  2 BLUE. Submit each with E.","Read the night-shift handover card in the west Security desk."},
 .SHELF={"East shelf coating","2 BLUE + F at the east shelf reveals the erased access code.","Read the loose records note or inspect the reference shelf in Records."},
 .HATCH={"M-04 service reader","Present M-04. Listen first, then repeat the numbered lamps. R replays a call.","Check the east mirror cabinet in the Staff Bathroom."},
 .LAB={"Calibration recording","Receiver A: 2 BLUE    B: 1 RED    C: 3 YELLOW. E sets each receiver.","Listen to the northwest recorder in Medical Laboratory."},
 .DETENTION={"Cell-lock bus","Code 731 is on file. Use 3 YELLOW + F at the southwest cell-lock bus.","Read the coated shelf in Records and the label on the cell-lock bus."},
 .RELAY={"Relay 3 service","Fit the flathead. 1 RED + F wakes Relay 3. Echo past the pause.","Read the Relay 3 placard beside the northeast panel."},
 .BRIDGE={"West-bank bridge","2 BLUE + E vents the line. Then 3 YELLOW + E engages the bridge.","Inspect the east-bank manifest in Waste Processing."},
 .NODES={"Tank isolation plate","West A: 3 YELLOW    South B: 2 BLUE    East C: 1 RED. F or E in any order.","Examine the observation glass at the Containment tank."},
 .MIRROR={"Evidence mirror","2 BLUE + F decrypts. E opens the carrier link. SPACE fires on mint. Get close and press E within 5s. Echo all five calls.","Read C-17 in Containment and examine the mirror."},
}
note_known :: proc(g:^Game,n:Note)->bool {
    switch n {
    case .GATE:return g.has_cemetery_key
    case .POWER:return g.reception_fuse_collected || g.reception_power || .POWER in g.inscribed
    case .BENCH:return .BENCH in g.inscribed || g.casework.induction==3
    case .ROUTER:return g.security_clue_read || g.security_keycard
    case .SHELF:return .SHELF in g.inscribed || g.archive_code_known
    case .HATCH:return inventory_has(g,.RELAY_BADGE)
    case .LAB:return g.lab_audio_log
    case .DETENTION:return g.archive_code_known && (.DETENTION in g.inscribed || g.detention_locks_bypassed)
    case .RELAY:return g.prop_interactions[int(Prop_ID.MAINTENANCE_SIGN)]>0 || g.stations.board_opened
    case .BRIDGE:return g.processing_bridge_extended || .BRIDGE in g.inscribed || g.prop_interactions[int(Prop_ID.PROCESSING_MANIFEST)]>0
    case .NODES:return g.containment_solved || g.prop_interactions[int(Prop_ID.CONTAINMENT_GLASS)]>0
    case .MIRROR:return g.final_decrypted || .MIRROR in g.inscribed
    }
    return false
}
note_for_lead :: proc(l:Lead)->(Note,bool) {
    #partial switch l {
    case .BARRIER:return .GATE,true
    case .FUSE,.POWER:return .POWER,true
    case .INDUCTION:return .BENCH,true
    case .ROUTER:return .ROUTER,true
    case .COATING:return .SHELF,true
    case .ECHO:return .HATCH,true
    case .A,.B,.C:return .LAB,true
    case .LOCK_BUS:return .DETENTION,true
    case .COVER,.RELAY:return .RELAY,true
    case .NODE_A,.NODE_B,.NODE_C:return .NODES,true
    case .DECRYPT:return .MIRROR,true
    }
    return .GATE,false
}
nearby_note :: proc(g:^Game)->(Note,bool) {
    if g.player_index<0 {return .GATE,false}
    best:=f32(136*136);winner:=Note.GATE;found:=false
    for i in 0..<g.entity_count {
        e:=&g.entities[i];if !e.active {continue}
        n:Note
        #partial switch e.kind {
        case .SIGNAL_BARRIER:n=.GATE
        case .FUSE_ITEM,.POWER_PANEL:n=.POWER
        case .SCANNER_BENCH:n=.BENCH
        case .SECURITY_CONSOLE,.LASER_BARRIER:n=.ROUTER
        case .ARCHIVE_HIDDEN_CLUE:n=.SHELF
        case .DOOR_TRIGGER:if !is_archive_reader(g,e) {continue};n=.HATCH
        case .LAB_RECEIVER_A,.LAB_RECEIVER_B,.LAB_RECEIVER_C:n=.LAB
        case .DETENTION_CONSOLE:n=.DETENTION
        case .MAINT_PANEL:n=.RELAY
        case .PROCESSING_CONSOLE:n=.BRIDGE
        case .CONTAINMENT_NODE_A,.CONTAINMENT_NODE_B,.CONTAINMENT_NODE_C:n=.NODES
        case .FINAL_TERMINAL:n=.MIRROR
        case:continue
        }
        d:=interaction_distance_sq(g,e)
        if d<best {best=d;winner=n;found=true}
    }
    return winner,found
}
draw_pocket_note :: proc(g:^Game) {
    if modal_active(g)||guidance_threat(g)||g.player_hidden||g.link.phase!=.IDLE {return}
    n,found:=nearby_note(g);if !found {return}
    note:=FIELD_NOTES[n]
    heading:cstring="LEAD";words:=note.source;colour:=SLATE
    if note_known(g,n) {heading="FILED";words=note.record;colour=MINT}
    // Replaces the static key legend for this interaction. Gold E/Q keeps its own band.
    rl.DrawRectangle(12,611,1076,27,INK)
    rl.DrawText(heading,22,618,12,colour)
    draw_text_wrapped(words,85,615,671,15,17,PAPER,1,g.resources.body)
    rl.DrawText("N  NOTES",780,618,11,AMBER)
}
draw_notes_tabs :: proc(g:^Game) {
    tabs:=[3]cstring{"CURRENT LEAD","SCANNER NOTES","FILED EVIDENCE"}
    for tab,i in tabs {
        x:=i32(126+i*230);c:=SLATE
        if i==g.casework.notes_tab {rl.DrawRectangle(x,177,216,28,{42,66,67,255});c=MINT}
        panel_type(g,tab,x+8,184,13,c)
    }
    panel_type(g,"UP / DOWN  Section",822,185,13,SLATE)
}
draw_note_book :: proc(g:^Game) {
    if g.casework.notes_tab==0 {draw_guide(g);draw_notes_tabs(g);return}
    if g.casework.notes_tab==2 {
        desk_frame("MARSHALL PD / NOTES / EVIDENCE","Recovered exhibits")
        for i in 0..<4 {
            id:=Evidence_ID(g.casework.notes_evidence_page*4+i)
            y:=i32(217+73*i)
            if !evidence_has(g,id) {panel_type(g,"Unfiled exhibit",126,y,14,SLATE);continue}
            d:=evidence_def(id);kind:cstring="OPTIONAL"
            if d.mandatory {kind="CASE REQUIRED"}
            objective_line(g,d.title,126,y,630,18,PAPER)
            panel_type(g,kind,785,y+3,12,MINT)
            draw_text_wrapped(d.summary,126,y+22,825,14,15,SLATE,3,g.resources.body)
        }
        draw_notes_tabs(g)
        desk_footer(rl.TextFormat("LEFT / RIGHT Page %d of 3     I Log     N / ESC Close",i32(g.casework.notes_evidence_page+1)))
        return
    }
    desk_frame("MARSHALL PD / NOTES / SCANNER","Recovered field notes")
    n:=g.note_cursor;entry:=FIELD_NOTES[n]
    rl.DrawText(rl.TextFormat("%02d / %02d",i32(n)+1,i32(len(Note))),126,220,15,SLATE)
    known:=note_known(g,n)
    related:=false
    if active,ok:=note_for_lead(active_lead(g));ok && active==n {related=true}
    if nearby,ok:=nearby_note(g);ok && nearby==n {related=true}
    title:=entry.title
    if !known && !related {title="Unfiled note"}
    rl.DrawText(title,126,257,25,PAPER)
    if known {
        rl.DrawText("FILED IN THIS CASE",126,310,15,MINT)
        draw_text_wrapped(entry.record,126,350,807,22,29,PAPER,4,g.resources.body)
    } else {
        rl.DrawText("SOURCE STILL OUTSTANDING",126,310,15,AMBER)
        source:cstring="Discover more of the investigation to unlock this note."
        if related {source=entry.source}
        draw_text_wrapped(source,126,350,807,22,29,PAPER,4,g.resources.body)
    }
    draw_notes_tabs(g)
    desk_footer("LEFT / RIGHT Browse sources     I Log     N / ESC Close")
}
open_note_book :: proc(g:^Game) {
    if n,ok:=nearby_note(g);ok {g.note_cursor=n}
    else if n,ok:=note_for_lead(active_lead(g));ok {g.note_cursor=n}
    g.casework.notes_tab=0;g.casework.guide_depth=0;g.casework.notes_hint_recorded=false
    g.objectives_open=false;g.casework.page=.NOTES
}
