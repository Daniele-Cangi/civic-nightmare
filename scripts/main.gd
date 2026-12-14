extends Node2D

const NEWS_BROADCAST_SEQUENCE_SCRIPT = preload("res://scripts/sequences/news_broadcast_sequence.gd")
const INTRO_SEQUENCE_SCRIPT = preload("res://scripts/sequences/intro_sequence.gd")
const ROOM_MANAGER_SCRIPT = preload("res://scripts/managers/room_manager.gd")
const KIM_PHONE_ENCOUNTER_SCRIPT = preload("res://scripts/encounters/kim_phone_encounter.gd")
const QUEST_MANAGER_SCRIPT = preload("res://scripts/managers/quest_manager.gd")
const DIALOGUE_MANAGER_SCRIPT = preload("res://scripts/managers/dialogue_manager.gd")
const XI_PRE_SCENE_SCRIPT = preload("res://scripts/encounters/xi_pre_scene.gd")
const BEZOS_ENCOUNTER_SCRIPT = preload("res://scripts/encounters/bezos_encounter.gd")
const BUNKER_ACCESS_GAUNTLET_SCRIPT = preload("res://scripts/encounters/bunker_access_gauntlet.gd")
const GREATEST_DEAL_SCRIPT = preload("res://scripts/encounters/greatest_deal.gd")
const CONSENSUS_ENGINE_SCRIPT = preload("res://scripts/encounters/consensus_engine.gd")
const PRICE_STABILITY_PINBALL_SCRIPT = preload("res://scripts/encounters/price_stability_pinball.gd")
const PUTIN_SPECIAL_OPERATION_SCRIPT = preload("res://scripts/encounters/putin_special_operation.gd")
const ENDING_SEQUENCE_SCRIPT = preload("res://scripts/sequences/ending_sequence.gd")
const MK_SEQUENCE_SCRIPT = preload("res://scripts/sequences/mk_sequence.gd")
const ENVIRONMENT_EFFECTS_SCRIPT = preload("res://scripts/managers/environment_effects.gd")
const BEZOS_DRONE_ENCOUNTER_SCRIPT = preload("res://scripts/encounters/bezos_drone_encounter.gd")
const WORLD_LANDMARK_BUILDER_SCRIPT = preload("res://scripts/managers/world_landmark_builder.gd")
const AUTHORITY_WORLD_PATCH_BUILDER_SCRIPT = preload("res://scripts/managers/authority_world_patch_builder.gd")
const UFO_ENCOUNTER_SCRIPT = preload("res://scripts/encounters/ufo_encounter.gd")
const UFO_OBSERVATION_PROBLEM_SCRIPT = preload("res://scripts/encounters/ufo_observation_problem.gd")
const RED_TAPE_ENCOUNTER_SCRIPT = preload("res://scripts/encounters/red_tape_encounter.gd")
const CHARACTER_VISUAL_CATALOG = preload("res://scripts/data/character_visual_catalog.gd")
const SAVE_MANAGER_SCRIPT = preload("res://scripts/managers/save_manager.gd")
const START_MENU_SCRIPT = preload("res://scripts/sequences/start_menu.gd")
const DOSSIER_MANAGER_SCRIPT = preload("res://scripts/managers/dossier_manager.gd")
const ADMINISTRATIVE_HOLD_SCRIPT = preload("res://scripts/sequences/administrative_hold.gd")
const TOUCH_CONTROL_LAYER_SCRIPT = preload("res://scripts/managers/touch_control_layer.gd")
const SOUTHERN_ANNEX_SCENE = preload("res://scenes/areas/southern_annex.tscn")
const SELF_SERVICE_CHANCERY_SCRIPT = preload("res://scripts/areas/self_service_chancery.gd")

const WORLD_DISTRICT_PLATE_PATH := "res://assets/backgrounds/world_district_plate_v3.png"

@onready var ground_map: TileMap = $GroundMap
@onready var player: CharacterBody2D = $Entities/Player
@onready var player_camera: Camera2D = $Entities/Player/Camera2D
@onready var entities_layer: Node2D = $Entities
@onready var ui_layer: CanvasLayer = $UI

var character_data_cache: Dictionary = {}
var dialogue_manager: Node
var is_dialogue_open: bool:
	get:
		return bool(dialogue_manager.get("is_dialogue_open")) if dialogue_manager else false
	set(value):
		if dialogue_manager:
			dialogue_manager.set("is_dialogue_open", value)
var room_manager: Node
var room_registry: Dictionary = {}
var active_room_id: String = ""
var door_cooldown_until_ms: int = 0
var is_room_transition: bool = false
var environment_effects: Node
var world_landmark_builder: Node
var authority_world_patch_builder: Node
var world_canvas_modulate: CanvasModulate
var screen_fx_material: ShaderMaterial
var interior_overlay: ColorRect
var transition_overlay: ColorRect
var room_title_card: PanelContainer
var room_title_label: Label
var room_title_subtitle: Label

# --- Dialogue UI (created in code) ---
var dialogue_anchor: Control:
	get: return dialogue_manager.get("dialogue_anchor") as Control if dialogue_manager else null
var dialogue_style: StyleBox:
	get: return dialogue_manager.get("dialogue_style") as StyleBox if dialogue_manager else null
var portrait_rect: TextureRect:
	get: return dialogue_manager.get("portrait_rect") as TextureRect if dialogue_manager else null
var name_label: Label:
	get: return dialogue_manager.get("name_label") as Label if dialogue_manager else null
var text_label: RichTextLabel:
	get: return dialogue_manager.get("text_label") as RichTextLabel if dialogue_manager else null
var continue_label: Label:
	get: return dialogue_manager.get("continue_label") as Label if dialogue_manager else null
var typewriter_timer: Timer:
	get: return dialogue_manager.get("typewriter_timer") as Timer if dialogue_manager else null
var typewriter_bip: AudioStreamPlayer:
	get: return dialogue_manager.get("typewriter_bip") as AudioStreamPlayer if dialogue_manager else null
var choice_container: VBoxContainer:
	get: return dialogue_manager.get("choice_container") as VBoxContainer if dialogue_manager else null
var typewriter_text: String:
	get: return str(dialogue_manager.get("typewriter_text")) if dialogue_manager else ""
var typewriter_index: int:
	get: return int(dialogue_manager.get("typewriter_index")) if dialogue_manager else 0
	set(value): dialogue_manager.set("typewriter_index", value)
var continue_blink: float:
	get: return float(dialogue_manager.get("continue_blink")) if dialogue_manager else 0.0
	set(value): dialogue_manager.set("continue_blink", value)
var dialogue_rest_top: float:
	get: return float(dialogue_manager.get("dialogue_rest_top")) if dialogue_manager else -210.0
var current_character_id: String:
	get: return str(dialogue_manager.get("current_character_id")) if dialogue_manager else ""
	set(value): dialogue_manager.set("current_character_id", value)
var dialogue_lines: Array:
	get: return dialogue_manager.get("dialogue_lines") as Array
	set(value): dialogue_manager.set("dialogue_lines", value)
var dialogue_line_index: int:
	get: return int(dialogue_manager.get("dialogue_line_index"))
	set(value): dialogue_manager.set("dialogue_line_index", value)
var dialogue_choices: Array:
	get: return dialogue_manager.get("dialogue_choices") as Array
	set(value): dialogue_manager.set("dialogue_choices", value)
var dialogue_choice_prompt: String:
	get: return str(dialogue_manager.get("dialogue_choice_prompt"))
	set(value): dialogue_manager.set("dialogue_choice_prompt", value)
var dialogue_farewell: String:
	get: return str(dialogue_manager.get("dialogue_farewell"))
	set(value): dialogue_manager.set("dialogue_farewell", value)
var is_choosing: bool:
	get: return bool(dialogue_manager.get("is_choosing"))
	set(value): dialogue_manager.set("is_choosing", value)
var choice_index: int:
	get: return int(dialogue_manager.get("choice_index"))
	set(value): dialogue_manager.set("choice_index", value)

# --- Quest state ---
var quest_manager: Node
var quest_index: int:
	get:
		return int(quest_manager.get("quest_index")) if quest_manager else -1
	set(value):
		if quest_manager:
			quest_manager.set("quest_index", value)
var quest_finished: bool:
	get:
		return bool(quest_manager.get("quest_finished")) if quest_manager else false
	set(value):
		if quest_manager:
			quest_manager.set("quest_finished", value)
var ai_terminal_data: Dictionary = {}
var ai_terminal_world_expression_textures: Dictionary = {}
var hidden_bunker_data: Dictionary = {}
var ai_override_lines: Array = []
var optional_ai_followup_lines: Array = []
var ufo_ai_followup_pending: bool = false
var ai_dialogue_override_active: bool = false
var seen_hidden_bunker_scene: bool = false
var hidden_bunker_scene_active: bool = false
var hidden_bunker_exit_acknowledged: bool = false
var hidden_bunker_ai_ack_pending: bool = false
var hidden_bunker_ai_ack_active: bool = false
var bunker_access_complete: bool = false
var trump_deal_complete: bool = false
var ursula_consensus_complete: bool = false
var lagarde_price_stability_complete: bool = false
var putin_special_operation_complete: bool = false
var authority_access_intro_pending: String = ""
var contamination_active: bool = false
var contamination_seen_sources: Dictionary = {}
var contamination_appearance_count: int = 0
var contamination_terminal_ready: bool = false
var contamination_terminal_dialogue_seen: bool = false
var contamination_terminal_departed: bool = false
var contamination_terminal_afterglow_pending: bool = false
var contamination_root: Node2D

# --- Encounter modules ---
var kim_phone_encounter: Node
var xi_pre_scene_encounter: Node
var xi_pre_scene_seen: bool:
	get:
		return bool(xi_pre_scene_encounter.get("xi_pre_scene_seen")) if xi_pre_scene_encounter else false
var xi_pre_scene_active: bool:
	get:
		return bool(xi_pre_scene_encounter.get("xi_pre_scene_active")) if xi_pre_scene_encounter else false

const CONTAMINATION_MAX_APPEARANCES := 3
const CONTAMINATION_SPRITE_PATH := "res://assets/sprites/npc_contamination_v2.png"
const CONTAMINATION_SPRITE_FALLBACK_PATH := "res://assets/sprites/npc_contamination.png"
const CONTAMINATION_SOURCE_OFFSETS := {
	"oval_office": Vector2(-116, -24),
	"kremlin": Vector2(122, -24),
	"mountain_bunker": Vector2(112, -18)
}
const CONTAMINATION_TERMINAL_OFFSET := Vector2(-140, -8)

# --- Opening sequences ---
var news_broadcast_sequence: Node
var news_broadcast_active: bool:
	get:
		return bool(news_broadcast_sequence.get("active")) if news_broadcast_sequence else false
var intro_sequence: Node
var intro_active: bool:
	get:
		return bool(intro_sequence.get("active")) if intro_sequence else false
var opening_active: bool:
	get:
		return news_broadcast_active or intro_active

# --- Dossier / continue flow ---
var save_manager: Node
var dossier_manager: Node
var behavioural_world_state: Dictionary = {}
var administrative_hold: Node
var touch_controls: Node
var start_menu: Node
var start_menu_active: bool:
	get:
		return bool(start_menu.get("active")) if start_menu else false
var autosave_enabled: bool = true
var autosave_pending: bool = false
var last_safe_world_position := Vector2(64, 80)
var last_safe_area_id := ""

# --- Ending sequence ---
var ending_triggered: bool = false
var ending_sequence: Node
var ending_active: bool:
	get:
		return bool(ending_sequence.get("ending_active")) if ending_sequence else false
	set(value):
		if ending_sequence:
			ending_sequence.set("ending_active", value)
var ending_layer: CanvasLayer:
	get:
		return ending_sequence.get("ending_layer") as CanvasLayer if ending_sequence else null


# --- Bezos cinematic encounter ---
var bezos_encounter: Node
var bezos_cinematic_active: bool:
	get:
		return bool(bezos_encounter.get("bezos_cinematic_active")) if bezos_encounter else false
var bezos_cinematic_seen: bool:
	get:
		return bool(bezos_encounter.get("bezos_cinematic_seen")) if bezos_encounter else false

# --- Hidden bunker access gauntlet ---
var bunker_access_gauntlet: Node
var bunker_access_active: bool:
	get:
		return bool(bunker_access_gauntlet.get("active")) if bunker_access_gauntlet else false

# --- Authority access procedures ---
var greatest_deal: Node
var greatest_deal_active: bool:
	get:
		return bool(greatest_deal.get("active")) if greatest_deal else false
var consensus_engine: Node
var consensus_engine_active: bool:
	get:
		return bool(consensus_engine.get("active")) if consensus_engine else false
var price_stability_pinball: Node
var price_stability_pinball_active: bool:
	get:
		return bool(price_stability_pinball.get("active")) if price_stability_pinball else false
var putin_special_operation: Node
var putin_special_operation_active: bool:
	get:
		return bool(putin_special_operation.get("active")) if putin_special_operation else false


# --- Final Mission ---
var final_mission_active: bool = false
var final_mission_done: bool = false
var final_mission_margin_text: String = ""

# --- Red Tape optional encounter ---
var red_tape_encounter: Node
var red_tape_active: bool:
	get:
		return bool(red_tape_encounter.get("active")) if red_tape_encounter else false
var red_tape_submitted: bool = false
var red_tape_dispenser_armed: bool = true
var final_mission_choice: int = -1
var final_mission_npc: StaticBody2D
var final_mission_awaiting_input: bool = false
var final_mission_text_field: LineEdit
var postgame_free_roam_started: bool = false

# --- MK Sequence ---
var mk_sequence: Node

var hud_panel: PanelContainer

# --- Tile sources ---
# Source 0 = procedural world_tiles.png (buildings, furniture, fallback)
# Source 1 = nature_32.png   (trees, bushes, flowers, rocks)
# Source 2 = field_32.png    (grass)
# Source 3 = water_32.png    (water)
# Source 4 = floor_32.png    (paths and floors)
const SRC_PROC := 0
const SRC_NATURE := 1
const SRC_FIELD := 2
const SRC_WATER := 3
const SRC_FLOOR := 4
const SRC_INTERIOR_FLOOR := 5
const SRC_HOUSE := 6

const LAYER_GROUND := 0
const LAYER_DECOR := 1
const LAYER_STRUCT := 2

const WORLD_MIN_X := -34
const WORLD_MAX_X := 34
const WORLD_MIN_Y := -32
const WORLD_MAX_Y := 32
const BUILDING_CLEARANCE := 10
const PATH_HALF_WIDTH := 1
const BORDER_WIDTH := 2
const GREAT_WALL_APPROACH_TILE := Vector2i(0, -31)
const NORTHERN_WALL_CAMERA_EXTENSION := 403
const NORTHERN_WALL_FOCUS_BEGIN_Y := -720.0
const NORTHERN_WALL_FOCUS_FULL_Y := -900.0
const NORTHERN_WALL_FOCUS_OFFSET_Y := -150.0
const NORTHERN_WALL_FOCUS_SPEED := 520.0
const INDOOR_CAMERA_VERTICAL_TRACK_RATIO := 0.48
const INDOOR_CAMERA_MAX_VERTICAL_OFFSET := 80.0
const SOUTHERN_ANNEX_GATE_TILE := Vector2i(0, 32)
const SOUTHERN_ANNEX_WORLD_OFFSET := Vector2(4096.0, 0.0)
const RED_TAPE_DISPENSER_TILE := Vector2i(2, 1)
const SELF_SERVICE_CHANCERY_TILE := Vector2i(-5, 1)
const SELF_SERVICE_CHANCERY_WORLD_OFFSET := Vector2(4400.0, 2320.0)
const UFO_TILE := Vector2i(30, -6)
const UFO_FLOAT_OFFSET := Vector2(0, -24)
const BEZOS_DRONE_TILE := Vector2i(24, 10)
const BEZOS_DRONE_FLOAT_OFFSET := Vector2(0, -14)
const HIDDEN_BUNKER_TILE := Vector2i(-30, -11)
const HIDDEN_BUNKER_EXIT_WORLD_OFFSET := Vector2(360.0, 0.0)

var _pack_sources: Dictionary = {
	SRC_NATURE: "res://assets/tiles/nature_32.png",
	SRC_FIELD: "res://assets/tiles/field_32.png",
	SRC_WATER: "res://assets/tiles/water_32.png",
	SRC_FLOOR: "res://assets/tiles/floor_32.png",
	SRC_INTERIOR_FLOOR: "res://assets/tiles/interior_floor_32.png",
	SRC_HOUSE: "res://assets/tiles/house_32.png",
}
var _pack_ready: bool = false
var _path_cells: Dictionary = {}
var _solid_positions: Dictionary = {}
var ufo_encounter: Node
var ufo_observation_problem: Node
var ufo_observation_complete: bool = false
var ufo_observation_problem_active: bool:
	get:
		return bool(ufo_observation_problem.get("active")) if ufo_observation_problem else false
var ufo_abduction_active: bool = false
var bezos_drone_encounter: Node

# --- Procedural atlas tiles (source 0 — fallback & buildings) ---
const TILE_GRASS = Vector2i(0, 0)
const TILE_WOOD = Vector2i(1, 0)
const TILE_PATH = Vector2i(2, 0)

const TILE_BRICK = Vector2i(0, 1)
const TILE_METAL_FLOOR = Vector2i(1, 1)
const TILE_METAL_WALL = Vector2i(2, 1)
const TILE_VAULT_WALL = Vector2i(3, 1)

const TILE_KREMLIN_WALL = Vector2i(0, 2)
const TILE_MARBLE_FLOOR = Vector2i(1, 2)
const TILE_MARBLE_WALL = Vector2i(2, 2)

const TILE_TREE_TOP = Vector2i(0, 3)
const TILE_TREE_TRUNK = Vector2i(1, 3)
const TILE_BUSH = Vector2i(2, 3)

const TILE_GOLD = Vector2i(3, 4)
const TILE_FLAG = Vector2i(4, 4)
const TILE_DOOR = Vector2i(7, 2)
const TILE_WINDOW = Vector2i(6, 2)
const TILE_COLUMN = Vector2i(6, 6)

# --- Pack tile coordinates (when _pack_ready) ---
const NT_BUSH := Vector2i(8, 5)
# Field terrain biome tiles
const FD_DIRT := Vector2i(1, 1)
const FD_DIRT2 := Vector2i(1, 1)
const FD_LGREEN := Vector2i(1, 4)
const FD_LGREEN2 := Vector2i(1, 4)
const FD_GRASS := Vector2i(1, 7)
const FD_GRASS2 := Vector2i(1, 7)
const FD_PINK := Vector2i(1, 10)
const FD_PINK2 := Vector2i(1, 10)
const FD_SNOW := Vector2i(1, 13)
const FD_SNOW2 := Vector2i(1, 13)

# --- Floor/path autotile (first set in floor_32.png, sandy path) ---
const FL_EDGE_T := Vector2i(3, 0)
const FL_EDGE_B := Vector2i(3, 2)
const FL_EDGE_L := Vector2i(2, 1)
const FL_EDGE_R := Vector2i(4, 1)
const FL_CENTER := Vector2i(3, 1)
const FL_CORNER_TL := Vector2i(2, 0)
const FL_CORNER_TR := Vector2i(4, 0)
const FL_CORNER_BL := Vector2i(2, 2)
const FL_CORNER_BR := Vector2i(4, 2)

# --- Biome system: each building has a climate zone ---
# Biome IDs
enum Biome { DEFAULT, AMERICAN, MARTIAN, EUROPEAN, SIBERIAN, FINANCIAL, FRENCH }

# Tree variants per biome (from nature_32.png)
var trees_green: Array = [
	{"size": Vector2i(2, 2), "tiles": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "solid_offset": Vector2i(0, 1)},
	{"size": Vector2i(2, 2), "tiles": [Vector2i(8, 0), Vector2i(9, 0), Vector2i(8, 1), Vector2i(9, 1)], "solid_offset": Vector2i(0, 1)},
	{"size": Vector2i(2, 2), "tiles": [Vector2i(10, 0), Vector2i(11, 0), Vector2i(10, 1), Vector2i(11, 1)], "solid_offset": Vector2i(0, 1)},
	{"size": Vector2i(2, 2), "tiles": [Vector2i(12, 0), Vector2i(13, 0), Vector2i(12, 1), Vector2i(13, 1)], "solid_offset": Vector2i(0, 1)},
]
var trees_snow: Array = [
	{"size": Vector2i(2, 2), "tiles": [Vector2i(4, 0), Vector2i(5, 0), Vector2i(4, 1), Vector2i(5, 1)], "solid_offset": Vector2i(0, 1)},
	{"size": Vector2i(2, 2), "tiles": [Vector2i(4, 4), Vector2i(5, 4), Vector2i(4, 5), Vector2i(5, 5)], "solid_offset": Vector2i(0, 1)},
]
var trees_pink: Array = [
	{"size": Vector2i(2, 2), "tiles": [Vector2i(6, 0), Vector2i(7, 0), Vector2i(6, 1), Vector2i(7, 1)], "solid_offset": Vector2i(0, 1)},
]
var trees_dead: Array = [
	{"size": Vector2i(2, 2), "tiles": [Vector2i(0, 4), Vector2i(1, 4), Vector2i(0, 5), Vector2i(1, 5)], "solid_offset": Vector2i(0, 1)},
]

# Decorations per biome
var flower_tiles: Array = [
	Vector2i(2, 11), Vector2i(3, 11), Vector2i(12, 11), Vector2i(13, 11), Vector2i(13, 12)
]
var tuft_tiles: Array = [
	Vector2i(12, 9), Vector2i(6, 10), Vector2i(12, 10), Vector2i(8, 13), Vector2i(9, 13),
	Vector2i(13, 12)
]
var rock_tiles: Array = [
	Vector2i(4, 12), Vector2i(6, 12), Vector2i(7, 12), Vector2i(9, 12),
	Vector2i(11, 12), Vector2i(12, 12)
]
# Cacti from nature_32
var cactus_tiles: Array = [
	Vector2i(8, 7), Vector2i(9, 7)
]

var biome_map: Dictionary = {}  # Vector2i -> Biome

var building_specs: Array = [
	{
		"key": "oval_office",
		"npc": "donald_trump",
		"center": Vector2i(16, -23),
		"npc_spawn": Vector2i(16, -16),
		"entrance": Vector2i(16, -17),
		"light_color": Color(1.0, 0.85, 0.6)
	},
	{
		"key": "spaceship",
		"npc": "elon_musk",
		"center": Vector2i(-17, -23),
		"npc_spawn": Vector2i(-17, -15),
		"entrance": Vector2i(-17, -17),
		"light_color": Color(0.6, 0.8, 1.0)
	},
	{
		"key": "eu_palace",
		"npc": "ursula_von_der_leyen",
		"center": Vector2i(16, -2),
		"npc_spawn": Vector2i(16, 6),
		"entrance": Vector2i(16, 4),
		"light_color": Color(0.7, 0.75, 1.0)
	},
	{
		"key": "kremlin",
		"npc": "vladimir_putin",
		"center": Vector2i(-17, -2),
		"npc_spawn": Vector2i(-17, 6),
		"entrance": Vector2i(-17, 4),
		"light_color": Color(0.9, 0.7, 0.5)
	},
	{
		"key": "vault",
		"npc": "christine_lagarde",
		"center": Vector2i(16, 19),
		"npc_spawn": Vector2i(16, 27),
		"entrance": Vector2i(16, 25),
		"light_color": Color(1.0, 0.9, 0.6)
	},
	{
		"key": "elysee",
		"npc": "emmanuel_macron",
		"center": Vector2i(-17, 20),
		"npc_spawn": Vector2i(-17, 27),
		"entrance": Vector2i(-17, 25),
		"light_color": Color(0.75, 0.8, 1.0)
	}
]

# ============================================================
#  SETUP
# ============================================================

func _setup_quest_manager() -> void:
	quest_manager = QUEST_MANAGER_SCRIPT.new()
	quest_manager.name = "QuestManager"
	add_child(quest_manager)

func _setup_dossier_manager() -> void:
	dossier_manager = DOSSIER_MANAGER_SCRIPT.new()
	dossier_manager.name = "DossierManager"
	add_child(dossier_manager)

func _ready() -> void:
	_setup_quest_manager()
	_setup_dossier_manager()
	_setup_authority_world_patch_builder()
	# Remove old dialogue box from scene (if present)
	var old_box = get_node_or_null("UI/DialogueBox")
	if old_box:
		old_box.queue_free()

	_setup_tileset_sources()
	_generate_world_layout()
	_load_character_data()
	_setup_environment_effects()
	_create_dialogue_ui()
	_create_transition_fx()
	_setup_interiors()
	_remove_world_npcs()
	_setup_world_landmark_builder()
	var district_world_bounds := Rect2(
		Vector2(WORLD_MIN_X * 32, WORLD_MIN_Y * 32),
		Vector2((WORLD_MAX_X - WORLD_MIN_X) * 32, (WORLD_MAX_Y - WORLD_MIN_Y) * 32)
	)
	world_landmark_builder.create_great_wall(
		district_world_bounds,
		GREAT_WALL_APPROACH_TILE
	)
	_setup_southern_annex()
	_setup_self_service_chancery()
	world_landmark_builder.create_southern_annex_gate(SOUTHERN_ANNEX_GATE_TILE)
	_setup_red_tape_encounter()
	_setup_ufo_encounter()
	_setup_ufo_observation_problem()
	_setup_bezos_drone_encounter()
	world_landmark_builder.create_hidden_bunker(district_world_bounds, HIDDEN_BUNKER_TILE)
	_ensure_contamination_figure()
	CHARACTER_VISUAL_CATALOG.assign_npc_textures(get_tree().get_nodes_in_group("npc"))
	_create_ai_terminal()
	_create_typewriter_bip()
	environment_effects.setup_ambient_audio()
	environment_effects.create_atmosphere_particles()
	_create_ending_overlay()
	_create_bezos_cinematic_overlay()
	_setup_bunker_access_gauntlet()
	_setup_authority_access_procedures()
	_setup_save_manager()
	_setup_start_menu()
	_setup_administrative_hold()
	_setup_touch_controls()
	_refresh_behavioral_world_state()

func _remove_world_npcs() -> void:
	for child in entities_layer.get_children():
		if child == player:
			continue
		if child.is_in_group("npc"):
			entities_layer.remove_child(child)
			child.queue_free()


func _setup_world_landmark_builder() -> void:
	world_landmark_builder = WORLD_LANDMARK_BUILDER_SCRIPT.new()
	world_landmark_builder.name = "WorldLandmarkBuilder"
	add_child(world_landmark_builder)
	world_landmark_builder.setup(entities_layer, ground_map)


func _setup_southern_annex() -> void:
	var annex = SOUTHERN_ANNEX_SCENE.instantiate()
	annex.name = "SouthernAdministrativeAnnex"
	annex.position = SOUTHERN_ANNEX_WORLD_OFFSET
	add_child(annex)
	room_manager.register_room_instance("southern_annex", annex)
	room_manager.world_spawn_points["southern_annex_exterior"] = Vector2(
		0.0,
		float((SOUTHERN_ANNEX_GATE_TILE.y - 4) * 32)
	)

func _setup_self_service_chancery() -> void:
	_clear_decor_patch(SELF_SERVICE_CHANCERY_TILE, 2, 2)
	var chancery := SELF_SERVICE_CHANCERY_SCRIPT.new()
	chancery.name = "SelfServiceChancery"
	chancery.position = SELF_SERVICE_CHANCERY_WORLD_OFFSET
	add_child(chancery)
	room_manager.register_room_instance("self_service_chancery", chancery)
	room_manager.world_spawn_points["self_service_chancery_exterior"] = _tile_to_actor_position(
		SELF_SERVICE_CHANCERY_TILE + Vector2i(0, 2)
	)
	room_manager.create_world_doorway(
		"SelfServiceChanceryDoor",
		SELF_SERVICE_CHANCERY_TILE,
		"self_service_chancery",
		"EntryMarker"
	)
	var door_node := entities_layer.get_node_or_null("SelfServiceChanceryDoor")
	if door_node:
		door_node.set("prompt_name", "Enter Self-Service Chancery")
	var pavilion := Node2D.new()
	pavilion.name = "SelfServiceChanceryPavilion"
	pavilion.position = _tile_to_body_position(SELF_SERVICE_CHANCERY_TILE)
	pavilion.z_index = 1
	entities_layer.add_child(pavilion)
	var base := Polygon2D.new()
	base.color = Color("#466A63")
	base.polygon = PackedVector2Array([
		Vector2(-32, -40), Vector2(32, -40), Vector2(32, -4), Vector2(-32, -4)
	])
	pavilion.add_child(base)
	var roof := Polygon2D.new()
	roof.color = Color("#D6A24A")
	roof.polygon = PackedVector2Array([
		Vector2(-36, -44), Vector2(36, -44), Vector2(36, -38), Vector2(-36, -38)
	])
	pavilion.add_child(roof)
	var mat := Polygon2D.new()
	mat.color = Color("#2E4E7E")
	mat.polygon = PackedVector2Array([
		Vector2(-18, -4), Vector2(18, -4), Vector2(18, 12), Vector2(-18, 12)
	])
	pavilion.add_child(mat)
	var plaque := Label.new()
	plaque.text = "CHANCERY"
	plaque.position = Vector2(-34, -34)
	plaque.size = Vector2(68, 18)
	plaque.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plaque.add_theme_font_size_override("font_size", 9)
	plaque.add_theme_color_override("font_color", Color("#EAF3E6"))
	pavilion.add_child(plaque)


func _setup_authority_world_patch_builder() -> void:
	authority_world_patch_builder = AUTHORITY_WORLD_PATCH_BUILDER_SCRIPT.new()
	authority_world_patch_builder.name = "AuthorityWorldPatchBuilder"
	add_child(authority_world_patch_builder)
	authority_world_patch_builder.setup(entities_layer)


func _setup_ufo_encounter() -> void:
	_clear_decor_patch(UFO_TILE, 3, 2)
	ufo_encounter = UFO_ENCOUNTER_SCRIPT.new()
	ufo_encounter.name = "UfoEncounter"
	add_child(ufo_encounter)
	ufo_encounter.triggered.connect(_on_ufo_triggered)
	var spawn_position := _tile_to_body_position(UFO_TILE) + UFO_FLOAT_OFFSET
	ufo_encounter.setup(player, entities_layer, spawn_position)


func _setup_ufo_observation_problem() -> void:
	ufo_observation_problem = UFO_OBSERVATION_PROBLEM_SCRIPT.new()
	ufo_observation_problem.name = "UfoObservationProblem"
	add_child(ufo_observation_problem)
	ufo_observation_problem.completed.connect(_on_ufo_observation_problem_completed)
	ufo_observation_problem.setup(self)

func _setup_red_tape_encounter() -> void:
	_clear_decor_patch(RED_TAPE_DISPENSER_TILE, 1, 1)
	red_tape_encounter = RED_TAPE_ENCOUNTER_SCRIPT.new()
	red_tape_encounter.name = "RedTapeEncounter"
	add_child(red_tape_encounter)
	red_tape_encounter.completed.connect(_on_red_tape_completed)
	red_tape_encounter.cancelled.connect(_on_red_tape_cancelled)
	var dispenser := Node2D.new()
	dispenser.name = "RedTapeDispenser"
	dispenser.position = _tile_to_body_position(RED_TAPE_DISPENSER_TILE)
	dispenser.z_index = 2
	entities_layer.add_child(dispenser)
	var dispenser_body := Polygon2D.new()
	dispenser_body.color = Color(0.45, 0.05, 0.08)
	dispenser_body.polygon = PackedVector2Array([
		Vector2(-11, -18), Vector2(11, -18), Vector2(11, 14), Vector2(-11, 14)
	])
	dispenser.add_child(dispenser_body)
	var dispenser_label := Label.new()
	dispenser_label.text = "FORM 447"
	dispenser_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dispenser_label.position = Vector2(-45, -48)
	dispenser_label.size = Vector2(90, 20)
	dispenser_label.add_theme_font_size_override("font_size", 12)
	dispenser_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	dispenser.add_child(dispenser_label)


func _check_red_tape_dispenser() -> void:
	if not player or not red_tape_encounter:
		return
	var dispenser_position := _tile_to_body_position(RED_TAPE_DISPENSER_TILE)
	var distance := player.global_position.distance_to(dispenser_position)
	if distance > 80.0:
		red_tape_dispenser_armed = true
		return
	if not red_tape_dispenser_armed or distance > 48.0:
		return
	if red_tape_active or start_menu_active or active_room_id != "" or is_dialogue_open or is_room_transition or opening_active or ending_active or contamination_active:
		return
	red_tape_dispenser_armed = false
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	red_tape_encounter.start(self)


func _on_red_tape_completed(_result: Dictionary) -> void:
	red_tape_submitted = true
	if player and not is_dialogue_open:
		player.set_physics_process(true)
	door_cooldown_until_ms = Time.get_ticks_msec() + 550
	_request_autosave()


func _on_red_tape_cancelled() -> void:
	if player and not is_dialogue_open:
		player.set_physics_process(true)
	door_cooldown_until_ms = Time.get_ticks_msec() + 550


func _setup_bezos_drone_encounter() -> void:
	_clear_decor_patch(BEZOS_DRONE_TILE, 2, 2)
	bezos_drone_encounter = BEZOS_DRONE_ENCOUNTER_SCRIPT.new()
	bezos_drone_encounter.name = "BezosDronePrelude"
	add_child(bezos_drone_encounter)
	bezos_drone_encounter.triggered.connect(_on_bezos_drone_triggered)
	bezos_drone_encounter.dialogue_requested.connect(open_dialogue)
	var spawn_position := _tile_to_body_position(BEZOS_DRONE_TILE) + BEZOS_DRONE_FLOAT_OFFSET
	bezos_drone_encounter.setup(player, entities_layer, spawn_position)


func _on_bezos_drone_triggered() -> void:
	if bezos_cinematic_seen or bezos_cinematic_active or bool(bezos_drone_encounter.get("bezos_escalation_active")) or ufo_abduction_active or contamination_active:
		return
	if is_room_transition or opening_active or ending_active or is_dialogue_open or active_room_id != "":
		return
	call_deferred("_start_bezos_escalation")


func _start_bezos_escalation() -> void:
	if bezos_cinematic_seen or bezos_cinematic_active or bool(bezos_drone_encounter.get("bezos_escalation_active")) or contamination_active:
		return
	is_dialogue_open = false
	bezos_drone_encounter.start(dialogue_anchor, typewriter_timer, typewriter_bip, contamination_root)


func _start_bezos_cinematic() -> void:
	bezos_drone_encounter.prepare_cinematic()
	await _fade_transition(1.0, 0.15)
	if transition_overlay:
		transition_overlay.visible = false
		transition_overlay.modulate.a = 0.0
	bezos_encounter.start()

func _on_ufo_triggered() -> void:
	if ufo_abduction_active or ufo_observation_problem_active or is_room_transition or opening_active or ending_active or is_dialogue_open or active_room_id != "":
		return
	call_deferred("_start_ufo_abduction")

func _start_ufo_abduction() -> void:
	if ufo_abduction_active or ufo_observation_problem_active or is_room_transition or opening_active or ending_active or is_dialogue_open or active_room_id != "":
		return
	ufo_abduction_active = true
	is_room_transition = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

	if screen_fx_material:
		screen_fx_material.set_shader_parameter("effect_strength", 0.16)
		screen_fx_material.set_shader_parameter("color_levels", 8.0)
		screen_fx_material.set_shader_parameter("scanline_strength", 0.07)
		screen_fx_material.set_shader_parameter("vignette_strength", 0.24)
		screen_fx_material.set_shader_parameter("overlay_strength", 0.34)
		screen_fx_material.set_shader_parameter("tint_color", Color(0.8, 1.0, 0.88, 1.0))

	_show_room_title("UNIDENTIFIED CRAFT", "Please remain vaguely calm.")
	await _fade_transition(1.0, 0.08)
	if not ufo_observation_complete:
		if transition_overlay:
			transition_overlay.visible = false
			transition_overlay.modulate.a = 0.0
		is_room_transition = false
		ufo_observation_problem.start()
		return
	await _finish_ufo_abduction_transfer()


func _on_ufo_observation_problem_completed(observation_result: Dictionary) -> void:
	ufo_observation_complete = true
	var metadata := {
		"before_time": "14:03",
		"invalid_time": "14:04",
		"return_time": "14:04",
		"elapsed_local": "01:12",
		"recorded_system": "17:44",
	}
	metadata.merge(observation_result, true)
	dossier_manager.record_anomaly(
		"anomaly:ufo_time_discontinuity",
		"ufo_observation_chamber",
		"Three simultaneous observations were accepted for one registered citizen; temporal reconciliation was postponed.",
		metadata
	)
	_refresh_behavioral_world_state()
	_request_autosave()
	call_deferred("_finish_ufo_abduction_transfer")


func _finish_ufo_abduction_transfer() -> void:
	if not ufo_abduction_active:
		return
	is_room_transition = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	await _fade_transition(1.0, 0.08)
	_enter_room("ufo_lab", "EntryMarker")
	_set_room_presentation(true)
	var ufo_room = room_registry.get("ufo_lab")
	if ufo_encounter and ufo_room:
		ufo_encounter.prepare_lab(ufo_room, CHARACTER_VISUAL_CATALOG.NPC_SPRITE_PATHS)
	_show_room_title("OBSERVATION DECK", "Two geniuses. One functioning calculator.")
	await _fade_transition(0.0, 0.14)
	if not is_dialogue_open:
		player.set_physics_process(true)
	ufo_abduction_active = false
	is_room_transition = false

func _clear_decor_patch(center_tile: Vector2i, x_radius: int, y_radius: int) -> void:
	for x in range(center_tile.x - x_radius, center_tile.x + x_radius + 1):
		for y in range(center_tile.y - y_radius, center_tile.y + y_radius + 2):
			ground_map.erase_cell(LAYER_DECOR, Vector2i(x, y))

func _setup_tileset_sources() -> void:
	var tileset := ground_map.tile_set
	while ground_map.get_layers_count() <= LAYER_STRUCT:
		ground_map.add_layer(-1)
	ground_map.set_layer_z_index(LAYER_DECOR, 1)
	ground_map.set_layer_z_index(LAYER_STRUCT, 2)

	# Register each pack tileset as an additional TileSetAtlasSource
	for src_id in _pack_sources:
		if tileset.has_source(src_id):
			continue
		var path: String = _pack_sources[src_id]
		if not ResourceLoader.exists(path):
			push_warning("Pack tileset not imported yet: %s — using procedural fallback" % path)
			continue
		var tex = load(path) as Texture2D
		if not tex:
			continue
		var source = TileSetAtlasSource.new()
		source.texture = tex
		source.texture_region_size = Vector2i(32, 32)
		# Register every tile position in the atlas
		var cols = int(float(tex.get_width()) / 32.0)
		var rows = int(float(tex.get_height()) / 32.0)
		for ty in range(rows):
			for tx in range(cols):
				source.create_tile(Vector2i(tx, ty))
		tileset.add_source(source, src_id)

	_pack_ready = (
		tileset.has_source(SRC_NATURE)
		and tileset.has_source(SRC_FIELD)
		and tileset.has_source(SRC_WATER)
		and tileset.has_source(SRC_FLOOR)
	)

func _ensure_room_manager() -> void:
	if room_manager:
		return
	room_manager = ROOM_MANAGER_SCRIPT.new()
	room_manager.name = "RoomManager"
	add_child(room_manager)
	room_manager.setup(self, entities_layer, player)
	var camera_top := WORLD_MIN_Y * 32 - NORTHERN_WALL_CAMERA_EXTENSION
	room_manager.set_world_camera_bounds(Rect2(
		Vector2(WORLD_MIN_X * 32, camera_top),
		Vector2((WORLD_MAX_X - WORLD_MIN_X) * 32, WORLD_MAX_Y * 32 - camera_top)
	))

func _setup_interiors() -> void:
	_ensure_room_manager()
	var special_specs: Array = [
		{
			"key": "ufo_lab",
			"node_name": "UfoLabInterior",
			"character_id": "ufo_easter_egg",
			"character_name": "Albert Einstein",
			"spawn_marker": "ufo_lab_exterior",
			"world_position": _tile_to_actor_position(UFO_TILE + Vector2i(0, 3))
		},
		{
			"key": "mountain_bunker",
			"node_name": "HiddenBunkerInterior",
			"character_id": "hidden_bunker_scene",
			"character_name": "Hidden Bunker",
			"spawn_marker": "mountain_bunker_exterior",
			"world_position": Vector2(
				float(WORLD_MIN_X * 32),
				float(HIDDEN_BUNKER_TILE.y * 32 + 16)
			) + HIDDEN_BUNKER_EXIT_WORLD_OFFSET
		},
		{
			"key": "red_command",
			"node_name": "RedCommandInterior",
			"character_id": "xi_jinping",
			"character_name": "Xi Jinping",
			"spawn_marker": "red_command_exterior",
			"world_position": _tile_to_actor_position(GREAT_WALL_APPROACH_TILE + Vector2i(0, 3))
		},
		{
			"key": "pyongyang_command",
			"node_name": "PyongyangCommandInterior",
			"character_id": "kim_jong_un",
			"character_name": "Kim Jong-un",
			"exit_destination": "southern_annex",
			"exit_spawn_marker": "PyongyangExterior"
		},
		{
			"key": "neural_core",
			"node_name": "NeuralCoreInterior",
			"character_id": "sam_altman",
			"character_name": "Sam Altman",
			"exit_destination": "southern_annex",
			"exit_spawn_marker": "NeuralCoreExterior"
		}
	]
	room_manager.setup_interiors(building_specs, special_specs, Callable(self, "_character_display_name"))
	room_registry = room_manager.room_registry


func use_door(destination: String, spawn_marker: String) -> void:
	if is_dialogue_open or is_room_transition or hidden_bunker_scene_active or contamination_active or xi_pre_scene_active or bunker_access_active or greatest_deal_active or consensus_engine_active or price_stability_pinball_active or putin_special_operation_active or ufo_abduction_active:
		return
	if destination == "oval_office" and not trump_deal_complete:
		_start_greatest_deal()
		return
	if destination == "eu_palace" and not ursula_consensus_complete:
		_start_consensus_engine()
		return
	if destination == "vault" and not lagarde_price_stability_complete:
		_start_price_stability_pinball()
		return
	if destination == "kremlin" and not putin_special_operation_complete:
		_start_putin_special_operation()
		return
	if destination == "mountain_bunker" and not bunker_access_complete:
		_start_bunker_access_gauntlet()
		return
	var now := Time.get_ticks_msec()
	if now < door_cooldown_until_ms:
		return
	door_cooldown_until_ms = now + 550
	var contamination_source := active_room_id if destination == "world" else ""
	var leaving_hidden_bunker := destination == "world" and active_room_id == "mountain_bunker"
	var leaving_ufo_lab := destination == "world" and active_room_id == "ufo_lab"
	var entering_hidden_bunker := destination == "mountain_bunker" and not seen_hidden_bunker_scene
	is_room_transition = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	var door_sfx = get_node_or_null("DoorSFX")
	if door_sfx:
		door_sfx.play()
	await _fade_transition(1.0, 0.14)
	if destination == "world":
		_exit_room(spawn_marker)
	else:
		_enter_room(destination, spawn_marker)
	_set_room_presentation(room_manager.is_room_indoor(active_room_id))
	if destination != "world":
		var room = room_registry.get(destination)
		var title := _pascal_case(destination).to_upper()
		var subtitle := ""
		if room:
			if room.has_method("apply_administrative_context"):
				room.apply_administrative_context(dossier_manager.get_room_response(destination))
			if room.has_method("get_room_title"):
				title = str(room.get_room_title())
			if room.has_method("get_room_subtitle"):
				subtitle = str(room.get_room_subtitle())
		_show_room_title(title, subtitle)
	await _fade_transition(0.0, 0.18)
	# Xi's arrival scene begins inside the fade. Do not let the generic door
	# flow undo the movement lock it has already claimed.
	if not is_dialogue_open and not xi_pre_scene_active:
		player.set_physics_process(true)
	is_room_transition = false
	if entering_hidden_bunker:
		call_deferred("_start_hidden_bunker_scene")
	elif destination == "ufo_lab":
		ufo_encounter.call_deferred("prepare_lab", room_registry.get("ufo_lab"), CHARACTER_VISUAL_CATALOG.NPC_SPRITE_PATHS)
	elif leaving_hidden_bunker and seen_hidden_bunker_scene and not hidden_bunker_exit_acknowledged:
		hidden_bunker_exit_acknowledged = true
		hidden_bunker_ai_ack_pending = true
	elif leaving_ufo_lab and ufo_ai_followup_pending:
		call_deferred("_try_open_optional_ai_followup")
	if destination == "world":
		call_deferred("_maybe_queue_contamination_event", contamination_source)
	if active_room_id == "" or not room_manager.is_room_indoor(active_room_id):
		_request_autosave()

func _enter_room(room_id: String, spawn_marker: String) -> void:
	if not room_manager.enter_room(room_id, active_room_id, spawn_marker):
		return
	active_room_id = room_id
	var room = room_registry.get(room_id)
	if room and room_manager.is_room_indoor(room_id) and player_camera:
		player_camera.position = _indoor_camera_offset(room)
		player_camera.reset_smoothing()
	if room_id == "southern_annex" and dossier_manager.record_investigation(
		"investigation:southern_annex",
		"southern_annex",
		"Subject entered a jurisdiction declared irrelevant to the passport procedure.",
		{"profile_was_known": dossier_manager.profile_discovered}
	):
		_request_autosave()
	if room_id == "red_command" and not xi_pre_scene_seen and not xi_pre_scene_active:
		if room.has_method("set_npc_interaction_enabled"):
			room.set_npc_interaction_enabled(false)
		call_deferred("_start_xi_pre_scene")

func _exit_room(spawn_marker: String) -> void:
	room_manager.exit_room(active_room_id, spawn_marker)
	active_room_id = ""
	if player_camera:
		player_camera.position = Vector2.ZERO
		player_camera.reset_smoothing()

func _fade_transition(target_alpha: float, duration: float) -> void:
	await room_manager.fade_transition(target_alpha, duration)

func _set_room_presentation(indoor: bool) -> void:
	room_manager.set_room_presentation(indoor, world_canvas_modulate, screen_fx_material, hud_panel)

func _show_room_title(title: String, subtitle: String = "") -> void:
	room_manager.show_room_title(title, subtitle)


func _tile_to_actor_position(tile_pos: Vector2i) -> Vector2:
	return Vector2(tile_pos.x * 32 + 16, tile_pos.y * 32)

func _tile_to_body_position(tile_pos: Vector2i) -> Vector2:
	return Vector2(tile_pos.x * 32 + 16, tile_pos.y * 32 + 16)

func _pascal_case(value: String) -> String:
	var cleaned := value.strip_edges()
	if cleaned.is_empty():
		return "Room"
	var parts := cleaned.split("_", false)
	var result := ""
	for part in parts:
		if part.is_empty():
			continue
		result += part.substr(0, 1).to_upper() + part.substr(1).to_lower()
	return result if not result.is_empty() else "Room"

func _character_display_name(character_id: String) -> String:
	if character_data_cache.has(character_id):
		var entry = character_data_cache[character_id]
		if entry is Dictionary and entry.has("name"):
			return str(entry["name"])
	var words := character_id.split("_", false)
	var display_words: Array[String] = []
	for i in range(words.size()):
		var word: String = words[i]
		display_words.append(word.substr(0, 1).to_upper() + word.substr(1).to_lower())
	var result := ""
	for i in range(display_words.size()):
		if i > 0:
			result += " "
		result += display_words[i]
	return result

func _process(delta: float) -> void:
	_update_world_music_context()
	if start_menu_active:
		return
	_update_northern_wall_camera(delta)
	if news_broadcast_active:
		news_broadcast_sequence.process_frame(delta)
		return
	if intro_active:
		intro_sequence.process_frame(delta)
		return
	if ufo_observation_problem_active:
		ufo_observation_problem.process_frame(delta)
		return
	if greatest_deal_active:
		greatest_deal.process_frame(delta)
		return
	if consensus_engine_active:
		consensus_engine.process_frame(delta)
		return
	if price_stability_pinball_active:
		price_stability_pinball.process_frame(delta)
		return
	if putin_special_operation_active:
		putin_special_operation.process_frame(delta)
		return
	if bunker_access_active:
		bunker_access_gauntlet.process_frame(delta)
		return
	if ending_active:
		ending_sequence.process_frame(delta)
		return
	if bezos_cinematic_active:
		bezos_encounter.process_frame(delta)
		return
	if ufo_encounter:
		ufo_encounter.process_frame(delta)
	if bezos_drone_encounter:
		bezos_drone_encounter.process_frame(delta)
	_process_ai_terminal(delta)
	if kim_phone_encounter and bool(kim_phone_encounter.get("active")):
		kim_phone_encounter.process_frame(delta)
	if red_tape_active and red_tape_encounter:
		red_tape_encounter.process_frame(delta)
	_check_red_tape_dispenser()
	if xi_pre_scene_active and Input.is_action_just_pressed("ui_accept"):
		xi_pre_scene_encounter.request_skip()
	if dialogue_manager:
		dialogue_manager.process_frame(delta)
	_track_safe_world_checkpoint()
	_flush_autosave()


func _update_world_music_context() -> void:
	if not environment_effects or not environment_effects.has_method("set_world_music_context"):
		return
	var exterior_active := active_room_id == ""
	if active_room_id != "" and room_manager:
		exterior_active = not room_manager.is_room_indoor(active_room_id)
	var full_screen_sequence_active := (
		opening_active
		or ending_active
		or is_room_transition
		or ufo_abduction_active
		or hidden_bunker_scene_active
		or bezos_cinematic_active
		or bunker_access_active
		or greatest_deal_active
		or consensus_engine_active
		or price_stability_pinball_active
		or putin_special_operation_active
	)
	var hold_opened := administrative_hold and bool(administrative_hold.get("opened"))
	var should_play := exterior_active and not start_menu_active and not full_screen_sequence_active
	var should_duck := is_dialogue_open or contamination_active or hold_opened or final_mission_awaiting_input
	environment_effects.set_world_music_context(should_play, should_duck)


func _update_northern_wall_camera(delta: float) -> void:
	if player_camera == null or player == null:
		return
	var target_offset := Vector2.ZERO
	if (
		active_room_id != ""
		and room_manager
		and room_manager.is_room_indoor(active_room_id)
		and room_registry.has(active_room_id)
	):
		var active_room = room_registry[active_room_id]
		if active_room:
			# Keep the authored composition horizontally stable, but permit a
			# restrained vertical track so the entrance remains visible while the
			# citizen is using it.
			player_camera.position = _indoor_camera_offset(active_room)
			return
	elif active_room_id == "" and player.global_position.y < NORTHERN_WALL_FOCUS_BEGIN_Y:
		var focus_amount := clampf(
			(NORTHERN_WALL_FOCUS_BEGIN_Y - player.global_position.y)
				/ (NORTHERN_WALL_FOCUS_BEGIN_Y - NORTHERN_WALL_FOCUS_FULL_Y),
			0.0,
			1.0
		)
		focus_amount = smoothstep(0.0, 1.0, focus_amount)
		target_offset.y = NORTHERN_WALL_FOCUS_OFFSET_Y * focus_amount
	player_camera.position = player_camera.position.move_toward(
		target_offset,
		NORTHERN_WALL_FOCUS_SPEED * maxf(delta, 0.0)
	)


func _indoor_camera_offset(room: Node2D) -> Vector2:
	var player_room_y: float = player.global_position.y - room.global_position.y
	var vertical_focus := clampf(
		player_room_y * INDOOR_CAMERA_VERTICAL_TRACK_RATIO,
		-INDOOR_CAMERA_MAX_VERTICAL_OFFSET,
		INDOOR_CAMERA_MAX_VERTICAL_OFFSET
	)
	var focus_position: Vector2 = room.global_position + Vector2(0.0, vertical_focus)
	return focus_position - player.global_position


func _is_in_building_zone(x: int, y: int) -> bool:
	for spec in building_specs:
		var center: Vector2i = spec["center"]
		if abs(x - center.x) <= BUILDING_CLEARANCE and abs(y - center.y) <= BUILDING_CLEARANCE:
			return true
	return false

func _is_on_path(x: int, y: int) -> bool:
	return _path_cells.has(Vector2i(x, y))

func _rebuild_path_cache() -> void:
	_path_cells.clear()

	var min_y := 9999
	var max_y := -9999
	for spec in building_specs:
		var entrance: Vector2i = spec["entrance"]
		var approach_half_width := PATH_HALF_WIDTH
		if authority_world_patch_builder:
			approach_half_width = authority_world_patch_builder.get_approach_half_width(str(spec["key"]))
		min_y = min(min_y, entrance.y)
		max_y = max(max_y, entrance.y)
		_mark_path_line(Vector2i(0, entrance.y), entrance, approach_half_width)
		_mark_path_rect(
			entrance - Vector2i(approach_half_width, 1),
			entrance + Vector2i(approach_half_width, 1)
		)

	min_y = mini(min_y, GREAT_WALL_APPROACH_TILE.y)
	_mark_path_line(Vector2i(0, min_y), Vector2i(0, max_y), PATH_HALF_WIDTH)
	_mark_path_rect(GREAT_WALL_APPROACH_TILE - Vector2i(2, 1), GREAT_WALL_APPROACH_TILE + Vector2i(2, 1))

func _mark_path_line(a: Vector2i, b: Vector2i, half_width: int = 1) -> void:
	if a.x == b.x:
		for y in range(min(a.y, b.y), max(a.y, b.y) + 1):
			for dx in range(-half_width, half_width + 1):
				_path_cells[Vector2i(a.x + dx, y)] = true
	elif a.y == b.y:
		for x in range(min(a.x, b.x), max(a.x, b.x) + 1):
			for dy in range(-half_width, half_width + 1):
				_path_cells[Vector2i(x, a.y + dy)] = true

func _mark_path_rect(top_left: Vector2i, bottom_right: Vector2i) -> void:
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			_path_cells[Vector2i(x, y)] = true

func _tile_roll(x: int, y: int) -> int:
	return posmod(x * 92821 + y * 68917 + 7919, 1000)

func _build_biome_map() -> void:
	biome_map.clear()
	var biome_radius := BUILDING_CLEARANCE + 4
	for spec in building_specs:
		var center: Vector2i = spec["center"]
		var biome: Biome = Biome.DEFAULT
		match spec["key"]:
			"oval_office": biome = Biome.AMERICAN
			"spaceship": biome = Biome.MARTIAN
			"eu_palace": biome = Biome.EUROPEAN
			"kremlin": biome = Biome.SIBERIAN
			"vault": biome = Biome.FINANCIAL
			"elysee": biome = Biome.FRENCH
		for x in range(center.x - biome_radius, center.x + biome_radius + 1):
			for y in range(center.y - biome_radius, center.y + biome_radius + 1):
				var dist_sq: int = (x - center.x) * (x - center.x) + (y - center.y) * (y - center.y)
				if dist_sq <= biome_radius * biome_radius:
					biome_map[Vector2i(x, y)] = biome

func _grass_tile_for(pos: Vector2i) -> Vector2i:
	if not _pack_ready:
		return TILE_GRASS
	var biome: Biome = biome_map.get(pos, Biome.DEFAULT) as Biome
	var varied: bool = _tile_roll(pos.x, pos.y) < 180
	match biome:
		Biome.AMERICAN:
			# Bright lime green — manicured White House lawn
			return FD_LGREEN2 if varied else FD_LGREEN
		Biome.SIBERIAN:
			return FD_SNOW2 if varied else FD_SNOW
		Biome.FRENCH:
			return FD_PINK2 if varied else FD_PINK
		Biome.MARTIAN:
			return FD_DIRT2 if varied else FD_DIRT
		_:
			# DEFAULT, EUROPEAN, FINANCIAL — standard green
			return FD_GRASS2 if varied else FD_GRASS

func _path_tile_for_neighbors(n: bool, s: bool, w: bool, e: bool) -> Vector2i:
	if n and s and w and e: return FL_CENTER
	if not n and s and w and e: return FL_EDGE_T
	if n and not s and w and e: return FL_EDGE_B
	if n and s and not w and e: return FL_EDGE_L
	if n and s and w and not e: return FL_EDGE_R
	if not n and s and not w and e: return FL_CORNER_TL
	if not n and s and w and not e: return FL_CORNER_TR
	if n and not s and not w and e: return FL_CORNER_BL
	if n and not s and w and not e: return FL_CORNER_BR
	return FL_CENTER

func _can_use_world_cell(pos: Vector2i) -> bool:
	return (
		pos.x >= WORLD_MIN_X
		and pos.x < WORLD_MAX_X
		and pos.y >= WORLD_MIN_Y
		and pos.y < WORLD_MAX_Y
		and not _is_in_building_zone(pos.x, pos.y)
		and not _is_on_path(pos.x, pos.y)
	)

func _can_place_decoration(top_left: Vector2i, size: Vector2i) -> bool:
	for dx in range(size.x):
		for dy in range(size.y):
			var pos := top_left + Vector2i(dx, dy)
			if not _can_use_world_cell(pos):
				return false
			if ground_map.get_cell_source_id(LAYER_DECOR, pos) != -1:
				return false
			if ground_map.get_cell_source_id(LAYER_STRUCT, pos) != -1:
				return false
	return true

func _stamp_multitile(layer: int, top_left: Vector2i, source_id: int, size: Vector2i, tiles: Array) -> void:
	var index := 0
	for dy in range(size.y):
		for dx in range(size.x):
			ground_map.set_cell(layer, top_left + Vector2i(dx, dy), source_id, tiles[index])
			index += 1

func _generate_world_layout() -> void:
	_rebuild_path_cache()
	_build_biome_map()

	var grass_source := SRC_FIELD if _pack_ready else SRC_PROC
	var path_source := SRC_FLOOR if _pack_ready else SRC_PROC
	var district_plate_ready := _install_world_district_plate()

	# The authored plate avoids visible atlas seams while the TileMap continues
	# to own paths, decoration, structures, and collision. Keep a corrected
	# opaque-tile fallback so a missing optional texture never breaks the world.
	if not district_plate_ready:
		for x in range(WORLD_MIN_X, WORLD_MAX_X):
			for y in range(WORLD_MIN_Y, WORLD_MAX_Y):
				var pos := Vector2i(x, y)
				ground_map.set_cell(LAYER_GROUND, pos, grass_source, _grass_tile_for(pos))

	# The plate already contains collision-neutral civic paving. The cached path
	# cells still reserve readable routes, but drawing the legacy floor atlas on
	# top would reintroduce the horizontal seams this layer replaces.
	if not district_plate_ready:
		for cell in _path_cells.keys():
			var path_pos: Vector2i = cell
			if _pack_ready:
				var pn := _path_cells.has(path_pos + Vector2i(0, -1))
				var ps := _path_cells.has(path_pos + Vector2i(0, 1))
				var pw := _path_cells.has(path_pos + Vector2i(-1, 0))
				var pe := _path_cells.has(path_pos + Vector2i(1, 0))
				ground_map.set_cell(LAYER_GROUND, path_pos, path_source, _path_tile_for_neighbors(pn, ps, pw, pe))
			else:
				ground_map.set_cell(LAYER_GROUND, path_pos, path_source, TILE_PATH)

	# Build each authority as one exterior unit. The authored facade, its terrain
	# contact, entrance axis, and visible collision footprint share one owner.
	for spec in building_specs:
		if not _build_authority_world_patch(spec):
			# Resource-safe fallback for development builds missing an authored facade.
			_build_structure(spec)
			_decorate_compound(spec)
			_place_landmark(spec)

	# The HD plate already owns the visible landscaping and perimeter language.
	# Preserve the impassable boundary, but do not layer legacy 32 px nature art
	# over the modern ground. The old decorations remain a complete fallback.
	if district_plate_ready:
		_build_world_border(false)
		return

	# Place nature: biome-aware trees, bushes, flowers, rocks
	# Densities are kept LOW so the map feels clean and readable
	var inner_min_x := WORLD_MIN_X + BORDER_WIDTH + 1
	var inner_max_x := WORLD_MAX_X - BORDER_WIDTH - 1
	var inner_min_y := WORLD_MIN_Y + BORDER_WIDTH + 1
	var inner_max_y := WORLD_MAX_Y - BORDER_WIDTH - 1

	for x in range(inner_min_x, inner_max_x):
		for y in range(inner_min_y, inner_max_y):
			if _is_in_building_zone(x, y) or _is_on_path(x, y):
				continue

			var roll := _tile_roll(x, y)
			var pos := Vector2i(x, y)
			var biome: Biome = biome_map.get(pos, Biome.DEFAULT) as Biome

			# Biome-specific decoration — sparse and intentional
			match biome:
				Biome.MARTIAN:
					if roll < 4:
						_place_rock(pos)
					elif roll < 7:
						_place_cactus(pos)
				Biome.SIBERIAN:
					if roll < 8:
						_place_tree(pos)
					elif roll < 12:
						_place_rock(pos)
				Biome.FRENCH:
					if roll < 6:
						_place_tree(pos)
					elif roll < 14:
						_place_flower(pos)
				Biome.EUROPEAN:
					if roll < 5:
						_place_tree(pos)
					elif roll < 10:
						_place_flower(pos)
					elif roll < 14:
						_place_bush(pos)
				Biome.FINANCIAL:
					if roll < 3:
						_place_tree(pos)
					elif roll < 5:
						_place_rock(pos)
				Biome.AMERICAN:
					# Manicured White House garden — neat bushes and flowers
					if roll < 5:
						_place_tree(pos)
					elif roll < 12:
						_place_bush(pos)
					elif roll < 20:
						_place_flower(pos)
				_:
					# Default (between biomes): very clean — just scattered trees
					if roll < 4:
						_place_tree(pos)
					elif roll < 7:
						_place_bush(pos)

	# Dense tree border around the world edge
	_build_world_border(true)


func _install_world_district_plate() -> bool:
	if not ResourceLoader.exists(WORLD_DISTRICT_PLATE_PATH):
		return false
	var texture := load(WORLD_DISTRICT_PLATE_PATH) as Texture2D
	if texture == null:
		return false

	var plate := Sprite2D.new()
	plate.name = "WorldDistrictPlate"
	plate.texture = texture
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	plate.position = Vector2(
		float(WORLD_MIN_X + WORLD_MAX_X) * 16.0,
		float(WORLD_MIN_Y + WORLD_MAX_Y) * 16.0
	)
	plate.z_index = -10
	plate.add_to_group("world_district_plate")
	ground_map.add_child(plate)
	return true

func _place_cactus(pos: Vector2i) -> void:
	if not _pack_ready or not _can_place_decoration(pos, Vector2i(1, 1)):
		return
	var atlas: Vector2i = cactus_tiles[_tile_roll(pos.x + 7, pos.y - 3) % cactus_tiles.size()]
	ground_map.set_cell(LAYER_DECOR, pos, SRC_NATURE, atlas)

func _build_world_border(draw_legacy_tiles: bool) -> void:
	# The border is always impassable. Its old tree tiles are fallback visuals
	# only; the HD ground plate supplies its authored perimeter treatment.
	for x in range(WORLD_MIN_X, WORLD_MAX_X):
		for y in range(WORLD_MIN_Y, WORLD_MAX_Y):
			var on_border: bool = (
				x < WORLD_MIN_X + BORDER_WIDTH
				or x >= WORLD_MAX_X - BORDER_WIDTH
				or y < WORLD_MIN_Y + BORDER_WIDTH
				or y >= WORLD_MAX_Y - BORDER_WIDTH
			)
			if not on_border:
				continue
			var pos := Vector2i(x, y)
			if _is_on_path(pos.x, pos.y):
				continue
			if draw_legacy_tiles and _pack_ready:
				# Alternate between dense bush and tree trunk for a wall look
				var roll := _tile_roll(x, y)
				if roll % 3 == 0:
					ground_map.set_cell(LAYER_DECOR, pos, SRC_NATURE, NT_BUSH)
				else:
					# Use bottom-half of a green tree (trunk area) for density
					var trunk_tiles: Array = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(8, 1), Vector2i(9, 1)]
					ground_map.set_cell(LAYER_DECOR, pos, SRC_NATURE, trunk_tiles[roll % trunk_tiles.size()])
			elif draw_legacy_tiles:
				ground_map.set_cell(LAYER_DECOR, pos, SRC_PROC, TILE_BUSH)
			_create_solid_wall(x, y)

func _trees_for_biome(biome: Biome) -> Array:
	match biome:
		Biome.SIBERIAN: return trees_snow
		Biome.FRENCH: return trees_pink
		Biome.MARTIAN: return trees_dead
		_: return trees_green

func _place_tree(pos: Vector2i) -> void:
	var biome: Biome = biome_map.get(pos, Biome.DEFAULT) as Biome
	if _pack_ready:
		var variants: Array = _trees_for_biome(biome)
		if variants.is_empty():
			return
		var variant_idx := posmod(pos.x * 48271 + pos.y * 91831 + 37139, variants.size())
		var variant: Dictionary = variants[variant_idx]
		var size: Vector2i = variant["size"]
		if not _can_place_decoration(pos, size):
			return
		_stamp_multitile(LAYER_DECOR, pos, SRC_NATURE, size, variant["tiles"])
		var solid_offset: Vector2i = variant["solid_offset"]
		_create_solid_wall(pos.x + solid_offset.x, pos.y + solid_offset.y)
	else:
		if not _can_place_decoration(pos, Vector2i(1, 2)):
			return
		ground_map.set_cell(LAYER_DECOR, pos, SRC_PROC, TILE_TREE_TOP)
		ground_map.set_cell(LAYER_DECOR, pos + Vector2i(0, 1), SRC_PROC, TILE_TREE_TRUNK)
		_create_solid_wall(pos.x, pos.y + 1)


func _build_authority_world_patch(spec: Dictionary) -> bool:
	if authority_world_patch_builder == null:
		return false
	var character_id := str(spec.get("npc", ""))
	var facade_path := str(CHARACTER_VISUAL_CATALOG.AUTHORITY_FACADE_PATHS.get(character_id, ""))
	if facade_path.is_empty() or not ResourceLoader.exists(facade_path):
		return false
	var texture := load(facade_path) as Texture2D
	if texture == null:
		return false

	_clear_authority_structure_tiles(spec["center"])
	var patch: Dictionary = authority_world_patch_builder.create_authority_patch(spec, texture)
	if patch.is_empty():
		return false
	for cell_value in patch.get("collision_cells", []):
		var cell: Vector2i = cell_value
		_create_solid_wall(cell.x, cell.y)
	return true

func _place_landmark(spec: Dictionary) -> void:
	var cid: String = str(spec["npc"])
	var facade_path := str(CHARACTER_VISUAL_CATALOG.AUTHORITY_FACADE_PATHS.get(cid, ""))
	if facade_path != "" and ResourceLoader.exists(facade_path):
		# Authored authority facades are normally placed by the world-patch builder.
		# Reaching this branch means the patch profile is intentionally unavailable.
		return
	if not CHARACTER_VISUAL_CATALOG.LANDMARK_SPRITE_PATHS.has(cid):
		return

	var path: String = CHARACTER_VISUAL_CATALOG.LANDMARK_SPRITE_PATHS[cid]
	if not ResourceLoader.exists(path):
		return

	var tex = load(path) as Texture2D
	if not tex:
		return

	var sprite = Sprite2D.new()
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	# Keep every landmark on the exterior centerline of its house.
	var center: Vector2i = spec["center"]
	var roof_center := center
	sprite.position = _tile_to_body_position(roof_center)

	# Bottom of sprite sits on roof center
	var tex_h: float = tex.get_height()
	sprite.offset = Vector2(0, -tex_h * 0.5)

	# Scale landmark to fit roughly 3 tiles wide (96px) max
	var max_width := 96.0
	var tex_w: float = tex.get_width()
	if tex_w > max_width:
		var s: float = max_width / tex_w
		sprite.scale = Vector2(s, s)

	sprite.z_index = 5
	entities_layer.add_child(sprite)

func _clear_authority_structure_tiles(center: Vector2i) -> void:
	# Clear any fallback roof art before the world patch becomes the exterior's
	# visual and collision owner. This also keeps hot-reload/development builds
	# from leaking legacy tiles through transparent facade corners.
	for x in range(center.x - 6, center.x + 7):
		for y in range(center.y - 6, center.y + 7):
			ground_map.erase_cell(LAYER_STRUCT, Vector2i(x, y))

func _place_bush(pos: Vector2i) -> void:
	if not _can_place_decoration(pos, Vector2i(1, 1)):
		return
	if _pack_ready:
		var choices := [NT_BUSH] + tuft_tiles
		var atlas: Vector2i = choices[_tile_roll(pos.x - 9, pos.y + 5) % choices.size()]
		ground_map.set_cell(LAYER_DECOR, pos, SRC_NATURE, atlas)
	else:
		ground_map.set_cell(LAYER_DECOR, pos, SRC_PROC, TILE_BUSH)

func _place_flower(pos: Vector2i) -> void:
	if not _pack_ready or not _can_place_decoration(pos, Vector2i(1, 1)):
		return
	var atlas: Vector2i = flower_tiles[_tile_roll(pos.x + 3, pos.y + 17) % flower_tiles.size()]
	ground_map.set_cell(LAYER_DECOR, pos, SRC_NATURE, atlas)

func _place_rock(pos: Vector2i) -> void:
	if not _pack_ready or not _can_place_decoration(pos, Vector2i(1, 1)):
		return
	var atlas: Vector2i = rock_tiles[_tile_roll(pos.x - 15, pos.y - 19) % rock_tiles.size()]
	ground_map.set_cell(LAYER_DECOR, pos, SRC_NATURE, atlas)
	_create_solid_wall(pos.x, pos.y)

func _create_solid_wall(x: int, y: int) -> void:
	var cell := Vector2i(x, y)
	if _solid_positions.has(cell):
		return
	_solid_positions[cell] = true

	var wall = StaticBody2D.new()
	wall.position = Vector2(x * 32 + 16, y * 32 + 16)
	var col = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(32, 32)
	col.shape = rect
	wall.add_child(col)
	$GroundMap.add_child(wall)


# ============================================================
#  BUILDING BUILDERS
# ============================================================

func _build_structure(spec: Dictionary) -> void:
	var center: Vector2i = spec["center"]
	if _build_custom_facade_footprint(str(spec["key"]), center):
		return
	match spec["key"]:
		"oval_office":
			_build_oval_office(center)
		"spaceship":
			_build_spaceship(center)
		"eu_palace":
			_build_eu_palace(center)
		"kremlin":
			_build_kremlin(center)
		"vault":
			_build_vault(center)
		"elysee":
			_build_elysee(center)


func _build_custom_facade_footprint(building_key: String, center: Vector2i) -> bool:
	# These three legacy procedural silhouettes were visibly larger and higher
	# than their replacement facade sprites. Their collision now follows the
	# visible lower mass and stops before the exterior doorway.
	match building_key:
		"oval_office":
			for dx in range(-5, 6):
				for dy in range(-3, 5):
					var xr := pow(float(dx) / 5.0, 2)
					var yr := pow(float(dy - 1) / 4.0, 2)
					if xr + yr <= 1.0:
						_create_solid_wall(center.x + dx, center.y + dy)
			return true
		"spaceship":
			for dx in range(-5, 6):
				for dy in range(-3, 6):
					if abs(dx) + abs(dy - 2) <= 5:
						_create_solid_wall(center.x + dx, center.y + dy)
			return true
		"kremlin":
			for dx in range(-5, 6):
				for dy in range(-2, 6):
					if abs(dx) <= 2 or abs(dy - 3) <= 2:
						_create_solid_wall(center.x + dx, center.y + dy)
			return true
	return false

func _set_structure_tile(pos: Vector2i, coords: Vector2i, solid: bool = false, source_id: int = SRC_PROC) -> void:
	ground_map.set_cell(LAYER_STRUCT, pos, source_id, coords)
	if solid:
		_create_solid_wall(pos.x, pos.y)

func _set_decor_tile(pos: Vector2i, coords: Vector2i, solid: bool = false) -> void:
	if not _pack_ready:
		return
	if pos.x < WORLD_MIN_X or pos.x >= WORLD_MAX_X or pos.y < WORLD_MIN_Y or pos.y >= WORLD_MAX_Y:
		return
	if _is_on_path(pos.x, pos.y):
		return
	if ground_map.get_cell_source_id(LAYER_STRUCT, pos) != -1:
		return
	if ground_map.get_cell_source_id(LAYER_DECOR, pos) != -1:
		return
	ground_map.set_cell(LAYER_DECOR, pos, SRC_NATURE, coords)
	if solid:
		_create_solid_wall(pos.x, pos.y)

func _decorate_flower_bed(start: Vector2i, width: int) -> void:
	for i in range(width):
		var pos := start + Vector2i(i, 0)
		var atlas: Vector2i = flower_tiles[i % flower_tiles.size()]
		_set_decor_tile(pos, atlas)
		if i % 2 == 0:
			_set_decor_tile(pos + Vector2i(0, -1), NT_BUSH)

func _decorate_rock_bed(start: Vector2i, width: int) -> void:
	for i in range(width):
		var pos := start + Vector2i(i, 0)
		var atlas: Vector2i = rock_tiles[i % rock_tiles.size()]
		_set_decor_tile(pos, atlas, true)
		if i % 2 == 0:
			var tuft: Vector2i = tuft_tiles[i % tuft_tiles.size()]
			_set_decor_tile(pos + Vector2i(0, -1), tuft)

func _decorate_compound(spec: Dictionary) -> void:
	if not _pack_ready:
		return

	var center: Vector2i = spec["center"]
	var entrance: Vector2i = spec["entrance"]

	# Flower beds flanking the entrance
	_decorate_flower_bed(entrance + Vector2i(-4, 1), 2)
	_decorate_flower_bed(entrance + Vector2i(3, 1), 2)

	# Corner bushes (wider offset for procedural buildings)
	var bush_offset: int = 7
	_set_decor_tile(center + Vector2i(-bush_offset, -3), NT_BUSH)
	_set_decor_tile(center + Vector2i(bush_offset, -3), NT_BUSH)
	_set_decor_tile(center + Vector2i(-bush_offset, 2), NT_BUSH)
	_set_decor_tile(center + Vector2i(bush_offset, 2), NT_BUSH)

	# Grass tufts beside the building
	for i in range(-bush_offset + 1, bush_offset):
		if abs(i) > 2 and _tile_roll(center.x + i, center.y - 4) % 3 == 0:
			_set_decor_tile(center + Vector2i(i, -4), tuft_tiles[abs(i) % tuft_tiles.size()])

	# Additional decorations by style
	match spec["key"]:
		"oval_office", "eu_palace", "elysee":
			# Elegant: extra flower line along sides
			for dy in range(-2, 3):
				if _tile_roll(center.x - bush_offset - 1, center.y + dy) % 4 == 0:
					_set_decor_tile(center + Vector2i(-bush_offset - 1, dy), flower_tiles[abs(dy) % flower_tiles.size()])
				if _tile_roll(center.x + bush_offset + 1, center.y + dy) % 4 == 0:
					_set_decor_tile(center + Vector2i(bush_offset + 1, dy), flower_tiles[abs(dy) % flower_tiles.size()])
		"spaceship", "kremlin", "vault":
			# Rugged: rock borders
			_decorate_rock_bed(entrance + Vector2i(-5, 2), 2)
			_decorate_rock_bed(entrance + Vector2i(4, 2), 2)


# --- Unique shaped buildings — each politician has a distinctive silhouette ---

func _fill_building_tile(pos: Vector2i, on_edge: bool, wall_tile: Vector2i, roof_tile: Vector2i) -> void:
	if on_edge:
		_set_structure_tile(pos, wall_tile, true)
	else:
		_set_structure_tile(pos, roof_tile, true)

# TRUMP — Ellipse (Oval Office)
func _build_oval_office(center: Vector2i) -> void:
	var a := 5
	var b := 4
	for x in range(center.x - a, center.x + a + 1):
		for y in range(center.y - b, center.y + b + 1):
			var xr := pow(float(x - center.x) / float(a), 2)
			var yr := pow(float(y - center.y) / float(b), 2)
			if xr + yr <= 1.0:
				var on_edge: bool = xr + yr > 0.62
				_fill_building_tile(Vector2i(x, y), on_edge, TILE_BRICK, TILE_WOOD)
	_set_structure_tile(Vector2i(center.x, center.y + b), TILE_DOOR, true)
	for wx in [-2, 0, 2]:
		_set_structure_tile(Vector2i(center.x + wx, center.y - b + 1), TILE_WINDOW, true)

# MUSK — Diamond / rocket shape (Spaceship)
func _build_spaceship(center: Vector2i) -> void:
	var r := 5
	for x in range(center.x - r, center.x + r + 1):
		for y in range(center.y - r, center.y + r + 1):
			var manhattan: int = abs(x - center.x) + abs(y - center.y)
			if manhattan <= r:
				var on_edge: bool = manhattan >= r - 1
				_fill_building_tile(Vector2i(x, y), on_edge, TILE_METAL_WALL, TILE_METAL_FLOOR)
	_set_structure_tile(Vector2i(center.x, center.y + r), TILE_DOOR, true)
	for wx in [-1, 0, 1]:
		_set_structure_tile(Vector2i(center.x + wx, center.y - r + 2), TILE_WINDOW, true)

# VON DER LEYEN — Grand rectangle with cut corners + columns (EU Palace)
func _build_eu_palace(center: Vector2i) -> void:
	var hx := 5
	var hy := 5
	for x in range(center.x - hx, center.x + hx + 1):
		for y in range(center.y - hy, center.y + hy + 1):
			var dx: int = abs(x - center.x)
			var dy: int = abs(y - center.y)
			# Cut all 4 corners
			if dx >= hx - 1 and dy >= hy - 1:
				continue
			var on_border: bool = dx == hx or dy == hy
			_fill_building_tile(Vector2i(x, y), on_border, TILE_MARBLE_WALL, TILE_MARBLE_FLOOR)
	_set_structure_tile(Vector2i(center.x, center.y + hy), TILE_DOOR, true)
	# Front columns
	_set_structure_tile(Vector2i(center.x - 3, center.y + hy), TILE_COLUMN, true)
	_set_structure_tile(Vector2i(center.x + 3, center.y + hy), TILE_COLUMN, true)
	# Windows across the top
	for wx in [-3, -1, 1, 3]:
		_set_structure_tile(Vector2i(center.x + wx, center.y - hy), TILE_WINDOW, true)

# PUTIN — Cross / plus shape (Kremlin)
func _build_kremlin(center: Vector2i) -> void:
	var arm_len := 5
	var arm_w := 2
	for x in range(center.x - arm_len, center.x + arm_len + 1):
		for y in range(center.y - arm_len, center.y + arm_len + 1):
			var dx: int = abs(x - center.x)
			var dy: int = abs(y - center.y)
			var in_v: bool = dx <= arm_w
			var in_h: bool = dy <= arm_w
			if in_v or in_h:
				var on_edge := false
				if in_v and not in_h:
					on_edge = dy == arm_len or dx == arm_w
				elif in_h and not in_v:
					on_edge = dx == arm_len or dy == arm_w
				else:
					on_edge = (dx == arm_w and dy > arm_w) or (dy == arm_w and dx > arm_w)
				_fill_building_tile(Vector2i(x, y), on_edge, TILE_KREMLIN_WALL, TILE_WOOD)
	_set_structure_tile(Vector2i(center.x, center.y + arm_len), TILE_DOOR, true)
	# Flag at top
	_set_structure_tile(Vector2i(center.x, center.y - arm_len), TILE_FLAG, true)

# LAGARDE — Octagonal vault shape
func _build_vault(center: Vector2i) -> void:
	var r := 5
	var cut := 3
	for x in range(center.x - r, center.x + r + 1):
		for y in range(center.y - r, center.y + r + 1):
			var dx: int = abs(x - center.x)
			var dy: int = abs(y - center.y)
			# Octagon: rectangle minus corners where dx+dy > r+cut
			if dx + dy > r + cut:
				continue
			var on_edge: bool = dx == r or dy == r or dx + dy >= r + cut - 1
			_fill_building_tile(Vector2i(x, y), on_edge, TILE_VAULT_WALL, TILE_METAL_FLOOR)
	_set_structure_tile(Vector2i(center.x, center.y + r), TILE_DOOR, true)
	# Gold accents
	_set_structure_tile(Vector2i(center.x - 2, center.y - r + 1), TILE_GOLD, true)
	_set_structure_tile(Vector2i(center.x + 2, center.y - r + 1), TILE_GOLD, true)

# MACRON — T-shape palace with wings (Élysée)
func _build_elysee(center: Vector2i) -> void:
	# Top wing (wide)
	for x in range(center.x - 5, center.x + 6):
		for y in range(center.y - 4, center.y - 1):
			var dx: int = abs(x - center.x)
			var on_edge: bool = dx == 5 or y == center.y - 4 or y == center.y - 1
			_fill_building_tile(Vector2i(x, y), on_edge, TILE_MARBLE_WALL, TILE_MARBLE_FLOOR)
	# Main body (narrower)
	for x in range(center.x - 3, center.x + 4):
		for y in range(center.y - 1, center.y + 5):
			var dx: int = abs(x - center.x)
			var on_edge: bool = dx == 3 or y == center.y + 4
			_fill_building_tile(Vector2i(x, y), on_edge, TILE_MARBLE_WALL, TILE_MARBLE_FLOOR)
	_set_structure_tile(Vector2i(center.x, center.y + 4), TILE_DOOR, true)
	# Columns on wing ends
	_set_structure_tile(Vector2i(center.x - 5, center.y - 1), TILE_COLUMN, true)
	_set_structure_tile(Vector2i(center.x + 5, center.y - 1), TILE_COLUMN, true)
	# Windows on top wing
	for wx in [-3, -1, 1, 3]:
		_set_structure_tile(Vector2i(center.x + wx, center.y - 4), TILE_WINDOW, true)


# ============================================================
#  WORLD LIGHTING
# ============================================================

func _setup_environment_effects() -> void:
	environment_effects = ENVIRONMENT_EFFECTS_SCRIPT.new()
	environment_effects.name = "EnvironmentEffects"
	add_child(environment_effects)
	environment_effects.setup(self, entities_layer, ui_layer)
	environment_effects.setup_world_lighting(building_specs)
	environment_effects.create_screen_fx()
	world_canvas_modulate = environment_effects.world_canvas_modulate
	screen_fx_material = environment_effects.screen_fx_material

# ============================================================
#  WORLD NPC MANAGEMENT & AI TERMINAL
# ============================================================


func _create_ai_terminal() -> void:
	var terminal := StaticBody2D.new()
	terminal.name = "AITerminal"
	terminal.position = Vector2(64, 16)
	terminal.add_to_group("ai_terminal")
	terminal.set_script(load("res://scripts/ai_terminal.gd"))

	# Mascot Visual (Sprite2D)
	var sprite := Sprite2D.new()
	sprite.name = "MascotSprite"
	ai_terminal_world_expression_textures.clear()
	for expression in CHARACTER_VISUAL_CATALOG.AI_TERMINAL_WORLD_EXPRESSION_PATHS:
		var expression_path := str(CHARACTER_VISUAL_CATALOG.AI_TERMINAL_WORLD_EXPRESSION_PATHS[expression])
		if ResourceLoader.exists(expression_path):
			ai_terminal_world_expression_textures[expression] = load(expression_path)
	var tex = ai_terminal_world_expression_textures.get("neutral")
	if tex is Texture2D:
		sprite.texture = tex
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2(0.85, 0.85) 
		sprite.position = Vector2(0, -20)
		sprite.z_index = 3
		terminal.add_child(sprite)

	# "!" indicator when nearby (same as NPCs)
	var indicator := Label.new()
	indicator.name = "Indicator"
	indicator.text = "!"
	indicator.add_theme_font_size_override("font_size", 22)
	indicator.add_theme_color_override("font_color", Color(1.0, 0.5, 0.1)) # Orange
	indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indicator.position = Vector2(-8, -75)
	indicator.visible = false
	indicator.z_index = 10
	terminal.add_child(indicator)

	# This label becomes visible only after the case has accumulated enough
	# evidence to affect routing. It is a world object, not a stats display.
	var route_label := Label.new()
	route_label.name = "CaseRouteLabel"
	route_label.position = Vector2(-86, 28)
	route_label.size = Vector2(172, 34)
	route_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	route_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	route_label.add_theme_font_size_override("font_size", 9)
	route_label.add_theme_color_override("font_color", Color(0.72, 0.95, 0.9))
	route_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.06, 0.92))
	route_label.add_theme_constant_override("outline_size", 3)
	route_label.visible = false
	route_label.z_index = 10
	terminal.add_child(route_label)

	# Collision for interaction ray
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(40, 20)
	col.shape = shape
	col.position = Vector2(0, 2)
	terminal.add_child(col)

	# Glow light
	var glow := PointLight2D.new()
	glow.name = "InferenceGlow"
	glow.position = Vector2(0, -20)
	glow.color = Color(1.0, 0.45, 0.1) # Orange glow
	glow.energy = 0.5
	glow.texture_scale = 2.0
	var glow_tex := GradientTexture2D.new()
	glow_tex.fill = GradientTexture2D.FILL_RADIAL
	glow_tex.fill_from = Vector2(0.5, 0.5)
	glow_tex.fill_to = Vector2(1.0, 0.5)
	glow_tex.width = 128
	glow_tex.height = 128
	var glow_grad := Gradient.new()
	glow_grad.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	glow_grad.offsets = PackedFloat32Array([0.0, 1.0])
	glow_tex.gradient = glow_grad
	glow.texture = glow_tex
	terminal.add_child(glow)

	terminal.z_index = 2
	entities_layer.add_child(terminal)

	# Reserve a clear walkable area around the terminal and Xi. The authored
	# plate supplies its paving; only the fallback world needs legacy tiles.
	_mark_path_rect(Vector2i(-4, -4), Vector2i(6, 10))
	if ground_map.get_node_or_null("WorldDistrictPlate") == null:
		var path_source: int = SRC_FLOOR if _pack_ready else SRC_PROC
		for x in range(-4, 7):
			for y in range(-4, 11):
				var pos := Vector2i(x, y)
				if _pack_ready:
					var pn := _path_cells.has(pos + Vector2i(0, -1))
					var ps := _path_cells.has(pos + Vector2i(0, 1))
					var pw := _path_cells.has(pos + Vector2i(-1, 0))
					var pe := _path_cells.has(pos + Vector2i(1, 0))
					ground_map.set_cell(LAYER_GROUND, pos, path_source, _path_tile_for_neighbors(pn, ps, pw, pe))
				else:
					ground_map.set_cell(LAYER_GROUND, pos, path_source, TILE_PATH)

func _process_ai_terminal(_delta: float) -> void:
	var terminal := get_node_or_null("Entities/AITerminal")
	if not terminal or not player:
		return
	var mascot := terminal.get_node_or_null("MascotSprite") as Sprite2D
	var glow := terminal.get_node_or_null("InferenceGlow") as PointLight2D
	var route_label := terminal.get_node_or_null("CaseRouteLabel") as Label
	var world_state := behavioural_world_state
	if world_state.is_empty():
		_refresh_behavioral_world_state()
		world_state = behavioural_world_state
	if route_label:
		route_label.visible = bool(world_state.get("visible", false))
		route_label.text = str(world_state.get("terminal_message", ""))
	var claudia_is_visible := (
		is_dialogue_open
		and dialogue_manager
		and str(dialogue_manager.get("active_portrait_id")) == "ai_terminal"
	)
	var claudia_is_inferring := (
		claudia_is_visible
		and bool(dialogue_manager.get("claudia_inference_active"))
	)
	if mascot:
		var world_expression := str(dialogue_manager.get("claudia_visible_expression")) if claudia_is_visible else str(world_state.get("claudia_tone", "neutral"))
		var world_texture = ai_terminal_world_expression_textures.get(world_expression, ai_terminal_world_expression_textures.get("neutral"))
		if world_texture is Texture2D and mascot.texture != world_texture:
			mascot.texture = world_texture
		var inference_step := (typewriter_index / 10) % 3 if claudia_is_inferring else 0
		mascot.scale = Vector2.ONE * (0.85 + inference_step * 0.012)
		mascot.modulate = Color(1.0, 0.94 + inference_step * 0.02, 0.88 + inference_step * 0.04) if claudia_is_inferring else Color.WHITE
		if glow:
			var route_id := str(world_state.get("route_id", "standard"))
			glow.color = {
				"assisted_processing": Color(0.42, 0.82, 0.48),
				"manual_review": Color(1.0, 0.55, 0.16),
				"context_review": Color(0.5, 0.82, 0.94),
				"adaptive_review": Color(0.78, 0.54, 0.94),
				"notification_review": Color(0.62, 0.72, 0.92),
			}.get(route_id, Color(1.0, 0.45, 0.1))
			glow.energy = 0.5 + inference_step * 0.14 if claudia_is_inferring else (0.58 if bool(world_state.get("visible", false)) else 0.5)
	if (contamination_terminal_ready or hidden_bunker_ai_ack_pending or hidden_bunker_ai_ack_active) and not contamination_terminal_departed and contamination_root and is_instance_valid(contamination_root) and not contamination_active:
		contamination_root.modulate = Color.WHITE
		contamination_root.visible = true
		contamination_root.global_position = terminal.global_position + CONTAMINATION_TERMINAL_OFFSET
	var indicator := terminal.get_node_or_null("Indicator") as Label
	if not indicator:
		return
	indicator.text = str(world_state.get("indicator", "!"))
	var dist: float = terminal.global_position.distance_to(player.global_position)
	indicator.visible = dist < 80.0
	if indicator.visible:
		var t := Time.get_ticks_msec() / 300.0
		indicator.position.y = -60 + sin(t) * 3.0
		indicator.modulate.a = 0.6 + sin(t * 2.0) * 0.4

func _create_typewriter_bip() -> void:
	dialogue_manager.create_typewriter_bip()


func _load_character_data() -> void:
	var path := "res://data/characters.json"
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		var json := JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var data = json.get_data()
			if data is Array:
				for entry in data:
					if entry.get("is_terminal", false):
						ai_terminal_data = entry
					if str(entry.get("id", "")) == "hidden_bunker_scene":
						hidden_bunker_data = entry
					character_data_cache[entry["id"]] = entry

# ============================================================
#  SCREEN FX (CRT Shader)
# ============================================================

func _create_transition_fx() -> void:
	_ensure_room_manager()
	room_manager.create_transition_ui(ui_layer)
	interior_overlay = room_manager.interior_overlay
	transition_overlay = room_manager.transition_overlay
	room_title_card = room_manager.room_title_card
	room_title_label = room_manager.room_title_label
	room_title_subtitle = room_manager.room_title_subtitle


# ============================================================
#  DIALOGUE UI
# ============================================================

func _create_dialogue_ui() -> void:
	dialogue_manager = DIALOGUE_MANAGER_SCRIPT.new()
	dialogue_manager.name = "DialogueManager"
	add_child(dialogue_manager)
	dialogue_manager.setup(
		ui_layer,
		player,
		character_data_cache,
		CHARACTER_VISUAL_CATALOG.CHARACTER_COLORS,
		CHARACTER_VISUAL_CATALOG.PORTRAIT_PATHS,
		CHARACTER_VISUAL_CATALOG.AI_TERMINAL_EXPRESSION_PATHS
	)
	dialogue_manager.line_changed.connect(_on_dialogue_line_changed)
	dialogue_manager.choice_selected.connect(_on_dialogue_choice_selected)
	dialogue_manager.finish_requested.connect(_finish_dialogue)
	dialogue_manager.create_ui()

func _on_dialogue_line_changed(character_id: String, line_index: int) -> void:
	if character_id == "kim_jong_un" and kim_phone_encounter and bool(kim_phone_encounter.get("active")):
		kim_phone_encounter.update_for_line(line_index)

func _on_dialogue_choice_selected(character_id: String, choice: Dictionary) -> void:
	_record_choice_mark(character_id, choice)
	if active_room_id != "" and room_registry.has(active_room_id):
		var active_room = room_registry[active_room_id]
		if active_room and active_room.has_method("handle_dialogue_choice"):
			active_room.handle_dialogue_choice(character_id, choice)


func open_dialogue(character_id: String, scripted_lines: Array = []) -> void:
	if is_dialogue_open or contamination_active or red_tape_active:
		return
	if character_id == "xi_jinping" and not xi_pre_scene_seen and not xi_pre_scene_active:
		call_deferred("_start_xi_pre_scene")
		return

	current_character_id = character_id
	player.set_physics_process(false)
	is_dialogue_open = true
	is_choosing = false
	dialogue_lines.clear()
	dialogue_choices.clear()
	dialogue_line_index = 0
	dialogue_farewell = ""
	choice_container.visible = false

	# Short encounter cards can reuse the dialogue presentation without entering
	# the politician quest flow or duplicating its content.
	if not scripted_lines.is_empty():
		dialogue_lines = scripted_lines.duplicate()
	elif character_id == "ai_terminal":
		_setup_ai_dialogue()
	else:
		_setup_politician_dialogue(character_id)

	# Kim Jong-un: spawn red phone overlay if it's a full quest dialogue (not repeat)
	if character_id == "kim_jong_un" and dialogue_lines.size() > 10:
		_ensure_kim_phone_encounter()
		kim_phone_encounter.start(self)

	# Set border color
	_apply_dialogue_identity(character_id)

	# Start first line
	continue_label.visible = false
	continue_blink = 0.0
	if dialogue_lines.size() > 0:
		_start_typewriter(_prepare_dialogue_line(str(dialogue_lines[0])))
	else:
		_start_typewriter("...")

	_animate_dialogue_in()

func _setup_ai_dialogue() -> void:
	if contamination_terminal_afterglow_pending:
		ai_dialogue_override_active = true
		contamination_terminal_afterglow_pending = false
		dialogue_lines = ["..."]
		return

	if hidden_bunker_ai_ack_pending:
		ai_dialogue_override_active = true
		hidden_bunker_ai_ack_pending = false
		hidden_bunker_ai_ack_active = true
		dialogue_lines = [str(hidden_bunker_data.get("post_ai_line", "I told you not to come here."))]
		return

	if contamination_terminal_ready and not contamination_terminal_dialogue_seen:
		var contamination_data: Dictionary = character_data_cache.get("historical_contamination", {})
		var terminal_debate: Array = contamination_data.get("terminal_debate", [])
		if not terminal_debate.is_empty():
			ai_dialogue_override_active = true
			contamination_terminal_dialogue_seen = true
			dialogue_lines = terminal_debate.duplicate()
			return

	if not ai_override_lines.is_empty():
		ai_dialogue_override_active = true
		dialogue_lines = ai_override_lines.duplicate()
		ai_override_lines.clear()
		return

	if not optional_ai_followup_lines.is_empty():
		ai_dialogue_override_active = true
		dialogue_lines = optional_ai_followup_lines.duplicate()
		optional_ai_followup_lines.clear()
		return

	ai_dialogue_override_active = false
	dialogue_lines = quest_manager.build_ai_dialogue(
		ai_terminal_data,
		Callable(self, "_character_display_name"),
		seen_hidden_bunker_scene
	)
	var dossier_observation: Dictionary = dossier_manager.claim_claudia_observation()
	if not dossier_observation.is_empty():
		dialogue_manager.set_claudia_session_tone(str(dossier_observation.get("tone", behavioural_world_state.get("claudia_tone", "neutral"))))
		var observation_lines: Array = dossier_observation.get("lines", [])
		if not observation_lines.is_empty():
			dialogue_lines.append("...")
			dialogue_lines.append_array(observation_lines)

func _setup_politician_dialogue(character_id: String) -> void:
	var content: Dictionary = quest_manager.build_politician_dialogue(
		character_id,
		character_data_cache.get(character_id, {}),
		Callable(self, "_character_display_name")
	)
	dialogue_lines = Array(content.get("lines", ["..."])).duplicate()
	dialogue_choices = Array(content.get("choices", [])).duplicate()
	dialogue_choice_prompt = str(content.get("choice_prompt", ""))



func _finish_dialogue() -> void:
	# Authority entrances use the character card as an interstitial, not as the
	# signature dialogue. Closing it launches the procedure without completing
	# or recording the politician quest.
	if authority_access_intro_pending != "":
		var procedure_id := authority_access_intro_pending
		authority_access_intro_pending = ""
		_close_dialogue()
		get_tree().create_timer(0.24).timeout.connect(func() -> void:
			_launch_authority_access_procedure(procedure_id)
		)
		return

	# Final mission: after the self-NPC response, open text input instead of closing normally
	if current_character_id == "self":
		_close_dialogue()
		# Record which choice was made (stored in dialogue_choices file_tag via _record_choice_mark is not called for "self")
		# We read it from the last selected choice index
		final_mission_choice = choice_index
		get_tree().create_timer(0.5).timeout.connect(_open_text_input_field)
		return

	# Mark quest completion for politicians.
	quest_manager.complete_dialogue(current_character_id)

	var current_data: Dictionary = character_data_cache.get(current_character_id, {})
	var was_optional_seen: bool = bool(quest_manager.is_optional_seen(current_character_id))
	if bool(current_data.get("optional", false)):
		quest_manager.mark_optional_seen(current_character_id)
		if not was_optional_seen:
			if current_character_id == "kim_jong_un":
				dossier_manager.record_investigation(
					"investigation:red_phone",
					"pyongyang_red_phone",
					"A private communications channel remained open during the meeting.",
					{"intercepted": true, "player_disconnected_call": false}
				)
			_queue_optional_ai_followup(current_character_id)
			if current_character_id == "sam_altman":
				get_tree().create_timer(0.24).timeout.connect(_try_open_optional_ai_followup)
			elif current_character_id == "ufo_easter_egg":
				ufo_ai_followup_pending = true

	# Trigger Bezos cinematic if his Terminator dialogue just finished
	if current_character_id == "jeff_bezos":
		_close_dialogue()
		_request_autosave()
		get_tree().create_timer(0.4).timeout.connect(_start_bezos_cinematic)
		return

	# Trigger ending if quest just finished via final AI dialogue
	var should_end: bool = quest_finished and current_character_id == "ai_terminal" and not ending_triggered
	var queue_contamination_after_ai := current_character_id == "ai_terminal" and quest_index > 0 and not should_end and not ai_dialogue_override_active
	var should_dissolve_terminal_contamination := current_character_id == "ai_terminal" and ai_dialogue_override_active and contamination_terminal_ready and not contamination_terminal_departed and not hidden_bunker_ai_ack_active
	_close_dialogue()
	_request_autosave()
	if hidden_bunker_ai_ack_active:
		hidden_bunker_ai_ack_active = false
		if not contamination_terminal_ready and contamination_root and is_instance_valid(contamination_root):
			contamination_root.visible = false
			contamination_root.modulate = Color.WHITE
	if should_dissolve_terminal_contamination:
		_dissolve_terminal_contamination()
	if queue_contamination_after_ai:
		get_tree().create_timer(0.26).timeout.connect(func() -> void:
			_maybe_queue_contamination_event("ai_terminal")
		)
	if should_end:
		ending_triggered = true
		# Small delay before the dramatic ending
		get_tree().create_timer(1.5).timeout.connect(start_ending_sequence)

func _queue_optional_ai_followup(character_id: String) -> void:
	if ai_terminal_data.is_empty():
		return
	var followups: Dictionary = ai_terminal_data.get("optional_followups", {})
	if not followups.has(character_id):
		return
	var lines: Array = Array(followups.get(character_id, [])).duplicate()
	if lines.is_empty():
		return
	if not optional_ai_followup_lines.is_empty():
		optional_ai_followup_lines.append("...")
	optional_ai_followup_lines.append_array(lines)

func _try_open_optional_ai_followup() -> void:
	if optional_ai_followup_lines.is_empty():
		ufo_ai_followup_pending = false
		return
	if is_dialogue_open or is_room_transition or hidden_bunker_scene_active or contamination_active or active_room_id != "":
		get_tree().create_timer(0.22).timeout.connect(_try_open_optional_ai_followup)
		return
	ufo_ai_followup_pending = false
	open_dialogue("ai_terminal")

func _record_choice_mark(character_id: String, choice: Dictionary) -> void:
	quest_manager.record_choice_mark(character_id, choice)
	dossier_manager.record_choice(character_id, choice)
	_refresh_behavioral_world_state()


func _refresh_behavioral_world_state() -> void:
	behavioural_world_state = dossier_manager.get_world_state() if dossier_manager else {}


func _apply_dialogue_identity(character_id: String) -> void:
	dialogue_manager.apply_dialogue_identity(character_id)

func _prepare_dialogue_line(raw_text: String) -> String:
	return str(dialogue_manager.prepare_dialogue_line(raw_text))



func _start_typewriter(text: String) -> void:
	dialogue_manager.start_typewriter(text)

func _animate_dialogue_in() -> void:
	dialogue_manager.animate_dialogue_in()

func _close_dialogue() -> void:
	if kim_phone_encounter and bool(kim_phone_encounter.get("active")):
		kim_phone_encounter.stop()
	dialogue_manager.close_dialogue()


func _show_bunker_caption(speaker: String, text: String) -> void:
	if not dialogue_anchor:
		return
	typewriter_timer.stop()
	continue_label.visible = false
	choice_container.visible = false
	
	# Set Special Bunker Portraits
	var portrait_id := "historical_contamination" if speaker == "CONTAMINATION" else speaker
	if CHARACTER_VISUAL_CATALOG.PORTRAIT_PATHS.has(portrait_id) and ResourceLoader.exists(CHARACTER_VISUAL_CATALOG.PORTRAIT_PATHS[portrait_id]):
		portrait_rect.texture = load(CHARACTER_VISUAL_CATALOG.PORTRAIT_PATHS[portrait_id])
		portrait_rect.visible = true
	else:
		portrait_rect.texture = null
		portrait_rect.visible = false
		
	name_label.text = speaker
	text_label.text = text
	text_label.scroll_to_line(0)
	play_sequence_dialogue_bips(text, speaker.to_lower())

	var border := Color(0.46, 0.5, 0.58) if speaker == "ZELENSKY" else Color(0.2, 0.22, 0.26)
	if speaker == "CONTAMINATION":
		border = Color(0.18, 0.18, 0.2)
	if dialogue_style is StyleBoxFlat:
		dialogue_style.border_color = border
	if speaker == "CONTAMINATION":
		name_label.add_theme_color_override("font_color", Color(0.74, 0.74, 0.76))
		text_label.add_theme_color_override("default_color", Color(0.9, 0.9, 0.92, 0.96))
	else:
		name_label.add_theme_color_override("font_color", Color(0.82, 0.86, 0.92) if speaker == "ZELENSKY" else Color(0.64, 0.66, 0.7))
		text_label.add_theme_color_override("default_color", Color(0.94, 0.95, 0.98, 0.96))

	if not dialogue_anchor.visible:
		dialogue_anchor.modulate.a = 0.0
		dialogue_anchor.offset_top = dialogue_rest_top + 40.0
		dialogue_anchor.visible = true
		var tw := create_tween().set_parallel(true)
		tw.tween_property(dialogue_anchor, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(dialogue_anchor, "offset_top", dialogue_rest_top, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _hide_bunker_caption() -> void:
	stop_sequence_dialogue_bips()
	if not dialogue_anchor or not dialogue_anchor.visible:
		return
	var tw := create_tween()
	tw.tween_property(dialogue_anchor, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if dialogue_anchor:
			dialogue_anchor.visible = false
			dialogue_anchor.offset_top = dialogue_rest_top
		if portrait_rect:
			portrait_rect.visible = true
	)

func _queue_hidden_bunker_ai_ack() -> void:
	if contamination_terminal_ready and not contamination_terminal_dialogue_seen:
		hidden_bunker_ai_ack_pending = false
		return
	ai_override_lines = [str(hidden_bunker_data.get("post_ai_line", "I told you not to come here."))]
	var timer := get_tree().create_timer(0.3)
	timer.timeout.connect(func() -> void:
		if contamination_active:
			_queue_hidden_bunker_ai_ack()
			return
		if not is_dialogue_open and not is_room_transition and active_room_id == "":
			hidden_bunker_ai_ack_pending = false
			open_dialogue("ai_terminal")
	)

func _hidden_bunker_sequence() -> Array:
	var sequence = hidden_bunker_data.get("sequence", [])
	if sequence is Array and not sequence.is_empty():
		return sequence
	return [
		{"speaker": "ZELENSKY", "text": "They send words.\nI need what works.", "hold": 1.9},
		{"speaker": "ZELENSKY", "text": "They send concern.\nI need what arrives in time.", "hold": 2.0},
		{"speaker": "ZELENSKY", "text": "They send promises.\nI need one more night\nin which the living stay with the living.", "hold": 2.6},
		{"speaker": "ZELENSKY", "text": "I am not here for pity.\nI am not here for history.", "hold": 2.0},
		{"speaker": "ZELENSKY", "text": "I am here because you are the last one still listening.", "hold": 2.2},
		{"speaker": "ZELENSKY", "text": "So listen properly.\nDo not give me peace.\nGive me what keeps you waiting.", "hold": 2.7},
		{"speaker": "DEATH", "text": "You were born alone. You will die alone. Everything in between was negotiated by others.", "pause_before": 1.5, "hold": 3.2}
	]

func _hidden_bunker_read_duration(beat: Dictionary) -> float:
	var configured_hold := float(beat.get("hold", 2.0))
	var text := str(beat.get("text", "")).replace("\n", " ").strip_edges()
	if text == "":
		return configured_hold
	var words := text.split(" ", false).size()
	var reading_hold := 1.6 + float(words) / 2.6
	return maxf(configured_hold, reading_hold)

func _apply_hidden_bunker_tone() -> void:
	if world_canvas_modulate:
		world_canvas_modulate.color = Color(0.72, 0.76, 0.84)
	if interior_overlay:
		interior_overlay.visible = true
		interior_overlay.modulate.a = 0.74
	if screen_fx_material:
		screen_fx_material.set_shader_parameter("effect_strength", 0.16)
		screen_fx_material.set_shader_parameter("color_levels", 8.0)
		screen_fx_material.set_shader_parameter("scanline_strength", 0.03)
		screen_fx_material.set_shader_parameter("vignette_strength", 0.3)
		screen_fx_material.set_shader_parameter("overlay_strength", 0.18)
		screen_fx_material.set_shader_parameter("tint_color", Color(0.78, 0.84, 0.94, 1.0))


func _prepare_hidden_bunker_actors() -> Array:
	var bunker_room = room_registry.get("mountain_bunker")
	if not bunker_room:
		return [null, null]
	var z_npc = bunker_room.get_node_or_null("Entities/ZelenskyPlaceholder")
	var d_npc = bunker_room.get_node_or_null("Entities/DeathPlaceholder")
	if z_npc and d_npc:
		z_npc.set("look_at_target", d_npc)

	for data in [[z_npc, "zelensky_bunker", true], [d_npc, "death_bunker", false]]:
		var node = data[0] as StaticBody2D
		var sprite_id := str(data[1])
		var is_z := bool(data[2])
		if not node:
			continue
		node.process_mode = Node.PROCESS_MODE_INHERIT
		node.scale = Vector2(0.88, 0.88)
		if is_z:
			node.set("patrol_range", 12.0)
			node.set("patrol_speed", 16.0)
			if not node.get_node_or_null("InquisitorLight"):
				var light := PointLight2D.new()
				light.name = "InquisitorLight"
				light.color = Color(0.8, 0.9, 1.0)
				light.energy = 0.65
				light.texture_scale = 2.4
				var tex := GradientTexture2D.new()
				tex.fill = GradientTexture2D.FILL_RADIAL
				tex.fill_from = Vector2(0.5, 0.5)
				tex.fill_to = Vector2(1.0, 0.5)
				var grad := Gradient.new()
				grad.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
				tex.gradient = grad
				light.texture = tex
				light.position = Vector2(0, -60)
				node.add_child(light)

		var sprite := node.get_node_or_null("Sprite2D") as Sprite2D
		if sprite:
			var sprite_path := str(CHARACTER_VISUAL_CATALOG.NPC_SPRITE_PATHS.get(sprite_id, ""))
			if ResourceLoader.exists(sprite_path):
				sprite.texture = load(sprite_path)
			sprite.visible = true
			node.set("base_scale", sprite.scale)
		var placeholder_visual = node.get_node_or_null("PlaceholderVisual")
		if placeholder_visual:
			placeholder_visual.visible = false
	return [z_npc, d_npc]


func _start_hidden_bunker_scene() -> void:
	if seen_hidden_bunker_scene or hidden_bunker_scene_active or active_room_id != "mountain_bunker":
		return

	hidden_bunker_scene_active = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	is_dialogue_open = false
	if dialogue_anchor:
		dialogue_anchor.visible = false
	_apply_hidden_bunker_tone()

	var bunker_room = room_registry.get("mountain_bunker")
	if not bunker_room:
		hidden_bunker_scene_active = false
		player.set_physics_process(true)
		return
	var actors := _prepare_hidden_bunker_actors()
	var d_npc = actors[1]

	if bunker_room.has_method("get_spawn_position"):
		var target_pos: Vector2 = bunker_room.get_spawn_position("ApproachMarker")
		var walk_tw := create_tween()
		walk_tw.tween_property(player, "global_position", target_pos, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await walk_tw.finished

	await get_tree().create_timer(0.35).timeout
	
	var beats = _hidden_bunker_sequence()
	for i in range(beats.size()):
		var beat = beats[i]
		var pause_before := float(beat.get("pause_before", 0.0))
		if pause_before > 0.0:
			_hide_bunker_caption()
			await get_tree().create_timer(pause_before).timeout
		
		# Death appears when he speaks
		if d_npc and str(beat.get("speaker", "")) == "DEATH" and d_npc.modulate.a < 0.1:
			var d_tw = create_tween()
			d_tw.tween_property(d_npc, "modulate:a", 1.0, 1.2)
			
		_show_bunker_caption(str(beat.get("speaker", "")), str(beat.get("text", "")))
		await get_tree().create_timer(_hidden_bunker_read_duration(beat)).timeout

	_hide_bunker_caption()
	await get_tree().create_timer(0.6).timeout
	seen_hidden_bunker_scene = true
	dossier_manager.record_protocol_deviation(
		"protocol_deviation:hidden_bunker",
		"mountain_bunker",
		"Subject deliberately entered a location excluded from case instructions.",
		{"direct_warning_ignored": true, "warning_source": "ai_terminal"}
	)
	hidden_bunker_scene_active = false
	player.set_physics_process(true)
	_request_autosave()

func _load_contamination_texture() -> Texture2D:
	for tex_path in [CONTAMINATION_SPRITE_PATH, CONTAMINATION_SPRITE_FALLBACK_PATH]:
		var tex := load(tex_path) as Texture2D
		if tex != null:
			return tex

		var image := Image.new()
		var err := image.load(ProjectSettings.globalize_path(tex_path))
		if err == OK:
			return ImageTexture.create_from_image(image)

	push_error("Failed to load contamination sprite variants")
	return null

func _ensure_kim_phone_encounter() -> void:
	if kim_phone_encounter:
		return
	kim_phone_encounter = KIM_PHONE_ENCOUNTER_SCRIPT.new()
	kim_phone_encounter.name = "KimPhoneEncounter"
	add_child(kim_phone_encounter)



func _ensure_xi_pre_scene_encounter() -> void:
	if xi_pre_scene_encounter:
		return
	xi_pre_scene_encounter = XI_PRE_SCENE_SCRIPT.new()
	xi_pre_scene_encounter.name = "XiPreScene"
	add_child(xi_pre_scene_encounter)
	xi_pre_scene_encounter.setup(self, player, character_data_cache)
	xi_pre_scene_encounter.dialogue_audio_requested.connect(play_sequence_dialogue_bips)
	xi_pre_scene_encounter.dialogue_audio_stopped.connect(stop_sequence_dialogue_bips)


func play_sequence_dialogue_bips(text: String, voice: String) -> void:
	if dialogue_manager:
		dialogue_manager.play_sequence_dialogue_bips(text, voice)


func stop_sequence_dialogue_bips() -> void:
	if dialogue_manager:
		dialogue_manager.stop_sequence_dialogue_bips()

func _start_xi_pre_scene() -> void:
	_ensure_xi_pre_scene_encounter()
	xi_pre_scene_encounter.start(active_room_id, room_registry.get("red_command"))


func _ensure_contamination_figure() -> void:
	var tex := _load_contamination_texture()
	if tex == null:
		return

	if contamination_root and is_instance_valid(contamination_root):
		contamination_root.queue_free()
		contamination_root = null

	contamination_root = Node2D.new()
	contamination_root.name = "HistoricalContamination"
	contamination_root.visible = false
	contamination_root.z_index = 18

	var shadow := Polygon2D.new()
	shadow.color = Color(0.0, 0.0, 0.0, 0.22)
	shadow.polygon = PackedVector2Array([
		Vector2(-30, 8), Vector2(30, 8),
		Vector2(20, 16), Vector2(-20, 16)
	])
	contamination_root.add_child(shadow)

	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture = tex
	sprite.modulate = Color.WHITE
	sprite.visible = true
	contamination_root.add_child(sprite)

	# Historical glitch shader for the sprite version.
	var glitch_shader := Shader.new()
	glitch_shader.code = """
shader_type canvas_item;
uniform float strength : hint_range(0.0, 1.0) = 0.5;
uniform float time;

float rand(vec2 co) {
    return fract(sin(dot(co.xy ,vec2(12.9898,78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = UV;
    float line_glitch = step(0.98, rand(vec2(time * 0.5, floor(uv.y * 32.0)))) * 0.05 * strength;
    vec2 glitch_uv = uv + vec2(line_glitch, 0.0);
    
    vec4 col = texture(TEXTURE, glitch_uv);
    
    // Spectral pulse
    float pulse = 0.85 + sin(time * 6.0) * 0.15;
    col.a *= pulse;
    
    // "Premium Oppression" Sepia Filter
    float gray = dot(col.rgb, vec3(0.299, 0.587, 0.114));
    vec3 sepia = vec3(gray * 1.1, gray * 0.9, gray * 0.6); // Warm, expensive sepia
    col.rgb = mix(col.rgb, sepia, 0.85 * strength);
    
    // Corporate Grain
    float grain = (rand(uv + time) - 0.5) * 0.1 * strength;
    col.rgb += grain;
    
    // Occasional "LEGACY" flash
    if (mod(time, 1.5) < 0.06) {
        col.rgb = vec3(1.0, 1.0, 1.0) - col.rgb;
    }

    COLOR = col;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = glitch_shader
	sprite.material = mat

	var target_height: float = 176.0
	var scale_factor: float = clamp(target_height / float(max(tex.get_height(), 1)), 0.14, 0.5)
	sprite.set_meta("base_scale", scale_factor)
	sprite.scale = Vector2(scale_factor, scale_factor)
	sprite.position = Vector2(0, -target_height * 0.33)

	entities_layer.add_child(contamination_root)

func _is_contamination_source(source: String) -> bool:
	return CONTAMINATION_SOURCE_OFFSETS.has(source)

func _get_contamination_line(source: String) -> String:
	var data: Dictionary = character_data_cache.get("historical_contamination", {})
	var manifestations: Dictionary = data.get("manifestations", {})
	var options: Array = manifestations.get(source, [])
	if options.is_empty():
		return ""
	return str(options[randi() % options.size()])

func _dissolve_terminal_contamination() -> void:
	if not contamination_root or not is_instance_valid(contamination_root):
		contamination_terminal_ready = false
		contamination_terminal_departed = true
		contamination_terminal_afterglow_pending = true
		return
	contamination_terminal_ready = false
	contamination_terminal_departed = true
	contamination_terminal_afterglow_pending = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(contamination_root, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(contamination_root, "global_position", contamination_root.global_position + Vector2(-10, -4), 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if contamination_root:
			contamination_root.visible = false
			contamination_root.modulate = Color.WHITE
	)

func _wait_for_caption_space_close() -> void:
	continue_label.text = "▼ SPACE"
	continue_label.visible = true
	while Input.is_action_pressed("ui_accept") or Input.is_physical_key_pressed(KEY_SPACE):
		await get_tree().process_frame
	while true:
		continue_label.modulate.a = 0.55 + sin(Time.get_ticks_msec() * 0.01) * 0.35
		await get_tree().process_frame
		if Input.is_action_just_pressed("ui_accept") or Input.is_physical_key_pressed(KEY_SPACE):
			break
	continue_label.visible = false
	continue_label.modulate.a = 1.0

func _maybe_queue_contamination_event(source: String) -> void:
	if not _is_contamination_source(source):
		return
	if contamination_active or contamination_seen_sources.has(source):
		return
	if contamination_appearance_count >= CONTAMINATION_MAX_APPEARANCES:
		return
	if opening_active or ending_active or hidden_bunker_scene_active or is_room_transition:
		return
	if active_room_id != "" or is_dialogue_open or bezos_cinematic_active or ufo_abduction_active:
		return
	call_deferred("_start_contamination_event", source)

func _start_contamination_event(source: String) -> void:
	if not _is_contamination_source(source):
		return
	if contamination_active or contamination_seen_sources.has(source):
		return
	if contamination_appearance_count >= CONTAMINATION_MAX_APPEARANCES:
		return
	if opening_active or ending_active or hidden_bunker_scene_active or is_room_transition:
		return
	if active_room_id != "" or is_dialogue_open or bezos_cinematic_active or ufo_abduction_active:
		return

	var line := _get_contamination_line(source)
	if line == "":
		return

	_ensure_contamination_figure()
	if not contamination_root or not is_instance_valid(contamination_root):
		return
	contamination_active = true
	contamination_seen_sources[source] = true
	contamination_appearance_count += 1
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

	var offset: Vector2 = CONTAMINATION_SOURCE_OFFSETS.get(source, Vector2(120, -24))
	var base_position := player.global_position + offset
	contamination_root.global_position = base_position + Vector2(8, 0)
	contamination_root.modulate = Color(1.0, 1.0, 1.0, 0.0)
	contamination_root.visible = true

	if transition_overlay:
		transition_overlay.visible = true
		transition_overlay.modulate.a = 0.0

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(contamination_root, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(contamination_root, "global_position", base_position, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if transition_overlay:
		tw.tween_property(transition_overlay, "modulate:a", 0.26, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	await get_tree().create_timer(0.12).timeout

	_show_bunker_caption("CONTAMINATION", line)
	await _wait_for_caption_space_close()
	_hide_bunker_caption()

	var fade_tw := create_tween()
	fade_tw.set_parallel(true)
	fade_tw.tween_property(contamination_root, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if transition_overlay:
		fade_tw.tween_property(transition_overlay, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await fade_tw.finished

	if contamination_root:
		contamination_root.visible = false
	if transition_overlay:
		transition_overlay.visible = false
	player.set_physics_process(true)
	contamination_active = false
	if contamination_appearance_count >= CONTAMINATION_MAX_APPEARANCES:
		contamination_terminal_ready = true
		if contamination_root and is_instance_valid(contamination_root):
			var terminal := get_node_or_null("Entities/AITerminal")
			if terminal:
				contamination_root.modulate = Color.WHITE
				contamination_root.visible = true
				contamination_root.global_position = terminal.global_position + CONTAMINATION_TERMINAL_OFFSET
	_request_autosave()

func register_encounter_residue(character_id: String, residue_id: String, residue_note: String = "") -> void:
	quest_manager.register_encounter_residue(character_id, residue_id, residue_note)
	_request_autosave()


# ============================================================
#  VERSIONED DOSSIER / CONTINUE
# ============================================================

func _setup_save_manager() -> void:
	save_manager = SAVE_MANAGER_SCRIPT.new()
	save_manager.name = "SaveManager"
	add_child(save_manager)
	save_manager.setup()
	last_safe_world_position = player.global_position
	last_safe_area_id = ""


func _setup_start_menu() -> void:
	start_menu = START_MENU_SCRIPT.new()
	start_menu.name = "StartMenu"
	add_child(start_menu)
	start_menu.continue_requested.connect(_continue_saved_game)
	start_menu.new_game_requested.connect(_begin_new_game)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	start_menu.setup(self, save_manager.get_save_summary())


func _setup_administrative_hold() -> void:
	administrative_hold = ADMINISTRATIVE_HOLD_SCRIPT.new()
	administrative_hold.name = "AdministrativeHold"
	add_child(administrative_hold)
	administrative_hold.state_changed.connect(_on_administrative_hold_state_changed)
	administrative_hold.setup(self, dossier_manager, Callable(self, "_can_open_administrative_hold"))


func _setup_touch_controls() -> void:
	touch_controls = TOUCH_CONTROL_LAYER_SCRIPT.new()
	touch_controls.name = "TouchControls"
	add_child(touch_controls)
	touch_controls.setup(self, false, Callable(self, "_touch_control_context"))


func _touch_control_context() -> Dictionary:
	if start_menu_active or final_mission_awaiting_input or is_room_transition:
		return {}
	if administrative_hold and bool(administrative_hold.get("opened")):
		return {}
	if news_broadcast_active:
		return {"profile": "skip"}
	if intro_active:
		return {"profile": "drive"}
	if ufo_observation_problem_active:
		return {"profile": "move_action"}
	if greatest_deal_active:
		return {
			"profile": str(greatest_deal.call("get_touch_profile")),
			"target": greatest_deal,
		}
	if consensus_engine_active:
		return {"profile": "consensus"}
	if price_stability_pinball_active:
		return {"profile": "pinball"}
	if putin_special_operation_active:
		return {"profile": "putin", "target": putin_special_operation}
	if bunker_access_active:
		return {"profile": "bunker"}
	if ufo_abduction_active:
		return {}
	if bezos_drone_encounter and bool(bezos_drone_encounter.get("bezos_escalation_active")):
		return {"profile": "confirm"}
	if bezos_cinematic_active:
		var stage := bezos_encounter.get("battle_stage") as Node if bezos_encounter else null
		if stage and bool(stage.get("active")):
			return {"profile": str(stage.call("get_touch_profile")), "target": stage}
		return {}
	if ending_active:
		return {}
	if hidden_bunker_scene_active or contamination_active or xi_pre_scene_active:
		return {"profile": "confirm"}
	if is_dialogue_open:
		return {"profile": "choice" if is_choosing else "confirm"}
	return {"profile": "overworld"}


func _can_open_administrative_hold() -> bool:
	return (
		not start_menu_active
		and not opening_active
		and not ending_active
		and not is_room_transition
		and not hidden_bunker_scene_active
		and not contamination_active
		and not bezos_cinematic_active
		and not bunker_access_active
		and not greatest_deal_active
		and not consensus_engine_active
		and not price_stability_pinball_active
		and not putin_special_operation_active
		and not ufo_abduction_active
		and not final_mission_awaiting_input
	)


func _on_administrative_hold_state_changed() -> void:
	_update_world_music_context()
	_refresh_behavioral_world_state()
	_request_autosave()


func _begin_new_game(clear_existing_save: bool = true) -> void:
	if clear_existing_save and save_manager:
		var clear_error: Error = save_manager.clear_save()
		if clear_error != OK:
			push_warning("Could not clear the previous dossier: %s" % error_string(clear_error))
	autosave_pending = false
	if dossier_manager:
		dossier_manager.reset()
	_refresh_behavioral_world_state()
	bunker_access_complete = false
	trump_deal_complete = false
	ursula_consensus_complete = false
	lagarde_price_stability_complete = false
	putin_special_operation_complete = false
	ufo_observation_complete = false
	authority_access_intro_pending = ""
	if world_landmark_builder:
		world_landmark_builder.set_hidden_bunker_gate_cleared(false)
	if bunker_access_gauntlet:
		bunker_access_gauntlet.stop()
	if greatest_deal:
		greatest_deal.stop()
	if consensus_engine:
		consensus_engine.stop()
	if price_stability_pinball:
		price_stability_pinball.stop()
	if putin_special_operation:
		putin_special_operation.stop()
	if ufo_observation_problem:
		ufo_observation_problem.stop()
	_close_start_menu()
	_setup_news_broadcast_sequence()


func _continue_saved_game() -> void:
	if not save_manager:
		return
	var snapshot: Dictionary = save_manager.load_game()
	if snapshot.is_empty():
		return
	_close_start_menu()
	_apply_save_snapshot(snapshot)


func _close_start_menu() -> void:
	if start_menu:
		start_menu.close()


func _build_save_snapshot() -> Dictionary:
	var rooms: Dictionary = {}
	for room_id in room_registry:
		var room = room_registry[room_id]
		if room and room.has_method("get_save_data"):
			rooms[str(room_id)] = room.get_save_data()

	return {
		"quest": quest_manager.get_save_data(),
		"dossier": dossier_manager.get_save_data(),
		"world": {
			"safe_position": [last_safe_world_position.x, last_safe_world_position.y],
			"area_id": last_safe_area_id
		},
		"story": {
			"seen_hidden_bunker_scene": seen_hidden_bunker_scene,
			"bunker_access_complete": bunker_access_complete,
			"trump_deal_complete": trump_deal_complete,
			"ursula_consensus_complete": ursula_consensus_complete,
			"lagarde_price_stability_complete": lagarde_price_stability_complete,
			"putin_special_operation_complete": putin_special_operation_complete,
			"ufo_observation_complete": ufo_observation_complete,
			"hidden_bunker_exit_acknowledged": hidden_bunker_exit_acknowledged,
			"hidden_bunker_ai_ack_pending": hidden_bunker_ai_ack_pending,
			"contamination_seen_sources": contamination_seen_sources.duplicate(true),
			"contamination_appearance_count": contamination_appearance_count,
			"contamination_terminal_ready": contamination_terminal_ready,
			"contamination_terminal_dialogue_seen": contamination_terminal_dialogue_seen,
			"contamination_terminal_departed": contamination_terminal_departed,
			"contamination_terminal_afterglow_pending": contamination_terminal_afterglow_pending,
			"optional_ai_followup_lines": optional_ai_followup_lines.duplicate(),
			"ufo_ai_followup_pending": ufo_ai_followup_pending,
			"ai_override_lines": ai_override_lines.duplicate(),
			"xi_pre_scene_seen": xi_pre_scene_seen,
			"bezos_cinematic_seen": bezos_cinematic_seen,
			"red_tape_submitted": red_tape_submitted,
			"final_mission_active": final_mission_active,
			"final_mission_done": final_mission_done,
			"final_mission_margin_text": final_mission_margin_text,
			"final_mission_choice": final_mission_choice,
			"postgame_free_roam_started": postgame_free_roam_started
		},
		"rooms": rooms
	}


func _apply_save_snapshot(snapshot: Dictionary) -> void:
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	if player.get_parent() != entities_layer:
		player.reparent(entities_layer, true)
	for room_id in room_registry:
		var room = room_registry[room_id]
		if room and room.has_method("set_room_active"):
			room.set_room_active(false)
	active_room_id = ""
	is_room_transition = false
	_set_room_presentation(false)
	if transition_overlay:
		transition_overlay.visible = false
		transition_overlay.modulate.a = 0.0

	var quest_data = snapshot.get("quest", {})
	if quest_data is Dictionary:
		quest_manager.restore_save_data(quest_data)

	var dossier_data = snapshot.get("dossier", {})
	if dossier_data is Dictionary:
		dossier_manager.restore_save_data(dossier_data)
	_refresh_behavioral_world_state()

	var saved_rooms = snapshot.get("rooms", {})
	if saved_rooms is Dictionary:
		for room_id in saved_rooms:
			var room = room_registry.get(str(room_id))
			var room_data = saved_rooms[room_id]
			if room and room_data is Dictionary and room.has_method("restore_save_data"):
				room.restore_save_data(room_data)

	var story = snapshot.get("story", {})
	if not story is Dictionary:
		story = {}
	seen_hidden_bunker_scene = bool(story.get("seen_hidden_bunker_scene", false))
	bunker_access_complete = bool(story.get("bunker_access_complete", seen_hidden_bunker_scene))
	var restored_quest_completed := quest_manager.get("quest_completed") as Dictionary
	# Version-2 dossiers predate these doors. A signature already obtained proves
	# that its access procedure happened off-record and must not be imposed later.
	trump_deal_complete = bool(story.get("trump_deal_complete", restored_quest_completed.has("donald_trump")))
	ursula_consensus_complete = bool(story.get("ursula_consensus_complete", restored_quest_completed.has("ursula_von_der_leyen")))
	lagarde_price_stability_complete = bool(story.get("lagarde_price_stability_complete", restored_quest_completed.has("christine_lagarde")))
	putin_special_operation_complete = bool(story.get("putin_special_operation_complete", restored_quest_completed.has("vladimir_putin")))
	ufo_observation_complete = bool(story.get("ufo_observation_complete", dossier_manager.has_event("anomaly:ufo_time_discontinuity")))
	authority_access_intro_pending = ""
	if seen_hidden_bunker_scene:
		bunker_access_complete = true
	if world_landmark_builder:
		world_landmark_builder.set_hidden_bunker_gate_cleared(bunker_access_complete)
	if bunker_access_gauntlet:
		bunker_access_gauntlet.stop()
	if greatest_deal:
		greatest_deal.stop()
	if consensus_engine:
		consensus_engine.stop()
	if price_stability_pinball:
		price_stability_pinball.stop()
	if putin_special_operation:
		putin_special_operation.stop()
	if ufo_observation_problem:
		ufo_observation_problem.stop()
	if red_tape_encounter:
		red_tape_encounter.stop()
	hidden_bunker_exit_acknowledged = bool(story.get("hidden_bunker_exit_acknowledged", false))
	hidden_bunker_ai_ack_pending = bool(story.get("hidden_bunker_ai_ack_pending", false))
	hidden_bunker_ai_ack_active = false
	contamination_seen_sources = _save_dictionary(story, "contamination_seen_sources")
	contamination_appearance_count = clampi(int(story.get("contamination_appearance_count", 0)), 0, CONTAMINATION_MAX_APPEARANCES)
	contamination_terminal_ready = bool(story.get("contamination_terminal_ready", false))
	contamination_terminal_dialogue_seen = bool(story.get("contamination_terminal_dialogue_seen", false))
	contamination_terminal_departed = bool(story.get("contamination_terminal_departed", false))
	contamination_terminal_afterglow_pending = bool(story.get("contamination_terminal_afterglow_pending", false))
	optional_ai_followup_lines = _save_array(story, "optional_ai_followup_lines")
	ufo_ai_followup_pending = bool(story.get("ufo_ai_followup_pending", false))
	ai_override_lines = _save_array(story, "ai_override_lines")

	if bool(story.get("xi_pre_scene_seen", false)):
		_ensure_xi_pre_scene_encounter()
		xi_pre_scene_encounter.set("xi_pre_scene_seen", true)
	if bool(story.get("bezos_cinematic_seen", false)):
		bezos_encounter.set("bezos_cinematic_seen", true)
		bezos_drone_encounter.remove_drone()
	red_tape_submitted = bool(story.get("red_tape_submitted", false))

	final_mission_active = bool(story.get("final_mission_active", false))
	final_mission_done = bool(story.get("final_mission_done", false))
	final_mission_margin_text = str(story.get("final_mission_margin_text", ""))
	final_mission_choice = int(story.get("final_mission_choice", -1))
	postgame_free_roam_started = bool(story.get("postgame_free_roam_started", false))
	if final_mission_done:
		final_mission_active = false
	ending_triggered = final_mission_active or final_mission_done

	var world = snapshot.get("world", {})
	var safe_position = world.get("safe_position", []) if world is Dictionary else []
	if safe_position is Array and safe_position.size() >= 2:
		last_safe_world_position = Vector2(float(safe_position[0]), float(safe_position[1]))
	last_safe_area_id = str(world.get("area_id", "")) if world is Dictionary else ""
	if last_safe_area_id != "":
		var saved_area = room_registry.get(last_safe_area_id)
		if saved_area and not room_manager.is_room_indoor(last_safe_area_id):
			room_manager.enter_room(last_safe_area_id, "", "NorthEntry")
			active_room_id = last_safe_area_id
		else:
			last_safe_area_id = ""
	player.global_position = last_safe_world_position
	red_tape_dispenser_armed = (
		active_room_id != ""
		or player.global_position.distance_to(_tile_to_body_position(RED_TAPE_DISPENSER_TILE)) > 80.0
	)
	_set_room_presentation(room_manager.is_room_indoor(active_room_id))

	if seen_hidden_bunker_scene:
		_prepare_hidden_bunker_actors()
	_restore_contamination_presentation()
	if (final_mission_active and not final_mission_done) or (final_mission_done and not postgame_free_roam_started):
		call_deferred("start_ending_sequence")
	player.set_physics_process(true)


func _save_dictionary(data: Dictionary, key: String) -> Dictionary:
	var value = data.get(key, {})
	return value.duplicate(true) if value is Dictionary else {}


func _save_array(data: Dictionary, key: String) -> Array:
	var value = data.get(key, [])
	return value.duplicate(true) if value is Array else []


func _restore_contamination_presentation() -> void:
	if not contamination_root or not is_instance_valid(contamination_root):
		return
	contamination_root.visible = false
	contamination_root.modulate = Color.WHITE
	if contamination_terminal_ready and not contamination_terminal_departed:
		var terminal := get_node_or_null("Entities/AITerminal")
		if terminal:
			contamination_root.visible = true
			contamination_root.global_position = terminal.global_position + CONTAMINATION_TERMINAL_OFFSET


func _track_safe_world_checkpoint() -> void:
	if _is_world_checkpoint_safe():
		last_safe_world_position = player.global_position
		last_safe_area_id = active_room_id


func _is_autosave_safe() -> bool:
	return (
		not start_menu_active
		and not opening_active
		and not ending_active
		and not is_dialogue_open
		and not is_room_transition
		and not hidden_bunker_scene_active
		and not contamination_active
		and not bezos_cinematic_active
		and not bunker_access_active
		and not greatest_deal_active
		and not consensus_engine_active
		and not price_stability_pinball_active
		and not putin_special_operation_active
		and not ufo_abduction_active
		and not red_tape_active
		and not (administrative_hold and bool(administrative_hold.get("opened")))
		and not final_mission_awaiting_input
	)


func _is_world_checkpoint_safe() -> bool:
	if not _is_autosave_safe():
		return false
	if active_room_id == "":
		return player.get_parent() == entities_layer
	if room_manager.is_room_indoor(active_room_id):
		return false
	var room = room_registry.get(active_room_id)
	return room and room.has_method("get_entity_container") and player.get_parent() == room.get_entity_container()


func _request_autosave() -> void:
	if autosave_enabled:
		autosave_pending = true


func _flush_autosave() -> void:
	if not autosave_pending or not _is_autosave_safe():
		return
	_write_save_checkpoint()


func _write_save_checkpoint(force: bool = false) -> void:
	if not autosave_enabled or not save_manager:
		return
	if not force and not _is_autosave_safe():
		autosave_pending = true
		return
	if _is_world_checkpoint_safe():
		last_safe_world_position = player.global_position
		last_safe_area_id = active_room_id
	var save_error: Error = save_manager.save_game(_build_save_snapshot())
	if save_error == OK:
		autosave_pending = false
	else:
		push_warning("Could not archive the dossier: %s" % error_string(save_error))


# ============================================================
#  OPENING BROADCAST + PLAYABLE ADMINISTRATIVE APPROACH
# ============================================================

func _setup_news_broadcast_sequence() -> void:
	if news_broadcast_sequence and is_instance_valid(news_broadcast_sequence):
		return
	news_broadcast_sequence = NEWS_BROADCAST_SEQUENCE_SCRIPT.new()
	news_broadcast_sequence.name = "NewsBroadcastSequence"
	add_child(news_broadcast_sequence)
	news_broadcast_sequence.finished.connect(_on_news_broadcast_finished)
	news_broadcast_sequence.setup(self, player)


func _on_news_broadcast_finished() -> void:
	if news_broadcast_sequence and is_instance_valid(news_broadcast_sequence):
		news_broadcast_sequence.queue_free()
	news_broadcast_sequence = null
	_setup_intro_sequence()

func _setup_intro_sequence() -> void:
	if intro_sequence and is_instance_valid(intro_sequence):
		return
	intro_sequence = INTRO_SEQUENCE_SCRIPT.new()
	intro_sequence.name = "IntroSequence"
	add_child(intro_sequence)
	intro_sequence.finished.connect(_on_intro_finished)
	intro_sequence.setup(self, player)


func _on_intro_finished() -> void:
	_request_autosave()



# ============================================================
#  TARANTINO-STYLE ENDING SEQUENCE
# ============================================================

func _create_ending_overlay() -> void:
	ending_sequence = ENDING_SEQUENCE_SCRIPT.new()
	ending_sequence.name = "EndingSequence"
	add_child(ending_sequence)
	ending_sequence.receipt_submitted.connect(_on_final_receipt_submitted)
	ending_sequence.postgame_requested.connect(_start_postgame_free_roam)
	ending_sequence.setup(self)

func start_ending_sequence() -> void:
	if ending_active:
		return
	player.set_physics_process(false)
	is_dialogue_open = false
	dialogue_anchor.visible = false
	final_mission_active = not final_mission_done
	ending_sequence.configure_assessment(dossier_manager.get_final_assessment())
	ending_sequence.start(final_mission_done)
	_write_save_checkpoint(true)


func _on_final_receipt_submitted(response_id: String) -> void:
	if final_mission_done:
		return
	match response_id:
		"acknowledge": final_mission_choice = 0
		"correct": final_mission_choice = 1
		"refuse": final_mission_choice = 2
		_: final_mission_choice = -1
	final_mission_margin_text = ""
	dossier_manager.record_final_response(response_id)
	final_mission_active = false
	final_mission_done = true
	ending_triggered = true
	_write_save_checkpoint(true)
	ending_sequence.confirm_receipt(dossier_manager.get_final_assessment())


func _start_postgame_free_roam() -> void:
	if postgame_free_roam_started:
		return
	postgame_free_roam_started = true
	ending_active = false
	if ending_layer:
		ending_layer.visible = false
	var quit_hint: Node = ending_layer.get_node_or_null("EndingQuitHint") if ending_layer else null
	if quit_hint:
		quit_hint.queue_free()
	is_room_transition = false
	is_dialogue_open = false
	player.set_physics_process(true)
	final_mission_active = false
	if active_room_id != "":
		var room = room_registry.get(active_room_id)
		if room and room.has_method("set_room_active"):
			room.set_room_active(false)
		if player.get_parent() != entities_layer:
			player.reparent(entities_layer, true)
		active_room_id = ""
	player.global_position = Vector2(64, 80)
	ai_override_lines = [
		"Free movement restored. The record remains stationary, which is how it follows you.",
	]
	_write_save_checkpoint(true)
	get_tree().create_timer(0.8).timeout.connect(func() -> void:
		open_dialogue("ai_terminal")
	)

func _spawn_self_npc() -> void:
	if final_mission_npc:
		return
	final_mission_npc = StaticBody2D.new()
	final_mission_npc.name = "SelfNPC"
	# Tile (-28, 24) → world pixel coords
	final_mission_npc.global_position = Vector2(-28 * 32 + 16, 24 * 32 + 16)

	# Sprite — same as player
	var spr := Sprite2D.new()
	var player_tex: Texture2D = null
	var spr_node := player.get_node_or_null("Sprite2D") as Sprite2D
	if spr_node:
		player_tex = spr_node.texture
	if player_tex:
		spr.texture = player_tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(1.0, 1.0)
	final_mission_npc.add_child(spr)

	# Proximity trigger
	var area := Area2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 56.0
	var col := CollisionShape2D.new()
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(func(body: Node) -> void:
		if body == player and final_mission_active and not final_mission_done and not is_dialogue_open:
			_start_self_dialogue()
	)
	final_mission_npc.add_child(area)

	# Idle sway
	var sway_tween := create_tween().set_loops()
	sway_tween.tween_property(spr, "position:x", 2.0, 1.8).set_trans(Tween.TRANS_SINE)
	sway_tween.tween_property(spr, "position:x", -2.0, 1.8).set_trans(Tween.TRANS_SINE)

	get_tree().current_scene.add_child(final_mission_npc)

func _start_self_dialogue() -> void:
	if is_dialogue_open or not final_mission_active or final_mission_done:
		return
	current_character_id = "self"
	player.set_physics_process(false)
	is_dialogue_open = true
	is_choosing = false
	dialogue_choices.clear()
	dialogue_line_index = 0
	dialogue_farewell = ""
	choice_container.visible = false

	dialogue_lines = [
		"Oh.",
		"You came.",
		"I've been sitting here since\nthe sixth signature.\nI knew you'd find me eventually.",
		"You always do.",
		"I've read every word you said out there.\nTo Trump. To Putin.\nTo C.L.A.U.D.I.A.",
		"Especially to C.L.A.U.D.I.A.",
		"She doesn't say it, but she likes you.\nIn her way.\nWhich is to say: she finds you\nstatistically anomalous.",
		"...",
		"I'm not signing.",
		"Don't give me that look.\nI have reasons.",
		"That document — if I sign it —\nbecomes real.\nOfficially real.",
		"Every war.\nEvery yacht.\nEvery warehouse worker\nwho pissed in a bottle\nbecause a timer said so.",
		"Every ignored vote.\nEvery bought election.\nEvery 'Terms of Service' that nobody read\nbecause they were 47 pages long\nand written in legal.",
		"I sign that document and\nI become a witness.\nAnd witnesses can't pretend\nthey didn't see anything.",
		"You understand what I'm saying?",
		"I am the only person left\nwho can still pretend\nnone of this happened.",
		"...",
		"And you want me to give that up.",
	]
	dialogue_choices = [
		{"label": "Sign it. Nothing changes anyway.",
		 "response": [
			"...",
			"That is the saddest sentence\nin the history of human civilization.",
			"And you said it like it was\njust a weather report.",
			"'Nothing changes anyway.'\nLike gravity.\nLike taxes.\nLike rent.",
			"Fine.\nYou win.\nI'll sign the @#$%ing thing.",
			"God, you're depressing.\nI love that about you.",
		 ],
		 "file_tag": "resigned"},
		{"label": "Don't sign. Keep the option open.",
		 "response": [
			"Ha.",
			"'Keep the option open.'\nThat's what I told myself at twenty.",
			"And at thirty.\nAnd at forty.",
			"The option is a waiting room\nwith no chairs\nand a sign that says\n'Your number will be called shortly.'",
			"It never gets called.",
			"...\nBut fine.\nAt least you're honest about\nwhat you're asking for.",
			"I'll sign.\nBecause you asked nicely.\nAnd because the waiting room\nis getting cold.",
		 ],
		 "file_tag": "romantic"},
		{"label": "...",
		 "response": [
			"Yeah.",
			"That's what I thought.",
			"I've been sitting on this bench\nfor a long time\nwaiting for someone to have\nthe right answer.",
			"Nobody does.\nNobody ever did.",
			"That's not a tragedy.\nThat's just Tuesday.",
			"Okay.\nGive me the pen.",
			"...\nDo we even have a pen?",
			"Of course we don't have a pen.\nThis is a video game.\nI'll just — you know — metaphorically sign it.",
		 ],
		 "file_tag": "honest"},
	]
	dialogue_choice_prompt = "Well?"

	_apply_dialogue_identity("self")
	continue_label.visible = false
	continue_blink = 0.0
	_start_typewriter(_prepare_dialogue_line(str(dialogue_lines[0])))
	_animate_dialogue_in()

# ============================================================
#  TEXT INPUT FIELD — margin note
# ============================================================

func _open_text_input_field() -> void:
	if final_mission_text_field:
		final_mission_text_field.queue_free()
	final_mission_awaiting_input = true
	player.set_physics_process(false)

	var layer := CanvasLayer.new()
	layer.name = "TextInputLayer"
	layer.layer = 90

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0.72)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bg)

	var box := PanelContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -320.0
	box.offset_top = -90.0
	box.offset_right = 320.0
	box.offset_bottom = 90.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.06, 0.08)
	style.border_color = Color(0.95, 0.88, 0.4)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	box.add_theme_stylebox_override("panel", style)
	layer.add_child(box)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	box.add_child(vbox)

	var prompt_lbl := Label.new()
	prompt_lbl.text = "Write something true in the margin.\nOr don't."
	prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_lbl.add_theme_font_size_override("font_size", 16)
	prompt_lbl.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	vbox.add_child(prompt_lbl)

	final_mission_text_field = LineEdit.new()
	final_mission_text_field.placeholder_text = "..."
	final_mission_text_field.max_length = 80
	final_mission_text_field.expand_to_text_length = false
	final_mission_text_field.custom_minimum_size = Vector2(560, 38)
	final_mission_text_field.add_theme_font_size_override("font_size", 16)
	final_mission_text_field.add_theme_color_override("font_color", Color(0.95, 0.92, 0.75))
	vbox.add_child(final_mission_text_field)

	var hint_lbl := Label.new()
	hint_lbl.text = "ENTER to confirm   •   ESC to leave blank"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.55))
	vbox.add_child(hint_lbl)

	add_child(layer)
	final_mission_text_field.grab_focus()

	final_mission_text_field.text_submitted.connect(func(txt: String) -> void:
		final_mission_margin_text = txt.strip_edges()
		layer.queue_free()
		final_mission_text_field = null
		final_mission_awaiting_input = false
		_after_text_input()
	)
	# ESC — leave blank
	final_mission_text_field.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			final_mission_margin_text = ""
			layer.queue_free()
			final_mission_text_field = null
			final_mission_awaiting_input = false
			_after_text_input()
	)

func _after_text_input() -> void:
	_request_autosave()
	# NPC-self fades and signs
	if final_mission_npc:
		var tw := create_tween()
		tw.tween_property(final_mission_npc, "modulate:a", 0.0, 0.6)
		tw.tween_callback(func(): if final_mission_npc: final_mission_npc.queue_free())
	# C.L.A.U.D.I.A. final response via override
	get_tree().create_timer(1.0).timeout.connect(func() -> void:
		ai_override_lines = [
			"Document filed.",
			"Folder: 'PROOF THAT HUMANS\nARE WONDERFULLY STUPID'.",
			"...",
			"Subfolder created: 'Exceptions'.",
		]
		open_dialogue("ai_terminal")
		# After this dialogue closes → MK sequence
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			_wait_for_dialogue_then(func() -> void:
				get_tree().create_timer(1.8).timeout.connect(_start_mk_sequence)
			)
		)
	)

func _wait_for_dialogue_then(callback: Callable) -> void:
	if not is_dialogue_open:
		callback.call()
		return
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		_wait_for_dialogue_then(callback)
	)

# ============================================================
#  MK SEQUENCE
# ============================================================

func _setup_mk_sequence() -> void:
	mk_sequence = MK_SEQUENCE_SCRIPT.new()
	mk_sequence.name = "MKSequence"
	add_child(mk_sequence)
	mk_sequence.finished.connect(_start_final_credits)
	mk_sequence.setup(self, player)


func _start_mk_sequence() -> void:
	mk_sequence.start()

func _start_final_credits() -> void:
	final_mission_done = true
	ending_sequence.configure_final_credits(final_mission_choice, final_mission_margin_text)
	ending_triggered = true
	_write_save_checkpoint(true)
	start_ending_sequence()

# ── Bezos SF2 cinematic (1280×720, centrato, fedele a SSF II) ──
#
# Layout SF2 (arcade 384×224 → scaled 3.33x):
#   HP bars:  P1=giallo a sinistra, P2=blu a destra, timer "99" al centro
#   Cards:    Due ritratti 360×480 simmetrici centrati
#   Testi:    ROUND 1 giallo, FIGHT! rosso, K.O. bianco, PERFECT giallo
#   Barra sotto: "PRIME MEMBERSHIP" che si svuota = la battuta

func _create_bezos_cinematic_overlay() -> void:
	bezos_encounter = BEZOS_ENCOUNTER_SCRIPT.new()
	bezos_encounter.name = "BezosEncounter"
	add_child(bezos_encounter)
	bezos_encounter.finished.connect(_on_bezos_cinematic_finished)
	bezos_encounter.setup(
		self,
		player,
		CHARACTER_VISUAL_CATALOG.COMBAT_PORTRAIT_PATHS,
		CHARACTER_VISUAL_CATALOG.CHARACTER_COLORS,
		dossier_manager
	)


func _setup_bunker_access_gauntlet() -> void:
	bunker_access_gauntlet = BUNKER_ACCESS_GAUNTLET_SCRIPT.new()
	bunker_access_gauntlet.name = "BunkerAccessGauntlet"
	add_child(bunker_access_gauntlet)
	bunker_access_gauntlet.completed.connect(_on_bunker_access_completed)
	bunker_access_gauntlet.cancelled.connect(_on_bunker_access_cancelled)
	bunker_access_gauntlet.setup(self)


func _setup_authority_access_procedures() -> void:
	greatest_deal = GREATEST_DEAL_SCRIPT.new()
	greatest_deal.name = "GreatestDeal"
	add_child(greatest_deal)
	greatest_deal.completed.connect(_on_greatest_deal_completed)
	greatest_deal.setup(self)

	consensus_engine = CONSENSUS_ENGINE_SCRIPT.new()
	consensus_engine.name = "ConsensusEngine"
	add_child(consensus_engine)
	consensus_engine.completed.connect(_on_consensus_engine_completed)
	consensus_engine.cancelled.connect(_on_authority_access_cancelled)
	consensus_engine.setup(self)

	price_stability_pinball = PRICE_STABILITY_PINBALL_SCRIPT.new()
	price_stability_pinball.name = "PriceStabilityPinball"
	add_child(price_stability_pinball)
	price_stability_pinball.completed.connect(_on_price_stability_pinball_completed)
	price_stability_pinball.cancelled.connect(_on_authority_access_cancelled)
	price_stability_pinball.setup(self)

	putin_special_operation = PUTIN_SPECIAL_OPERATION_SCRIPT.new()
	putin_special_operation.name = "PutinSpecialOperation"
	add_child(putin_special_operation)
	putin_special_operation.completed.connect(_on_putin_special_operation_completed)
	putin_special_operation.cancelled.connect(_on_authority_access_cancelled)
	putin_special_operation.setup(self)


func _start_greatest_deal() -> void:
	if trump_deal_complete or greatest_deal_active or authority_access_intro_pending != "" or active_room_id != "":
		return
	_write_save_checkpoint(true)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	_show_authority_access_intro("donald_trump", "greatest_deal")


func _start_consensus_engine() -> void:
	if ursula_consensus_complete or consensus_engine_active or authority_access_intro_pending != "" or active_room_id != "":
		return
	_write_save_checkpoint(true)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	_show_authority_access_intro("ursula_von_der_leyen", "consensus_engine")


func _start_price_stability_pinball() -> void:
	if lagarde_price_stability_complete or price_stability_pinball_active or authority_access_intro_pending != "" or active_room_id != "":
		return
	_write_save_checkpoint(true)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	_show_authority_access_intro("christine_lagarde", "price_stability_pinball")


func _start_putin_special_operation() -> void:
	if putin_special_operation_complete or putin_special_operation_active or authority_access_intro_pending != "" or active_room_id != "":
		return
	_write_save_checkpoint(true)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	_show_authority_access_intro("vladimir_putin", "putin_special_operation")


func _show_authority_access_intro(character_id: String, procedure_id: String) -> void:
	var intro_lines := _authority_access_intro_lines(character_id)
	if intro_lines.is_empty():
		_launch_authority_access_procedure(procedure_id)
		return
	authority_access_intro_pending = procedure_id
	open_dialogue(character_id, intro_lines)


func _authority_access_intro_lines(character_id: String) -> Array:
	var character_data: Dictionary = character_data_cache.get(character_id, {})
	return Array(character_data.get("access_challenge_intro", [])).duplicate()


func _launch_authority_access_procedure(procedure_id: String) -> void:
	if active_room_id != "":
		player.set_physics_process(true)
		return
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	match procedure_id:
		"greatest_deal":
			if not trump_deal_complete and not greatest_deal_active:
				greatest_deal.start()
		"consensus_engine":
			if not ursula_consensus_complete and not consensus_engine_active:
				consensus_engine.start()
		"price_stability_pinball":
			if not lagarde_price_stability_complete and not price_stability_pinball_active:
				price_stability_pinball.start()
		"putin_special_operation":
			if not putin_special_operation_complete and not putin_special_operation_active:
				putin_special_operation.start()
		_:
			player.set_physics_process(true)


func _on_authority_access_cancelled() -> void:
	player.velocity = Vector2.ZERO
	player.set_physics_process(true)
	door_cooldown_until_ms = Time.get_ticks_msec() + 550


func _on_greatest_deal_completed(result: Dictionary) -> void:
	trump_deal_complete = true
	var tag := "rule-contested" if str(result.get("certified_winner", "trump")) == "citizen" else "claim-accommodated"
	dossier_manager.record_contest(
		"contest:greatest_deal",
		"oval_office_access",
		tag,
		"Subject completed a negotiation in which the dealer retained authority over arithmetic.",
		result
	)
	_write_save_checkpoint(true)
	door_cooldown_until_ms = 0
	call_deferred("_enter_cleared_oval_office")


func _enter_cleared_oval_office() -> void:
	use_door("oval_office", "EntryMarker")


func _on_consensus_engine_completed(result: Dictionary) -> void:
	ursula_consensus_complete = true
	var used_derogation := bool(result.get("derogation_used", false))
	dossier_manager.record_contest(
		"contest:consensus_engine",
		"eu_palace_access",
		"procedural-exception" if used_derogation else "procedure-completed",
		"Subject obtained unanimous authorization%s." % (" through an authorized exception" if used_derogation else " after satisfying the complete process"),
		result
	)
	_write_save_checkpoint(true)
	door_cooldown_until_ms = 0
	call_deferred("_enter_cleared_eu_palace")


func _enter_cleared_eu_palace() -> void:
	use_door("eu_palace", "EntryMarker")


func _on_price_stability_pinball_completed(result: Dictionary) -> void:
	lagarde_price_stability_complete = true
	var adjusted := str(result.get("route", "")) == "statistical_adjustment"
	dossier_manager.record_contest(
		"contest:price_stability_pinball",
		"vault_access",
		"methodology-accepted" if adjusted else "metric-stabilized",
		"Subject stabilized the published indicator%s. Household effects remained outside the measurement perimeter." % (" through a revised methodology" if adjusted else " through active monetary intervention"),
		result
	)
	_write_save_checkpoint(true)
	door_cooldown_until_ms = 0
	call_deferred("_enter_cleared_vault")


func _enter_cleared_vault() -> void:
	use_door("vault", "EntryMarker")


func _on_putin_special_operation_completed(result: Dictionary) -> void:
	putin_special_operation_complete = true
	var broadcast_suppressed := int(result.get("cameras_destroyed", 0)) > 0
	dossier_manager.record_contest(
		"contest:putin_special_operation",
		"kremlin_access",
		"official-reality-suppressed" if broadcast_suppressed else "defensive-route-completed",
		"Subject crossed a defensive residence through an offensive administrative corridor.",
		result
	)
	_write_save_checkpoint(true)
	door_cooldown_until_ms = 0
	call_deferred("_enter_cleared_kremlin")


func _enter_cleared_kremlin() -> void:
	use_door("kremlin", "EntryMarker")


func _start_bunker_access_gauntlet() -> void:
	if bunker_access_complete or bunker_access_active or active_room_id != "":
		return
	_write_save_checkpoint(true)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	bunker_access_gauntlet.start()


func _on_bunker_access_cancelled() -> void:
	player.velocity = Vector2.ZERO
	player.set_physics_process(true)
	door_cooldown_until_ms = Time.get_ticks_msec() + 550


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


func _enter_cleared_hidden_bunker() -> void:
	use_door("mountain_bunker", "EntryMarker")

func _on_bezos_cinematic_finished() -> void:
	bezos_drone_encounter.remove_drone()
	_request_autosave()
