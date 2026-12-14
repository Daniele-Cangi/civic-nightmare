extends Node2D

const DOORWAY_SCRIPT = preload("res://scripts/doorway.gd")

# Centered around local (0, 0) to match main._indoor_camera_offset() and the
# 608x544 interior room contract used by authored authority rooms.
const AREA_SIZE := Vector2(608.0, 544.0)
const HALF_SIZE := AREA_SIZE * 0.5
const ENTRY_POSITION := Vector2(0.0, 182.0)
const DISPENSER_RETURN_POSITION := Vector2(-132.0, 82.0)
const EXIT_POSITION := Vector2(0.0, 242.0)
const DISPENSER_PLINTH_RECT := Rect2(Vector2(-236.0, 42.0), Vector2(54.0, 62.0))
const EXPRESS_LANE_POSITION := Vector2(188.0, -58.0)
const BACK_OFFICE_WINDOW_POSITION := Vector2(0.0, -170.0)

const COLOR_TERRAZZO := Color("#D9D2C3")
const COLOR_LAMINATE := Color("#C9BBA2")
const COLOR_TEAL := Color("#466A63")
const COLOR_SAFETY_BLUE := Color("#2E4E7E")
const COLOR_FLUORESCENT := Color("#EAF3E6")
const COLOR_BACK_OFFICE := Color("#A9BE9A")
const COLOR_BRASS := Color("#D6A24A")
const COLOR_LED_RED := Color("#C43A2E")
const COLOR_INK := Color("#24221F")

class InteractableStation:
	extends Area2D

	var handler: Callable = Callable()
	var prompt_name: String = ""

	func interact() -> void:
		if handler.is_valid():
			handler.call()


class InteractableBody:
	extends StaticBody2D

	var handler: Callable = Callable()
	var prompt_name: String = ""

	func interact() -> void:
		if handler.is_valid():
			handler.call()


var entities: Node2D
var markers: Node2D
var interactables: Node2D
var number_board_label: Label
var status_banner_label: Label
var express_lane_label: Label
var ticket_dispenser_body: StaticBody2D
var express_lane_area: Area2D
var back_office_window_area: Area2D
var return_door: Area2D

var has_ticket: bool = false
var current_ticket_number: String = ""
var tickets_taken: int = 0
var express_loops_completed: int = 0
var last_status_message: String = "Take a ticket at the dispenser to try the Express Lane."
var _express_redirect_cooldown_ms: int = 0
var _active: bool = false


func _ready() -> void:
	_build_room_structure()
	_build_floor_and_furniture()
	_build_interactive_stations()
	_create_south_exit()
	_create_perimeter_collision()
	_refresh_displays()
	set_room_active(false)


func set_room_active(active: bool) -> void:
	_active = active
	visible = active
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if active:
		_refresh_displays()


func is_indoor() -> bool:
	return true


func get_entity_container() -> Node2D:
	return entities


func get_spawn_position(marker_name: String) -> Vector2:
	if markers:
		var marker := markers.get_node_or_null(marker_name) as Marker2D
		if marker:
			return marker.global_position
	return global_position + ENTRY_POSITION


func get_room_title() -> String:
	return "SELF-SERVICE CHANCERY"


func get_room_subtitle() -> String:
	return "Take a ticket. Try the express lane. Repeat."


func apply_camera_limits(camera: Camera2D) -> void:
	camera.limit_left = int(global_position.x - HALF_SIZE.x)
	camera.limit_top = int(global_position.y - HALF_SIZE.y)
	camera.limit_right = int(global_position.x + HALF_SIZE.x)
	camera.limit_bottom = int(global_position.y + HALF_SIZE.y)
	camera.reset_smoothing()


func get_state_snapshot() -> Dictionary:
	return {
		"has_ticket": has_ticket,
		"current_ticket_number": current_ticket_number,
		"tickets_taken": tickets_taken,
		"express_loops_completed": express_loops_completed,
		"last_status_message": last_status_message,
	}


func get_save_data() -> Dictionary:
	return get_state_snapshot()


func restore_save_data(data: Dictionary) -> void:
	has_ticket = bool(data.get("has_ticket", false))
	current_ticket_number = str(data.get("current_ticket_number", ""))
	if not has_ticket:
		current_ticket_number = ""
	tickets_taken = maxi(0, int(data.get("tickets_taken", 0)))
	express_loops_completed = maxi(0, int(data.get("express_loops_completed", 0)))
	var saved_msg := str(data.get("last_status_message", ""))
	last_status_message = (
		saved_msg
		if saved_msg != ""
		else "Take a ticket at the dispenser to try the Express Lane."
	)
	_express_redirect_cooldown_ms = 0
	_refresh_displays()


func take_ticket() -> String:
	if has_ticket and current_ticket_number != "":
		last_status_message = "Ticket %s already issued. Proceed to the Express Lane on the right." % current_ticket_number
		_refresh_displays()
		return current_ticket_number

	tickets_taken += 1
	var suffix := "" if tickets_taken == 1 else "-%s" % char(64 + mini(tickets_taken, 26))
	current_ticket_number = "042%s" % suffix
	has_ticket = true
	if tickets_taken == 1:
		last_status_message = "Issued ticket %s (Now Serving: 041). Express Lane unlocked on the right." % current_ticket_number
	else:
		last_status_message = "Re-issued ticket %s (Now Serving: 041). Express Lane ready for re-validation." % current_ticket_number
	_refresh_displays()
	return current_ticket_number


func try_express_lane(actor: Node2D = null) -> bool:
	if not has_ticket:
		last_status_message = "Express Lane requires a ticket. Take a number at the dispenser first."
		_refresh_displays()
		return false

	var used_ticket := current_ticket_number
	has_ticket = false
	current_ticket_number = ""
	express_loops_completed += 1
	last_status_message = "Express Lane redirected ticket %s back to the dispenser for pre-approval (loop #%d)." % [
		used_ticket,
		express_loops_completed,
	]
	_express_redirect_cooldown_ms = Time.get_ticks_msec() + 500
	var target_actor := actor if actor != null else _find_player_in_room()
	if target_actor != null:
		if target_actor is CharacterBody2D:
			(target_actor as CharacterBody2D).velocity = Vector2.ZERO
		target_actor.global_position = get_spawn_position("DispenserReturnMarker")
	_refresh_displays()
	return true


func inspect_back_office_window() -> String:
	if has_ticket:
		last_status_message = "Window 4: You hold ticket %s. Please use the Express Lane on the right." % current_ticket_number
	else:
		last_status_message = "Window 4: All inquiries begin at the Ticket Dispenser on the left."
	_refresh_displays()
	return last_status_message


func _find_player_in_room() -> Node2D:
	if entities == null:
		return null
	for child in entities.get_children():
		if child is Node2D and child.is_in_group("player"):
			return child as Node2D
	return null


func _build_room_structure() -> void:
	entities = Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	add_child(entities)

	interactables = Node2D.new()
	interactables.name = "Interactables"
	add_child(interactables)

	markers = Node2D.new()
	markers.name = "Markers"
	add_child(markers)

	var entry_marker := Marker2D.new()
	entry_marker.name = "EntryMarker"
	entry_marker.position = ENTRY_POSITION
	markers.add_child(entry_marker)

	var dispenser_return := Marker2D.new()
	dispenser_return.name = "DispenserReturnMarker"
	dispenser_return.position = DISPENSER_RETURN_POSITION
	markers.add_child(dispenser_return)


func _build_floor_and_furniture() -> void:
	_add_rect(Rect2(-HALF_SIZE, AREA_SIZE), COLOR_INK, -10)
	_add_rect(Rect2(Vector2(-280, -176), Vector2(560, 424)), COLOR_TERRAZZO, -9)
	_add_rect(Rect2(Vector2(-280, -248), Vector2(560, 72)), COLOR_LAMINATE, -8)
	_add_rect(Rect2(Vector2(-260, -242), Vector2(520, 12)), COLOR_FLUORESCENT, -7)
	_add_rect(Rect2(Vector2(-280, -184), Vector2(560, 12)), COLOR_TEAL, -7)

	_add_rect(Rect2(Vector2(-80, -224), Vector2(160, 64)), COLOR_INK, -6)
	_add_rect(Rect2(Vector2(-74, -218), Vector2(148, 52)), COLOR_BACK_OFFICE, -5)
	_add_rect(Rect2(Vector2(-86, -164), Vector2(172, 12)), COLOR_LAMINATE, -4)
	add_child(_make_label("WINDOW 4 · BACK OFFICE", Vector2(-80, -238), Vector2(160, 16), 10, COLOR_INK))

	_add_rect(Rect2(Vector2(-262, -226), Vector2(164, 46)), COLOR_INK, -5)
	_add_rect(Rect2(Vector2(-258, -222), Vector2(156, 38)), Color(0.11, 0.08, 0.08), -4)
	number_board_label = _make_label("NOW SERVING: 041\nTICKET: ---", Vector2(-256, -220), Vector2(152, 34), 11, COLOR_LED_RED)
	add_child(number_board_label)

	_add_rect(Rect2(Vector2(-128, 84), Vector2(248, 6)), COLOR_BRASS, -6)
	_add_rect(Rect2(Vector2(116, -60), Vector2(6, 150)), COLOR_BRASS, -6)
	_add_rect(Rect2(Vector2(116, -60), Vector2(54, 6)), COLOR_BRASS, -6)
	_add_rect(Rect2(Vector2(-128, -98), Vector2(298, 4)), Color(0.84, 0.64, 0.29, 0.55), -6)
	_add_rect(Rect2(Vector2(-128, -98), Vector2(4, 182)), Color(0.84, 0.64, 0.29, 0.55), -6)

	_add_solid_rect("QueueRailSouth", Rect2(Vector2(-76, 32), Vector2(152, 14)), COLOR_TEAL, COLOR_BRASS)
	_add_solid_rect("QueueRailNorth", Rect2(Vector2(-76, -48), Vector2(152, 14)), COLOR_TEAL, COLOR_BRASS)

	_add_rect(Rect2(DISPENSER_PLINTH_RECT.position - Vector2(2, 2), DISPENSER_PLINTH_RECT.size + Vector2(4, 4)), COLOR_BRASS, -5)
	_add_rect(DISPENSER_PLINTH_RECT, COLOR_SAFETY_BLUE, -4)
	_add_rect(Rect2(Vector2(-226, 54), Vector2(34, 22)), COLOR_FLUORESCENT, -2)
	_add_rect(Rect2(Vector2(-215, 82), Vector2(12, 10)), COLOR_LED_RED, -1)
	add_child(_make_label("TICKETS\n[SPACE]", Vector2(-246, 14), Vector2(74, 28), 10, COLOR_INK))

	_add_rect(Rect2(Vector2(160, -96), Vector2(88, 76)), COLOR_SAFETY_BLUE, -6)
	_add_rect(Rect2(Vector2(166, -90), Vector2(76, 64)), COLOR_FLUORESCENT, -5)
	_add_rect(Rect2(Vector2(160, -100), Vector2(88, 6)), COLOR_BRASS, -4)
	express_lane_label = _make_label("EXPRESS\nLANE >>", Vector2(160, -80), Vector2(88, 44), 11, COLOR_SAFETY_BLUE)
	add_child(express_lane_label)

	_add_rect(Rect2(Vector2(-262, -148), Vector2(524, 24)), Color(0.14, 0.13, 0.12, 0.92), -3)
	status_banner_label = _make_label(last_status_message, Vector2(-256, -144), Vector2(512, 18), 10, COLOR_FLUORESCENT)
	add_child(status_banner_label)

	_add_rect(Rect2(Vector2(-44, 224), Vector2(88, 24)), COLOR_TEAL, -6)
	add_child(_make_label("EXIT", Vector2(-44, 227), Vector2(88, 18), 11, COLOR_FLUORESCENT))


func _build_interactive_stations() -> void:
	ticket_dispenser_body = InteractableBody.new()
	ticket_dispenser_body.name = "TicketDispenserPlinth"
	ticket_dispenser_body.collision_layer = 3
	ticket_dispenser_body.collision_mask = 0
	ticket_dispenser_body.prompt_name = "Take Ticket"
	ticket_dispenser_body.handler = Callable(self, "_on_dispenser_interacted")
	var disp_col := CollisionShape2D.new()
	var disp_shape := RectangleShape2D.new()
	disp_shape.size = DISPENSER_PLINTH_RECT.size
	disp_col.shape = disp_shape
	disp_col.position = DISPENSER_PLINTH_RECT.position + DISPENSER_PLINTH_RECT.size * 0.5
	ticket_dispenser_body.add_child(disp_col)
	interactables.add_child(ticket_dispenser_body)

	express_lane_area = InteractableStation.new()
	express_lane_area.name = "ExpressLaneStation"
	express_lane_area.position = EXPRESS_LANE_POSITION
	express_lane_area.collision_layer = 2
	express_lane_area.collision_mask = 1
	express_lane_area.monitoring = true
	express_lane_area.monitorable = true
	express_lane_area.prompt_name = "Try Express Lane"
	express_lane_area.handler = Callable(self, "_on_express_lane_interacted")
	express_lane_area.body_entered.connect(_on_express_lane_body_entered)
	var exp_col := CollisionShape2D.new()
	var exp_shape := RectangleShape2D.new()
	exp_shape.size = Vector2(76.0, 64.0)
	exp_col.shape = exp_shape
	express_lane_area.add_child(exp_col)
	interactables.add_child(express_lane_area)

	back_office_window_area = InteractableStation.new()
	back_office_window_area.name = "BackOfficeWindowStation"
	back_office_window_area.position = BACK_OFFICE_WINDOW_POSITION
	back_office_window_area.collision_layer = 2
	back_office_window_area.collision_mask = 0
	back_office_window_area.monitoring = false
	back_office_window_area.monitorable = true
	back_office_window_area.prompt_name = "Window 4"
	back_office_window_area.handler = Callable(self, "_on_window_interacted")
	var win_col := CollisionShape2D.new()
	var win_shape := RectangleShape2D.new()
	win_shape.size = Vector2(148.0, 24.0)
	win_col.shape = win_shape
	back_office_window_area.add_child(win_col)
	interactables.add_child(back_office_window_area)


func _on_dispenser_interacted() -> void:
	take_ticket()


func _on_express_lane_interacted() -> void:
	try_express_lane()


func _on_express_lane_body_entered(body: Node) -> void:
	if not _active or not body.is_in_group("player"):
		return
	if Time.get_ticks_msec() < _express_redirect_cooldown_ms:
		return
	try_express_lane(body as Node2D)


func _on_window_interacted() -> void:
	inspect_back_office_window()


func _create_south_exit() -> void:
	return_door = Area2D.new()
	return_door.name = "ReturnToMainDistrict"
	return_door.position = EXIT_POSITION
	return_door.collision_layer = 0
	return_door.collision_mask = 1
	return_door.monitoring = true
	return_door.monitorable = true
	return_door.set_script(DOORWAY_SCRIPT)
	return_door.set("destination", "world")
	return_door.set("spawn_marker", "self_service_chancery_exterior")
	return_door.set("prompt_name", "Return to Main District")
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(92.0, 28.0)
	col.shape = shape
	return_door.add_child(col)
	interactables.add_child(return_door)


func _create_perimeter_collision() -> void:
	var walls := StaticBody2D.new()
	walls.name = "PerimeterWalls"
	add_child(walls)
	var wall_rects: Array[Rect2] = [
		Rect2(Vector2(-HALF_SIZE.x, -HALF_SIZE.y), Vector2(AREA_SIZE.x, 114)),
		Rect2(Vector2(-HALF_SIZE.x, -HALF_SIZE.y), Vector2(28, AREA_SIZE.y)),
		Rect2(Vector2(HALF_SIZE.x - 28, -HALF_SIZE.y), Vector2(28, AREA_SIZE.y)),
		Rect2(Vector2(-HALF_SIZE.x, HALF_SIZE.y - 24), Vector2(252, 24)),
		Rect2(Vector2(HALF_SIZE.x - 252, HALF_SIZE.y - 24), Vector2(252, 24)),
	]
	for rect in wall_rects:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		col.shape = shape
		col.position = rect.position + rect.size * 0.5
		walls.add_child(col)


func _refresh_displays() -> void:
	if number_board_label:
		var ticket_text := current_ticket_number if has_ticket else "---"
		number_board_label.text = "NOW SERVING: 041\nTICKET: %s  LOOPS: %d" % [ticket_text, express_loops_completed]
	if status_banner_label:
		status_banner_label.text = last_status_message
	if express_lane_label:
		express_lane_label.text = "EXPRESS\nREADY >>" if has_ticket else "EXPRESS\nTICKET REQ."


func _add_rect(rect: Rect2, color: Color, z: int) -> void:
	var poly := Polygon2D.new()
	poly.color = color
	poly.z_index = z
	poly.polygon = PackedVector2Array([
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y),
	])
	add_child(poly)


func _add_solid_rect(body_name: String, rect: Rect2, fill: Color, border: Color) -> void:
	_add_rect(Rect2(rect.position - Vector2(2, 2), rect.size + Vector2(4, 4)), border, -5)
	_add_rect(rect, fill, -4)
	var body := StaticBody2D.new()
	body.name = body_name
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	col.position = rect.position + rect.size * 0.5
	body.add_child(col)
	add_child(body)


func _make_label(text_value: String, pos: Vector2, size: Vector2, font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text_value
	lbl.position = pos
	lbl.size = size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl
