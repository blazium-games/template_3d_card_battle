# Review: Card Battle (phase 2)

## What was missing or weak

- Art: every object was a coloured box. The "cards" were never shown; the costly card was only a key press and a line of text. The runner was a yellow cube.
- Readability: nothing showed which cards you could afford. The far-half rule was only in the status text; the marker looked the same on both halves. Tower damage was a box shrinking in height.
- Feedback: no sound at all. No hit effect, shake, or ending beat; the result scene loaded on the same frame as the last hit.
- HUD: plain labels with the default font, a key line at the bottom, no pause veil.
- Media: phase-1 screenshot and video showed the box version. No header image. README media used relative links that break in the release zip (docs/media is excluded).

## What changed

- 3D hand of cards (`scripts/hand_view.gd`, child of the camera): the deploy card (Quaternius "Block" art, cost 3, F / click) and the fireball card (cost 6, Space), plus a deck of card backs. Affordable cards rise, bob, and get a purple frame; others dim. Playing a card flies it out and draws a new one from the deck; a rejected card shakes and blinks red.
- Units and effects: a rigged KayKit Knight runs (Running_A clip from the shared Rig_Medium file) from the marker to the tower for each deploy. The costly card throws a glowing fireball with a trail. Hits spark, shake the camera, jolt the tower, and sink it as points drop. The last hit crumbles the tower (rubble, explosion sound) for about a second, then the result scene loads.
- Board: 8x8 KayKit board tiles (blue/red halves), a wooden rim, team flags, a purple midline, procedural sky, filmic tonemap, glow, and light fog. The tower is a KayKit dungeon pillar with a red banner and flag, and a floating points tag.
- Rules feedback: the marker turns red on the far half and pops when a deploy is refused there. The status line names your half when idle. Each reject plays an error tone; each play a confirm tone.
- HUD: m5x7 font, #231C37 panel with an #AD41DE accent bar, elixir and tower bars, key line, a pause veil ("Paused / Esc to resume"), and "Made with Blazium". The tower count follows hits as they land.
- Sound: confirm/error UI tones, fireball, impact, explosion, and a quiet looping fight track (-22 dB). All CC0.
- Result scene: the Knight hops on the tower rubble next to the planted blue flag, with a pulsing panel.
- Capture driver: `DEMO_NO_CAPTIONS=1` / `DEMO_NO_HUD=1` switches for clean frames, m5x7 captions in the top-right, and it now waits for the tower to crumble before checking the result scene. All 13 CHECK lines pass.
- README: absolute media URLs, header image, updated feature/controls/file lists, "Publish on Blazium Games", and Credits (`assets/CREDITS.md`).

## Engine issue found

The texture importer in Blazium 0.6.927 scrambles detailed PNGs (the Quaternius card renders came out as noisy, darkened images in every compress mode tried: lossless, lossy, VRAM uncompressed; with and without mipmaps and alpha-border fix). `Image.load_from_file` reads the same files correctly. Workaround: the three card PNGs use the `image` importer (`importer="image"` in their `.import` files, so they load as `Image` resources, exactly as drawn) and `hand_view.gd` builds `ImageTexture`s from them at runtime. This works in exports too. The flat-colour KayKit atlases look fine through the normal importer.

## Still left

- Rules are unchanged on purpose: there is no enemy, no unit health, and the hand always holds the same two cards. `rules.hand` / `draw_card` still only counts presses (see docs/engineer.md "Extend").
- The Knight is cosmetic; it does not collide or fight, and it vanishes on arrival.
- The tower is a single pillar prop; a proper castle tower model would read better.
- One grey frame appears during the scene change in raw captures (trimmed from preview.mp4).
- First headless import prints `ERROR: Parameter "t" is null.` once per KayKit gltf (engine importer bug); a second import is clean.
