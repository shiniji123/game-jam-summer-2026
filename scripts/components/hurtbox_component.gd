# ============================================================
# hurtbox_component.gd — Component พื้นที่รับดาเมจ (Damage Receiver)
# ============================================================
# ติดกับ Entity ที่ "รับ" ดาเมจ เช่น Player, Enemy
# เมื่อ HitboxComponent เข้ามาในพื้นที่ → จะส่ง signal hurt
# และลด HP จาก HealthComponent อัตโนมัติ (ถ้าเชื่อมไว้)
# ============================================================
class_name HurtboxComponent
extends Area2D

# === สัญญาณ ===
signal hurt(damage: float, attacker: Node)  # ส่งเมื่อโดนตี

# === เชื่อมกับ HealthComponent เพื่อลด HP อัตโนมัติ ===
var health_component: HealthComponent = null

# === สถานะ I-frame (ไม่โดน damage ชั่วคราว) ===
var is_invincible: bool = false

func _ready() -> void:
	# เชื่อม signal เมื่อ Area อื่นเข้ามา
	area_entered.connect(_on_area_entered)
	# พยายามหา HealthComponent จาก parent อัตโนมัติ
	_find_health_component()

# === หา HealthComponent จาก parent node ===
func _find_health_component() -> void:
	var parent = get_parent()
	if parent:
		for child in parent.get_children():
			if child is HealthComponent:
				health_component = child
				break

# === เมื่อ Area เข้ามาสัมผัส ===
func _on_area_entered(area: Area2D) -> void:
	# ถ้ากำลัง invincible → ไม่รับ damage
	if is_invincible:
		return
	# เช็คว่าเป็น HitboxComponent หรือไม่
	if area is HitboxComponent:
		var hitbox := area as HitboxComponent
		var damage_amount: float = hitbox.damage
		var attacker: Node = hitbox.get_parent()
		# ส่งสัญญาณว่าโดนตี
		hurt.emit(damage_amount, attacker)
		# ลด HP อัตโนมัติถ้ามี HealthComponent
		if health_component:
			health_component.take_damage(damage_amount)

# === เปิด I-frame ชั่วคราว ===
func start_invincibility(duration: float) -> void:
	is_invincible = true
	# สร้าง timer แล้วรอจนหมดเวลา
	var timer := get_tree().create_timer(duration)
	await timer.timeout
	is_invincible = false
