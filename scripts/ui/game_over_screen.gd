# ============================================================
# game_over_screen.gd — หน้าจอ Game Over
# ============================================================
# แสดงเมื่อ Player ตาย พร้อมสถิติและปุ่ม Retry
# ============================================================
class_name GameOverScreen
extends CanvasLayer

signal retry_pressed()

var panel: PanelContainer = null

func _ready() -> void:
	layer = 20
	visible = false
	_create_ui()

func _create_ui() -> void:
	# พื้นหลังมืด
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(bg)

	# Panel ตรงกลาง
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(300, 250)
	panel.position = Vector2(-150, -125)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.05, 0.15, 0.95)
	style.border_color = Color(0.8, 0.2, 0.2)
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.border_width_left = 3
	style.border_width_right = 3
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)

	# หัวข้อ
	var title := Label.new()
	title.text = "GAME OVER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	vbox.add_child(title)

	# สถิติ
	var stats := Label.new()
	stats.name = "StatsLabel"
	stats.text = "Kills: 0\nWave: 1"
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_size_override("font_size", 16)
	stats.add_theme_color_override("font_color", Color(0.8, 0.8, 0.9))
	vbox.add_child(stats)

	# ปุ่ม Retry
	var retry_btn := Button.new()
	retry_btn.text = "🔄 Retry"
	retry_btn.custom_minimum_size = Vector2(200, 40)
	retry_btn.add_theme_font_size_override("font_size", 18)
	retry_btn.pressed.connect(_on_retry)
	vbox.add_child(retry_btn)

# === แสดง Game Over ===
func show_game_over() -> void:
	visible = true
	# อัพเดทสถิิ
	if has_node("/root/GameSettings"):
		var gs = get_node("/root/GameSettings")
		var stats_label = panel.get_node("VBoxContainer/StatsLabel") if panel else null
		if stats_label == null:
			# หาจาก children
			for child in panel.get_children():
				if child is VBoxContainer:
					for sub in child.get_children():
						if sub.name == "StatsLabel":
							stats_label = sub
							break
		if stats_label:
			stats_label.text = "Kills: " + str(gs.total_kills) + "\nWave: " + str(gs.current_wave)
	# หยุดเกม
	get_tree().paused = true

func _on_retry() -> void:
	get_tree().paused = false
	retry_pressed.emit()
