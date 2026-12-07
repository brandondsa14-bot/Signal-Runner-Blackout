// interviews.odin — Draws missing-person interview panels and wrapped captions. Narrative content and interview progression are supplied by case_story.odin.

package main

import rl "vendor:raylib"

// Dialogue fits on a single card. The case scripts use ASCII, including
// punctuation, so byte offsets match the codepoint offsets of TextSubtext.
caption :: proc(g:^Game,words:cstring,x,y,width,size,line:i32) {
    s:=string(words);px,py:=x,y
    space:=i32(rl.MeasureTextEx(g.resources.body," ",f32(size),0).x)
    start:=0
    for end in 0..=len(s) {
        if end<len(s) && s[end]!=' ' {continue}
        if end>start {
            token:=rl.TextSubtext(words,i32(start),i32(end-start))
            w:=i32(rl.MeasureTextEx(g.resources.body,token,f32(size),0).x+0.5)
            if px+w>x+width {px=x;py+=line}
            col:=PAPER
            hi:=end
            for hi>start && s[hi-1]<'A' {hi-=1}
            switch s[start:hi] {
            case "Leah","Lena","Evan","Mateo","Voss","Vale","caller","cross","taps","copy","voice","mirror","C-17":col=AMBER
            case "E","B","H","Q","lift","badge","shaft","camera","seal","blue","relay","bridge","Containment","Detention","cartridge","handset","Observation","Relay","tape","call","gate","visitor","terminal","bracelet","scanner","glass","bell","order","Locker","locker","echo","plates","grille","recording":col=MINT
            }
            panel_type(g,token,px,py,size,col)
            px+=w+space
        }
        start=end+1
    }
}
draw_person_panel :: proc(g:^Game) {
    p:=g.casework.speaking;f:=PEOPLE[p];s:=&g.stations
    line:=g.casework.speech
    text:=([4]cstring{f.evidence,f.voice,f.finding,f.revisited})[line]
    them:=line==1
    if s.witness_choice {
        them=true
        if s.witness_reply {text=WITNESS_ANSWERS[s.witness_topic];them=s.witness_topic!=0}
        else {text="You heard me? Tell me what I said on the radio."}
    }
    rl.ClearBackground(INK)
    rl.DrawRectangle(60,42,980,561,{23,36,42,255})
    rl.DrawRectangle(60,42,980,3,AMBER)
    panel_type(g,"CASE 04-17   /   FIELD INTERVIEW",99,70,17,AMBER)
    panel_type(g,f.site,627,70,17,SLATE)
    a,b:=MINT,SLATE
    if them {a,b=b,a}
    for j in 0..<2 {
        x:=i32(113+j*672);c:=a;if j==1 {c=b}
        rl.DrawRectangle(x,124,183,196,INK);rl.DrawRectangle(x,316,183,4,c)
    }
    draw_actor(g,4,0,{156,162,96,137})
    pose:=1
    if them {pose=2}
    draw_actor(g,int(p),pose,{828,162,96,137},true)
    panel_type(g,"OFFICER",153,132,16,a)
    panel_type(g,f.name,798,132,16,b)
    if s.witness_choice && !s.witness_reply {
        for choice,i in WITNESS_TOPICS {
            y:=i32(134+i*46);c:=SLATE
            if s.witness_topic==i {rl.DrawRectangle(322,y-5,438,37,{36,66,69,255});c=MINT}
            panel_type(g,choice,337,y,18,c)
        }
    } else {
        labels:=([4]cstring{"FIRST OBSERVATION","RECOVERED AUDIO","CASE FINDING","RETURN VISIT"})
        label:=labels[line]
        if p==.LEAH {label="LIVE WITNESS"}
        panel_type(g,label,344,160,17,SLATE)
        panel_type(g,f.name,342,200,32,PAPER)
        panel_type(g,f.sign,344,262,17,AMBER)
    }
    rl.DrawRectangle(80,345,940,176,INK)
    speaker:cstring="OFFICER"
    if them {speaker=f.name}
    panel_type(g,speaker,103,358,17,MINT)
    caption(g,text,103,389,893,23,28)
    action:cstring="E / Enter    Continue"
    if line>=2 {action="E / Enter    Close and file"}
    if s.witness_choice && !s.witness_reply {action="Up / Down    Choose a question       E / Enter    Speak"}
    panel_type(g,action,101,549,18,PAPER)
    panel_type(g,"Esc    Leave",844,549,17,SLATE)
}
