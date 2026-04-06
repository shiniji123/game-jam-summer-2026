# ============================================================
# enemy_base.gd — ศัตรูพื้นฐาน (เดินตรงเข้าหา Player)
# ============================================================
# พฤติกรรม: วิ่งเข้าหา Player ตลอดเวลา (เหมือน Vampire Survivor)
# เมื่อชน Player → สร้าง damage ผ่าน Hitbox
# เมื่อ HP หมด → ตายพร้อม effect
# ============================================================
class_name EnemyBase
extends CharacterBody2D

# === สัญญาณ ===
signal enemy_died(enemy: EnemyBase)

# === ค่าศัตรู ===
var move_speed: float = 60.0
var contact_damage: float = 10.0
var enemy_hp: float = 30.0
var xp_value: int = 10  # XP ที่ได้เมื่อฆ่าศัตรูตัวนี้

# === Node References ===
var health_comp: HealthComponent = null
var hitbox: HitboxComponent = null
var hurtbox: HurtboxComponent = null
var flash_fx: FlashEffect = null
var hp_bar: ProgressBar = null

# === สถานะ ===
var target: Node2D = null  # Player ที่จะวิ่งเข้าหา
var is_dead: bool = false
var death_timer: float = 0.0
var body_color: Color = Color(1.0, 0.2, 0.2)  # สีแดง = virus
var body_radius: float = 12.0

func _ready() -> void:
	add_to_group("enemy")
	_create_components()
	_apply_game_settings()
	# หา Player
	await get_tree().process_frame
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target = players[0]

# === สร้าง component nodes ด้วยโค้ด ===
func _create_components() -> void:
	# --- HealthComponent ---
	health_comp = HealthComponent.new()
	health_comp.name = "HealthComponent"
	add_child(health_comp)
	health_comp.died.connect(_on_died)
	health_comp.health_changed.connect(_on_health_changed)

	# --- FlashEffect ---
	flash_fx = FlashEffect.new()
	flash_fx.name = "FlashEffect"
	add_child(flash_fx)

	# --- HitboxComponent (ทำ damage เมื่อชน Player) ---
	hitbox = HitboxComponent.new()
	hitbox.name = "Hitbox"
	hitbox.damage = contact_damage
	hitbox.collision_layer = 2   # Layer 2 = Enemy
	hitbox.collision_mask = 0
	var hitbox_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = body_radius
	hitbox_shape.shape = circle
	hitbox.add_child(hitbox_shape)
	add_child(hitbox)

	# --- HurtboxComponent (รับ damage จากกระสุน Player) ---
	hurtbox = HurtboxComponent.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 2   # Layer 2 = Enemy (ให้ Projectile ตรวจเจอ)
	hurtbox.collision_mask = 4   # Layer 3 = Player Projectile
	hurtbox.monitoring = true
	var hurtbox_shape := CollisionShape2D.new()
	var hcircle := CircleShape2D.new()
	hcircle.radius = body_radius
	hurtbox_shape.shape = hcircle
	hurtbox.add_child(hurtbox_shape)
	add_child(hurtbox)
	hurtbox.hurt.connect(_on_hurt)

	# --- CollisionShape2D สำหรับ CharacterBody2D ---
	var body_shape := CollisionShape2D.new()
	var bcircle := CircleShape2D.new()
	bcircle.radius = body_radius * 0.8
	body_shape.shape = bcircle
	add_child(body_shape)
	# ตั้ง collision layer ของ body
	collision_layer = 2
	collision_mask = 1

	# --- HP Bar เล็กๆ ด้านบน ---
	hp_bar = ProgressBar.new()
	hp_bar.name = "HPBar"
	hp_bar.max_value = 100
	hp_bar.value = 100
	hp_bar.show_percentage = false
	hp_bar.size = Vector2(24, 3)
	hp_bar.position = Vector2(-12, -body_radius - 8)
	hp_bar.visible = false  # ซ่อนจนกว่าจะโดนตี
	# สไตล์ HP bar
	var style_bg := StyleBoxFlat.new()
	style_bg.bg_color = Color(0.2, 0.2, 0.2, 0.8)
	var style_fill := StyleBoxFlat.new()
	style_fill.bg_color = Color(1.0, 0.2, 0.2)
	hp_bar.add_theme_stylebox_override("background", style_bg)
	hp_bar.add_theme_stylebox_override("fill", style_fill)
	add_child(hp_bar)

func _apply_game_settings() -> void:
	if not has_node("/root/GameSettings"):
		return
	var gs = get_node("/root/GameSettings")
	move_speed = gs.enemy_base_speed
	contact_damage = gs.enemy_base_damage
	enemy_hp = gs.enemy_base_hp
	if health_comp:
		health_comp.set_max_hp(enemy_hp, true)
	if hitbox:
		hitbox.damage = contact_damage

func _physics_process(delta: float) -> void:
	if is_dead:
		_handle_death_anim(delta)
		return
	if target == null or not is_instance_valid(target):
		return
	# วิ่งเข้าหา Player
	var dir := (target.global_position - global_position).normalized()
	velocity = dir * move_speed
	move_and_slide()
	queue_redraw()

# === วาดรูปศัตรู (placeholder วงกลมสีแดง) ===
func _draw() -> void:
	if is_dead:
		return
	# วงนอก (เรือง)
	draw_circle(Vector2.ZERO, body_radius + 2, Color(body_color.r, body_color.g, body_color.b, 0.3))
	# ตัวหลัก
	draw_circle(Vector2.ZERO, body_radius, body_color)
	# ตาสี่เหลี่ยม (ธีม virus)
	draw_rect(Rect2(-5, -4, 3, 3), Color.WHITE)
	draw_rect(Rect2(2, -4, 3, 3), Color.WHITE)

# === เมื่อโดนตี ===
func _on_hurt(_damage: float, _attacker: Node) -> void:
	if is_dead:
		return
	flash_fx.flash(0.08, Color.WHITE)
	hp_bar.visible = true
	queue_redraw()

# === เมื่อ HP เปลี่ยน ===
func _on_health_changed(current: float, max_val: float) -> void:
	if hp_bar:
		hp_bar.max_value = max_val
		hp_bar.value = current

# === เมื่อตาย ===
func _on_died() -> void:
	is_dead = true
	death_timer = 0.0
	# ปิด collision ทั้งหมด
	if hitbox:
		hitbox.set_deferred("monitoring", false)
	if hurtbox:
		hurtbox.set_deferred("monitoring", false)
	collision_layer = 0
	collision_mask = 0
	# อัพเดทสถิติ
	if has_node("/root/GameSettings"):
		var gs = get_node("/root/GameSettings")
		gs.total_kills += 1
		gs.add_xp(xp_value)
	# ส่งสัญญาณ
	enemy_died.emit(self)

func _handle_death_anim(delta: float) -> void:
	death_timer += delta
	# หดตัว + จางหาย
	var t := death_timer / 0.3
	scale = Vector2.ONE * maxf(0.0, 1.0 - t)
	modulate.a = maxf(0.0, 1.0 - t)
	if death_timer >= 0.3:
		queue_free()
