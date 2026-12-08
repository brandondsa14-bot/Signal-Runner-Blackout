# Signal Runner: Blackout — Postmortem

**Developer:** Brandon D'sa  
**Course:** CSCI 4160U — Game Development  
**Semester:** Fall 2026  
**Tools:** Odin, Raylib, LDtk and AI-assisted development

## 1. How My Original Idea Changed

My original intention was to make a 2D RPG about missing people, but the story was not nearly as defined as it is now. I imagined a Mission: Impossible-style game where the player would start at a gate and use a scanner to disable lasers and navigate a large maze. As they went deeper, they would uncover hidden items. I also considered parkour and a Cuphead-inspired running sequence where the player could use the scanner to destroy or send enemy bombs back at a boss. These were ideas I considered, not features that made it into the final game.

Around Checkpoint 4, I realized that the game was not becoming the kind of RPG I wanted to play. There was no real story unfolding as the player progressed. At one stage, there was only a red scanner, and players could spam it without thinking much about their surroundings. Even a later version with more scanner functionality ended as soon as the seventh piece of evidence was collected, without a concluding cutscene.

I started looking back at games I enjoyed growing up, especially Ao Oni and Pokémon X and Y, as well as The Legend of Zelda: Ocarina of Time. I wanted to combine the horror and suspense of Ao Oni with the exploration, environmental interactions and puzzles I enjoyed in RPGs. That helped me rethink the game as an investigation in which each room, puzzle and piece of evidence contributes to a larger story about four missing people. The scanner remained the core mechanic, but it was no longer the entire experience.

## 2. Three Things That Went Well

### 2.1 Distinct Room Identities

I was really happy with how the environments turned out. Early on, I used LDtk to work on level design because my priority was getting the game mechanics working rather than making the rooms look polished. The earlier Supply Storage, Medical Laboratory and Records Archive screenshots below show that stage of development. Although the rooms had different purposes, the objects were quite basic and the interface took up a large part of the screen.

| Supply Storage | Medical Laboratory | Records Archive |
| --- | --- | --- |
| ![Early Supply Storage](postmortem-images/early-supply-storage.png) | ![Early Medical Laboratory](postmortem-images/early-medical-laboratory.png) | ![Early Records Archive](postmortem-images/early-records-archive.png) |

*Earlier development: basic room artwork, rectangular lighting and the original HUD.*

By Checkpoints 5 and 6, I had a much clearer idea of how I wanted the final game to look. I owed it to myself to try to achieve that vision. I relied heavily on Codex (GPT-6.2 Astra, High, as I referred to the configuration during development) to bring my ideas to life, especially because manually designing everything would have taken me much longer. The final direction used more detailed pixel artwork, custom rendering, environmental lighting and room-specific objects to make the facility feel like a believable place rather than a series of generic rooms.

![Later-build Underground Reception](postmortem-images/later-underground-reception.png)

*Later-build gameplay: Underground Reception, with more detailed furnishings, lighting, signs and a more compact interface. This is a different room from the three earlier examples and illustrates the overall visual direction rather than a matched before-and-after view.*

### 2.2 Creative Puzzle Design

The musical puzzles were inspired by Ocarina of Time. I wanted the scanner to do more than detect evidence, reveal hidden objects and open doors. People who playtested my earlier game told me it became boring because they could repeatedly use the scanner to locate things without having to think much. That feedback made me realize that adding more scanner interactions alone would not necessarily make the game more enjoyable.

The musical sequences gave players something different to learn: listen to or observe a pattern, remember it and respond with the appropriate frequencies. They also gave me a way to connect puzzle-solving with the investigation. AI played a large role in implementing these ideas, but I still had to define what the puzzles should do, explain the intended experience and refine the results through multiple iterations.

![Musical relay puzzle in Maintenance](postmortem-images/musical-relay-puzzle.png)

*Musical puzzle in Maintenance: the player listens to a relay call and repeats its numbered, colour-coded scanner notes.*

### 2.3 Enemy Design and Final Boss Encounter

The Stalker and final boss are two aspects I am particularly proud of. I wanted players wearing headphones to experience that sudden indie-horror scare when the Stalker catches them. I also wanted the chase to involve more than running in a straight line. Learning the environment, breaking line of sight and juking the enemy were all part of the experience I wanted to create. The eight-state finite state machine helped give the Stalker different behaviours instead of making it constantly follow the player's position.

For the final encounter, I was inspired by the way games such as Elden Ring and Dark Souls encourage players to learn enemy patterns through repeated attempts. The repeating musical sequence associated with each boss heart was intentional. A player who fails can remember the pattern and improve on the next attempt, while someone who recognizes it quickly can progress without needing as many retries. I wanted the ending to feel earned and to bring together the mechanics the player had learned throughout the investigation. AI assistance after Checkpoint 4 was significant in realizing the enemy's appearance, interactions and boss mechanics.

| Stalker pursuit | Final boss encounter |
| --- | --- |
| ![Stalker pursuing the player in Maintenance](postmortem-images/stalker-pursuit.png) | ![Final boss combat in the Evidence Mirror room](postmortem-images/final-boss-encounter.png) |

*Left: the Stalker detects the player in Maintenance. Right: the fifth boss plate, showing the shooting mechanic and remaining heart.*

## 3. Three Things That Did Not Go Well

### 3.1 Inconsistent Player Guidance

Even now, the objective system is something I wish I could improve further. I went through many iterations, changing fonts, wording and the placement of objectives after playtesters told me they were confused about what to do next. I wanted the objectives to stand out as clearly as they do in games such as Call of Duty, Minecraft and Spider-Man on the PS3. However, with the scanner controls, minimap and other information that needed to remain visible, there was only so much room available on the HUD.

The bigger challenge was that my game was designed around the relationship between the player and their environment. Interacting with objects and uncovering clues is supposed to help the player discover the next step in the story. Changing that approach significantly would have meant reworking the core gameplay loop quite late in development. As the developer, I knew the game inside and out, but I underestimated how frustrating it could be for someone playing for the first time. I eventually relied on ChatGPT for additional guidance and implemented an optional objective marker. It does take away from the immersion of discovering things independently, but I would rather give a stuck player a way forward than have them become frustrated and give up on the game entirely.

### 3.2 UI and Visual Inconsistencies

My heavy reliance on AI helped me develop the game faster, but the results did not always match what I had envisioned. I repeatedly had to provide screenshots and clarify requests because of overlapping text, oversized HUD elements and inconsistent lighting. Even when a feature worked technically, it was not necessarily presented the way I wanted. Next time, I would establish clearer visual guidelines earlier and implement smaller changes instead of repeatedly redesigning the interface.

### 3.3 Level Design and Interaction Issues

One particularly frustrating issue was the invisible wall near the Stalker, where the player could not move through what appeared to be open floor. There were also overlapping objects and unclear interaction targets in earlier room designs. These issues made me realize that a room could look complete without actually being comfortable to navigate. I would test room layouts, collision boundaries and interactions together much earlier in development, especially in areas where players are expected to escape the enemy.

## 4. Known Bugs and Limitations

The outdated objectives, overlapping prompts and invisible collision boundaries described above were development issues that prompted fixes. I would not describe them as confirmed outstanding bugs without reproducing them in the final build. Checkpoints are session-only, and the more complex puzzles and boss attacks would benefit from additional first-time player testing. My Mac launch was successful, but a successful launch does not prove that every route or hardware configuration works. More structured before-and-after playtesting and testing on another machine would help verify the final balance and stability.

## 5. AI Usage and Final Reflection

I made extensive use of ChatGPT, Codex and AI-assisted image generation, particularly after Checkpoint 4. This included brainstorming, implementing and revising gameplay systems, debugging, environmental artwork, interface changes, testing assistance and documentation. AI helped turn my concepts into working features much faster than I could have done everything manually. At the same time, the process required me to define the mechanics, communicate my creative direction, test the game and request corrections when the output was not what I intended. I am not claiming that all of the code or artwork was created manually by me. AI also helped organize and edit this postmortem from my own reflections. Asset-specific attribution is addressed separately in `ATTRIBUTION.md`.

If I were to make another game, I would establish the story and the intended player experience earlier, test the core mechanic before expanding the scope, and break AI-assisted implementation into smaller tasks with clearer requirements. My biggest takeaway is that having a working mechanic is not the same as having an enjoyable game. The final version became closer to the kind of game I originally wanted to play once I started thinking more about what the player would actually experience.
