# ============================================================
# screen_shake.gd — ระบบสั่นกล้องเมื่อเกิดเหตุการณ์สำคัญ
# ============================================================
# ใช้กับ Camera2D — เรียก shake() เพื่อให้กล้องสั่น
# ============================================================
class_name ScreenShake
extends Camera2D

var shake_intensity: float = 0.0
var shake_decay: float = 5.0  # ความเร็วที่ shake ลดลง

func _process(delta: float) -> void:
	if shake_intensity > 0.0:
		# เลื่อน offset สุ่มตาม intensity
		offset = Vector2(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity)
		)
		# ลด intensity ทีละนิด
		shake_intensity = maxf(0.0, shake_intensity - shake_decay * delta)
	else:
		offset = Vector2.ZERO

# === เรียกเพื่อสั่นกล้อง ===
func shake(intensity: float = 5.0, decay: float = 5.0) -> void:
	shake_intensity = intensity
	shake_decay = decay
