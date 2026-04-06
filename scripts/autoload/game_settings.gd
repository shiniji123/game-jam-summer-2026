# ============================================================
# game_settings.gd — ค่าตั้งต้นทั้งหมดของเกม (Autoload Singleton)
# ============================================================
# ไฟล์นี้เก็บค่าตัวเลขทุกอย่างที่ส่งผลต่อ gameplay
# เปลี่ยนค่าที่นี่ที่เดียว แล้วทุกระบบจะใช้ค่าเดียวกัน
# ============================================================
extends Node

# === ค่าตั้งต้นของ Player ===
var player_max_hp: float = 100.0         # พลังชีวิตสูงสุด
var player_speed: float = 150.0          # ความเร็วเดิน (pixel/วินาที)
var player_dash_speed: float = 400.0     # ความเร็ว Dash
var player_dash_duration: float = 0.15   # ระยะเวลา Dash (วินาที)
var player_dash_cooldown: float = 1.0    # คูลดาวน์ Dash (วินาที)
var player_invincibility: float = 1.0    # ระยะเวลา I-frame (วินาที)
var player_knockback: float = 200.0      # แรงกระเด็นเมื่อโดนตี

# === ค่าตั้งต้นของอาวุธ ===
var weapon_damage: float = 1500.0          # ดาเมจต่อนัด
var weapon_fire_rate: float = 0.25        # วินาทีระหว่างแต่ละนัด
var weapon_projectile_speed: float = 1000.0  # ความเร็วกระสุน
var weapon_projectile_count: int = 1     # จำนวนกระสุนต่อรอบ
var weapon_projectile_pierce: int = 0    # จำนวนทะลุ (0 = ไม่ทะลุ)
var weapon_projectile_size: float = 1.0  # ตัวคูณขนาดกระสุน
var weapon_range: float = 150.0          # ระยะโจมตีสูงสุด (pixel) — พอดีหน้าจอ

# === ค่าตั้งต้นของศัตรูปกติ ===
var enemy_base_hp: float = 30.0          # HP ศัตรูปกติ
var enemy_base_speed: float = 60.0       # ความเร็วศัตรูปกติ
var enemy_base_damage: float = 10.0      # ดาเมจเมื่อชน Player
var enemy_contact_cooldown: float = 0.5  # วินาทีระหว่างดาเมจสัมผัส

# === ค่าตั้งต้นของ Boss ===
var boss_hp: float = 1500.0               # HP บอส
var boss_speed: float = 80.0             # ความเร็วบอส
var boss_damage: float = 20.0            # ดาเมจชน
var boss_projectile_damage: float = 15.0 # ดาเมจกระสุนบอส
var boss_charge_speed: float = 300.0     # ความเร็วพุ่งชาร์จ

# === สถิติเกมปัจจุบัน (รีเซ็ตทุกรอบ) ===
var total_kills: int = 0
var current_wave: int = 0

# === ระบบ XP / Level (รีเซ็ตทุกรอบ) ===
var player_xp: int = 0
var player_level: int = 1
var xp_to_next_level: int = 50
signal leveled_up(new_level: int)

# === Passive Skills (ถาวรข้ามด่าน ต่อ save slot) ===
var unlocked_passives: Array = []  # เก็บ passive_id ที่ปลดล็อคแล้ว

# === เพิ่ม XP — เรียกเมื่อศัตรูตาย ===
func add_xp(amount: int) -> void:
	player_xp += amount
	# ตรวจสอบ Level Up
	while player_xp >= xp_to_next_level:
		player_xp -= xp_to_next_level
		player_level += 1
		xp_to_next_level = _calc_xp_needed(player_level)
		leveled_up.emit(player_level)

# === คำนวณ XP ที่ต้องการสำหรับ level ถัดไป ===
func _calc_xp_needed(level: int) -> int:
	# Level 2=50, 3=80, 4=120, 5=170, 6+=+60 per level
	match level:
		2: return 50
		3: return 80
		4: return 120
		5: return 170
		_: return 170 + (level - 5) * 60

# === Apply Passive Skills ตอนเริ่มรอบ ===
func apply_passives() -> void:
	for passive_id in unlocked_passives:
		match passive_id:
			"passive_dmg": weapon_damage *= 1.5
			"passive_speed": player_speed *= 1.3
			"passive_hp": player_max_hp += 50.0
			"passive_multi": weapon_projectile_count += 2
			"passive_pierce": weapon_projectile_pierce += 3
			"passive_fire": weapon_fire_rate *= 0.6
			"passive_dash": player_dash_cooldown *= 0.4
			"passive_range": weapon_range *= 1.5

# === ฟังก์ชันรีเซ็ตค่าสถิติเมื่อเริ่มเกมใหม่ ===
func reset_stats() -> void:
	total_kills = 0
	current_wave = 0
	player_xp = 0
	player_level = 1
	xp_to_next_level = 50

# === ฟังก์ชันรีเซ็ตค่าทั้งหมดกลับเป็นค่าเริ่มต้น ===
func reset_all() -> void:
	player_max_hp = 100.0
	player_speed = 150.0
	player_dash_speed = 400.0
	player_dash_duration = 0.15
	player_dash_cooldown = 1.0
	weapon_damage = 10.0
	weapon_fire_rate = 0.5
	weapon_projectile_speed = 300.0
	weapon_projectile_count = 1
	weapon_projectile_pierce = 0
	weapon_projectile_size = 1.0
	weapon_range = 180.0
	reset_stats()
	# ไม่รีเซ็ต unlocked_passives — เพราะเก็บข้ามด่าน
