# Authoring a self-contained encounter

This guide answers one question: what is the smallest correct way to add an
encounter to Civic Nightmare? It describes the shape that already exists under
`scripts/encounters/` rather than proposing a framework. Read it together with
[`ARCHITECTURE.md`](ARCHITECTURE.md), which owns the full runtime map.

The short version: an encounter is a plain `Node` script that `main.gd`
instantiates, gives its dependencies to, drives each frame, and listens to for a
semantic result. It owns its presentation and local rules. It does not own
saving, quest order, dossier interpretation, or world travel.

## 1. Where the behavior belongs

Pick the smallest owner that can express the change. The four candidates are
not interchangeable.

| If the change is... | Put it in... | Why |
| --- | --- | --- |
| New or edited spoken lines, choices, or a scripted sequence for an existing character | `data/characters.json` | Content can change without new mechanics. `main.gd` loads and caches it. |
| Behavior tied to one interior's actors, furniture, exits, or local state | the room script (`scenes/interiors/`, `scripts/oval_office_room.gd`) | The room already owns its geometry and NPCs. |
| A self-contained overlay with its own timing, input, rules, visuals, and an outcome | `scripts/encounters/` | It can be started and stopped as one unit and tested in isolation. |
| Coordination between systems: freezing the world, choosing when to start, persisting a clearance bit, recording evidence, entering a room | `scripts/main.gd` | It is the only module that knows every manager and sequence. |

A useful test: if you can describe the feature as "while this runs, the player
does X and the result is Y", it is an encounter. If it is "after the player
talks to this character, the quest advances", it is `data/` plus
`QuestManager`. If it is "the door to this room behaves differently", it is
`main.gd` or `RoomManager`.

`docs/ARCHITECTURE.md` states the same boundary as an ownership table. Do not
teach an encounter about `SaveManager`, `QuestManager`, or `DossierManager`; do
not put encounter timing in `main.gd`.

## 2. The lifecycle

Every encounter in this repository follows the same small lifecycle, even when
it implements only part of it. The three reference files show the range:

| Reference | Shape | What it owns |
| --- | --- | --- |
| `scripts/encounters/kim_phone_encounter.gd` | presentation helper | A red-phone overlay driven by dialogue line index. `start(owner)`, `update_for_line(idx)`, `process_frame(delta)`, `stop()`. No signals, no result. |
| `scripts/encounters/ufo_encounter.gd` | world presentation plus handoff | A world-space UFO and trigger. `setup(player, entities_layer, spawn_position)`, `process_frame(delta)`, `prepare_lab(room, npc_sprite_paths)`, and a `triggered` signal. |
| `scripts/encounters/bunker_access_gauntlet.gd` | full encapsulated procedure | `setup(owner)`, `start(options)`, `process_frame(delta)`, `stop()`, `get_result()`, and `completed(result)` / `cancelled` signals. |

### `setup(...)` passes in what already exists

`main.gd` creates the node once during `_ready()` and calls `setup(...)` with
the dependencies the encounter needs. Managers receive existing nodes; nothing
searches for a global singleton.

Examples from the current code:

- `bunker_access_gauntlet.setup(self)` receives the composition root as `host`.
- `ufo_encounter.setup(player, entities_layer, spawn_position)` receives the
  player body, the world entity layer, and a world position.
- `ufo_observation_problem.setup(self)` and `greatest_deal.setup(self)` receive
  the host and build their overlays from it.
- `xi_pre_scene_encounter.setup(self, player, character_data_cache)` also
  receives the loaded character data because it reads its beats from
  `data/characters.json`.

Keep `setup` cheap and idempotent: store references, create the overlay, create
audio. Do not start gameplay or read input there.

### `start(options := {})` begins a run

`start` resets all local state, makes the overlay visible, and enters the first
state. It may accept an options dictionary for tuning and for tests:

```gdscript
func start(options: Dictionary = {}) -> void:
	run_duration = maxf(0.05, float(options.get("duration", DEFAULT_DURATION)))
	hazards_enabled = bool(options.get("hazards_enabled", true))
	result.clear()
	active = true
	layer.visible = true
	_reset_attempt(true)
```

Tests call `start` with short durations and disabled hazards, so keep timings
and toggles injectable instead of hard-coded in the middle of a routine.

### `process_frame(delta)` is driven by `main.gd`

Encounters do not usually run their own `_process`. `main.gd` dispatches to the
active encounter in its own `_process(delta)` and returns, so only one
full-screen procedure advances at a time:

```gdscript
if bunker_access_active:
	bunker_access_gauntlet.process_frame(delta)
	return
```

Read input inside `process_frame` with the existing actions (`ui_left`,
`ui_right`, `ui_up`, `ui_down`, `ui_accept`, `ui_cancel`) or physical keys, as
`bunker_access_gauntlet.gd` does. Do not add new global input actions for one
encounter.

### `stop()` releases the encounter

`stop()` must be safe to call at any time, including when the encounter never
started. The usual implementation is to clear `active`, reset the local state
machine, clear spawned nodes, stop audio, and hide the overlay:

```gdscript
func stop() -> void:
	active = false
	state = State.INACTIVE
	for audio_player in [hum_audio, record_audio, error_audio]:
		if audio_player:
			audio_player.stop()
	if layer:
		layer.visible = false
```

`main.gd` calls `stop()` on cancellation, on New Game, and on save restore. A
`stop()` that frees the encounter itself or its overlay cannot be restarted.

### Completion emits a semantic result

An encounter with a lasting consequence declares a completion signal and
builds a result dictionary before emitting it:

```gdscript
signal completed(result: Dictionary)
signal cancelled

func _finish_success() -> void:
	result = {
		"outcome": "access_granted",
		"attempts": attempt_count,
		"bomb_hits": bomb_hits,
	}
	var final_result := result.duplicate(true)
	stop()
	completed.emit(final_result)
```

`outcome` is a short semantic word, not a score: `access_granted` for the
bunker, `identity_verified` for the UFO observation problem. The remaining keys
are raw evidence that the dossier can interpret later. `main.gd` decides what
the outcome means.

## 3. The composition boundary in `main.gd`

Adding an encounter touches `main.gd` in a small, predictable set of places.

1. Preload the script as a constant:
   `const BUNKER_ACCESS_GAUNTLET_SCRIPT = preload("res://scripts/encounters/bunker_access_gauntlet.gd")`.
2. Hold it in a variable and expose an `_active` compatibility property if
   other systems need to ask whether it is running.
3. Instantiate it in a `_setup_*` function called from `_ready()`, add it as a
   child, connect its signals, then call `setup(...)`.
4. Guard every start: do not begin while dialogue, a room transition, another
   encounter, or the title flow is active.
5. Before starting, archive the safe checkpoint and freeze the player:
   `_write_save_checkpoint(true)`, `player.velocity = Vector2.ZERO`,
   `player.set_physics_process(false)`.
6. Dispatch `process_frame(delta)` from `_process` while active.
7. Handle completion in `main.gd`: set the clearance bit, record the result as
   raw evidence, save, and resume travel.

The bunker handoff is the complete example:

```gdscript
func _start_bunker_access_gauntlet() -> void:
	if bunker_access_complete or bunker_access_active or active_room_id != "":
		return
	_write_save_checkpoint(true)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	bunker_access_gauntlet.start()

func _on_bunker_access_completed(result: Dictionary) -> void:
	bunker_access_complete = true
	world_landmark_builder.set_hidden_bunker_gate_cleared(true)
	dossier_manager.record_investigation(
		"investigation:bunker_access_corridor",
		"mountain_bunker_access",
		"Subject crossed an active transfer corridor while avoiding both ordnance and disbursement.",
		result
	)
	_write_save_checkpoint(true)
	door_cooldown_until_ms = 0
	call_deferred("_enter_cleared_hidden_bunker")
```

The UFO handoff shows the same boundary when the consequence is a room change:
`ufo_encounter` emits `triggered`, `main.gd` starts the abduction, runs
`ufo_observation_problem` if the anomaly is not yet solved, and only then calls
`_enter_room("ufo_lab", "EntryMarker")` and `ufo_encounter.prepare_lab(...)`.
The encounter never enters the room itself.

If the encounter is touch-playable, `main.gd` returns a context from
`_touch_control_context()` and the encounter may expose `get_touch_profile()`
and `set_touch_control(control_id, pressed)` for semantic buttons. Device
detection and overlay layout stay in `TouchControlLayer`.

## 4. Cleanup, repeatability, and save boundaries

- **One long-lived node.** Most encounters are created once during `_ready()`:
  `start` and `stop` toggle them and never add or remove the node. A few are
  created lazily on first use, such as `kim_phone_encounter` and
  `xi_pre_scene_encounter`; even then the encounter node stays, and only the
  Kim phone frees its overlay in `stop()`.
- **Repeatable state.** Reset every counter, timer, spawned node, and visual in
  `start` (or a `_reset_attempt` helper). The bunker gauntlet restarts a failed
  attempt automatically with a full case, so retry must be a first-class path.
- **Never serialize mid-run state.** There is no save of a bomb, timer, partial
  health, or player position inside an encounter. `main.gd` writes the latest
  safe exterior checkpoint immediately before starting. Continue always resumes
  at that checkpoint, not inside the procedure.
- **Persist only completion.** The clearance bit (`bunker_access_complete`,
  `ufo_observation_complete`, `trump_deal_complete`, and so on) lives in the
  story section of the save snapshot. The raw dossier event
  (`investigation:bunker_access_corridor`, `anomaly:ufo_time_discontinuity`)
  is the evidence that lets older saves infer clearance.
- **Restore resets, it does not resume.** On load, `main.gd` sets the bits and
  calls `stop()` on the encounter. Do not try to reconstruct an in-progress
  overlay.

## 5. Where dialogue and assets live

Dialogue belongs in `data/characters.json`, keyed by character `id`, before it
is hard-coded in a manager. `main.gd` loads it once in `_load_character_data()`
and caches each entry. Existing shapes you can reuse:

- `quest_dialogue.lines` and `quest_dialogue.choices` for main signature talks;
- `optional_repeat_lines` for a second visit;
- `sequence` for speaker-timed scenes such as `hidden_bunker_scene`;
- `access_challenge_intro` for the portrait card shown before an authority
  access procedure;
- `xi_pre_scene` for the intercepted-communications beats read by
  `xi_pre_scene.gd`.

An encounter that needs spoken lines can call `open_dialogue(character_id,
scripted_lines)` through the host, or read the cache it was given in `setup`.
Line-synchronized presentation uses the `line_changed` signal, as the Kim phone
does in `_on_dialogue_line_changed`.

Media goes in `assets/` when it is runtime-ready, with retained masters in
`asset_sources/` and disposable output in ignored `tmp/generated/`. Read
[`ASSET_NOTICE.md`](../ASSET_NOTICE.md) before contributing media: the code is
MIT-licensed, but existing art, audio, and narrative are not automatically
covered. Disclose whether new media is original, generated, or third-party,
name the source or generation tool, and update `docs/ASSET_INVENTORY.md` when a
material asset enters or leaves the runtime set. Detailed rights policy is in
`CONTRIBUTING.md`.

## 6. An annotated example

The following is a minimal, self-contained encounter in the current style. It
is a shape to copy, not an existing file. `main.gd` would preload it, call
`setup(self)`, connect `completed`, and start it from a guarded trigger.

```gdscript
extends Node

# Required shape: one semantic signal, one raw-evidence result.
signal completed(result: Dictionary)

const VIEW_SIZE := Vector2(1280, 720)

# Encounter-specific state. Everything here is local and resettable.
var host: Node
var layer: CanvasLayer
var prompt_label: Label
var active := false
var press_count := 0
var result: Dictionary = {}


func setup(owner: Node) -> void:
	# Receive existing nodes. Never look up a singleton.
	host = owner
	_create_overlay()


func _create_overlay() -> void:
	# Encounter-specific presentation. Hidden until start().
	layer = CanvasLayer.new()
	layer.name = "StampDeskLayer"
	layer.layer = 120
	layer.visible = false
	add_child(layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	prompt_label = Label.new()
	prompt_label.position = Vector2(0, 620)
	prompt_label.size = Vector2(VIEW_SIZE.x, 60)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(prompt_label)


func start(options: Dictionary = {}) -> void:
	# Reset every run. Options keep tests short and deterministic.
	press_count = int(options.get("starting_presses", 0))
	result.clear()
	active = true
	layer.visible = true
	prompt_label.text = "SPACE  STAMP THE FORM"


func process_frame(_delta: float) -> void:
	# main.gd drives this while active. Read existing actions only.
	if not active:
		return
	if Input.is_action_just_pressed("ui_cancel"):
		stop()
		return
	if Input.is_action_just_pressed("ui_accept"):
		press_count += 1
		prompt_label.text = "STAMPED  %d" % press_count
		if press_count >= 3:
			_finish_success()


func _finish_success() -> void:
	# Semantic outcome first, raw evidence second.
	result = {
		"outcome": "form_certified",
		"stamps": press_count,
	}
	var final_result := result.duplicate(true)
	stop()
	completed.emit(final_result)


func stop() -> void:
	# Safe at any time. Hide, reset, release.
	active = false
	if layer:
		layer.visible = false


func get_result() -> Dictionary:
	return result.duplicate(true)
```

What is required in that example is the outer shape: `extends Node`,
`setup(owner)`, `start(options)`, a `process_frame` that does nothing when
inactive, `stop()`, a `completed(result)` signal, and a result with `outcome`.
What is specific to this encounter is the layer number and name, the label, the
three-stamp rule, and the `form_certified` wording. Replace those freely.

A run can also fail or be abandoned. If cancellation has a consequence for the
world, add a `cancelled` signal as the bunker and authority procedures do, and
let `main.gd` decide how to restore the player.

## 7. Checks before a pull request

Run these from the repository root with Godot 4.6 available as `godot` (or
substitute your executable path):

```bash
godot --headless --path . --editor --quit
godot --headless --path . --log-file .godot/flow-smoke.log --script res://tests/smoke_test.gd
```

For startup, scene-loading, or runtime-flow changes, also run the short launch
check:

```bash
godot --headless --path . --quit-after 3
```

If you changed dialogue or character data, validate it:

```bash
godot --headless --path . --script res://tools/validate_character_data.gd
```

`tests/smoke_test.gd` is a focused boundary test, not full coverage. It already
exercises the bunker gauntlet, the greatest deal, and the UFO observation
problem by constructing the encounter, running deterministic frames, checking
state transitions, and checking the semantic result. Add or extend a targeted
check when your encounter has a testable rule, and describe any manual visual,
audio, or input check in the pull request. Never weaken a smoke assertion to
make a feature mergeable.

A documentation-only change still has to agree with the code. If you add a
guide like this one, verify every path, method, and signal you name against the
current repository.

## 8. What is required versus encounter-specific

Required of every encounter that has a lasting consequence:

- a script under `scripts/encounters/` extending `Node`;
- `setup(...)` that accepts existing dependencies;
- `start(...)` that resets state and shows the overlay;
- `stop()` that is safe and repeatable;
- `process_frame(delta)` if it advances over time, driven by `main.gd`;
- a semantic result (`outcome` plus raw evidence) emitted by a signal;
- ownership of its overlay, local input, timing, and presentation.

Encounter-specific, and therefore yours to decide:

- the `CanvasLayer` number and node names;
- the state-machine enum and rules;
- the art, audio synthesis, and HUD layout;
- whether it needs `get_touch_profile()` / `set_touch_control(...)`;
- whether it has a retry loop, a skip, or a `cancelled` path;
- the exact result keys, as long as `main.gd` and the dossier can consume them.

Out of scope for this guide, and for a normal encounter pull request: a new
runtime framework, a plugin system, a rewrite of the composition root, or a
change to the main story. Keep the change bounded and let `main.gd` remain the
only module that knows all systems.
