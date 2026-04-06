# ============================================================
# victory_screen.gd — หน้าจอชนะหลังจัดการ Boss สำเร็จ
# ============================================================
class_name VictoryScreen
extends CanvasLayer

signal continue_pressed()

func _ready() -> void:
	layer = 20
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_create_ui()

func _create_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.position = Vector2(-150, -80)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	add_child(vbox)

	var title := Label.new()
	title.text = "🎉 VICTORY! 🎉"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 4)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Malware Core has been eliminated!"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	vbox.add_child(sub)

	var stats := Label.new()
	stats.name = "StatsLabel"
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_size_override("font_size", 14)
	stats.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	vbox.add_child(stats)

	var btn := Button.new()
	btn.text = "Continue →"
	btn.custom_minimum_size = Vector2(200, 40)
	btn.add_theme_font_size_override("font_size", 18)
	btn.pressed.connect(func(): continue_pressed.emit(); visible = false; get_tree().paused = false)
	vbox.add_child(btn)

func show_victory() -> void:
	visible = true
	get_tree().paused = true
	if has_node("/root/GameSettings"):
		var gs = get_node("/root/GameSettings")
		var stats_label = _find_node_by_name("StatsLabel")
		if stats_label:
			stats_label.text = "Total Kills: " + str(gs.total_kills)

func _find_node_by_name(node_name: String) -> Node:
	for child in get_children():
		var found := _search_recursive(child, node_name)
		if found:
			return found
	return null

func _search_recursive(node: Node, node_name: String) -> Node:
	if node.name == node_name:
		return node
	for child in node.get_children():
		var found := _search_recursive(child, node_name)
		if found:
			return found
	return null
