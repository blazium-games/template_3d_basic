# Basic 3D

![Basic 3D](https://raw.githubusercontent.com/blazium-games/template_3d_basic/master/docs/media/header.png)

![Basic 3D screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_basic/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_basic/blob/master/docs/media/preview.mp4)

One camera, one light, and one floor.

Follow-on scene: `scenes/annex.tscn`.

Use it when you want the smallest working 3D scene to build on: a lit floor, a fixed camera, a character you can walk, and one rule that decides when the next scene opens.

## What you get

- `scenes/opener.tscn`: a grass floor (`Deck`), a sun light with shadows (`SunLamp`), a sky with light fog (`SkyFill`), one fixed camera (`RigEye`), the walkable `Walker` (a capsule collider dressed as the KayKit Knight), a door (`GateMark`) at the far end, and a street lamp (`SecondLamp`) beside it.
- `scenes/annex.tscn`: the follow-on scene. Walking up to the door opens it.
- One rejection rule: the door stays shut while the second lamp has zero energy (`second_lamp` in `scripts/rules.gd`). The opener sets it to 1.2, so the annex opens in a normal run. The street lamp's light follows that energy, so you can see the rule: lamp dark, door shut.
- A small HUD in the Hub colours: title, controls, the lamp's state, a notice line for every rule ("The door stays shut: the second lamp is off", "You fell off the deck"), a pause veil, and a "Made with Blazium" line. Quiet sounds for leap, lamp on/off, reject, and the door opening.
- Autowork tests for the rules and the autoloads, plus a name check.

## How to play

Press Play. Walk the Knight with WASD (or the left stick) toward the door at the back of the floor. Space leaps. When you are close to the door and the street lamp is lit, the screen fades and the game switches to the annex. Walk off the edge and you are put back at the start. Escape pauses and unpauses.

The primary action (F, left click) is in the input map but nothing uses it yet. It is yours to wire up.

## Where to start editing

- `scripts/rules.gd`: the rules. `near_gate` says the Walker is close enough to the door; `may_annex` adds the lamp and decides when the annex opens.
- `scripts/presenter.gd`: reads input, moves `Walker`, shows the lamp, says why the door stays shut, and changes scene.
- `scripts/walker_look.gd`: the Knight model and its idle, run, and jump clips. Swap the model here; the capsule in `WalkerHit` still does the colliding.
- `scripts/hud.gd` and `scripts/sounds.gd`: on-screen text and sounds. No rules live there.
- `scenes/opener.tscn`: the layout. Move `GateMark` or resize the floor here. Props under `Scenery` have no collision.
- `scenes/annex.tscn`: the next scene to grow.
- `tools/capture/capture.tscn`: a scripted walkthrough that plays the loop, checks it, and prints `demo: PASS`. It made the preview video. Run it with `blazium --path . res://tools/capture/capture.tscn`. Set `DEMO_NO_CAPTIONS=1` to hide the captions and HUD.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the left stick moves. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_basic, reset_basic, set_halt, exercise_basic`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). The docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Credits

The Knight, props, sounds, and font are CC0 packs listed in [assets/CREDITS.md](assets/CREDITS.md).

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
