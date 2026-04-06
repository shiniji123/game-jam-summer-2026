# ============================================================
# projectile.gd — กระสุนที่ Player ยิงออกไป
# ============================================================
# เคลื่อนที่ตรงไปตามทิศทางที่กำหนด
# ทำ damage เมื่อชนศัตรู, ทำลายตัวเองเมื่อออกนอกจอ
# รองรับ pierce (ทะลุศัตรูหลายตัว)
# ============================================================
class_name Projectile
extends Area2D

# === ค่ากระสุน ===
var damage: float = 10.0
var speed: float = 300.0
var direction: Vector2 = Vector2.RIGHT
var pierce_remaining: int = 0  # จำนวนทะลุที่เหลือ
var max_lifetime: float = 5.0  # ทำลายตัวเองหลัง 5 วินาที

# === Internal ===
var lifetime: float = 0.0

func _ready() -> void:
	# เชื่อม signal เมื่อชนกับ Area อื่น
	area_entered.connect(_on_area_entered)
	# วาดรูปกระสุน (วงกลมเรืองแสง สี Cyan ธีม AI)
	queue_redraw()

# === ตั้งค่ากระสุน (เรียกจาก WeaponSystem ก่อน add_child) ===
func setup(dmg: float, spd: float, dir: Vector2, pierce: int = 0) -> void:
	damage = dmg
	speed = spd
	direction = dir.normalized()
	pierce_remaining = pierce
	# หมุนกระสุนให้หันไปตามทิศทาง
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	# เคลื่อนที่ตามทิศทาง
	position += direction * speed * delta
	# เช็คอายุกระสุน
	lifetime += delta
	if lifetime >= max_lifetime:
		queue_free()

# === วาดรูปกระสุน (วงกลมเรืองแสง สี Cyan) ===
func _draw() -> void:
	# วงกลมด้านนอก (เรือง)
	draw_circle(Vector2.ZERO, 7.0, Color(0.0, 1.0, 1.0, 0.3))
	# วงกลมกลาง
	draw_circle(Vector2.ZERO, 5.0, Color(0.0, 1.0, 1.0, 0.6))
	# แกนกลาง (สว่างสุด)
	draw_circle(Vector2.ZERO, 3.0, Color(0.8, 1.0, 1.0, 1.0))

# === เมื่อชนกับ Area อื่น (ศัตรูมี HurtboxComponent) ===
func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		var hurtbox = area as HurtboxComponent
		# ตรวจสอบว่า hurtbox ไม่ได้อยู่ใน invincible
		if not hurtbox.is_invincible:
			# ลด HP โดยตรงผ่าน HealthComponent
			if hurtbox.health_component:
				hurtbox.health_component.take_damage(damage)
			# ส่ง signal hurt เพื่อให้ enemy แสดง effect (flash, hp bar)
			hurtbox.hurt.emit(damage, self)
		# สร้าง damage number
		_spawn_damage_number(area.global_position)
		# เช็ค pierce
		if pierce_remaining <= 0:
			queue_free()
		else:
			pierce_remaining -= 1

# === สร้างเลข damage ลอยขึ้น ===
func _spawn_damage_number(pos: Vector2) -> void:
	var dmg_scene = preload("res://scenes/effects/damage_number.tscn")
	var dmg_num = dmg_scene.instantiate()
	dmg_num.setup(damage, pos)
	get_tree().current_scene.add_child(dmg_num)
