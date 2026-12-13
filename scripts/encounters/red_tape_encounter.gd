extends Node

signal completed(result: Dictionary)

var host: Node
var active: bool = false
var tape_layer: CanvasLayer
var tape_panel: Control
var tape_title: Label
var tape_form: VBoxContainer
var tape_field_name: LineEdit
var tape_field_reason: LineEdit
var tape_submit_btn: Button
var tape_result_label: Label
var tape_base_pos: Vector2 = Vector2.ZERO
var tape_blink_t: float = 0.0
var tape_submitted: bool = false

func start(owner: Node) -> void:
	host = owner
	if tape_layer and is_instance_valid(tape_layer):
		return
	tape_layer = CanvasLayer.new()
	tape_layer.layer = 8
	tape_layer.name = "RedTapeLayer"
	host.add_child(tape_layer)

	tape_panel = Control.new()
	tape_panel.name = "RedTapePanel"
	tape_panel.custom_minimum_size = Vector2(300, 240)
	tape_panel.position = Vector2(940, 260)
	tape_base_pos = tape_panel.position
	tape_panel.visible = false
	tape_layer.add_child(tape_panel)

	tape_bg := ColorRect.new()
	tape_bg.color = Color(0.07, 0.07, 0.09, 0.96)
	tape_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	tape_panel.add_child(tape_bg)

	tape_title := Label.new()
	tape_title.text = "  RED TAPE — FORM 447"
	tape_title.add_theme_font_size_override("font_size", 11)
	tape_title.add_theme_color_override("font_color", Color.WHITE)
	tape_title.position = Vector2(0, 0)
	tape_title.size = Vector2(300, 28)
	tape_panel.add_child(tape_title)

	tape_form := VBoxContainer.new()
	tape_form.alignment = VBoxContainer.ALIGNMENT_CENTER
	tape_form.horizontal_size_fill = true
	tape_form.vertical_size_flags = 1
	tape_form.position = Vector2(12, 38)
	tape_form.size = Vector2(276, 160)
	tape_panel.add_child(tape_form)

	var name_lbl := Label.new()
	name_lbl.text = "Full Name:"
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.position = Vector2(12, 0)
	tape_form.add_child(name_lbl)

	tape_field_name := LineEdit.new()
	tape_field_name.position = Vector2(12, 20)
	tape_field_name.size = Vector2(276, 30)
	tape_field_name.placeholder_text = "Your name here"
	tape_form.add_child(tape_field_name)

	var reason_lbl := Label.new()
	reason_lbl.text = "Brief reason:"
	reason_lbl.add_theme_font_size_override("font_size", 10)
	reason_lbl.position = Vector2(12, 56)
	tape_form.add_child(reason_lbl)

	tape_field_reason := LineEdit.new()
	tape_field_reason.position = Vector2(12, 72)
	tape_field_reason.size = Vector2(276, 30)
	tape_field_reason.placeholder_text = "Why you're here"
	tape_form.add_child(tape_field_reason)

	tape_submit_btn := Button.new()
	tape_submit_btn.text = "SUBMIT"
	tape_submit_btn.position = Vector2(100, 116)
	tape_submit_btn.size = Vector2(100, 30)
	tape_submit_btn.pressed.connect(_on_submit)
	tape_panel.add_child(tape_submit_btn)

	tape_result_label := Label.new()
	tape_result_label.position = Vector2(12, 160)
	tape_result_label.size = Vector2(276, 20)
	tape_panel.add_child(tape_result_label)

	panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	tape_layer.add_child(tape_panel)
	active = true
	tape_blink_t = 0.0
	tape_submitted = false

func _on_submit() -> void:
	name := tape_field_name.text.strip_edges()
	reason := tape_field_reason.text.strip_edges()
	if name == "" or reason == "":
		tape_result_label.text = "Please fill in all fields."
		tape_result_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.5))
		return
	var result := {"name": name, "reason": reason, "outcome": "recorded"}
	tapel_signal := Dictionary()
	tapel_signal["name"] = name
	tapel_signal["reason"] = reason
	tape_submitted = true
	emit_signal("completed", result)
	var tw := create_tween()
	tw.tween_property(tape_panel, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void:
		if tape_layer and is_instance_valid(tape_layer):
			tape_layer.queue_free()
		tape_layer = null
		tape_panel = null
		tape_title = null
		tape_form = null
		tape_field_name = null
		tape_field_reason = null
		tape_submit_btn = null
		tape_result_label = null
		active = false
	)

func stop() -> void:
	if not tape_layer or not is_instance_valid(tape_layer):
		active = false
		return
	var tw := create_tween()
	tw.tween_property(tape_panel, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void:
		if tape_layer and is_instance_valid(tape_layer):
			tape_layer.queue_free()
		tape_layer = null
		tape_panel = null
		tape_title = null
		tape_form = null
		tape_field_name = null
		tape_field_reason = null
		tape_submit_btn = null
		tape_result_label = null
		active = false
	)

func process_frame(delta: float) -> void:
	if not tape_panel or not is_instance_valid(tape_panel):
		return
	tape_blink_t += delta
	var blink_speed := 4.0
	var b1 := fmod(tape_blink_t * blink_speed, 1.0) < 0.5
	var b2 := fmod((tape_blink_t + 0.15) * blink_speed, 1.0) < 0.5
	var b3 := fmod((tape_blink_t + 0.30) * blink_speed, 1.0) < 0.5
	if tape_submitted:
		var settled_color := Color(0.2, 0.6, 0.2)
		if tape_result_label:
			tape_result_label.add_theme_color_override("font_color", settled_color)
			tape_result_label.text = "Recorded: " + tape_field_name.text.strip_edges() + " — " + tape_field_reason.text.strip_edges()
		if tape_submit_btn:
			tape_submit_btn.disabled = true
	else:
		if tape_title:
			tape_title.modulate = Color(1.0, 0.3 * b1 + 0.7, 0.1 * b2 + 0.75)