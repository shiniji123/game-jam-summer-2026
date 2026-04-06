# ============================================================
# augment_data.gd — ข้อมูล Augment แต่ละตัว
# ============================================================
# เก็บชื่อ, คำอธิบาย, สี, และวิธีใช้งานของ Augment
# ============================================================
class_name AugmentData
extends RefCounted

var id: String            # ID เฉพาะ
var augment_name: String  # ชื่อ
var description: String   # คำอธิบาย
var icon_color: Color     # สีไอคอน
var stat_key: String      # ค่าที่จะเปลี่ยนใน GameSettings
var modifier: float       # ตัวคูณหรือค่าบวก
var is_multiply: bool     # true = คูณ, false = บวก

func _init(p_id: String = "", p_name: String = "", p_desc: String = "",
		p_color: Color = Color.WHITE, p_key: String = "",
		p_mod: float = 1.0, p_mult: bool = true) -> void:
	id = p_id
	augment_name = p_name
	description = p_desc
	icon_color = p_color
	stat_key = p_key
	modifier = p_mod
	is_multiply = p_mult

# === ใช้งาน Augment (เปลี่ยนค่าใน GameSettings) ===
func apply() -> void:
	if not Engine.get_main_loop().root.has_node("GameSettings"):
		return
	var gs = Engine.get_main_loop().root.get_node("GameSettings")
	var current_val = gs.get(stat_key)
	if current_val == null:
		return
	if is_multiply:
		gs.set(stat_key, current_val * modifier)
	else:
		gs.set(stat_key, current_val + modifier)

# === สร้าง Pool ของ Augment ทั้งหมด ===
static func create_augment_pool() -> Array[AugmentData]:
	var pool: Array[AugmentData] = []

	pool.append(AugmentData.new(
		"dmg_up", "⚔ Damage Up",
		"Increase projectile damage by 25%",
		Color(1.0, 0.3, 0.3), "weapon_damage", 1.25, true
	))
	pool.append(AugmentData.new(
		"fire_rate_up", "🔥 Rapid Fire",
		"Reduce fire cooldown by 20%",
		Color(1.0, 0.6, 0.2), "weapon_fire_rate", 0.8, true
	))
	pool.append(AugmentData.new(
		"max_hp_up", "💚 Max HP Up",
		"Increase max HP by 30",
		Color(0.3, 0.9, 0.3), "player_max_hp", 30.0, false
	))
	pool.append(AugmentData.new(
		"heal", "💖 Heal",
		"Restore 50% of max HP",
		Color(1.0, 0.5, 0.7), "player_max_hp", 1.0, true  # จัดการพิเศษใน apply
	))
	pool.append(AugmentData.new(
		"speed_up", "👟 Speed Up",
		"Increase move speed by 20%",
		Color(0.3, 0.7, 1.0), "player_speed", 1.2, true
	))
	pool.append(AugmentData.new(
		"multi_shot", "🎯 Multi Shot",
		"Fire +1 additional projectile",
		Color(0.9, 0.9, 0.2), "weapon_projectile_count", 1, false
	))
	pool.append(AugmentData.new(
		"proj_size", "💎 Big Shot",
		"Increase projectile size by 30%",
		Color(0.5, 0.3, 0.9), "weapon_projectile_size", 1.3, true
	))
	pool.append(AugmentData.new(
		"pierce", "➡ Pierce",
		"Projectiles pierce +1 enemy",
		Color(0.2, 0.8, 0.8), "weapon_projectile_pierce", 1, false
	))
	pool.append(AugmentData.new(
		"dash_cd", "💨 Swift Dash",
		"Reduce dash cooldown by 30%",
		Color(0.6, 0.9, 0.4), "player_dash_cooldown", 0.7, true
	))
	pool.append(AugmentData.new(
		"proj_speed", "🚀 Velocity",
		"Increase projectile speed by 25%",
		Color(0.8, 0.8, 0.8), "weapon_projectile_speed", 1.25, true
	))
	return pool
