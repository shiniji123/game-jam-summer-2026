# ============================================================
# health_component.gd — Component จัดการพลังชีวิต (HP)
# ============================================================
# ใช้ได้กับทั้ง Player, Enemy, และ Boss
# แค่เพิ่ม Node นี้เป็น child แล้วเชื่อม signal ได้เลย
# ============================================================
class_name HealthComponent
extends Node

# === สัญญาณ ===
signal health_changed(current_hp: float, max_hp: float)  # HP เปลี่ยน
signal died()  # HP ถึง 0

# === ค่าตั้งต้น ===
@export var max_hp: float = 100.0  # พลังชีวิตสูงสุด
var current_hp: float              # พลังชีวิตปัจจุบัน

func _ready() -> void:
	# ตั้ง HP เริ่มต้นเป็นค่าสูงสุด
	current_hp = max_hp

# === รับ damage ===
func take_damage(amount: float) -> void:
	if current_hp <= 0.0:
		return
	current_hp = maxf(0.0, current_hp - amount)
	health_changed.emit(current_hp, max_hp)
	if current_hp <= 0.0:
		died.emit()

# === ฟื้นฟู HP ===
func heal(amount: float) -> void:
	current_hp = minf(max_hp, current_hp + amount)
	health_changed.emit(current_hp, max_hp)

# === ตั้งค่า HP ใหม่ (เช่น เมื่อได้ Augment เพิ่ม max HP) ===
func set_max_hp(new_max: float, heal_to_full: bool = false) -> void:
	max_hp = new_max
	if heal_to_full:
		current_hp = max_hp
	else:
		current_hp = minf(current_hp, max_hp)
	health_changed.emit(current_hp, max_hp)

# === เช็คว่ายังมีชีวิตอยู่ไหม ===
func is_alive() -> bool:
	return current_hp > 0.0

# === คืนค่า HP เป็นเปอร์เซ็นต์ (0.0 - 1.0) ===
func get_hp_percent() -> float:
	if max_hp <= 0.0:
		return 0.0
	return current_hp / max_hp
