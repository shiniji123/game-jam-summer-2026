# ============================================================
# hitbox_component.gd — Component พื้นที่สร้างดาเมจ (Damage Dealer)
# ============================================================
# ติดกับ Entity ที่ "สร้าง" ดาเมจ เช่น ศัตรู, กระสุน
# เมื่อ Hitbox เข้าไปใน Hurtbox → Hurtbox จะอ่านค่า damage จากที่นี่
# ============================================================
class_name HitboxComponent
extends Area2D

# === ค่า damage ที่จะสร้างเมื่อสัมผัส Hurtbox ===
@export var damage: float = 10.0
