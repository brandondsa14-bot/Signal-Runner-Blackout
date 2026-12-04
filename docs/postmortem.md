# Signal Runner: Blackout • Postmortem draft

**AI-assisted working draft for Brandon. Rewrite in your own words, correct any interpretation that does not match your experience and add the actual human retest before submission.** The original CP1 outline is in history/postmortem-cp1.md.

## What I was trying to make

My early design was about surviving a blackout with a transmitter. Sending a signal was supposed to help the player and sometimes put them in danger. By the final build, the question I wanted someone to ask had become much more specific. Why would someone call the police from below a cemetery at 2:14 in the morning?

That change gave me a way to judge the puzzles. If someone completes a task and all they learn is that another door opened, the investigation gets lost. The strongest example is Evan’s recording. The player has to get the receivers working and recover the wrist tape. The times on that tape matter because they tell us something about a person the officer came to find. The technical work and the story finally have a reason to be in the same room.

## Three things that worked

### 1. Reusing an input in different situations

The scanner gave the game a consistent vocabulary. At the surface the player can use a single number to change a barrier. Later they choose bands, listen to a call and answer it, or move a rover to a point where a different band is needed. I like that the player can recognize the three keys even when the problem has changed. The numbered lights and replay control also mean that recognizing a pitch by ear is not the only way forward.

### 2. Showing what the officer is about to do

One change I would keep even in a smaller version is the gold target for E. At the reception desk the officer can be close to a telephone, a document and a container at the same time. A generic interaction prompt gives the impression that choosing the wrong one is a control problem. Highlighting the selected object and letting the player cycle it with Q makes the choice visible before anything happens. That is a small change with a consequence in almost every room.

### 3. Making important behaviours repeatable

Having rooms and tuning outside the executable made comparisons practical. The before and after files let me check a parameter instead of relying on memory. The playback harness goes a step further. For the Archive it reads the lamps and sends the answer back through the controls. That checks the link between what the game displays and what it accepts. Testing the answer array alone would have missed a lamp drawn in the wrong place.

## Three things that needed more work

### 1. A visible room and a playable room can disagree

The Security desk is the clearest example. In an earlier version I could press up toward the creature and stop on what looked like open floor. An old blocker and an enemy position were both worth checking. From a player’s perspective that feels like broken input. From the code side there are separate questions about the drawing, the player rectangle and the enemy route. F8 and the playback check around the desk are useful because they give me a way to see those differences. Next time I would test each room from every entrance as soon as the furniture is placed.

### 2. More pressure did not always make the decision better

Earlier feedback about keeping up with pursuit on the harder settings pointed to a pacing problem. If I am still reading a new objective when the next chase begins, I can fail without ever deciding which direction to take. The CP5 profiles show a change from 0.62 to 0.78 seconds of alert time and from 2.6 to 3.2 seconds of protection after recovery. I can explain what those changes are meant to do. I cannot say how much they helped a typical player from one saved session.

The mirror had the opposite problem. Several circles could bunch up in one place and leave the rest of the room quiet. Simply adding more could also close the only way out. The current placement checks a straight route using the officer’s speed and the time left before impact. That makes it possible to ask a better playtest question. Even when the program finds a route, can somebody looking at the screen for the first time see it quickly enough?

### 3. The supporting material fell behind the game

The original postmortem was still an outline and the old walkthrough described three opening marks while the new encounter allowed eight. There were also audio files in the project that the current code no longer references. They would have gone into a package that copied the entire assets folder. A working game on my computer can hide both problems. I would now treat checking the exported folder and following its instructions as part of finishing a change.

## What I would do next

I would give two people the same starting conditions and stay quiet until they finish or ask for help. I would record the first place they hesitate, what they think a mark means, how often they lose a life and how long the complete run takes. Then I would change one thing and repeat the difficult section. That would tell me more than another optional room. I would also test the packaged build on a second machine, especially the music, window size and restart flow. Checkpoints currently last only for the session.

I used ChatGPT for brainstorming, implementation, debugging, asset preparation, test scripts, documentation and this draft. One concrete limit of that help came up during screenshot preparation. Resizing the test window disturbed the reader that checked the lamps. Capturing through a separate render target let the original check stay in place. I need to explain that difference myself and distinguish the automated checks from what people actually experienced.
