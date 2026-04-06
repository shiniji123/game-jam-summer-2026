# ============================================================
# hud.gd — HUD แสดงข้อมูลระหว่างเล่น
# ============================================================
# แสดง: HP Bar, Wave Counter, Kill Counter, Boss HP Bar,
#        ข้อความเตือน Wave ใหม่
# สร้าง UI nodes ด้วยโค้ดทั้งหมด (ไม่ต้องใช้ .tscn)
# ============================================================
class_name GameHUD
extends CanvasLayer

# === UI Nodes ===
var hp_bar: ProgressBar = null
var hp_label: Label = null
var wave_label: Label = null
var kill_label: Label = null
var wave_announce: Label = null
var boss_hp_bar: ProgressBar = null
var boss_name_label: Label = null
var xp_bar: ProgressBar = null
var level_label: Label = null
var announce_timer: float = 0.0

func _ready() -> void:
	layer = 10  # ให้อยู่บนสุด
	_create_ui()

func _create_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var vbox := VBoxContainer.new()
	margin.add_child(vbox)

	# --- HP Bar ---
	var hp_container := HBoxContainer.new()
	hp_container.add_theme_constant_override("separation", 8)
	vbox.add_child(hp_container)

	var hp_icon := Label.new()
	hp_icon.text = "❤"
	hp_icon.add_theme_font_size_override("font_size", 18)
	hp_container.add_child(hp_icon)

	hp_bar = ProgressBar.new()
	hp_bar.max_value = 100
	hp_bar.value = 100
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(180, 16)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.15, 0.15, 0.2, 0.9)
	bg.corner_radius_top_left = 4
	bg.corner_radius_top_right = 4
	bg.corner_radius_bottom_left = 4
	bg.corner_radius_bottom_right = 4
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.2, 0.9, 0.3)
	fill.corner_radius_top_left = 4
	fill.corner_radius_top_right = 4
	fill.corner_radius_bottom_left = 4
	fill.corner_radius_bottom_right = 4
	hp_bar.add_theme_stylebox_override("background", bg)
	hp_bar.add_theme_stylebox_override("fill", fill)
	hp_container.add_child(hp_bar)

	hp_label = Label.new()
	hp_label.text = "100 / 100"
	hp_label.add_theme_font_size_override("font_size", 14)
	hp_label.add_theme_color_override("font_color", Color.WHITE)
	hp_container.add_child(hp_label)

	# --- Wave + Kill ---
	var info_box := HBoxContainer.new()
	info_box.add_theme_constant_override("separation", 20)
	vbox.add_child(info_box)

	wave_label = Label.new()
	wave_label.text = "Wave: 1"
	wave_label.add_theme_font_size_override("font_size", 14)
	wave_label.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
	info_box.add_child(wave_label)

	kill_label = Label.new()
	kill_label.text = "Kills: 0"
	kill_label.add_theme_font_size_override("font_size", 14)
	kill_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	info_box.add_child(kill_label)

	level_label = Label.new()
	level_label.text = "Lv.1"
	level_label.add_theme_font_size_override("font_size", 14)
	level_label.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
	info_box.add_child(level_label)

	# --- XP Bar ---
	var xp_container := HBoxContainer.new()
	xp_container.add_theme_constant_override("separation", 8)
	vbox.add_child(xp_container)

	var xp_icon := Label.new()
	xp_icon.text = "⬆"
	xp_icon.add_theme_font_size_override("font_size", 12)
	xp_container.add_child(xp_icon)

	xp_bar = ProgressBar.new()
	xp_bar.max_value = 50
	xp_bar.value = 0
	xp_bar.show_percentage = false
	xp_bar.custom_minimum_size = Vector2(160, 8)
	var xp_bg := StyleBoxFlat.new()
	xp_bg.bg_color = Color(0.1, 0.1, 0.15, 0.9)
	xp_bg.set_corner_radius_all(3)
	var xp_fill := StyleBoxFlat.new()
	xp_fill.bg_color = Color(0.2, 0.7, 1.0)
	xp_fill.set_corner_radius_all(3)
	xp_bar.add_theme_stylebox_override("background", xp_bg)
	xp_bar.add_theme_stylebox_override("fill", xp_fill)
	xp_container.add_child(xp_bar)

	# --- Spacer ---
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	# --- Wave Announce (กลางจอ) ---
	wave_announce = Label.new()
	wave_announce.text = ""
	wave_announce.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_announce.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wave_announce.add_theme_font_size_override("font_size", 28)
	wave_announce.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2))
	wave_announce.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	wave_announce.add_theme_constant_override("outline_size", 4)
	wave_announce.set_anchors_preset(Control.PRESET_CENTER)
	wave_announce.visible = false
	add_child(wave_announce)

	# --- Boss HP Bar (ด้านล่างจอ) ---
	var boss_container := VBoxContainer.new()
	boss_container.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	boss_container.position.y = -60
	boss_container.visible = false
	boss_container.name = "BossContainer"
	add_child(boss_container)

	boss_name_label = Label.new()
	boss_name_label.text = "⚠ MALWARE CORE ⚠"
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.add_theme_font_size_override("font_size", 16)
	boss_name_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	boss_container.add_child(boss_name_label)

	boss_hp_bar = ProgressBar.new()
	boss_hp_bar.max_value = 100
	boss_hp_bar.value = 100
	boss_hp_bar.show_percentage = false
	boss_hp_bar.custom_minimum_size = Vector2(400, 12)
	var bbg := StyleBoxFlat.new()
	bbg.bg_color = Color(0.2, 0.1, 0.1, 0.9)
	bbg.corner_radius_top_left = 3
	bbg.corner_radius_top_right = 3
	bbg.corner_radius_bottom_left = 3
	bbg.corner_radius_bottom_right = 3
	var bfill := StyleBoxFlat.new()
	bfill.bg_color = Color(0.9, 0.2, 0.2)
	bfill.corner_radius_top_left = 3
	bfill.corner_radius_top_right = 3
	bfill.corner_radius_bottom_left = 3
	bfill.corner_radius_bottom_right = 3
	boss_hp_bar.add_theme_stylebox_override("background", bbg)
	boss_hp_bar.add_theme_stylebox_override("fill", bfill)
	boss_container.add_child(boss_hp_bar)

func _process(delta: float) -> void:
	# อัพเดท kill counter จาก GameSettings
	if has_node("/root/GameSettings"):
		var gs = get_node("/root/GameSettings")
		kill_label.text = "Kills: " + str(gs.total_kills)
		# XP Bar
		if xp_bar:
			xp_bar.max_value = gs.xp_to_next_level
			xp_bar.value = gs.player_xp
		if level_label:
			level_label.text = "Lv." + str(gs.player_level)
	# ซ่อน wave announce หลัง 2 วินาที
	if wave_announce.visible:
		announce_timer += delta
		if announce_timer >= 2.0:
			wave_announce.visible = false

# === อัพเดท HP Bar ===
func update_hp(current: float, max_val: float) -> void:
	if hp_bar:
		hp_bar.max_value = max_val
		hp_bar.value = current
		hp_label.text = str(int(current)) + " / " + str(int(max_val))
		# เปลี่ยนสีเมื่อ HP ต่ำ
		var fill_style: StyleBoxFlat = hp_bar.get_theme_stylebox("fill")
		if current / max_val <= 0.3:
			fill_style.bg_color = Color(0.9, 0.2, 0.2)
		elif current / max_val <= 0.6:
			fill_style.bg_color = Color(0.9, 0.7, 0.2)
		else:
			fill_style.bg_color = Color(0.2, 0.9, 0.3)

# === ประกาศ Wave ใหม่ ===
func announce_wave(wave_number: int, wave_name: String) -> void:
	wave_label.text = "Wave: " + str(wave_number)
	wave_announce.text = wave_name
	wave_announce.visible = true
	announce_timer = 0.0

# === แสดง Boss HP ===
func show_boss_hp(visible_flag: bool) -> void:
	var bc = get_node_or_null("BossContainer")
	if bc:
		bc.visible = visible_flag

func update_boss_hp(current: float, max_val: float) -> void:
	if boss_hp_bar:
		boss_hp_bar.max_value = max_val
		boss_hp_bar.value = current
