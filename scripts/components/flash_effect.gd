# ============================================================
# flash_effect.gd — Component เอฟเฟกต์ Flash เมื่อโดนโจมตี
# ============================================================
# เรียก flash() เพื่อให้ sprite เปลี่ยนเป็นสีขาว/แดงชั่วครู่
# ต้อง assign target_sprite ให้ชี้ไปที่ Sprite2D ที่ต้องการ flash
# ============================================================
class_name FlashEffect
extends Node

# === Sprite ที่จะ flash ===
var target_sprite: CanvasItem = null
# ShaderMaterial ที่สร้างขึ้น
var _flash_material: ShaderMaterial = null
# Shader ที่โหลดมา
var _shader: Shader = null

func _ready() -> void:
	# โหลด shader
	_shader = preload("res://assets/shaders/hit_flash.gdshader")

# === ตั้งค่า sprite ที่จะ flash (เรียกจาก parent ใน _ready) ===
func setup(sprite: CanvasItem) -> void:
	target_sprite = sprite
	if target_sprite:
		_flash_material = ShaderMaterial.new()
		_flash_material.shader = _shader
		_flash_material.set_shader_parameter("flash_intensity", 0.0)
		target_sprite.material = _flash_material

# === เรียกเพื่อ flash ===
func flash(duration: float = 0.1, color: Color = Color.WHITE) -> void:
	if not _flash_material:
		return
	# ตั้งค่าสีและเปิด flash
	_flash_material.set_shader_parameter("flash_color", color)
	_flash_material.set_shader_parameter("flash_intensity", 1.0)
	# รอตามระยะเวลาที่กำหนด
	await get_tree().create_timer(duration).timeout
	# ปิด flash
	if _flash_material:
		_flash_material.set_shader_parameter("flash_intensity", 0.0)
