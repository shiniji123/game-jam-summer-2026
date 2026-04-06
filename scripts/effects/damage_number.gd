# ============================================================
# damage_number.gd — เลข Damage ลอยขึ้นเมื่อตีโดน
# ============================================================
# สร้างเมื่อกระสุนชนศัตรู แสดงตัวเลข damage ลอยขึ้น + fade out
# ============================================================
class_name DamageNumber
extends Node2D

var damage_value: float = 0.0
var float_speed: float = 50.0    # ความเร็วลอยขึ้น
var lifetime: float = 0.8        # ระยะเวลาแสดง
var timer: float = 0.0
var label: Label = null

func _ready() -> void:
	# สร้าง Label แสดงตัวเลข
	label = Label.new()
	label.text = str(int(damage_value))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# ตั้ง font size ใหญ่
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.2))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 3)
	# จัดกึ่งกลาง
	label.position = Vector2(-20, -10)
	add_child(label)

# === ตั้งค่า (เรียกก่อน add_child) ===
func setup(dmg: float, pos: Vector2) -> void:
	damage_value = dmg
	global_position = pos + Vector2(randf_range(-10, 10), -15)

func _process(delta: float) -> void:
	timer += delta
	# ลอยขึ้น
	position.y -= float_speed * delta
	# Fade out
	var alpha := 1.0 - (timer / lifetime)
	modulate.a = maxf(0.0, alpha)
	# ขยายเล็กน้อยตอนเริ่ม
	if timer < 0.1:
		scale = Vector2.ONE * lerpf(1.5, 1.0, timer / 0.1)
	# ทำลายเมื่อหมดเวลา
	if timer >= lifetime:
		queue_free()
