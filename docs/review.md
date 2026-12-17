# Review: Basic 3D (phase 2, art and polish)

## What was missing or weak

- Art: everything was a primitive. The player was a grey capsule, the goal a grey 0.4 m box called a post, the floor a grey slab, all on a flat grey background (`background_mode = 1`, no sky). Nothing in the picture said what to do.
- The rule was invisible. `second_lamp` talks about a second light, but the scene had only the sun. With the lamp at zero energy the Walker reached the post and nothing happened, with no sign why.
- Camera: fixed at head height two metres behind the start, looking straight ahead, so the floor was a thin strip and the post was hard to read.
- Feedback: no sound, no text, no pause indicator (Escape froze the game silently), and the scene changed on the same frame the post was reached.
- Falling off the floor dropped the Walker forever.
- Annex: an empty slab and a box, with no sign that it was the next scene.
- Docs: README media links were relative (broken in the release zip, which excludes docs/media); no credits, no publishing section. The engine imported docs/media (no `docs/.gdignore`).

## What changed

- Art (CC0, `assets/`, 2.4 MB): the Walker is the KayKit Knight with idle, run, and jump clips from the Rig_Medium libraries (`scripts/walker_look.gd`); the capsule collider is unchanged. The post is now a KayKit Prototype door (same node `GateMark`, collider widened to the door's width). A KayKit City street lamp (`SecondLamp`) stands next to it. KayKit Forest trees, bushes, rocks, and grass plus a barrel and a crate dress the floor (`Scenery`, no collision). The floor sits on a dirt base above a distant meadow.
- Look: procedural sky, warm sun with shadows, light fog, SSAO, soft glow, filmic tonemap. The camera is still one fixed camera, now raised and tilted down so the whole floor reads. The annex gets a dusk sky and a lit street lamp.
- The rule is visible: the street lamp's OmniLight and bulb follow `rules.spare_energy`, so energy 0 means a dark lamp. The HUD shows "Second lamp: on/off (energy x)".
- Rules: `near_gate(distance)` split out of `may_annex` so the presenter can tell "close but shut" from "far". Behaviour of `may_annex` is the same. New test `test_near_gate`.
- Feedback (`scripts/hud.gd`, `scripts/sounds.gd`): m5x7 HUD with a #231C37 panel and #AD41DE bar, controls hint, lamp status, a notice for every rule ("The door stays shut: the second lamp is off.", "Second lamp on/off", "The door opens.", "You fell off the deck. Back to the start."), pause veil, "Made with Blazium". Quiet sounds (-12 dB) for leap, lamp on, lamp off, reject, door opening. A small camera shake on the rejection, a bulb pop when the lamp changes, a 0.6 s fade before the annex loads.
- Falling below y = -6 puts the Walker back at the start.
- Capture driver: m5x7 captions under the HUD panel, `DEMO_NO_CAPTIONS=1` hides captions and HUD, real mouse/keys are dropped so recordings repeat.
- README: absolute media URLs, header, updated scene description and file guide, Publish on Blazium Games, Credits. `docs/engineer.md` lists the new scripts and the full rule action list. `docs/.gdignore` added.

## Still left

- The primary action (F / left click) is still unused, as the README says. It is the obvious next thing to wire (for example: toggle the second lamp).
- Props have no collision; the Knight walks through the bushes and crates. Fine for a starter, but a real level should add colliders.
- The annex has no Walker; it is a stage for the next step.
- No music loop (kept the download small).
- The first headless import of the KayKit .gltf/.glb files prints `ERROR: Parameter "t" is null.` once per model (engine importer bug); a second import is clean and the models render.
- The notice fade keeps running while paused (the HUD always processes so the veil can show).
