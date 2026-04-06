# ============================================================
# passive_screen.gd — หน้าเลือก Passive Skill หลังชนะ Boss
# ============================================================
# แสดง 3 Passive Skill ให้เลือก — OP กว่า Augment ปกติ
# เก็บถาวรข้ามด่าน (ต่อ save slot)
# ============================================================
class_name PassiveScreen
extends CanvasLayer

signal passive_selected(passive_id: String)

var passive_pool: Array = []
var displayed_passives: Array = []

func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	passive_pool = PassiveData.create_pool()
	# กรองออก passive ที่ปลดล็อคแล้ว
	var gs = get_node("/root/GameSettings")
	var available: Array = []
	for p in passive_pool:
		if not gs.unlocked_passives.has(p.id):
			available.append(p)
	available.shuffle()
	# เลือก 3 ตัว (หรือน้อยกว่าถ้าไม่พอ)
	for i in range(mini(3, available.size())):
		displayed_passives.append(available[i])
	_create_ui()

func _create_ui() -> void:
	# พื้นหลังมืด
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(bg)

	# หัวข้อ
	var title := Label.new()
	title.text = "⭐ PASSIVE SKILL UNLOCKED ⭐"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(-140, 15)
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 4)
	add_child(title)

	var sub := Label.new()
	sub.text = "These skills are PERMANENT across stages!"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.set_anchors_preset(Control.PRESET_CENTER_TOP)
	sub.position = Vector2(-140, 38)
	sub.add_theme_font_size_override("font_size", 9)
	sub.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
	sub.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sub)

	# Cards container
	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_CENTER)
	hbox.position = Vector2(-215, -70)
	hbox.add_theme_constant_override("separation", 20)
	add_child(hbox)

	for i in range(displayed_passives.size()):
		var card := _create_card(displayed_passives[i], i)
		hbox.add_child(card)

func _create_card(passive: PassiveData, index: int) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(130, 160)
	card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.05, 0.15, 0.95)
	style.border_color = Color(1.0, 0.85, 0.2)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	card.add_child(vbox)

	# ไอคอนสี (ใหญ่กว่า Augment เพื่อแสดงความ OP)
	var icon := ColorRect.new()
	icon.custom_minimum_size = Vector2(32, 32)
	icon.color = passive.icon_color
	vbox.add_child(icon)

	# ⭐ badge
	var star := Label.new()
	star.text = "★ PASSIVE ★"
	star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	star.add_theme_font_size_override("font_size", 8)
	star.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	vbox.add_child(star)

	# ชื่อ
	var name_label := Label.new()
	name_label.text = passive.display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 10)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(name_label)

	# คำอธิบาย
	var desc := Label.new()
	desc.text = passive.description
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 8)
	desc.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(desc)

	# ปุ่มเลือก
	var btn := Button.new()
	btn.text = "Unlock"
	btn.custom_minimum_size = Vector2(80, 24)
	btn.pressed.connect(_on_select.bind(index))
	vbox.add_child(btn)

	return card

func _on_select(index: int) -> void:
	if index >= displayed_passives.size():
		return
	var passive = displayed_passives[index]
	# บันทึกลง GameSettings (ถาวรข้ามด่าน)
	var gs = get_node("/root/GameSettings")
	if not gs.unlocked_passives.has(passive.id):
		gs.unlocked_passives.append(passive.id)
	# ส่งสัญญาณ
	passive_selected.emit(passive.id)
	# ลบ UI
	visible = false
	get_tree().paused = false
