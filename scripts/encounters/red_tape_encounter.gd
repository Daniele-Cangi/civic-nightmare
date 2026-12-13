extends Node

signal completed(result: Dictionary)
signal cancelled

var host: Node
var active: bool = false
var closing: bool = false
var _active_tween: Tween = null
var tape_layer: CanvasLayer
var tape_panel: Control
var tape_title: Label
var tape_form: VBoxContainer
var tape_field_name: LineEdit
var tape_field_reason: LineEdit
var tape_submit_btn: Button
var tape_cancel_btn: Button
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
	tape_panel.custom_minimum_size = Vector2(300, 220)
	tape_panel.size = Vector2(300, 220)
	tape_panel.position = Vector2(940, 260)
	tape_base_pos = tape_panel.position
	tape_layer.add_child(tape_panel)

	var tape_bg := ColorRect.new()
	tape_bg.color = Color(0.07, 0.07, 0.09, 0.96)
	tape_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	tape_panel.add_child(tape_bg)

	tape_title = Label.new()
	tape_title.text = "  RED TAPE — FORM 447"
	tape_title.add_theme_font_size_override("font_size", 11)
	tape_title.add_theme_color_override("font_color", Color.WHITE)
	tape_title.position = Vector2(0, 0)
	tape_title.size = Vector2(300, 28)
	tape_panel.add_child(tape_title)

	tape_form = VBoxContainer.new()
	tape_form.alignment = VBoxContainer.ALIGNMENT_CENTER
	tape_form.size_flags_horizontal = Control.SIZE_FILL
	tape_form.size_flags_vertical = Control.SIZE_FILL
	tape_form.position = Vector2(12, 38)
	tape_form.size = Vector2(276, 110)
	tape_panel.add_child(tape_form)

	var name_lbl := Label.new()
	name_lbl.text = "Full Name:"
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.position = Vector2(12, 0)
	tape_form.add_child(name_lbl)

	tape_field_name = LineEdit.new()
	tape_field_name.position = Vector2(12, 20)
	tape_field_name.size = Vector2(276, 30)
	tape_field_name.placeholder_text = "Your name here"
	tape_form.add_child(tape_field_name)

	var reason_lbl := Label.new()
	reason_lbl.text = "Brief reason:"
	reason_lbl.add_theme_font_size_override("font_size", 10)
	reason_lbl.position = Vector2(12, 56)
	tape_form.add_child(reason_lbl)

	tape_field_reason = LineEdit.new()
	tape_field_reason.position = Vector2(12, 72)
	tape_field_reason.size = Vector2(276, 30)
	tape_field_reason.placeholder_text = "Why you're here"
	tape_form.add_child(tape_field_reason)

	tape_submit_btn = Button.new()
	tape_submit_btn.text = "SUBMIT"
	tape_submit_btn.position = Vector2(40, 156)
	tape_submit_btn.size = Vector2(100, 30)
	tape_submit_btn.pressed.connect(_on_submit)
	tape_panel.add_child(tape_submit_btn)

	tape_cancel_btn = Button.new()
	tape_cancel_btn.text = "CANCEL"
	tape_cancel_btn.position = Vector2(160, 156)
	tape_cancel_btn.size = Vector2(100, 30)
	tape_cancel_btn.pressed.connect(_on_cancel)
	tape_panel.add_child(tape_cancel_btn)

	tape_result_label = Label.new()
	tape_result_label.position = Vector2(12, 192)
	tape_result_label.size = Vector2(276, 20)
	tape_panel.add_child(tape_result_label)

	tape_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	active = true
	closing = false
	_active_tween = create_tween()
	_active_tween.tween_property(tape_panel, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	tape_blink_t = 0.0
	tape_submitted = false

func _on_submit() -> void:
	if closing:
		return
	var entered_name := tape_field_name.text.strip_edges()
	var entered_reason := tape_field_reason.text.strip_edges()
	if entered_name == "" or entered_reason == "":
		tape_result_label.text = "Please fill in all fields."
		tape_result_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.5))
		return
	var result := {"name": entered_name, "reason": entered_reason, "outcome": "recorded"}
	tape_submitted = true
	closing = true
	tape_submit_btn.disabled = true
	tape_cancel_btn.disabled = true
	tape_result_label.text = "Recorded: " + entered_name + " — " + entered_reason
	tape_result_label.add_theme_color_override("font_color", Color(0.2, 0.6, 0.2))
	emit_signal("completed", result)
	_fade_out_panel(0.9)

func _on_cancel() -> void:
	if closing:
		return
	closing = true
	if tape_submit_btn:
		tape_submit_btn.disabled = true
	if tape_cancel_btn:
		tape_cancel_btn.disabled = true
	emit_signal("cancelled")
	_fade_out_panel(0.0)

func stop() -> void:
	if _active_tween and _active_tween.is_valid():
		_active_tween.kill()
	_active_tween = null
	_teardown_panel()

func _fade_out_panel(hold_seconds: float) -> void:
	if _active_tween and _active_tween.is_valid():
		_active_tween.kill()
	_active_tween = create_tween()
	if hold_seconds > 0.0:
		_active_tween.tween_interval(hold_seconds)
	_active_tween.tween_property(tape_panel, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE)
	_active_tween.tween_callback(_teardown_panel)

func _teardown_panel() -> void:
	if tape_layer and is_instance_valid(tape_layer):
		tape_layer.queue_free()
	tape_layer = null
	tape_panel = null
	tape_title = null
	tape_form = null
	tape_field_name = null
	tape_field_reason = null
	tape_submit_btn = null
	tape_cancel_btn = null
	tape_result_label = null
	_active_tween = null
	closing = false
	active = false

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
			tape_title.modulate = Color(1.0, 0.3 * float(b1) + 0.7, 0.1 * float(b2) + 0.75)
