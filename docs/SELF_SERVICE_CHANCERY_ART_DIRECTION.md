# Self-Service Chancery art direction

Status: first playable optional room (`self_service_chancery`, code-built from the blockout palette with no external raster assets). Separate from Form 447 and the main quest.

The Self-Service Chancery is a municipal pavilion built around one automated service kiosk that has grown into an institution. Its public hall is polished, generous, and almost empty. Its working building is cramped, manual, and full. The architecture states the joke before anyone speaks: the queue occupies most of the floor, the service counter occupies almost none, and every route presented as a shortcut returns to the ticket dispenser.

## Proposal package

### Working name

**Self-Service Chancery** (`self_service_chancery`).

- Room title: `SELF-SERVICE CHANCERY`
- Subtitle: `You are already next`

### Narrative function

An optional civic investigation outside the six authority signatures. The player enters to resolve a discrepancy: an appointment that the dossier remembers but the pavilion does not. The pavilion answers procedurally rather than hostilely. It issues a ticket, calls the number immediately, offers a kiosk menu whose three options differ only in claimed waiting time, and eventually asks the player to sign a statement that the appointment existed. Signing produces a stamped document. Refusing produces a longer queue and a copy of the refusal in the player's file.

The room can carry a short clerk encounter, a dossier evidence key, or no dialogue at all. The environment already performs the story: convenience has been achieved by moving the counter work to the citizen and the waiting to the architecture.

### Visual thesis

Convenience is a building that waits for you.

The pavilion is a diagram of self-service: one screen, one queue, and an institution grown around the distance between them. The public side is designed like an airport chapel, all terrazzo, chrome, soft light, and ceremonial emptiness. The working side is a dense manual office where clerks stamp, sort, and operate the "automatic" screen by hand. The plan is a single continuous line with one entrance. Nothing branches except the shortcuts, and the shortcuts are loops.

### Player-readable focal points

| # | Focal point | Reads as | Is actually | Role |
|---|---|---|---|---|
| 1 | Revolving entrance and ticket dispenser | a welcome counter | the only counter; it issues one number to everyone | threshold, first interaction |
| 2 | Number board | queue status | a tracking display that always shows the number of whoever is standing in front of it | first punchline, ambient chime |
| 3 | Central kiosk | a self-service terminal | a puppet operated by a clerk's hand through a hatch under the screen | desk, NPC station, dialogue anchor |
| 4 | Back-office window | staff support | a crowded manual filing floor visible through smoked glass | reveal, inaccessible |
| 5 | Stamp press | a ceremonial archive | a machine driven by the queue belt; every step forward stamps a form | animated machine, document source |
| 6 | Express lane | a shortcut | a treadmill loop back to the ticket dispenser | optional space joke |
| 7 | Forms vending machine | supplies | a machine stocked with the same form in different sizes | object interaction |
| 8 | Comment box | public feedback | a shredder that supplies the kiosk printer | object interaction, loop made physical |
| 9 | Next-window shutters and belt maze | orderly flow | automated herding; service points close as the player approaches | spatial hazard |
| 10 | Staff door | an exit | the only door out, into a break room nicer than the hall | final beat |

### Approximate format

Authored interior. One opaque `608x544` room plate with a bottom-centre entrance, a central approach lane, one room NPC (the clerk), and the kiosk as a stationary interaction. The shared doorway remains the travel threshold; the staff door is an encounter beat, not a second travel edge.

A later phase could add a bus-shelter-sized exterior kiosk in the district, but the interior is the proposal.

### Blockout sketch

![Self-Service Chancery blockout](self_service_chancery_blockout.svg)

The encounter line, if the room is used for a story:

`entrance -> ticket -> queue -> kiosk -> back office -> kiosk -> staff door`

## Art direction

### Palette and materials

| Role | Color | Use |
|---|---|---|
| Terrazzo | `#D9D2C3` | public floor, warm neutral base |
| Laminate | `#C9BBA2` | partitions, counters, chair shells |
| Partition teal | `#466A63` | wainscot and queue hardware |
| Safety blue | `#2E4E7E` | signage fields, kiosk bezel |
| Fluorescent | `#EAF3E6` | ceiling light, cold highlights |
| Back-office green | `#A9BE9A` | staff-side walls and window glow |
| Brass | `#D6A24A` | floor inlay, stamp press, ceremonial trim |
| LED red | `#C43A2E` | number board, ticket dot, the only saturated emitter |
| Ink | `#24221F` | line work, shadows, board housing |

Materials are municipal and contemporary: terrazzo, brushed stainless, beige laminate, vinyl seating, frosted glass, painted steel, and paper. Nothing is futuristic. The only expensive object is the number board, and it is expensive in the way an airport sign is expensive.

### Light

- Upper-left key light, consistent with the district plate.
- A flat fluorescent ceiling grid fills the public hall.
- The kiosk receives one warm ceremonial spot, as if it were a reliquary.
- The back office is lit sickly green through the window. The contrast between warm public light and green working light carries the joke.
- The number board is the only saturated emitter. Its glow and scanlines belong to a runtime shader, not the plate.

### Readability rules

- At gameplay zoom the silhouette reads in this order: number board, kiosk, queue rails, back-office window.
- No readable text is baked into the plate. Signage uses pictograms: a person, an arrow, a ticket, a stamp, and a fast-forward symbol that loops.
- Furniture collisions follow visible furniture. The queue rails and the kiosk are collision; the back-office window is not.
- The brass floor inlay suggests a guidance line but terminates at the comment box shredder.
- Props below 16 px exist only as texture, not as interaction.

## Encounter sketch

1. The player takes a ticket. The board chimes and displays the same number.
2. The kiosk offers three buttons. All three advance the queue; each claims a different wait.
3. The player is routed around the rails once. The stamp press stamps each time they pass. The kiosk prints a second ticket with the first number.
4. The clerk asks for a signature confirming that the appointment existed. Accept: a stamped proof of waiting enters the dossier. Refuse: the refusal is copied, the express lane opens, and it leads back to the kiosk.
5. The staff door opens. The break room is quiet, carpeted, and has a working coffee machine. The encounter ends.

## Existing visual contracts respected

- Same rectangular `608x544` gameplay canvas, bottom-centre entrance, central approach lane, NPC interaction contract, and room-transition scene as the authored authority rooms.
- Opaque full-room plate in `assets/interiors/`, nearest filtering, with no characters, UI, text, or baked interaction prompts.
- Collision stays code-owned and follows the visible furniture.
- `RoomManager` owns instancing, travel, player reparenting, return points, and save/resume.
- The shared room scene owns NPC spawning, dialogue access, exit triggers, lighting, and boundaries.
- The room does not copy the Putin or Macron layouts. It discovers its own civic machine.

## Asset policy

- The text and the vector blockout are original, hand-authored for this proposal by the contributor.
- No third-party media, generated imagery, or external reference art is included.
- The SVG is a design sketch, not a production asset. If a raster interior plate is produced later, it must be disclosed as generated or sourced in `ASSET_NOTICE.md` before it enters `assets/`.

## Integration path when approved

- Add `assets/interiors/self_service_chancery_v1.png` at `608x544`, opaque.
- Register `self_service_chancery` in `AUTHORED_INTERIOR_PATHS` and add its theme entry in `scripts/oval_office_room.gd`.
- Build the kiosk, board, rails, press, and window props in a room-local builder. Keep named collisions separate from the plate.
- Register a special interior spec in `main.gd` with the clerk NPC and a return marker.
- If an exterior kiosk is added, `WorldLandmarkBuilder` owns its entrance trigger and collision.
- Store the stamped proof of waiting as a dossier evidence key rather than a story flag if it should feed C.L.A.U.D.I.A.

## Open questions

- Should the clerk be a named character or an anonymous civic voice?
- Does signing grant access, or does it only close the encounter?
- Is the board's tracking behaviour comic enough at gameplay zoom, or does it need a visible camera?

## Where to enter and how to try it

The first playable version of the Self-Service Chancery is optional and completely separate from Form 447 and the main authority quest line:

1. **Where to enter:** From the central plaza at the start of the district, walk a few tiles west (left) to the small teal-and-brass **CHANCERY** pavilion at tile `(-5, 1)` (opposite the Form 447 dispenser on the east side at `(2, 1)`). Step onto the doorway mat to enter.
2. **Take a ticket:** Walk left up to the blue **TICKETS** kiosk and press **Space** / **Enter** (`ui_accept`, controller accept, or touch **ACT**) to take ticket `042`. The overhead red LED board stays on `NOW SERVING: 041` while showing your ticket.
3. **Try the Express Lane:** Walk right to the **EXPRESS LANE** archway (step into the lane or press **Space** / **Enter** / **ACT**). If you try it without a ticket, the status ticker tells you to take a number first; with a ticket, the Express Lane redirects you straight back in front of the ticket dispenser for pre-approval and increments the loop counter.
4. **Leave anytime:** Walk down onto the south **EXIT** mat to return to the Main District right outside the pavilion. Your held ticket and loop count persist across exit/re-entry and save/continue, while no main quest flags, authority gates, or Form 447 state are modified.
