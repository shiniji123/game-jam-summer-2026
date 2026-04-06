# ============================================================
# wave_data.gd — Resource เก็บข้อมูล Wave แต่ละ Wave
# ============================================================
# ใช้กำหนดจำนวนศัตรู, ความเร็ว spawn, ฯลฯ
# แก้ไขค่าได้ง่ายโดยไม่ต้องแก้โค้ด
# ============================================================
class_name WaveData
extends Resource

@export var wave_name: String = "Wave 1"
@export var enemy_count: int = 15          # จำนวนศัตรูใน wave นี้
@export var spawn_interval: float = 1.5    # วินาทีระหว่างการ spawn แต่ละตัว
@export var enemy_speed_mult: float = 1.0  # ตัวคูณความเร็วศัตรู
@export var enemy_hp_mult: float = 1.0     # ตัวคูณ HP ศัตรู
@export var is_boss_wave: bool = false      # เป็น boss wave หรือไม่
