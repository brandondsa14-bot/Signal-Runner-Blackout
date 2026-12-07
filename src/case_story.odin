// case_story.odin — Narrative and case state: missing-person records, witness interactions, cinematics, difficulty options and story progression.

package main

import rl "vendor:raylib"
import "core:math"

Scene :: enum { DISPATCH, CONTACT, REVELATION, HOMECOMING, CREDITS, AFTER }
Desk_Page :: enum { NONE, PAUSE, MAP, LOCK, PERSON, NOTES }
Difficulty :: enum { FIELD, STORY, NIGHT }
Person :: enum { LENA, MATEO, EVAN, LEAH }
Casework :: struct {
    interview_time:f32, pause_tab,pause_row:int, archive_seen,lift_seen,tank_seen:bool,
    page:Desk_Page, scene:Scene, scene_time:f32, shot:int, guide_depth,notes_tab,notes_evidence_page:int, notes_hint_recorded:bool, lock:Room_ID,
    speaking:Person, speech:int, escaped:bool, difficulty:Difficulty,
    induction:int, filing_code:bool, map_focus:Room_ID, step_time:f32, idle_lead:Lead, evidence_page:int, locker_notice:f32,
}
Person_File :: struct {name, site, sign, evidence, voice, finding, revisited:cstring, reward:Item_ID}
PEOPLE := [Person]Person_File{
 .LENA={"Lena Park","Records / shaft 2","PRESS","The film has run out. The motor keeps turning. L. Park on the strap, 731 on the shaft. It's Lena. I switch the camera off.",
 "Recorder: If the paper calls this place abandoned, ask who paid the power bill. I've got Vale's signature. Send the original, please.",
 "Lena died behind the shutter. Her transfer seal matches the Observation recess in Detention. You bag the seal and mark the shaft for recovery.",
 "Shaft 2 is marked for recovery. Lena's signed transfer is in your custody.",.TRANSFER_SEAL},
 .MATEO={"Mateo Ruiz","Maintenance / Relay 3","R-03","One glove is folded under his head. Someone stayed here with him. His meter is still clipped to his coat. The job tape says Mateo Ruiz.",
 "Job tape: The blue lead runs to the cells. If I pull the feed they'll lose the locks. Tell my apprentice he drew the diagram right.",
 "Mateo died in the arc that interrupted the tests. His insulated bridge fits the Containment release. You isolate the terminals and take it.",
 "Relay 3 is isolated. Mateo's bridge is accounted for.",.BRIDGE},
 .EVAN={"Evan Cole","Laboratory / observation cot","EC","02:03 intake. At 02:08 the chapel bell rings. At 02:11 the monitor goes flat. EC on his cuff. That's Evan. I've seen him unlock the cemetery every morning.",
 "Test tape: I wound that chapel bell every Sunday. It doesn't ring underground. Somebody put that sound in my head.",
 "He died during calibration. The cartridge under his wrist isolates a human subject from the loop. Take it to Containment.",
 "Evan's cot is tagged. The isolation cartridge is in the case inventory.",.ISOLATOR},
 .LEAH={"Leah Morrison","Detention / Observation recess","EMS","Two taps behind the lift. An EMT draws her sleeve over her badge. 'Keep the light down. The last man who said he was here to help had a key.'",
 "Leah: You heard the cross. Okay. My patient's strap is on that lift. Hold the brake while I get in. Take this handset. If I tap twice, I'm still here.",
 "I lock the stretcher brake. Leah climbs in and taps twice. The lift rises. Her handset stays warm in my palm. I promised I'd be at the visitor gate.",
 "The empty stretcher lift has a green return light. Leah is waiting at the surface.",.HANDSET},
}
person_for_room :: proc(room:Room_ID)->Person {
 #partial switch room {case .ARCHIVE:return .LENA;case .MAINTENANCE:return .MATEO;case .LABORATORY:return .EVAN;case:return .LEAH}
}
person_ready :: proc(g:^Game,p:Person)->bool {
 switch p {case .LENA:return g.archive_records && g.archive_code_known
 case .MATEO:return g.maintenance_online
 case .EVAN:return g.lab_alignment_solved && g.lab_audio_log
 case .LEAH:return g.has_personal_effects && inventory_has(g,.TRANSFER_SEAL)}
 return false
}
open_person :: proc(g:^Game){
 p:=person_for_room(g.room)
 if !person_ready(g,p) {
    #partial switch p {
    case .LENA:show_custom_message(g,"Shaft ID sealed. Read the intake files, then scan the eastern shelf.","The shelf tag uses the evidence carrier.")
    case .EVAN:show_custom_message(g,"The cot ID is still scrambled.","Play the northwest recording and align receivers A, B and C.")
    case .MATEO:show_custom_message(g,"Live bus. His work coat is beyond the isolation stripe.","Open the northeast panel with a flathead and pulse its power carrier.")
    case .LEAH:
        if !lead_done(g,.LENA) {show_custom_message(g,"Observation requires a signed civilian transfer.","Find Lena at the east service shaft in Records Archive.")}
        else {show_custom_message(g,"The recess is mechanically locked.","Recover the Cell 04 key and belongings after bypassing the lock bus.")}
    }
    return
 }
 if p==.EVAN && !g.stations.reconstructed && !inventory_has(g,.ISOLATOR) {show_custom_message(g,"EC / A tape is still strapped to the patient.","Use 2 then F at the cot. The blue carrier recovers his last minutes.");return}
 g.stations.witness_choice=false;g.stations.witness_reply=false;g.stations.witness_topic=0
 g.casework.page=.PERSON;g.casework.interview_time=0; g.casework.speaking=p; g.casework.speech=0
 if inventory_has(g,PEOPLE[p].reward){g.casework.speech=3}
 rl.PlaySound(g.resources.radio_tick)
}
// Advance the current missing-person interaction and file the relevant result.
advance_person :: proc(g:^Game) {
 p:=g.casework.speaking
 if p==.LEAH && g.casework.speech==0 {g.stations.witness_choice=true;return}
 if g.casework.speech<2 {
    g.casework.speech+=1;g.casework.interview_time=0
    if p==.LEAH && g.casework.speech==2 {rl.PlaySound(g.resources.two_taps)}
    else {rl.PlaySound(g.resources.radio_tick)}
    return
 }
 if !inventory_has(g,PEOPLE[p].reward){
   add_item_with_progress(g,PEOPLE[p].reward)
   rl.PlaySound(g.resources.pickup_sound)
   if p==.LEAH { evidence_add(g,.LEAH_RADIO_LOG);g.case_leah_clue=true }
   if p==.MATEO || p==.LEAH {set_checkpoint(g,g.room)}
 }
 g.casework.page=.NONE
}
Shot :: struct { frame:int, slug, speaker, words:cstring }
SHOTS := [?]Shot{
 {0,"MARSHALL POLICE / 02:14","DISPATCH","Lena Park, reporter. Mateo Ruiz, electrician. Evan Cole, groundskeeper. Leah Morrison, EMT. Four files on your desk. Tonight the evidence line rings."},
 {1,"CHANNEL 04 / INCOMING","UNKNOWN CALLER","Officer? Under St. Mercy. The marker with the cross. Four of us came down here. Wait. That voice behind me... that's my voice."},
 {2,"COUNTY ROAD / EAST BRIDGE","DISPATCH","Second unit is stranded at the flood barrier. We've logged your location. You follow the caller ahead, with your badge and a three-band receiver."},
 {3,"ST. MERCY / VISITOR ENTRANCE","FIELD NOTE","Find all four. Bring survivors home. Walk with arrows or WASD. E inspects the gold target. Q changes targets. B shows a route. N opens Notes; Enter reveals clues."},
 {4,"SECURITY / CAMERA 03","CAMERA FEED","An empty corridor. Then a coat with a guard number. The figure turns before the camera motor moves. Two taps. The microphone is unplugged."},
 {5,"SECURITY / LOCAL AUDIO","OFFICER","He hears the scanner. Break sight behind a desk. E hides in a locker. L rings a marked fixture to draw him away. If he sees you go in, keep moving."},
 {6,"C-17 / EXPERIMENT RECORD","ARCHIVE PLAYBACK","Elias Voss. Security officer. Vale signed the order to bind a human nervous system to the annex carriers. Voss tapped twice on the glass before every test."},
 {7,"C-17 / CARRIER LOSS","OFFICER","The mirror can keep a voice after its owner goes quiet. It copied Voss. Vale signed every page. I need his order in dispatch hands before the purge."},
 {8,"SURFACE / ST. MERCY","LEAH","I counted every step on the stairs. When the vault blew I stopped counting. Then you opened that gate. You kept your word."},
 {9,"MARSHALL PD / PACKET RECEIVED","DISPATCH","You and Leah are clear. We have the intake sheets, Cell 04 belongings and C-17 log. Dispatch duplicates the evidence before Vale can order a purge."},
 {0,"DAWN / CASE 04-17","CASE DISPOSITION","Lena is recovered from the shaft, Mateo from Relay 3, Evan from the lab. Their families receive named reports. Leah gives her statement. Vale is arrested and the annex sealed."},
 {3,"SIGNAL RUNNER / BLACKOUT","CREDITS","A Marshall County case. Original student project by Brandon D'sa. Built with Odin and raylib. Release design, engineering and original generated assets developed with AI assistance."},
 {1,"REPEATER / AFTER DISCONNECT","RECEIVER BUFFER","The battery is on the desk. The sealed handset taps twice. Then it plays tomorrow's dispatch in the officer's voice."},
}
scene_span :: proc(s:Scene)->(int,int){
 switch s {case .DISPATCH:return 0,4;case .CONTACT:return 4,2;case .REVELATION:return 6,2;case .HOMECOMING:return 8,3;case .CREDITS:return 11,1;case .AFTER:return 12,1}
 return 0,1
}
// Enter a cinematic and initialize its scene state.
start_scene :: proc(g:^Game,s:Scene){
 g.casework.scene=s;g.casework.shot=0;g.casework.scene_time=0
 g.casework.page=.NONE;g.state=.STORY
 if s==.HOMECOMING || s==.CREDITS || s==.AFTER {g.state=.ENDING}
 stop_enemy_audio(g)
 rl.PlaySound(g.resources.radio_tick)
}
// Move through cinematic captions or skip the scene.
advance_scene :: proc(g:^Game,skip:bool){
 _,count:=scene_span(g.casework.scene)
 if !skip && g.casework.shot+1<count {g.casework.shot+=1;g.casework.scene_time=0;rl.PlaySound(g.resources.radio_tick);return}
 switch g.casework.scene {
 case .DISPATCH: g.state=.PLAYING
 case .CONTACT: g.state=.PLAYING;spawn_enemy_patrol(g);g.enemy.last_seen=g.entities[g.player_index].position;enemy_set_state(g,.INVESTIGATE);g.enemy.state_timer=4;g.respawn_protection=3
 case .REVELATION: g.state=.PLAYING;g.respawn_protection=3
 case .HOMECOMING:start_scene(g,.CREDITS)
 case .CREDITS:start_scene(g,.AFTER)
 case .AFTER:reset_progress(g);g.state=.TITLE
 }
}
update_cinema :: proc(g:^Game,dt:f32){
 g.casework.scene_time+=dt
 if rl.IsKeyPressed(.ESCAPE){advance_scene(g,true)}
 else if rl.IsKeyPressed(.ENTER)||rl.IsKeyPressed(.SPACE)||rl.IsKeyPressed(.E){advance_scene(g,false)}
}
draw_scene_art :: proc(g:^Game,index:int,clock:f32){
 // Each original 275x100 plate is painted at exactly four screen pixels per texel.
 yr:=f32(index*100)
 rl.DrawTexturePro(g.resources.film,{0,yr,275,100},{0,75,1100,400},{},0,rl.WHITE)
 t:=i32(clock*22)
 if index==2||index==3||index==8 {
   for i in 0..<76 {x:=(i32(i*79)-t*2)%1116;y:=82+(i32(i*47)+t*5)%377;rl.DrawRectangle((x+1116)%1116,y,2,8,{144,182,194,132})}
 }
 if index==0||index==1||index==9 {
   for i in 0..<39 {x:=i32(705+i*5);h:=i32((math.sin(f64(i)*0.7+f64(clock)*5)+1)*8)+2;rl.DrawRectangle(x,318-h,3,h,{116,211,173,255})}
 }
 if index==4||index==5||index==7 {
   x:=f32(495)+min(clock*14,72); draw_actor(g,5,int(clock*3)%4,{x,184,96,136})
 }
 if index==8 {
    height:=min(i32(clock*14),93)
    for i in 0..<7 {rl.DrawRectangle(423+i32(i*17),234,4,height,{44,55,58,255})}
    rl.DrawRectangle(420,232+height,115,5,{71,83,83,255})
    draw_actor(g,4,int(clock*3)%4,{515-min(clock*12,85),260,50,72});draw_actor(g,3,int(clock*2)%4,{386,259,50,72})}
 if !g.reduced_fx && (index==4||index==6) && int(clock*7)%29==6 {rl.DrawRectangle(0,75,1100,400,{141,168,159,24})}
}
render_cinema :: proc(g:^Game){
 rl.ClearBackground({12,19,23,255})
 base,n:=scene_span(g.casework.scene)
 sh:=SHOTS[base+g.casework.shot]
 draw_scene_art(g,sh.frame,g.casework.scene_time)
 rl.DrawText(sh.slug,62,32,18,rl.BEIGE)
 rl.DrawText(rl.TextFormat("%02d / %02d",g.casework.shot+1,n),967,34,14,rl.LIGHTGRAY)
 rl.DrawRectangle(64,490,4,83,rl.GOLD)
 rl.DrawText(sh.speaker,85,489,15,rl.GOLD)
 caption(g,sh.words,85,514,930,21,24)
 if g.casework.scene==.HOMECOMING && g.casework.shot==1 {
    photo:cstring="unfiled";incident:cstring="unfiled"
    if g.optional_photo {photo="filed"}
    if g.processing_evidence {incident="filed"}
    rl.DrawText(rl.TextFormat("%d exhibits received   /   Gate photograph: %s   /   Relay incident: %s",evidence_collected_count(g),photo,incident),86,584,14,MINT)
 }
 rl.DrawText("ENTER  NEXT",86,614,14,rl.BEIGE)
 rl.DrawText("ESC  SKIP SCENE",849,614,14,rl.LIGHTGRAY)
}

