# Attribution

## Dispatch additions

`assets/field_drip.wav`, `assets/field_vent.wav`, `assets/field_contactor.wav`, `assets/dispatch_filed.wav` and `assets/dispatch_checkpoint.wav` are original programmatic PCM recordings synthesized for this edition by `tools/make_dispatch_audio.py`. The room-relative mix also uses the project’s existing heavy footstep and distant-metal samples. The new floor marks and navigation symbols are drawn from raylib primitives. Screenshots prefixed `dispatch-` in `docs/screenshots` are captures of the running game. The presentation PDF uses DejaVu Sans, with the font license already supplied in the project.

Signal Runner: Blackout is Brandon D'sa's student game. The original conceit, Marshall police investigation, tri-band scanner and project checkpoints come from the submitted project. Ao Oni is an influence on room pacing, hiding and vulnerability. The four civilians, dialogue, facilities, sprites, sounds and environments in this release belong to this project's fiction.

| Shipped material | Source and use |
| --- | --- |
| Odin and raylib | The gameplay uses the Odin programming language and its vendor raylib bindings. The compiler and framework are installed separately. Upstream terms apply to their distributions. |
| Original project art | player_police.png, player_portrait.png and monster_jumpscare.png came from the uploaded build. Its attribution identifies them as project-specific, AI-assisted artwork. They are retained for movement fallback, officer dialogue and capture. |
| Existing project sounds | monster_chase.wav, monster_jumpscare.wav, scanner_success.wav, scanner_fail.wav, distant_metal.wav, power_restore.wav, monitor_flicker.wav and plumbing.wav are original project audio according to the supplied attribution. |
| Body typeface | Unmodified DejaVu Sans from the DejaVu project. Bitstream Vera license and copyright notices accompany the font in assets/licenses/DejaVu-font.txt. It is used for captions, guidance and long-form reading. The original pixel lettering remains on equipment and in headings. |
| Release artwork | case_cast.png, case_reel.png, annex_materials.png and annex_fixtures.png were generated for this release from original pixel geometry and seeded material patterns. The editable source is tools/make_release_art.py. No sampled commercial frames or sprites are used. |
| Release sound | annex_tone.wav, rain_line.wav, boot.wav, locker_beat.wav, radio_tick.wav, evidence_click.wav relay_door.wav, heavy_step.wav, case_coda.wav and the three carrier files are synthesized from oscillators and filtered noise in tools/make_release_audio.py. The game reads their shipped WAVs directly. |
| New officer and facility illustrations | OpenAI image generation produced original industrial fixture masters, an officer at the M-04 receiver and a four-direction Marshall officer sprite sheet for this game. The project uses normalized/cropped sprite sheets. The room layouts, object bounds, materials, light placement, live overlays and puzzle UI are authored in the accompanying code. |
| New scanner and relay audio | Three original short signals are synthesized at 146.83 Hz (D3), 220 Hz (A3) and 329.63 Hz (E4). The three calls, acknowledgement and mismatch tones were composed for the annex. The editable synthesis is in tools/make_carrier_audio.py. |
| Visual references | The Pokémon image informed action readability, the Ocarina of Time image informed listening and repeating, and the supplied Reception illustration informed the architecture and light. All screenshots in docs/screenshots are captures of this build. |
| Tooling | Art generation uses Python and Pillow. Audio generation uses Python and NumPy. These are optional authoring tools. The gameplay and its data loaders are Odin. |
| AI assistance | OpenAI's assistant contributed narrative adaptation, authored dialogue, generated art and sound source, implementation, QA automation and documentation. Automated playback results are documented as automated observations. |

The Danganronpa-derived ambience and Puppet Combo pickup sample identified in the submitted attribution were replaced for this distribution. The merge utility does not remove personal copies from the existing checkout. The original checkpoint attribution is archived in docs/history/ATTRIBUTION-checkpoints.md.

[Odin](https://odin-lang.org/) · [raylib](https://www.raylib.com/) · [Pillow](https://python-pillow.org/) · [NumPy](https://numpy.org/)
