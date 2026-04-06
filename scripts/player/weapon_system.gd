# ============================================================
# weapon_system.gd — ระบบอาวุธยิงอัตโนมัติ (Auto-fire)
# ============================================================
# ยิง Projectile ไปหาศัตรูที่ใกล้ที่สุดโดยอัตโนมัติ
# ไม่ต้องกดปุ่มยิง — เหมือน Vampire Survivor
# ============================================================
class_name WeaponSystem
extends Node2D

# === ค่าอาวุธ (ดึงจาก GameSettings) ===
var damage: float = 10.0
var fire_rate: float = 0.5          # วินาทีระหว่างแต่ละนัด
var projectile_speed: float = 300.0
var projectile_count: int = 1       # จำนวนกระสุนต่อรอบ
var projectile_pierce: int = 0      # จำนวนทะลุ
var projectile_size: float = 1.0    # ตัวคูณขนาด
var weapon_range: float = 180.0     # ระยะโจมตีสูงสุด (ต้องอยู่ในจอ)

# === Internal ===
var fire_timer: float = 0.0
var projectile_scene: PackedScene = null

func _ready() -> void:
	# โหลด scene กระสุน
	projectile_scene = preload("res://scenes/combat/projectile.tscn")
	_apply_game_settings()

# === ดึงค่าจาก GameSettings ===
func _apply_game_settings() -> void:
	if not has_node("/root/GameSettings"):
		return
	var gs = get_node("/root/GameSettings")
	damage = gs.weapon_damage
	fire_rate = gs.weapon_fire_rate
	projectile_speed = gs.weapon_projectile_speed
	projectile_count = gs.weapon_projectile_count
	projectile_pierce = gs.weapon_projectile_pierce
	projectile_size = gs.weapon_projectile_size
	weapon_range = gs.weapon_range

func _process(delta: float) -> void:
	# ดึงค่าจาก GameSettings ทุกเฟรม เพื่อให้ Augment มีผลทันที
	_apply_game_settings()
	fire_timer += delta
	if fire_timer >= fire_rate:
		fire_timer = 0.0
		_auto_fire()

# === ยิงอัตโนมัติไปหาศัตรูใกล้สุด ===
func _auto_fire() -> void:
	var target := _find_nearest_enemy()
	if target == null:
		return
	# คำนวณทิศทางไปหาเป้าหมาย
	var direction := (target.global_position - global_position).normalized()
	# ยิงหลายนัดถ้ามี multi-shot
	_fire_projectiles(direction)

# === หาศัตรูที่ใกล้ที่สุด ===
func _find_nearest_enemy() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemy")
	if enemies.is_empty():
		return null
	var nearest: Node2D = null
	var nearest_dist: float = INF
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var dist := global_position.distance_to(enemy.global_position)
		# เช็คว่าอยู่ในระยะโจมตีหรือไม่
		if dist > weapon_range:
			continue
		if dist < nearest_dist:
			nearest_dist = dist
			nearest = enemy
	return nearest

# === ยิงกระสุน ===
func _fire_projectiles(base_direction: Vector2) -> void:
	if projectile_scene == null:
		return
	# คำนวณมุมกระจายถ้ามีหลายนัด
	var spread_angle := 15.0  # องศาระหว่างแต่ละนัด
	var start_angle := -spread_angle * (projectile_count - 1) / 2.0
	for i in range(projectile_count):
		var angle_offset := start_angle + spread_angle * i
		var dir := base_direction.rotated(deg_to_rad(angle_offset))
		_spawn_projectile(dir)

# === สร้างกระสุน 1 นัด ===
func _spawn_projectile(direction: Vector2) -> void:
	var proj = projectile_scene.instantiate()
	# ตั้งค่ากระสุน
	proj.setup(damage, projectile_speed, direction, projectile_pierce)
	proj.scale = Vector2.ONE * projectile_size
	proj.global_position = global_position
	# เพิ่มกระสุนเข้า scene tree (ผ่าน ProjectileContainer)
	var container = get_tree().get_first_node_in_group("projectile_container")
	if container:
		container.add_child(proj)
	else:
		get_tree().current_scene.add_child(proj)
