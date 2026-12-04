package main

import rl "vendor:raylib"

// Order is the default dispatch route. Completion always reads the actual case.
Lead :: enum {
    TERMINAL, BARRIER, GATE, SHAFT, STAIRS, FUSE, POWER, INDUCTION, BADGE, SECURITY_DOOR,
    MANUAL, CARD, ROUTER, BRASS, ARCHIVE_DOOR, INTAKE, COATING, LENA, WASH_BADGE, ECHO,
    TAPE, A, B, C, EVAN, LOCK_BUS, CELL_KEY, BAG, LEAH, DRIVER, COVER,
    RELAY, MATEO, NODE_A, NODE_B, NODE_C, LOG, DECRYPT, COUNTER, RELEASE, SURFACE,
}
Lead_Note :: struct {room: Room_ID, title, object, clue, action: cstring}
LEADS := [Lead]Lead_Note{
 .TERMINAL={.ENTRANCE,"Trace the cemetery call","Visitor terminal / upper left","A green screen glows inside the gatehouse.","Move with WASD or arrows. Approach the green terminal and press E."},
 .BARRIER={.ENTRANCE,"Cross the gatehouse","Red partition / lower gap","A single carrier stripe runs through the barrier.","Press 1 to enable RED. Walk through the lower gap in the partition."},
 .GATE={.ENTRANCE,"Open the cemetery gate","Iron gate / right edge of gatehouse","The terminal key bears the gatekeeper's crest.","Approach the right-hand gate. Press E when its brackets appear."},
 .SHAFT={.ENTRANCE,"Investigate the caller's marker","Cross-marked grave / far right","One stone has fresh earth at its base.","Walk east onto the grass. Inspect the marked grave three times with E."},
 .STAIRS={.ENTRANCE,"Follow the buried signal","Stair under the grave","Warm air rises from the opening.","Press E at the opened grave to descend to Reception."},
 .FUSE={.RECEPTION,"Bring the lights back","Loose ceramic fuse / southeast floor","A fuse has rolled out of the dark power cabinet.","Take the small striped 20A fuse beside the southeast power panel with E. Q changes targets."},
 .POWER={.RECEPTION,"Bring the lights back","Power panel / southeast","The empty socket is stamped 20A.","Press E at the power panel, choose 20A Ceramic Fuse with the arrows and confirm with Enter."},
 .INDUCTION={.RECEPTION,"Commission the police scanner","Carrier bench / west wall","Dispatch can trace a live receiver. The bench plays a test call first.","Press E at the west bench. Listen to each call, then echo its lit keys from left to right. R replays."},
 .BADGE={.RECEPTION,"Get staff access","Reception desk drawer / centre","The staff clerk signed out, but left the drawer unlocked.","E at Reception Desk Drawer. Choose Reception staff ID, press Enter to take it. I closes."},
 .SECURITY_DOOR={.RECEPTION,"Reach the night-shift station","Staff door / north wall","Its reader carries the same crest as the clerk's badge.","E at the north door. Select Old Employee ID Badge and Enter. E again to enter."},
 .MANUAL={.SECURITY,"Learn the three carriers","Security officer desk / west","The router has four sockets. The operator kept instructions at the desk.","E at Security Officer Desk. Inspect Frequency Router instructions with Enter."},
 .CARD={.SECURITY,"Find the night-shift order","Handover card / west desk drawer","Harrow underlined four verbs in his handover.","Open the same desk. Inspect Night-shift handover card with Enter. I closes."},
 .ROUTER={.SECURITY,"Release the security keycard","Frequency router / centre","The handover tells you which carrier to transmit in each slot.","At the router, tap 1 E, 2 E, 3 E, 2 E. Then pilot the rover to CARD. Take it with E and return to DOCK via the freight shutter."},
 .BRASS={.RECEPTION,"Get into Records","Rusted brass key / Reception desk drawer","Security unlocked the reader, but Records still uses a physical key.","At the central Reception desk, take Rusted brass key with Enter. Keep it for the east Records door."},
 .ARCHIVE_DOOR={.RECEPTION,"Get into Records","Archive door / east wall","The archive key fits the second lock.","At the east door press E, select Rusted Brass Archive Key and Enter. E again to enter."},
 .INTAKE={.ARCHIVE,"Identify the four civilian intakes","Intake index / centre desk","Four carbon copies remain in the file tray.","Approach the desk in the middle of Records. Press E on the intake records."},
 .COATING={.ARCHIVE,"Recover the Detention access code","Eastern records shelf / upper right","Erased numbers in the east stacks reflect the evidence carrier.","At the rightmost bookcase press 2 for BLUE, then F. Code 731 is stored automatically."},
 .LENA={.ARCHIVE,"Locate Lena Park","Service shaft / northeast end of the stacks","Lena's transfer tag names a shaft beside the erased shelf.","With the files and shelf code recovered, press E at the woman's camera by the east shaft."},
.WASH_BADGE={.BATHROOM,"Recover the relay operator's badge","Lost property / east mirror cabinet","The Archive hatch carries a staff note: M-04 turned in to the bathroom, through the north door.","In the Staff Bathroom, search LOST PROPERTY above the cracked east basin with E. Take Old Security Badge M-04 with Enter, then close with I."},
 .ECHO={.ARCHIVE,"Authenticate the Maintenance hatch","M-04 reader / south service door","A badge identifies the operator. The intercom then asks the scanner to answer three calls.","E at the south door. Present Old Security Badge M-04. Watch each call, then echo its pitches with 1, 2 and 3. R repeats it. There is no time limit."},
  .TAPE={.LABORATORY,"Trace the groundskeeper's transfer","Calibration recording / northwest","The recorder has three tracks, one for each labelled receiver.","Enter Medical Laboratory from Security's east door. Press E on the northwest recording."},
 .A={.LABORATORY,"Align the laboratory receivers","Receiver A / left","The recording calls for the evidence carrier first.","Stand beside A. Select 2 BLUE and press E to tune A."},
 .B={.LABORATORY,"Align the laboratory receivers","Receiver B / centre","The middle station measures the power feed.","Stand beside B. Select 1 RED and press E to tune B."},
 .C={.LABORATORY,"Align the laboratory receivers","Receiver C / right","The last station authenticates the response.","Stand beside C. Select 3 YELLOW and press E to tune C."},
 .EVAN={.LABORATORY,"Identify the observation patient","Observation cot / lower left","The groundskeeper's cap and an isolation cartridge lie on the cot.","After playing the recording and aligning A, B and C, select 2 and press F at the cot. Read Evan's recovered wrist recording."},
 .LOCK_BUS={.DETENTION,"Open the Observation wing","Cell-lock bus / southwest","The code and security card authorize a lock-carrier pulse.","Enter the Lab's south door. At the southwest control box select 3 YELLOW and press F."},
 .CELL_KEY={.DETENTION,"Recover the mechanical override","Cell key / north-centre aisle","The electronic release unlatched the key rack.","Press E on the numbered key between the upper cells."},
 .BAG={.DETENTION,"Identify Cell 04's occupant","Cell 04 belongings / southeast","A matching number is stitched into the evidence bag.","Press E on the Cell 04 belongings in the southeast. The bag holds the Maintenance Badge."},
 .LEAH={.DETENTION,"Find the caller alive","Observation recess / east side","A voice finishes the transmission from the gate. The seal matches the transfer.","With Lena's seal and the Cell 04 belongings, press E at the EMT. Ask about the call, then reassure her and arrange the lift."},
 .DRIVER={.MAINTENANCE,"Restore the service circuit","Flathead / northwest tool bench","A service sketch shows a removable relay cover.","Exit Detention west. Press E on the flathead screwdriver on the northwest bench."},
 .COVER={.MAINTENANCE,"Expose Relay 3","Relay panel / northeast bench","The service cover has two flathead screws.","Press E at Relay Panel 3. Select Flathead Screwdriver, then Enter."},
 .RELAY={.MAINTENANCE,"Restore the service circuit","Open Relay 3 / northeast bench","The breaker responds to the power carrier.","Select 1 and press F at the open panel. Echo both motor calls. A pause needs no key."},
 .MATEO={.MAINTENANCE,"Find Mateo Ruiz","Relay service recess / east aisle","The restored inspection light falls on a striped work coat.","Press E beside Mateo in the east service recess. Recover his insulated bridge."},
 .NODE_A={.CONTAINMENT,"Isolate the C-17 archive","Node A / west of the tank","The node's faceplate identifies an access circuit.","Enter Maintenance's south door. At the left node select 3 YELLOW and press E."},
 .NODE_B={.CONTAINMENT,"Isolate the C-17 archive","Node B / below the tank","The lower node is the archive carrier.","At the node below the tank select 2 BLUE and press E."},
 .NODE_C={.CONTAINMENT,"Isolate the C-17 archive","Node C / east of the tank","The last node feeds the power bus.","At the right node select 1 RED and press E."},
 .LOG={.CONTAINMENT,"Identify the Clay Stalker","C-17 archive / southeast","The tank archive lets you read the original guard's name.","When all three nodes light, press E at the southeast C-17 log."},
 .DECRYPT={.FINAL_AREA,"Preserve Vale's orders","Evidence mirror / centre","The same carrier that recovered the erased code can read the mirror.","Go south from Containment. Beside the central mirror select 2 BLUE and press F."},
 .COUNTER={.FINAL_AREA,"Break the C-17 carrier link","Decrypted evidence mirror / centre","Voss answers the line. The mirror can reflect his carrier back.","E opens the guard locker. Evade the marks, land shots with Space once the shell opens, then approach and press E. Echo the lamps. A wrong note wakes the shell."},
 .RELEASE={.FINAL_AREA,"Transmit and open the emergency shutter","Evidence mirror / centre","Leah's handset is paired with dispatch. A transmission powers the release.","Press E on the decrypted mirror. The evidence is sent and the surface return begins."},
 .SURFACE={.ENTRANCE,"Reach Leah at the surface call box","Visitor terminal / west gatehouse","Follow the illuminated exit bars uphill. Leah is on the lift circuit.","Follow M's marked route to Reception's south stair. Cross west through the iron gate and lower partition. Press E at the visitor terminal."},
}
lead_done :: proc(g:^Game, s:Lead)->bool {
 switch s {
 case .TERMINAL:return g.has_cemetery_key
 case .BARRIER:return g.red_signal_on || g.hidden_stair_found
 case .GATE:return g.cemetery_door_open
 case .SHAFT:return g.hidden_stair_found
 case .STAIRS:return g.explored_rooms[int(Room_ID.RECEPTION)]
 case .FUSE:return g.reception_fuse_collected
 case .POWER:return g.reception_power
 case .INDUCTION:return g.casework.induction==3
 case .BADGE:return inventory_has(g,.EMPLOYEE_BADGE)
 case .SECURITY_DOOR:return g.security_door_unlocked
 case .MANUAL:return g.security_instructions_read || g.security_unlocked
 case .CARD:return g.security_clue_read || g.security_unlocked
 case .ROUTER:return g.security_unlocked && g.security_keycard
 case .BRASS:return inventory_has(g,.ARCHIVE_KEY)
 case .ARCHIVE_DOOR:return g.archive_door_unlocked
 case .INTAKE:return g.archive_records
 case .COATING:return g.archive_code_known
 case .LENA:return inventory_has(g,.TRANSFER_SEAL)
 case .WASH_BADGE:return inventory_has(g,.RELAY_BADGE)
 case .ECHO:return hatch_unlocked(g)
 case .TAPE:return g.lab_audio_log
 case .A:return g.lab_receiver_a
 case .B:return g.lab_receiver_b
 case .C:return g.lab_receiver_c
 case .EVAN:return inventory_has(g,.ISOLATOR)
 case .LOCK_BUS:return g.detention_locks_bypassed
 case .CELL_KEY:return g.has_cell_key
 case .BAG:return g.has_personal_effects
 case .LEAH:return inventory_has(g,.HANDSET)
 case .DRIVER:return g.has_screwdriver
 case .COVER:return g.maintenance_panel_open
 case .RELAY:return g.maintenance_online
 case .MATEO:return inventory_has(g,.BRIDGE)
 case .NODE_A:return g.containment_node_a
 case .NODE_B:return g.containment_node_b
 case .NODE_C:return g.containment_node_c
 case .LOG:return g.has_experiment_log
 case .DECRYPT:return g.final_decrypted
 case .COUNTER:return g.link.broken==len(LINK_CALLS)
 case .RELEASE:return g.case_transmitted
 case .SURFACE:return g.casework.escaped
 }
 return false
}

active_lead :: proc(g:^Game)->Lead {
 if g.case_transmitted { return .SURFACE }
 if g.casework.filing_code && !g.archive_code_known {
    for s in ([]Lead{.BRASS,.ARCHIVE_DOOR,.COATING}) {if !lead_done(g,s) {return s}}
 }
 if g.hatch.follow_up && !hatch_unlocked(g) && g.archive_door_unlocked {
    if !lead_done(g,.WASH_BADGE) {return .WASH_BADGE}
    return .ECHO
 }
 // An officer already searching this drawer can file both credentials in one visit.
 if g.room==.RECEPTION && lead_done(g,.BADGE) && !g.security_door_unlocked && !lead_done(g,.BRASS) {return .BRASS}
 // A player who visits the Lab first can follow the tape through identification.
 if g.room==.LABORATORY && g.security_unlocked {
    for s in ([]Lead{.TAPE,.A,.B,.C,.EVAN}) { if !lead_done(g,s) {return s} }
 }
 for s in Lead { if !lead_done(g,s) {return s} }
 return .SURFACE
}

GATE_REQUIREMENTS := [Room_ID][]Lead{
    .ENTRANCE=nil,
    .RECEPTION={.SHAFT},
    .STORAGE={.POWER},
    .SECURITY={.POWER,.INDUCTION,.SECURITY_DOOR},
    .ARCHIVE={.ROUTER,.ARCHIVE_DOOR},
    .LABORATORY={.ROUTER},
    .DETENTION={.ROUTER,.A,.B,.C,.COATING},
    .MAINTENANCE={.ECHO},
    .BATHROOM=nil,
    .PROCESSING={.RELAY},
    .CONTAINMENT={.ROUTER,.A,.B,.C,.RELAY,.EVAN,.MATEO},
    .FINAL_AREA={.NODE_A,.NODE_B,.NODE_C,.LOG,.LENA,.LEAH},
}
DETENTION_SERVICE := [?]Lead{.ECHO,.BAG}
gate_steps :: proc(origin, target: Room_ID) -> []Lead {
    if origin == .DETENTION && target == .MAINTENANCE { return DETENTION_SERVICE[:] }
    return GATE_REQUIREMENTS[target]
}

can_enter_room :: proc(g:^Game, target:Room_ID)->bool {
 return passage_open(g,g.room,target)
}
passage_open :: proc(g:^Game,origin,target:Room_ID)->bool {
 for s in gate_steps(origin,target) { if !lead_done(g,s) {return false} }
 return true
}

gate_label :: proc(s:Lead)->cstring {
 #partial switch s {
 case .ROUTER:return "Router authorization / Security Keycard"
 case .SECURITY_DOOR:return "Staff badge verified at Security"
 case .ARCHIVE_DOOR:return "Brass key turned at Records"
 case .COATING:return "Archive access code"
 case .A:return "Laboratory receiver A"
 case .B:return "Laboratory receiver B"
 case .C:return "Laboratory receiver C"
 case .ECHO:return "Archive service hatch / three calls accepted"
 case .BAG:return "Maintenance badge from Cell 04"
 case .LENA:return "Lena's transfer seal"
 case .MATEO:return "Mateo's insulated bridge"
 case .EVAN:return "Evan's isolation cartridge"
 case .LEAH:return "Leah's dispatch handset"
 case:return LEADS[s].object
 }
}

Passage :: struct{a,b: Room_ID, a_side,b_side:cstring}
PASSAGES := [?]Passage{
 {.ENTRANCE,.RECEPTION,"grave stair","south stair"},{.RECEPTION,.SECURITY,"north","south"},
 {.RECEPTION,.STORAGE,"west","east"},{.RECEPTION,.ARCHIVE,"east","west"},
 {.SECURITY,.LABORATORY,"east","west"},{.LABORATORY,.DETENTION,"south","north"},
 {.DETENTION,.MAINTENANCE,"west","east"},{.ARCHIVE,.MAINTENANCE,"south","north"},
 {.MAINTENANCE,.PROCESSING,"west","east"},{.MAINTENANCE,.CONTAINMENT,"south","north"},
 {.CONTAINMENT,.FINAL_AREA,"south","north"},{.ARCHIVE,.BATHROOM,"north","south"},
}
next_passage :: proc(g:^Game,destination:Room_ID)->(Room_ID,cstring,bool) {
 origin:=g.room
 if origin==destination{return origin,"here",false}
 seen:[Room_ID]bool
 first:[Room_ID]Room_ID
 sides:[Room_ID]cstring
 queue:[ROOM_COUNT]Room_ID
 queue[0]=origin
 seen[origin]=true
 n,head:=1,0
 for head<n {
    here:=queue[head]; head+=1
    for p in PASSAGES {
       to,side:=p.b,p.a_side
       if here==p.b {to,side=p.a,p.b_side} else if here!=p.a {continue}
       if seen[to] {continue}
       if !passage_open(g,here,to) {continue}
       seen[to]=true
       if here==origin {first[to],sides[to]=to,side} else {first[to],sides[to]=first[here],sides[here]}
       if to==destination{return first[to],sides[to],true}
       queue[n]=to; n+=1
    }
 }
 return origin,"",false
}
lead_location :: proc(g:^Game,s:Lead)->cstring {
 l:=LEADS[s]
 if to,side,ok:=next_passage(g,l.room);ok { return rl.TextFormat("%s exit to %s",side,room_name(to)) }
 return l.object
}

