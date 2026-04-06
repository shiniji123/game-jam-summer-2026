# ============================================================
# enemy_spawner.gd — ระบบ Spawn ศัตรูรอบ Player
# ============================================================
# สร้างศัตรูนอกจอรอบๆ Player (เหมือน Vampire Survivor)
# สุ่มตำแหน่งให้อยู่ห่างจาก Player พอสมควร
# ============================================================
class_name EnemySpawner
extends Node2D

# === ระยะ spawn (นอกจอ) ===
@export var min_spawn_distance: float = 350.0
@export var max_spawn_distance: float = 500.0

# === Scene ที่จะ spawn ===
var enemy_scene: PackedScene = null
var boss_scene: PackedScene = null

# === Reference ===
var wave_manager: WaveManager = null

func _ready() -> void:
	add_to_group("enemy_spawner")

# === ตั้งค่า scene (เรียกจาก fight_scene) ===
func setup(enemy_scn: PackedScene, boss_scn: PackedScene, wave_mgr: WaveManager) -> void:
	enemy_scene = enemy_scn
	boss_scene = boss_scn
	wave_manager = wave_mgr

# === Spawn ศัตรูปกติ ===
func spawn_enemy(is_boss: bool = false, speed_mult: float = 1.0, hp_mult: float = 1.0) -> void:
	var scn := boss_scene if is_boss else enemy_scene
	if scn == null:
		return
	var enemy = scn.instantiate()
	# ตั้งตำแหน่ง spawn รอบ Player
	enemy.global_position = _get_spawn_position()
	# ปรับค่าตามตัวคูณของ wave
	if not is_boss and enemy is EnemyBase:
		enemy.move_speed *= speed_mult
		enemy.enemy_hp *= hp_mult
	# เชื่อม signal เมื่อศัตรูตาย
	if enemy.has_signal("enemy_died"):
		enemy.enemy_died.connect(_on_enemy_died)
	if is_boss and enemy is BossEnemy:
		enemy.boss_defeated.connect(_on_boss_defeated)
	# เพิ่มเข้า container
	var container = get_tree().get_first_node_in_group("enemy_container")
	if container:
		container.add_child(enemy)
	else:
		get_tree().current_scene.add_child(enemy)

# === Spawn ศัตรูที่ตำแหน่งที่กำหนด (ใช้โดย Boss summon) ===
func spawn_enemy_at(pos: Vector2) -> void:
	if enemy_scene == null:
		return
	var enemy = enemy_scene.instantiate()
	enemy.global_position = pos
	if enemy.has_signal("enemy_died"):
		enemy.enemy_died.connect(_on_enemy_died)
	# นับลูกน้องเข้า wave manager ด้วย เพื่อไม่ให้ wave จบก่อนที่ boss ตาย
	if wave_manager:
		wave_manager.enemies_alive += 1
	var container = get_tree().get_first_node_in_group("enemy_container")
	if container:
		container.add_child(enemy)
	else:
		get_tree().current_scene.add_child(enemy)

# === คำนวณตำแหน่ง spawn (สุ่มรอบ Player, นอกจอ) ===
func _get_spawn_position() -> Vector2:
	var players := get_tree().get_nodes_in_group("player")
	var center := Vector2.ZERO
	if not players.is_empty():
		center = players[0].global_position
	# สุ่มมุมรอบ Player
	var angle := randf() * TAU
	var distance := randf_range(min_spawn_distance, max_spawn_distance)
	return center + Vector2(cos(angle), sin(angle)) * distance

# === เมื่อศัตรูตาย ===
func _on_enemy_died(_enemy: EnemyBase) -> void:
	if wave_manager:
		wave_manager.on_enemy_killed()

# === เมื่อบอสตาย ===
func _on_boss_defeated() -> void:
	pass
