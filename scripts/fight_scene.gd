# ============================================================
# fight_scene.gd — Main combat scene controller
# ============================================================
# Manages the full game flow:
# Start → Wave 1 → Wave 2 → Wave 3 → Boss → Victory
# Connects Player, Enemy, Wave, and HUD systems together.
# All nodes (player, UI, managers) are instantiated via code.
# ============================================================
extends Node2D

# === Node References ===
var player: Player = null
var camera: ScreenShake = null
var hud: GameHUD = null
var wave_manager: WaveManager = null
var enemy_spawner: EnemySpawner = null
var game_over_screen: GameOverScreen = null
var victory_screen: VictoryScreen = null
var augment_screen: AugmentScreen = null
var enemy_container: Node2D = null
var projectile_container: Node2D = null

# === Preloaded Scenes ===
var player_scene: PackedScene = preload("res://scenes/player/player.tscn")
var enemy_scene: PackedScene = preload("res://scenes/enemies/enemy_base.tscn")
var boss_scene: PackedScene = preload("res://scenes/enemies/boss_enemy.tscn")

func _ready() -> void:
	# Reset per-run stats (keep passives & cross-stage unlocks)
	if has_node("/root/GameSettings"):
		var gs = get_node("/root/GameSettings")
		gs.reset_stats()
		gs.leveled_up.connect(_on_leveled_up)

	# Ensure "interact" action exists
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
		var ev := InputEventKey.new()
		ev.keycode = KEY_E
		InputMap.action_add_event("interact", ev)

	_setup_background()
	_setup_containers()
	_setup_player()
	_setup_camera()
	_setup_managers()
	_setup_ui()

	# Short delay before starting waves
	await get_tree().create_timer(2.0).timeout
	wave_manager.start_waves()

# === Arena Background ===
func _setup_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.06, 0.12)
	bg.size = Vector2(5000, 5000)
	bg.position = Vector2(-2500, -2500)
	bg.z_index = -10
	add_child(bg)

# === Containers for enemies & projectiles ===
func _setup_containers() -> void:
	enemy_container = Node2D.new()
	enemy_container.name = "EnemyContainer"
	enemy_container.add_to_group("enemy_container")
	add_child(enemy_container)

	projectile_container = Node2D.new()
	projectile_container.name = "ProjectileContainer"
	projectile_container.add_to_group("projectile_container")
	add_child(projectile_container)

# === Player ===
func _setup_player() -> void:
	player = player_scene.instantiate()
	player.position = Vector2(320, 180)
	add_child(player)
	player.player_died.connect(_on_player_died)
	player.player_health_changed.connect(_on_player_hp_changed)
	# Screen shake on hit
	var hurtbox = player.get_node_or_null("Hurtbox")
	if hurtbox and hurtbox.has_signal("hurt"):
		hurtbox.hurt.connect(_on_player_hurt)

# === Camera with screen shake ===
func _setup_camera() -> void:
	camera = ScreenShake.new()
	camera.name = "Camera"
	camera.zoom = Vector2(2.0, 2.0)
	player.add_child(camera)
	camera.make_current()

# === Wave Manager & Enemy Spawner ===
func _setup_managers() -> void:
	wave_manager = WaveManager.new()
	wave_manager.name = "WaveManager"
	add_child(wave_manager)
	wave_manager.wave_started.connect(_on_wave_started)
	wave_manager.wave_completed.connect(_on_wave_completed)
	wave_manager.boss_wave_started.connect(_on_boss_wave)
	wave_manager.all_waves_completed.connect(_on_all_waves_completed)

	enemy_spawner = EnemySpawner.new()
	enemy_spawner.name = "EnemySpawner"
	add_child(enemy_spawner)
	enemy_spawner.setup(enemy_scene, boss_scene, wave_manager)

# === UI Layers ===
func _setup_ui() -> void:
	hud = GameHUD.new()
	hud.name = "HUD"
	add_child(hud)

	game_over_screen = GameOverScreen.new()
	game_over_screen.name = "GameOverScreen"
	add_child(game_over_screen)
	game_over_screen.retry_pressed.connect(_on_retry)

	victory_screen = VictoryScreen.new()
	victory_screen.name = "VictoryScreen"
	add_child(victory_screen)
	victory_screen.continue_pressed.connect(_on_victory_continue)

	augment_screen = AugmentScreen.new()
	augment_screen.name = "AugmentScreen"
	add_child(augment_screen)
	augment_screen.augment_selected.connect(_on_augment_selected)

# ============================================================
# Signal Callbacks
# ============================================================

func _on_player_hp_changed(current: float, max_val: float) -> void:
	if hud:
		hud.update_hp(current, max_val)

func _on_player_hurt(_damage: float, _attacker: Node) -> void:
	if camera:
		camera.shake(4.0, 8.0)

func _on_player_died() -> void:
	if game_over_screen:
		game_over_screen.show_game_over()

func _on_wave_started(wave_num: int, wave_name: String) -> void:
	if hud:
		hud.announce_wave(wave_num, wave_name)

func _on_wave_completed(_wave_num: int) -> void:
	# Clear all active projectiles between waves
	if projectile_container:
		for child in projectile_container.get_children():
			child.queue_free()

func _on_boss_wave() -> void:
	if hud:
		hud.show_boss_hp(true)
	# Wait for boss to spawn then hook its HP into the HUD
	await get_tree().create_timer(0.5).timeout
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy is BossEnemy:
			enemy.health_comp.health_changed.connect(
				func(hp: float, mx: float): hud.update_boss_hp(hp, mx)
			)
			if camera:
				camera.shake(8.0, 4.0)
			break

# Level up via XP threshold → show augment selection screen
func _on_leveled_up(_new_level: int) -> void:
	if augment_screen:
		augment_screen.show_augments()

func _on_all_waves_completed() -> void:
	if hud:
		hud.show_boss_hp(false)
	if victory_screen:
		victory_screen.show_victory()

func _on_victory_continue() -> void:
	# Check if any passives are still available to unlock
	var gs = get_node_or_null("/root/GameSettings")
	var all_passives := PassiveData.create_pool()
	var available: Array = []
	if gs:
		for p in all_passives:
			if not gs.unlocked_passives.has(p.id):
				available.append(p)

	if available.is_empty():
		# All passives already unlocked — skip straight to exploration
		_go_to_exploration()
		return

	# Show passive skill selection screen
	var passive_scr := PassiveScreen.new()
	passive_scr.name = "PassiveScreen"
	add_child(passive_scr)
	get_tree().paused = true
	passive_scr.passive_selected.connect(_on_passive_selected)

func _on_passive_selected(_passive_id: String) -> void:
	await get_tree().create_timer(0.8).timeout
	_go_to_exploration()

func _go_to_exploration() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/exploration_scene.tscn")

func _on_augment_selected(_augment) -> void:
	# Augment is already applied inside AugmentScreen._on_select()
	pass

func _on_retry() -> void:
	if has_node("/root/GameSettings"):
		get_node("/root/GameSettings").reset_all()
	get_tree().reload_current_scene()
