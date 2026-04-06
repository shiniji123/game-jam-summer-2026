# ============================================================
# passive_data.gd — ข้อมูล Passive Skill (OP, ถาวรข้ามด่าน)
# ============================================================
# Passive Skills ได้หลังชนะ Boss
# แรงกว่า Augment ปกติ และอยู่ถาวรข้ามด่าน (ต่อ save slot)
# ============================================================
class_name PassiveData
extends RefCounted

var id: String
var display_name: String
var description: String
var icon_color: Color

func _init(p_id: String = "", p_name: String = "", p_desc: String = "", p_color: Color = Color.WHITE) -> void:
	id = p_id
	display_name = p_name
	description = p_desc
	icon_color = p_color

# === สร้าง Pool ของ Passive Skills ทั้งหมด ===
static func create_pool() -> Array[PassiveData]:
	var pool: Array[PassiveData] = []
	pool.append(PassiveData.new(
		"passive_dmg", "⚔ Overclock Damage",
		"+50% weapon damage permanently",
		Color(1.0, 0.2, 0.2)
	))
	pool.append(PassiveData.new(
		"passive_speed", "⚡ Turbo Core",
		"+30% movement speed permanently",
		Color(0.3, 0.8, 1.0)
	))
	pool.append(PassiveData.new(
		"passive_hp", "🛡 Fortified Shield",
		"+50 max HP permanently",
		Color(0.2, 0.9, 0.3)
	))
	pool.append(PassiveData.new(
		"passive_multi", "🔫 Dual Barrels",
		"+2 projectiles permanently",
		Color(0.9, 0.9, 0.2)
	))
	pool.append(PassiveData.new(
		"passive_pierce", "💀 Armor Piercing",
		"Projectiles pierce +3 enemies permanently",
		Color(0.7, 0.2, 0.9)
	))
	pool.append(PassiveData.new(
		"passive_fire", "🔥 Rapid Core",
		"Fire rate 40% faster permanently",
		Color(1.0, 0.5, 0.1)
	))
	pool.append(PassiveData.new(
		"passive_dash", "💨 Phantom Dash",
		"Dash cooldown 60% faster permanently",
		Color(0.5, 1.0, 0.5)
	))
	pool.append(PassiveData.new(
		"passive_range", "🎯 Eagle Eye",
		"+50% weapon range permanently",
		Color(0.8, 0.8, 0.3)
	))
	return pool
