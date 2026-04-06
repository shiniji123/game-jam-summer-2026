# ============================================================
# boss_enemy.gd — บอส (มี pattern โจมตีหลายแบบ)
# ============================================================
# extends EnemyBase เพิ่มระบบ State Machine สำหรับ pattern:
# CHASE → วิ่งเข้าหา player
# CHARGE → พุ่งชาร์จเข้าหา player
# SHOOT → หยุดแล้วยิงกระสุนรอบทิศ
# SUMMON → เรียกลูกน้อง
# IDLE → หยุดพักระหว่าง pattern
# ============================================================
class_name BossEnemy
extends EnemyBase

# === สัญญาณ ===
signal boss_defeated()

# === State Machine ===
enum BossState { CHASE, CHARGE, SHOOT, SUMMON, IDLE }
var current_state: BossState = BossState.CHASE
var state_timer: float = 0.0

# === ค่าบอส ===
var charge_speed: float = 300.0
var charge_direction: Vector2 = Vector2.ZERO
var boss_projectile_damage: float = 15.0
var patterns_used: int = 0  # นับ pattern ที่ใช้แล้ว

# === ค่าเวลาแต่ละ state ===
const CHASE_DURATION: float = 3.0
const CHARGE_DURATION: float = 0.5
const SHOOT_DURATION: float = 1.0
const SUMMON_DURATION: float = 1.5
const IDLE_DURATION: float = 1.0

func _ready() -> void:
	# ตั้งค่าบอสให้ใหญ่กว่าและสีต่าง
	body_radius = 24.0
	body_color = Color(0.6, 0.1, 0.8)  # สีม่วง
	# เรียก parent _ready (สร้าง components ทั้งหมด)
	super._ready()
	_apply_boss_settings()
	# เริ่มด้วย chase
	_change_state(BossState.CHASE)

func _apply_boss_settings() -> void:
	if not has_node("/root/GameSettings"):
		return
	var gs = get_node("/root/GameSettings")
	move_speed = gs.boss_speed
	contact_damage = gs.boss_damage
	enemy_hp = gs.boss_hp
	charge_speed = gs.boss_charge_speed
	boss_projectile_damage = gs.boss_projectile_damage
	if health_comp:
		health_comp.set_max_hp(enemy_hp, true)
	if hitbox:
		hitbox.damage = contact_damage
	# HP bar ใหญ่ขึ้น
	if hp_bar:
		hp_bar.size = Vector2(40, 5)
		hp_bar.position = Vector2(-20, -body_radius - 10)
		hp_bar.visible = true  # แสดง HP bar ตลอด

func _physics_process(delta: float) -> void:
	if is_dead:
		_handle_death_anim(delta)
		return
	if target == null or not is_instance_valid(target):
		return
	state_timer += delta
	match current_state:
		BossState.CHASE:
			_state_chase(delta)
		BossState.CHARGE:
			_state_charge(delta)
		BossState.SHOOT:
			_state_shoot(delta)
		BossState.SUMMON:
			_state_summon(delta)
		BossState.IDLE:
			_state_idle(delta)
	move_and_slide()
	queue_redraw()

# === State: วิ่งเข้าหา Player ===
func _state_chase(_delta: float) -> void:
	var dir := (target.global_position - global_position).normalized()
	velocity = dir * move_speed
	if state_timer >= CHASE_DURATION:
		_next_pattern()

# === State: พุ่งชาร์จ ===
func _state_charge(_delta: float) -> void:
	velocity = charge_direction * charge_speed
	if state_timer >= CHARGE_DURATION:
		_change_state(BossState.IDLE)

# === State: ยิงกระสุนรอบทิศ ===
func _state_shoot(_delta: float) -> void:
	velocity = Vector2.ZERO
	if state_timer >= SHOOT_DURATION:
		_fire_boss_projectiles()
		_change_state(BossState.IDLE)

# === State: เรียกลูกน้อง ===
func _state_summon(_delta: float) -> void:
	velocity = Vector2.ZERO
	if state_timer >= SUMMON_DURATION:
		_spawn_minions()
		_change_state(BossState.IDLE)

# === State: หยุดพัก ===
func _state_idle(_delta: float) -> void:
	velocity = Vector2.ZERO
	if state_timer >= IDLE_DURATION:
		_change_state(BossState.CHASE)

# === เลือก pattern ถัดไป ===
func _next_pattern() -> void:
	patterns_used += 1
	# สลับระหว่าง charge, shoot, summon
	var pattern := patterns_used % 3
	match pattern:
		0: # Charge
			charge_direction = (target.global_position - global_position).normalized()
			_change_state(BossState.CHARGE)
		1: # Shoot
			_change_state(BossState.SHOOT)
		2: # Summon
			_change_state(BossState.SUMMON)

# === เปลี่ยน state ===
func _change_state(new_state: BossState) -> void:
	current_state = new_state
	state_timer = 0.0

# === ยิงกระสุนรอบทิศ (8 ทิศ) ===
func _fire_boss_projectiles() -> void:
	var proj_scene = preload("res://scenes/combat/projectile.tscn")
	for i in range(8):
		var angle := (PI * 2.0 / 8.0) * i
		var dir := Vector2(cos(angle), sin(angle))
		var proj = proj_scene.instantiate()
		proj.setup(boss_projectile_damage, 200.0, dir, 0)
		proj.global_position = global_position
		# กระสุนบอสเป็นสีม่วง (เปลี่ยน layer ให้โดน Player)
		proj.collision_layer = 8   # Layer 4 = Enemy Projectile
		proj.collision_mask = 1    # Layer 1 = Player
		proj.modulate = Color(0.8, 0.3, 1.0)
		var container = get_tree().get_first_node_in_group("projectile_container")
		if container:
			container.add_child(proj)
		else:
			get_tree().current_scene.add_child(proj)

# === เรียกลูกน้อง (3 ตัว) ===
func _spawn_minions() -> void:
	var spawner = get_tree().get_first_node_in_group("enemy_spawner")
	if spawner and spawner.has_method("spawn_enemy_at"):
		for i in range(3):
			var offset := Vector2(randf_range(-80, 80), randf_range(-80, 80))
			spawner.spawn_enemy_at(global_position + offset)

# === Override: เมื่อตาย ===
func _on_died() -> void:
	super._on_died()
	boss_defeated.emit()

# === Override: วาดรูปบอส (ใหญ่กว่า + หนาม) ===
func _draw() -> void:
	if is_dead:
		return
	# เงาด้านนอก
	draw_circle(Vector2.ZERO, body_radius + 4, Color(0.6, 0.1, 0.8, 0.2))
	# ตัวหลัก
	draw_circle(Vector2.ZERO, body_radius, body_color)
	# หนาม 6 อัน
	for i in range(6):
		var angle := (PI * 2.0 / 6.0) * i
		var spike_start := Vector2(cos(angle), sin(angle)) * body_radius
		var spike_end := Vector2(cos(angle), sin(angle)) * (body_radius + 10)
		draw_line(spike_start, spike_end, Color(0.8, 0.3, 1.0), 3.0)
	# ตา (ธีม AI)
	draw_circle(Vector2(-7, -5), 5, Color(1.0, 0.3, 0.3))
	draw_circle(Vector2(7, -5), 5, Color(1.0, 0.3, 0.3))
	draw_circle(Vector2(-7, -5), 2, Color.WHITE)
	draw_circle(Vector2(7, -5), 2, Color.WHITE)
