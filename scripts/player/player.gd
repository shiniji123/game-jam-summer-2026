# ============================================================
# player.gd — Script ตัวละครหลัก (AI Antivirus)
# ============================================================
# จัดการ: เคลื่อนที่ 8 ทิศ, Dash, Animation 6 ทิศ,
#         รับ damage + I-frame, knockback, กะพริบเมื่อโดนตี
# ============================================================
class_name Player
extends CharacterBody2D

# === สัญญาณ ===
signal player_died()
signal player_health_changed(current_hp: float, max_hp: float)

# === ค่าการเคลื่อนที่ (ดึงจาก GameSettings ใน _ready) ===
var move_speed: float = 150.0
var dash_speed: float = 400.0
var dash_duration: float = 0.15
var dash_cooldown: float = 1.0
var knockback_force: float = 200.0
var invincibility_duration: float = 1.0

# === Node References ===
@onready var sprite: Sprite2D = $Sprite2D
@onready var health_comp: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $Hurtbox
@onready var weapon_system: Node2D = $WeaponSystem
@onready var flash_fx: FlashEffect = $FlashEffect

# === สถานะภายใน ===
var is_dashing: bool = false
var can_dash: bool = true
var is_dead: bool = false
var is_invincible: bool = false
var current_direction: String = "down"
var dash_direction: Vector2 = Vector2.ZERO
var knockback_vel: Vector2 = Vector2.ZERO
var last_input: Vector2 = Vector2.ZERO

# === Animation ===
# เก็บ texture ของ spritesheet แต่ละทิศแต่ละท่า
var textures: Dictionary = {}  # {"idle_down": Texture2D, ...}
var current_frame: int = 0
var frame_timer: float = 0.0
var anim_fps: float = 10.0
const TOTAL_FRAMES: int = 8

# === Blink (กะพริบตอน I-frame) ===
var blink_timer: float = 0.0
const BLINK_INTERVAL: float = 0.08

func _ready() -> void:
	add_to_group("player")
	_load_textures()
	_apply_game_settings()
	# ตั้งค่า sprite เริ่มต้น
	sprite.hframes = TOTAL_FRAMES
	sprite.texture = textures.get("idle_down")
	# ตั้งค่า flash effect
	flash_fx.setup(sprite)
	# เชื่อม signals
	hurtbox.hurt.connect(_on_hurt)
	health_comp.died.connect(_on_died)
	health_comp.health_changed.connect(func(hp, mx): player_health_changed.emit(hp, mx))

# === โหลด Texture ทั้งหมดจากโฟลเดอร์ assets/character ===
func _load_textures() -> void:
	var base := "res://assets/character/"
	var dirs := {
		"down": "Down", "left_down": "Left_Down", "left_up": "Left_Up",
		"right_down": "Right_Down", "right_up": "Right_Up", "up": "Up"
	}
	for key in dirs:
		var s: String = dirs[key]
		textures["idle_" + key] = load(base + "Idle/Idle_" + s + ".png")
		textures["walk_" + key] = load(base + "Walk/walk_" + s + ".png")
		textures["dash_" + key] = load(base + "Dash/Dash_" + s + ".png")
		textures["death_" + key] = load(base + "Death/death_" + s + ".png")

# === ดึงค่าจาก GameSettings Autoload ===
func _apply_game_settings() -> void:
	if not has_node("/root/GameSettings"):
		return
	var gs = get_node("/root/GameSettings")
	move_speed = gs.player_speed
	dash_speed = gs.player_dash_speed
	dash_duration = gs.player_dash_duration
	dash_cooldown = gs.player_dash_cooldown
	knockback_force = gs.player_knockback
	invincibility_duration = gs.player_invincibility
	# อัพเดท max_hp แต่ไม่ heal เต็ม (heal_to_full = false)
	# ถ้า max_hp เพิ่มจาก augment จะอัพเดท แต่ HP ปัจจุบันจะไม่เปลี่ยน
	health_comp.set_max_hp(gs.player_max_hp, false)

# === Physics Process — ทำงานทุกเฟรม ===
func _physics_process(delta: float) -> void:
	if is_dead:
		_update_animation(delta, "death")
		return

	# ดึงค่าจาก GameSettings ทุกเฟรม เพื่อให้ Augment มีผลทันที
	_apply_game_settings()

	# --- รับ input ---
	var input := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	).normalized()

	if input != Vector2.ZERO:
		last_input = input

	# --- Dash ---
	if Input.is_action_just_pressed("dash") and can_dash and not is_dashing:
		_start_dash(input if input != Vector2.ZERO else last_input)

	# --- คำนวณ velocity ---
	if is_dashing:
		velocity = dash_direction * dash_speed
	else:
		velocity = input * move_speed + knockback_vel

	# --- ลด knockback ทีละนิด ---
	knockback_vel = knockback_vel.move_toward(Vector2.ZERO, 600.0 * delta)

	# --- อัพเดทิศทาง ---
	if input != Vector2.ZERO and not is_dashing:
		current_direction = _get_direction(input)

	move_and_slide()

	# --- Animation ---
	var anim_state := "idle"
	if is_dashing:
		anim_state = "dash"
	elif input != Vector2.ZERO:
		anim_state = "walk"
	_update_animation(delta, anim_state)

	# --- Blink ตอน I-frame ---
	if is_invincible:
		blink_timer += delta
		if blink_timer >= BLINK_INTERVAL:
			blink_timer = 0.0
			sprite.visible = not sprite.visible
	else:
		sprite.visible = true
		blink_timer = 0.0

# === แปลง input vector → ชื่อทิศทาง (6 ทิศ) ===
# แบ่ง 360° เป็น 6 ส่วน ส่วนละ 60° ชัดเจน:
# right_down [0°, 60°), down [60°, 120°), left_down [120°, 180°]
# left_up [-180°, -120°), up [-120°, -60°), right_up [-60°, 0°)
func _get_direction(vec: Vector2) -> String:
	if vec.is_zero_approx():
		return current_direction
	var deg := rad_to_deg(vec.angle())
	if deg >= 0.0 and deg < 60.0:
		return "right_down"
	elif deg >= 60.0 and deg < 120.0:
		return "down"
	elif deg >= 120.0:  # 120° ถึง 180° (ไม่ต้องมี upper bound เพราะ atan2 max = 180°)
		return "left_down"
	elif deg < -120.0:  # -180° ถึง -120° (ไม่ต้องมี lower bound)
		return "left_up"
	elif deg >= -120.0 and deg < -60.0:
		return "up"
	else:  # deg >= -60.0 and deg < 0.0
		return "right_up"

# === อัพเดท Animation ===
func _update_animation(delta: float, state: String) -> void:
	frame_timer += delta
	if frame_timer >= 1.0 / anim_fps:
		frame_timer = 0.0
		current_frame = (current_frame + 1) % TOTAL_FRAMES
	# เลือก texture ตาม state + direction
	var tex_key := state + "_" + current_direction
	var tex = textures.get(tex_key)
	if tex:
		sprite.texture = tex
	sprite.frame = current_frame

# === เริ่ม Dash ===
func _start_dash(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		dir = Vector2.DOWN
	is_dashing = true
	can_dash = false
	dash_direction = dir.normalized()
	current_direction = _get_direction(dash_direction)
	# หยุด dash หลังจาก duration
	await get_tree().create_timer(dash_duration).timeout
	is_dashing = false
	# cooldown
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true

# === เมื่อโดนตี ===
func _on_hurt(_damage: float, attacker: Node) -> void:
	if is_invincible or is_dead:
		return
	# Flash effect
	flash_fx.flash(0.1, Color.WHITE)
	# Knockback — ดันออกจากศัตรู
	if attacker and is_instance_valid(attacker) and attacker is Node2D:
		var attacker_2d: Node2D = attacker as Node2D
		var push_dir: Vector2 = (global_position - attacker_2d.global_position).normalized()
		knockback_vel = push_dir * knockback_force
	# I-frame
	is_invincible = true
	hurtbox.is_invincible = true
	await get_tree().create_timer(invincibility_duration).timeout
	is_invincible = false
	hurtbox.is_invincible = false

# === เมื่อตาย ===
func _on_died() -> void:
	is_dead = true
	current_frame = 0
	velocity = Vector2.ZERO
	# ปิด collision
	$CollisionShape2D.set_deferred("disabled", true)
	hurtbox.set_deferred("monitoring", false)
	# รอ death animation จบ
	await get_tree().create_timer(TOTAL_FRAMES / anim_fps).timeout
	player_died.emit()
