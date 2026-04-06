# ============================================================
# augment_screen.gd — หน้าจอเลือก Augment หลังชนะ Boss
# ============================================================
# แสดง 3 ตัวเลือก, เลือกได้ 1, แต่ละตัวเลือก Reroll ได้ 1 ครั้ง
# ============================================================
class_name AugmentScreen
extends CanvasLayer

signal augment_selected(augment: AugmentData)

var augment_pool: Array[AugmentData] = []
var displayed_augments: Array[AugmentData] = []
var reroll_used: Array[bool] = [false, false, false]  # แต่ละช่อง reroll แล้วหรือยัง
var card_containers: Array[PanelContainer] = []
var reroll_buttons: Array[Button] = []

func _ready() -> void:
	layer = 20
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	augment_pool = AugmentData.create_augment_pool()
	_create_ui()

func _create_ui() -> void:
	# พื้นหลังมืด
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.75)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# หัวข้อ
	var title := Label.new()
	title.text = "🏆 Choose Augment"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(-80, 15)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 4)
	add_child(title)

	# Container สำหรับ 3 การ์ด
	var hbox := HBoxContainer.new()
	hbox.name = "CardContainer"
	hbox.set_anchors_preset(Control.PRESET_CENTER)
	hbox.position = Vector2(-215, -85)
	hbox.add_theme_constant_override("separation", 20)
	add_child(hbox)

	# สร้าง 3 การ์ด
	for i in range(3):
		var card := _create_card(i)
		hbox.add_child(card)
		card_containers.append(card)

func _create_card(index: int) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(130, 160)
	card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.1, 0.18, 0.95)
	style.border_color = Color(0.5, 0.4, 0.7)
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	card.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(vbox)

	# ไอคอนสี
	var icon := ColorRect.new()
	icon.name = "Icon"
	icon.custom_minimum_size = Vector2(24, 24)
	icon.color = Color.WHITE
	vbox.add_child(icon)

	# ชื่อ
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = "Augment Name"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(name_label)

	# คำอธิบาย
	var desc_label := Label.new()
	desc_label.name = "DescLabel"
	desc_label.text = "Description"
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.add_theme_font_size_override("font_size", 9)
	desc_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8))
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(desc_label)

	# ปุ่มเลือก
	var select_btn := Button.new()
	select_btn.name = "SelectBtn"
	select_btn.text = "Select"
	select_btn.custom_minimum_size = Vector2(80, 24)
	select_btn.pressed.connect(_on_select.bind(index))
	vbox.add_child(select_btn)

	# ปุ่ม Reroll
	var reroll_btn := Button.new()
	reroll_btn.name = "RerollBtn"
	reroll_btn.text = "🎲 Reroll (1)"
	reroll_btn.custom_minimum_size = Vector2(80, 20)
	reroll_btn.add_theme_font_size_override("font_size", 9)
	reroll_btn.pressed.connect(_on_reroll.bind(index))
	vbox.add_child(reroll_btn)
	reroll_buttons.append(reroll_btn)

	return card

# === แสดงหน้าจอ Augment ===
func show_augments() -> void:
	reroll_used = [false, false, false]
	# สุ่ม 3 augment จาก pool
	displayed_augments = _pick_random_augments(3)
	_update_cards()
	visible = true
	get_tree().paused = true
	# อัพเดทปุ่ม reroll
	for btn in reroll_buttons:
		btn.text = "🎲 Reroll (1)"
		btn.disabled = false

# === สุ่ม augment จาก pool ===
func _pick_random_augments(count: int) -> Array[AugmentData]:
	var pool_copy := augment_pool.duplicate()
	pool_copy.shuffle()
	var result: Array[AugmentData] = []
	for i in range(mini(count, pool_copy.size())):
		result.append(pool_copy[i])
	return result

# === อัพเดทการ์ดตามข้อมูล augment ===
func _update_cards() -> void:
	for i in range(mini(3, displayed_augments.size())):
		var aug := displayed_augments[i]
		var card := card_containers[i]
		# หา children
		var margin = card.get_child(0)
		var vbox = margin.get_child(0)
		var icon: ColorRect = vbox.get_node("Icon")
		var name_lbl: Label = vbox.get_node("NameLabel")
		var desc_lbl: Label = vbox.get_node("DescLabel")
		# อัพเดทข้อมูล
		icon.color = aug.icon_color
		name_lbl.text = aug.augment_name
		desc_lbl.text = aug.description
		# อัพเดทสีขอบการ์ด
		var style: StyleBoxFlat = card.get_theme_stylebox("panel").duplicate()
		style.border_color = aug.icon_color.darkened(0.3)
		card.add_theme_stylebox_override("panel", style)

# === เมื่อกด เลือก ===
func _on_select(index: int) -> void:
	if index >= displayed_augments.size():
		return
	var selected := displayed_augments[index]
	selected.apply()
	get_tree().paused = false
	visible = false
	augment_selected.emit(selected)

# === เมื่อกด Reroll ===
func _on_reroll(index: int) -> void:
	if reroll_used[index]:
		return
	reroll_used[index] = true
	# หา augment ใหม่ที่ไม่ซ้ำกับที่แสดงอยู่
	var used_ids: Array[String] = []
	for aug in displayed_augments:
		used_ids.append(aug.id)
	var available: Array[AugmentData] = []
	for aug in augment_pool:
		if aug.id not in used_ids:
			available.append(aug)
	if available.size() > 0:
		available.shuffle()
		displayed_augments[index] = available[0]
		_update_cards()
	# ปิดปุ่ม reroll
	reroll_buttons[index].text = "🎲 Used"
	reroll_buttons[index].disabled = true
