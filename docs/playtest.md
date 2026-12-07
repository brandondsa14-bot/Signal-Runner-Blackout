# Balance evidence • what can be defended

## Evidence available

Read [CP5_BASELINE_ASSESSMENT.md](history/CP5_BASELINE_ASSESSMENT.md), [CP5_BALANCING_REPORT.md](history/CP5_BALANCING_REPORT.md), [CP5_PLAYTEST_PROTOCOL.md](history/CP5_PLAYTEST_PROTOCOL.md) and [CP5_DEMO_SCRIPT.md](history/CP5_DEMO_SCRIPT.md) alongside data/tuning_before.json and data/tuning_after.json. The active file matches AFTER byte for byte. No separate CP6, SQ5 or SQ6 report was found. Bring any originals from your course submissions. Earlier author notes identify Brandon and Abirami and describe the harder pursuit as difficult to keep up with. Confirm attribution, date, build and individual observations. Earlier builds had different enemy terminology. Do not attribute this to the final mirror or claim those players approved Storm.

The supplied telemetry/latest_after.csv (archived as [CP5-after.csv](history/CP5-after.csv)) records 133.94 session seconds, three encounters, three captures, zero escapes and three checkpoint retries in Investigation. This is one snapshot labelled manual_keyboard_mac, without a tester ID or a matched BEFORE file. It suggests investigating how players break sight. It cannot establish a success rate for the campaign. F9 may replace the live snapshot, so keep a copy.

## Intended difficulty

Start gently enough to discover E and the scanner, raise pressure while searching, peak in Containment and ease slightly before the mirror’s own escalation. Story is for a blind run, Field for a standard replay and Night for tighter reactions. G changes assistance separately. Values below are configuration, not measured outcomes. Reasons are design interpretations. For instance src/balance.odin multiplies chase speed by 1.035, encounter speed and the room scale. A base of 138 does not promise the officer can outrun every chase.

| CP5 field or pair | Before | After | Intended effect |
|---|---:|---:|---|
| Patrol / chase |72 / 142|70 / 138|More room to read a turn and break sight|
| Sight / hearing |250 / 360|235 / 340|Fewer early detections|
| Alert seconds |0.62|0.78|Longer cue before pursuit|
| Lost / search seconds |1.35 / 4.2|1.75 / 4.8|Keep pressure after losing sight|
| Respawn range seconds |5–10|6.5–11.5|More time between interruptions|
| Cross-room / disengage seconds |0.85 / 2.2|1.05 / 2.5|Intended door buffer and clearer separation. Check difficulty-specific DOOR_DELAY in ai.odin before claiming an actual arrival time|
| Recovery protection seconds |2.6|3.2|Reduce immediate recapture|
| Hint interval seconds |60|55|Offer help sooner|
| Intro / investigation |1 / 1|0.75 / 0.88|Teach before heavy pursuit|
| Rising / peak / resolution |1 / 1 / 1|1 / 1.12 / 1.06|Keep midgame, peak at Containment, taper after|

Player speed stays 155. The separate Storm change raises mark caps from 3/4/5/6/8 to 8/11/14/17/20 with 1/2/2/3/4 pulses. Automated follow-up in [playback.txt](history/playback.txt) checks all stages and sampled exit paths. Human reaction and readability remain open.

## Collect the missing evidence

1. Preserve the original CSV. Use two disposable project copies. In one run `cp data/tuning_before.json data/tuning_active.json`. In the other use tuning_after.json as the source. Start fresh, verify with F6. F5 reloads. Keep Field, Guided, hardware and route fixed. This compares profiles on the same code, not two historical binaries.
2. Ask two other people to play unaided. Time the complete first run from Enter through the return. Record pauses separately. For the controlled comparison repeat Security to Containment in the opposite profile. Reverse profile order for the second person. Do not present the repeat as blind.
3. Press F9 before quitting. Copy each latest profile CSV to a unique file immediately. Ask what first indicated danger, what caused the last failure and where they expected to go. Record actual words only with consent.
4. Compare captures, retries and hesitation at matching locations. Note practice effects. If a specific problem repeats, adjust one field, repeat the section and record the outcome even if worse. Keep AFTER as the submission default unless evidence supports a change.

|Anonymous ID / date / build|Mode and order|First run min|Segment seconds / captures / retries|Observation|Change and reason|Retest result / file|
|---|---|---|---|---|---|---|
|A| | | | | | |
|B| | | | | | |
