# ============================================================
# exploration_scene.gd — Scene สำรวจหลังจบด่าน (OS Desktop)
# ============================================================
# จำลองหน้าจอ OS/Desktop ที่ Player เดินสำรวจได้
# ใช้ window_bg.png เป็น background
# มี action buttons สำหรับเข้าด่านถัดไป / ดู passive skills
# ============================================================
extends Node2D

var player: CharacterBody2D = null

func _ready() -> void:
	_create_background()
	_create_player()
	_create_camera()
	_create_ui()
	_create_interact_zones()

# === พื้นหลัง ===
func _create_background() -> void:
	var bg := Sprite2D.new()
	bg.name = "Background"
	var tex = load("res://assets/map/Main/window_bg.png")
	if tex:
		bg.texture = tex
		bg.centered = false
	else:
		# Fallback: Dark background
		var fallback := ColorRect.new()
		fallback.color = Color(0.05, 0.08, 0.15)
		fallback.size = Vector2(1920, 1080)
		add_child(fallback)
	add_child(bg)

# === Player (เดินได้ ไม่มีอาวุธ) ===
func _create_player() -> void:
	player = CharacterBody2D.new()
	player.name = "ExplorePlayer"
	player.position = Vector2(320, 500)

	# Sprite ตัวละคร (ใช้ idle sprite)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var tex = load("res://assets/character/Idle/Idle_Down.png")
	if tex:
		sprite.texture = tex
		sprite.hframes = 8
		sprite.frame = 0
	player.add_child(sprite)

	# Collision Shape
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16, 16)
	col.shape = shape
	player.add_child(col)

	# Script สำหรับเดิน
	var script := GDScript.new()
	script.source_code = """
extends CharacterBody2D

var move_speed: float = 120.0
var current_dir: String = "down"
var sprite_ref: Sprite2D = null
var anim_timer: float = 0.0

func _ready() -> void:
	sprite_ref = $Sprite2D

func _physics_process(delta: float) -> void:
	var input := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	).normalized()
	velocity = input * move_speed
	move_and_slide()
	# Simple animation
	if input.length() > 0.1:
		anim_timer += delta * 8.0
		if sprite_ref:
			sprite_ref.frame = int(anim_timer) % 8
	elif sprite_ref:
		sprite_ref.frame = 0
"""
	script.reload()
	player.set_script(script)
	add_child(player)

# === Camera ===
func _create_camera() -> void:
	var cam := Camera2D.new()
	cam.name = "Camera2D"
	cam.zoom = Vector2(2.0, 2.0)
	cam.enabled = true
	if player:
		player.add_child(cam)

# === UI Overlay ===
func _create_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "UI"
	canvas.layer = 10
	add_child(canvas)

	# Top bar (จำลอง OS taskbar)
	var taskbar := PanelContainer.new()
	taskbar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	taskbar.custom_minimum_size = Vector2(0, 28)
	taskbar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var taskbar_style := StyleBoxFlat.new()
	taskbar_style.bg_color = Color(0.08, 0.12, 0.2, 0.9)
	taskbar.add_theme_stylebox_override("panel", taskbar_style)
	canvas.add_child(taskbar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	taskbar.add_child(hbox)

	# OS Title
	var os_label := Label.new()
	os_label.text = "  🖥 AntiVirus OS v2.1"
	os_label.add_theme_font_size_override("font_size", 11)
	os_label.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	hbox.add_child(os_label)

	# Passive Skills info
	var passive_label := Label.new()
	passive_label.name = "PassiveInfo"
	var gs = get_node("/root/GameSettings")
	passive_label.text = "  Passives: " + str(gs.unlocked_passives.size())
	passive_label.add_theme_font_size_override("font_size", 10)
	passive_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	hbox.add_child(passive_label)

	# Level info
	var level_label := Label.new()
	level_label.text = "  Stage Clear!"
	level_label.add_theme_font_size_override("font_size", 10)
	level_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))
	hbox.add_child(level_label)

# === Interact Zones (จำลอง Desktop Icons) ===
func _create_interact_zones() -> void:
	# === Icon 1: Next Mission ===
	_create_desktop_icon(
		Vector2(200, 300),
		"📁 Next Mission",
		Color(0.2, 0.5, 1.0),
		_on_next_mission
	)
	# === Icon 2: Passive Skills ===
	_create_desktop_icon(
		Vector2(400, 300),
		"🛡 Passives",
		Color(1.0, 0.8, 0.2),
		_on_view_passives
	)
	# === Icon 3: System Info ===
	_create_desktop_icon(
		Vector2(300, 450),
		"ℹ System Info",
		Color(0.5, 0.8, 0.5),
		_on_system_info
	)

func _create_desktop_icon(pos: Vector2, text: String, color: Color, callback: Callable) -> void:
	# Area2D สำหรับ detect player
	var zone := Area2D.new()
	zone.name = "Zone_" + text.get_slice(" ", 1)
	zone.position = pos
	zone.collision_layer = 0
	zone.collision_mask = 1  # Player layer

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(60, 60)
	col.shape = shape
	zone.add_child(col)

	# Visual (Icon block)
	var icon_bg := ColorRect.new()
	icon_bg.size = Vector2(50, 50)
	icon_bg.position = Vector2(-25, -25)
	icon_bg.color = Color(color.r, color.g, color.b, 0.3)
	zone.add_child(icon_bg)

	var label := Label.new()
	label.text = text
	label.position = Vector2(-30, 28)
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	zone.add_child(label)

	# Prompt (แสดงเมื่อ player เข้าใกล้)
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.text = "[E] Interact"
	prompt.position = Vector2(-25, -42)
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.add_theme_color_override("font_color", Color(1.0, 1.0, 0.5))
	prompt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	prompt.visible = false
	zone.add_child(prompt)

	zone.body_entered.connect(func(_body: Node2D):
		prompt.visible = true
		zone.set_meta("player_inside", true)
	)
	zone.body_exited.connect(func(_body: Node2D):
		prompt.visible = false
		zone.set_meta("player_inside", false)
	)
	zone.set_meta("callback", callback)
	zone.set_meta("player_inside", false)
	add_child(zone)

func _process(_delta: float) -> void:
	# ตรวจสอบการกดปุ่ม interact
	if Input.is_action_just_pressed("interact"):
		for child in get_children():
			if child is Area2D and child.has_meta("player_inside"):
				if child.get_meta("player_inside"):
					var cb = child.get_meta("callback")
					if cb is Callable:
						cb.call()
					break

# === Callbacks ===
func _on_next_mission() -> void:
	var gs = get_node("/root/GameSettings")
	gs.reset_all()
	gs.apply_passives()
	get_tree().change_scene_to_file("res://scenes/fight_scene.tscn")

func _on_view_passives() -> void:
	var gs = get_node("/root/GameSettings")
	var popup := CanvasLayer.new()
	popup.layer = 80
	popup.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(popup)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	popup.add_child(bg)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-120, -80)
	panel.custom_minimum_size = Vector2(240, 160)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.18, 0.95)
	style.border_color = Color(1.0, 0.85, 0.2)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	popup.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🛡 Unlocked Passives"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	vbox.add_child(title)

	if gs.unlocked_passives.is_empty():
		var empty := Label.new()
		empty.text = "No passives unlocked yet."
		empty.add_theme_font_size_override("font_size", 10)
		empty.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		vbox.add_child(empty)
	else:
		for pid in gs.unlocked_passives:
			var lbl := Label.new()
			lbl.text = "• " + pid.replace("passive_", "").to_upper()
			lbl.add_theme_font_size_override("font_size", 10)
			lbl.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
			vbox.add_child(lbl)

	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.custom_minimum_size = Vector2(80, 24)
	close_btn.pressed.connect(func(): popup.queue_free())
	vbox.add_child(close_btn)

func _on_system_info() -> void:
	var gs = get_node("/root/GameSettings")
	var popup := CanvasLayer.new()
	popup.layer = 80
	add_child(popup)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	popup.add_child(bg)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-100, -60)
	panel.custom_minimum_size = Vector2(200, 120)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.18, 0.95)
	style.border_color = Color(0.4, 0.6, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	popup.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "ℹ System Info"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	vbox.add_child(title)

	var info := Label.new()
	info.text = "Kills: " + str(gs.total_kills) + "\nPassives: " + str(gs.unlocked_passives.size()) + "\nOS: AntiVirus v2.1"
	info.add_theme_font_size_override("font_size", 10)
	info.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	vbox.add_child(info)

	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.custom_minimum_size = Vector2(80, 24)
	close_btn.pressed.connect(func(): popup.queue_free())
	vbox.add_child(close_btn)
