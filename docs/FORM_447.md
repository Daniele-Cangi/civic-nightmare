# Form 447 — Red Tape (small playable version)

A small optional encounter: a red "FORM 447" dispenser in the overworld.
Walking into it opens a short two-field form (full name, brief reason).
Submitting with both fields filled records the entry and closes the form;
empty submissions are rejected in place, and CANCEL closes it without
recording anything. Walk away from the dispenser and back to try it again.

This is deliberately separate from the Self-Service Chancery idea (#118):
no room, no ticket dispenser loop, and no main-quest changes.

## Where to trigger it

In the overworld, two tiles east and one tile south of the starting
position (tile `2, 1`). Look for the small red dispenser labelled
"FORM 447" — it is visible on screen shortly after starting a new game.

## How to try it

1. Run the main scene and start a new game.
2. Walk east/southeast into the red FORM 447 dispenser.
3. The form opens and the player stops moving:
   - SUBMIT with a field blank → "Please fill in all fields."
   - Fill in both fields and SUBMIT → "Recorded: <name> — <reason>", the
     form fades, movement resumes, and `red_tape_submitted` is saved.
   - CANCEL → the form closes and movement resumes, nothing recorded.

## Code

- Encounter UI/behaviour: `scripts/encounters/red_tape_encounter.gd`
  (`completed` / `cancelled` signals, `start(owner)` / `stop()`).
- Trigger, dispenser prop, and save flag: `scripts/main.gd`
  (`RED_TAPE_DISPENSER_TILE`, `_setup_red_tape_encounter()`,
  `_check_red_tape_dispenser()`).
- Coverage: `_test_red_tape_encounter()` in `tests/smoke_test.gd`.
