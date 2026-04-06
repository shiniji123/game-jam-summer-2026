# ============================================================
# wave_manager.gd — จัดการระบบ Wave (3 Wave + Boss)
# ============================================================
# ควบคุมลำดับ Wave, บอกเมื่อไหร่ต้อง spawn ศัตรู,
# เมื่อ wave จบ, และเมื่อ Boss มา
# ============================================================
class_name WaveManager
extends Node

# === สัญญาณ ===
signal wave_started(wave_number: int, wave_name: String)
signal wave_completed(wave_number: int)
signal boss_wave_started()
signal all_waves_completed()

# === ข้อมูล Wave ทั้งหมด ===
var waves: Array[WaveData] = []
var current_wave_index: int = -1
var current_wave: WaveData = null

# === สถานะ ===
var enemies_spawned: int = 0      # จำนวนที่ spawn แล้ว
var enemies_alive: int = 0        # จำนวนที่ยังมีชีวิต
var spawn_timer: float = 0.0
var is_active: bool = false
var is_boss_active: bool = false
var all_spawned: bool = false      # spawn ครบแล้วหรือยัง
var wave_pause_timer: float = 0.0  # เวลาพักระหว่าง wave
var is_pausing: bool = false

const WAVE_PAUSE_DURATION: float = 3.0  # พัก 3 วินาทีระหว่าง wave

func _ready() -> void:
	_create_default_waves()

# === สร้าง Wave data เริ่มต้น ===
func _create_default_waves() -> void:
	# Wave 1: ง่าย
	var w1 := WaveData.new()
	w1.wave_name = "Wave 1 — Initial Breach"
	w1.enemy_count = 5
	w1.spawn_interval = 1.5
	w1.enemy_speed_mult = 1.0
	w1.enemy_hp_mult = 1.0
	waves.append(w1)

	# Wave 2: ปานกลาง
	var w2 := WaveData.new()
	w2.wave_name = "Wave 2 — Virus Area"
	w2.enemy_count = 5
	w2.spawn_interval = 1.0
	w2.enemy_speed_mult = 2.0
	w2.enemy_hp_mult = 1.3
	waves.append(w2)

	# Wave 3: ยาก
	var w3 := WaveData.new()
	w3.wave_name = "Wave 3 — Heavy Assault"
	w3.enemy_count = 10
	w3.spawn_interval = 0.7
	w3.enemy_speed_mult = 3.0
	w3.enemy_hp_mult = 1.6
	waves.append(w3)

	# Boss Wave
	var bw := WaveData.new()
	bw.wave_name = "⚠ BOSS — Malware ⚠"
	bw.enemy_count = 1
	bw.spawn_interval = 0.0
	bw.is_boss_wave = true
	waves.append(bw)

# === เริ่มระบบ Wave ===
func start_waves() -> void:
	is_active = true
	_start_next_wave()

func _process(delta: float) -> void:
	if not is_active:
		return

	# --- พักระหว่าง wave ---
	if is_pausing:
		wave_pause_timer += delta
		if wave_pause_timer >= WAVE_PAUSE_DURATION:
			is_pausing = false
			_start_next_wave()
		return

	# --- Spawn ศัตรู ---
	if current_wave and not all_spawned:
		spawn_timer += delta
		if spawn_timer >= current_wave.spawn_interval:
			spawn_timer = 0.0
			_request_spawn()

	# --- เช็คว่า wave จบหรือยัง ---
	if all_spawned and enemies_alive <= 0:
		_on_wave_completed()

# === เริ่ม wave ถัดไป ===
func _start_next_wave() -> void:
	current_wave_index += 1
	if current_wave_index >= waves.size():
		all_waves_completed.emit()
		is_active = false
		return

	current_wave = waves[current_wave_index]
	enemies_spawned = 0
	enemies_alive = 0
	spawn_timer = 0.0
	all_spawned = false

	# อัพเดทสถิติ
	if has_node("/root/GameSettings"):
		get_node("/root/GameSettings").current_wave = current_wave_index + 1

	if current_wave.is_boss_wave:
		is_boss_active = true
		boss_wave_started.emit()
	wave_started.emit(current_wave_index + 1, current_wave.wave_name)

# === ขอให้ spawner สร้างศัตรู ===
func _request_spawn() -> void:
	if enemies_spawned >= current_wave.enemy_count:
		all_spawned = true
		return
	var spawner = get_tree().get_first_node_in_group("enemy_spawner")
	if spawner:
		var is_boss := current_wave.is_boss_wave
		var speed_mult := current_wave.enemy_speed_mult
		var hp_mult := current_wave.enemy_hp_mult
		spawner.spawn_enemy(is_boss, speed_mult, hp_mult)
	enemies_spawned += 1
	enemies_alive += 1

# === เมื่อศัตรูตาย (เรียกจากภายนอก) ===
func on_enemy_killed() -> void:
	enemies_alive -= 1
	if enemies_alive < 0:
		enemies_alive = 0

# === เมื่อ wave จบ ===
func _on_wave_completed() -> void:
	wave_completed.emit(current_wave_index + 1)
	if current_wave.is_boss_wave:
		is_boss_active = false
		all_waves_completed.emit()
		is_active = false
	else:
		# พักก่อน wave ถัดไป
		is_pausing = true
		wave_pause_timer = 0.0
