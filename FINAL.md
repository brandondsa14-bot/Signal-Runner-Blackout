# Signal Runner: Blackout • Final submission map

Deadline supplied: Monday, December 7, 2026 at 11:59 PM. Use this index ahead of the historical checkpoint material. **Private working archive. Do not publish the full ZIP as supplied.** Read the audio and Git checks below first.

## Where to check every requirement

| Brief | Status | Open or demonstrate |
|---|---|---|
| 1–3, 21 • preservation and audit | Completed and verified for supplied files | docs/changes.md lists all edits. src, data and assets unchanged. docs/qa-final.md lists scope and limits. |
| 4 • playable loop | Implemented but requires manual verification | Enter on Story + Guided. Try E and Q at Reception, H for hints, M for routes, N for scanner memory. DEVELOPER_COMPLETE_WALKTHROUGH.md covers solutions through credits. Time an uncoached run. |
| 5 • balance | Partially completed | docs/playtest.md, CP5 reports, data/tuning_before.json and tuning_after.json. F6 diagnostics, F9 export. Collect two testers and retests. |
| 6 • QA | Completed and verified within tested scope | docs/qa-final.md and docs/playback.txt. F8 shows geometry. Repeat on Mac and second machine. |
| 7 • polish | Implemented but requires manual verification | Esc then Tab for key guide. Check E brackets, numbered lamps, V, music levels, endgame warnings and retry messages. |
| 8–10 • structure, README, GDD | Completed and verified in snapshot | README.md, docs/gdd.md, docs/history, store/store.md. Earlier versions remain for comparison. |
| 11–12, 18 • architecture and defense | Completed and verified against source | docs/architecture.svg, editable docs/architecture.dot, docs/defense.md. Rehearse with main.odin, game.odin, data.odin and ai.odin open. |
| 13 • postmortem | Requires my personal involvement | Rewrite docs/postmortem.md yourself. Check 2–4 pages after formatting. Replace draft warning only after revision. |
| 14 • attribution | Partially completed | ATTRIBUTION.md and docs/assets.csv. Resolve rights and check history before making anything public. |
| 15 • store | Partially completed | store/store.md and six PNGs under store/screenshots. Record and link your own trailer. |
| 16 • playable | Completed and verified for Linux launch | Separate Signal-Runner-Linux-x86_64.zip. Mac packaging below. |
| 17 • remote and second device | Not completed due to technical limitations | No Git history, account access or second physical machine in the ZIP. Follow release steps below. |
| 19–20 • estimate and handoff | Completed and verified for document coverage | Rubric below, docs/changes.md and linked project files. Your slide, narration, live demo and defense remain yours. |

## Provisional rubric • 20–26 out of 30

| Category | Estimate | Evidence and biggest remaining risk |
|---|---:|---|
| Mechanics | 7–8/8 | Scanner connects exploration, rover, pitch matching and mirror. Show how the same three keys change meaning. Engagement is subjective. |
| Content | 4–5/6 | Twelve rooms, failure, recovery and endings exercised. Verify ten minutes blind and sound on real hardware. |
| Balance | 2–3/5 | Real profile differences and one snapshot. Missing paired human evidence is the biggest avoidable loss. |
| Architecture and defense | 2–3/4 | Three source-backed examples. Personal writing, oral understanding and commit history remain unverified. |
| Stability | 3–4/4 | Repeated routes and native build. Test a fresh clone on the target computer. |
| Polish | 2–3/3 | Contextual prompts, captions and warnings. Watch a novice read a crowded final wave. |

The category intervals sum to 20–26. Use that conservative range until personal evidence is complete. No score is guaranteed.

## Merge into the existing Mac repository

Download Final-Assessment.patch to Downloads. This patch includes only changed and new files. Use it once, without the legacy merge script. The full private ZIP is an alternative working copy.

```sh
cd "$HOME/Developer/Signal-Runner-Blackout"
git status --short --branch
git remote -v
git apply --stat "$HOME/Downloads/Final-Assessment.patch"
git apply --check "$HOME/Downloads/Final-Assessment.patch" && git apply "$HOME/Downloads/Final-Assessment.patch"
git diff --stat
odin check src && odin run src
```

If the check fails, stop and compare the named file with the private ZIP. Never force it or discard your local edits. New files also appear under git status. If your checkout is older, compare src with the ZIP before assuming the Storm gameplay is already present.

## Personal submission sequence

1. Today, check the Mac launch and book two blind runs. Resolve the audio issue. Playback does not use assets/ambience.mp3 or assets/pickup.mp3. Keep your private copies. Check tracked files and previous commits below. If found, obtain permission or agree an appropriate submission route with the instructor before public release. Ignoring a file cannot erase history.
2. Record tests in docs/playtest.md and add actual supporting evidence with consent. Write your own postmortem. Confirm AI disclosure and review every asset source. Capture the trailer and replace the pending paragraph in store/store.md. Make your own slide using three successes and three setbacks you can defend.
3. Check the branch, remote, changes and old binary/credential exposure. These commands assume the existing main branch. Review output locally. Do not share secrets.

```sh
git branch --show-current
git log --oneline --reverse
git ls-files -- assets/ambience.mp3 assets/pickup.mp3 src.bin
git log --all --oneline -- assets/ambience.mp3 assets/pickup.mp3
git status --short
git tag -l final
git ls-remote --tags origin refs/tags/final
```

Stop if final already exists, rights are unresolved or the remote is wrong. Review the listed paths for unrelated work before staging. Stage any additional approved evidence separately.

```sh
git add -- .gitignore README.md ATTRIBUTION.md FINAL.md DEVELOPER_COMPLETE_WALKTHROUGH.md FULL_GAME_WALKTHROUGH.md docs store tests/playback.odin.in tools/build_portable.py
git diff --cached --stat
git diff --cached --check
git commit -m "Prepare Blackout final assessment, evidence and store kit"
git push origin main
```

4. Test the committed version independently. Use an unused temporary folder. On the intended Mac with Odin and Python 3 installed run the following.

```sh
remote=$(git remote get-url origin)
testroot=$(mktemp -d)
git clone --branch main "$remote" "$testroot/blackout"
cd "$testroot/blackout"
odin check src && odin run src
python3 tools/build_portable.py "$testroot/Blackout-Mac.zip"
echo "$testroot"
```

Extract the whole ZIP on a second compatible Mac. Open Play.command from Finder or use `sh Play.command` from the extracted directory. On Linux x86-64 use `sh play.sh` with X11, OpenGL and compatible system libraries. Native packages contain the game, assets and JSON, not an operating system. Missing art usually means the wrong working directory. If blocked by platform security, verify the source and rebuild locally. Test launch, audio, interaction, retry and ending. Fix any failure and repeat before tagging.

5. From the verified clean checkout check that HEAD matches the commit you intend to submit. With GitHub CLI installed and authenticated, run these commands only after rights clearance and successful tests.

```sh
git rev-parse HEAD
git tag -a final -m "CSCI 4160U Final Boss"
git push origin refs/tags/final
gh release create final "$testroot/Blackout-Mac.zip" --verify-tag --title "Signal Runner Blackout — Final" --notes "Extract the complete folder and open Play.command on a compatible Mac. See README for controls."
```

Alternatively use GitHub → Releases → Draft a new release → choose existing final → attach the playable ZIP → publish. Label CPU and OS. Add Linux separately if desired. Check the repo, README, screenshot links, trailer, final tag and downloadable build in a signed-out private window. Verify the correct GitHub visibility in Settings after rights clearance. Submit the links before the deadline.
