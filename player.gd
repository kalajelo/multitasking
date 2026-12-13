extends CharacterBody2D
@onready var visual: Node2D = $visual
@onready var dash_timer: Timer = $dashtimer
@onready var bomb_timer: Timer = $bombtimer
@onready var pop_timer: Timer = $poptimer
@onready var teleport_timer: Timer = $teleporttimer
@onready var dashbar: ProgressBar = $"../UI/dashbar"
@onready var healthbar: ProgressBar = $"../UI/healthbar"
@onready var bombbar: ProgressBar = $"../UI/bombbar"
@onready var popbar: ProgressBar = $"../UI/popbar"
@onready var teleportbar: ProgressBar = $"../UI/teleportbar"
@onready var hurtbox: Area2D = $hurtbox
@onready var i_frame_timer: Timer = $"i frame timer"
@onready var deathtext: Label = $"../UI/deathtext"
@onready var pop_aoe: Area2D = $"pop aoe"
@onready var pop_mesh: MeshInstance2D = $"pop aoe/MeshInstance2D"
const BOMB = preload("uid://b3k352gtjqerg")
@onready var wave_manager: Node = $"../wave manager"
@onready var damagesound: AudioStreamPlayer2D = $damagesound
@onready var i_frame_sound: AudioStreamPlayer2D = $"i frame sound"
@onready var bomb_throw: AudioStreamPlayer2D = $bomb_throw
@onready var pop_sound: AudioStreamPlayer2D = $pop_sound
@onready var dash_sound: AudioStreamPlayer2D = $"dash sound"
@onready var teleport_sound: AudioStreamPlayer2D = $teleport_sound
@onready var border: TileMapLayer = $"../border"
@onready var damageflash: MeshInstance2D = $"../UI/damageflash"


var money = 0.0
var in_menu = false

var can_dash = false
var can_bomb = false
var can_pop = false
var can_teleport = false

var dash_cooldown = 2.0
var bomb_cooldown = 3.0
var pop_cooldown = 5.0
var teleport_cooldown = 2.0

var health = 100
var alive = true

func _ready() -> void:
	money = 0.0
	dash_timer.wait_time = dash_cooldown
	bomb_timer.wait_time = bomb_cooldown
	pop_timer.wait_time = pop_cooldown
	teleport_timer.wait_time = teleport_cooldown

func is_valid_teleport_spot():
	var mouse_pos: Vector2 = border.get_local_mouse_position()
	var cell: Vector2i = border.local_to_map(mouse_pos)
	var map_rect: Rect2i = border.get_used_rect()
	
	if not map_rect.has_point(cell):
		return false
	if border.get_cell_source_id(cell) != -1:
		return false
		
	return true

func _physics_process(delta: float) -> void:
	
	# flashing damage
	damageflash.modulate.a *= 1-(health/500.0)**1.7
	
	# falling
	if not is_on_floor():
		if Input.is_action_pressed("down"):
			velocity += Vector2(0,1500) * delta
		elif Input.is_action_pressed("jump") or Input.is_action_pressed("up"):
			velocity += Vector2(0,300) * delta
		else:
			velocity += Vector2(0,500) * delta

	# falling through platforms
	if Input.is_action_pressed("down"):
		global_position += Vector2(0,1)
	
	# dashing
	if Input.is_action_just_pressed("dash") and can_dash and dash_timer.time_left == 0:
		var vec = get_local_mouse_position().normalized()
		vec.x *= 1
		velocity = vec*700
		dash_timer.start()
		dash_sound.playing = 1
	# dash bar
	dashbar.visible = can_dash
	dashbar.value = 1 - dash_timer.time_left / dash_cooldown
	
	# throwing bombs
	if Input.is_action_just_pressed("bomb") and can_bomb and bomb_timer.time_left == 0:
		bomb_timer.start()
		var bomb:RigidBody2D = BOMB.instantiate()
		get_tree().current_scene.add_child(bomb)
		bomb.global_position = global_position
		var vec = get_local_mouse_position()/500
		bomb.apply_central_impulse(vec*1000)
		bomb.angular_velocity = vec.x*50
		bomb_throw.playing = 1
	# bomb bar
	bombbar.visible = can_bomb
	bombbar.value = 1 - bomb_timer.time_left / bomb_cooldown
	
	# popping
	if Input.is_action_just_pressed("pop") and can_pop and pop_timer.time_left == 0:
		pop_timer.start()
		var bodies = pop_aoe.get_overlapping_bodies()
		for body in bodies:
			if body.has_method("take_damage"):
				if (body.is_in_group("enemies")):
					var vec = (body.global_position - global_position.normalized())
					var dist = body.global_position.distance_to(global_position)
					body.take_damage( 1000-(dist/10) , vec*(max(0,5000-dist)) ,"bomb")
		pop_mesh.modulate.a = 1
		pop_sound.playing = 1
	# pop bar
	popbar.visible = can_pop
	popbar.value = 1 - pop_timer.time_left / pop_cooldown
	pop_mesh.visible = can_pop
	pop_mesh.modulate.a *= 0.9
	if (pop_timer.time_left == 0):
		pop_mesh.modulate.a = max(0.04,pop_mesh.modulate.a)
	
	
	# teleporting
	if Input.is_action_just_pressed("teleport") and is_valid_teleport_spot() and can_teleport and teleport_timer.time_left == 0:
		teleport_sound.playing = 1
		# make line (stolen from laser code lmfao)
		var line = Line2D.new()
		line.width = 8
		line.default_color = Color(0.745, 0.0, 1.0, 1.0)
		line.top_level = true
		line.show_behind_parent = true
		line.z_index = -100
		line.add_point(global_position)
		line.add_point(global_position + get_local_mouse_position())
		get_tree().current_scene.add_child(line)
		
		# stupid tweening
		var tween = create_tween()
		tween.tween_property(line, "modulate:a", 0.0, 0.5)
		tween.tween_callback(line.queue_free)
		
		# actually teleport lmao
		var vec = get_local_mouse_position().normalized()
		global_position += get_local_mouse_position()
		velocity = vec*500
		teleport_timer.start()
		
	# teleport bar
	teleportbar.visible = can_teleport
	teleportbar.value = 1 - teleport_timer.time_left / teleport_cooldown
	
	# jumping
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -300.0

	# moving
	var direction := Input.get_axis("left", "right")
	if direction:
		if not (abs(velocity.x) > 400 and direction == sign(velocity.x)): # can only add more force in opposite direction
			velocity.x += direction * 50.0
	if is_on_floor():
		velocity.x *= 0.9
	
	# rotating while moving
	visual.global_rotation += velocity.x/800
	
	
	# i frames
	visual.modulate = Color(1,1,1,1)
	if i_frame_timer.time_left > 0:
		visual.modulate = Color(0.5,0.5,0.5,1)
	
	# health
	healthbar.value = max(0,health)
	#healthbar.global_position = global_position + Vector2(-healthbar.size.x/2,-25)
	healthbar.modulate = Color.from_hsv((max(0,health)/healthbar.max_value)*0.33,1,1)
	if health <= 0:
		alive = false
		visible = false

	deathtext.visible = not alive
	
	if alive:
		if wave_manager.playing:
			move_and_slide()
		else:
			velocity = Vector2(0,0)
	else:
		velocity = Vector2(0,0)
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
	

func _on_hurtbox_body_entered(body) -> void:
	if body.is_in_group("enemies"):
		if i_frame_timer.time_left == 0:
			take_damage(10)

func take_damage(amount) -> void:
	if alive:
		health -= amount
		i_frame_timer.start()
		damagesound.playing = 1
		damageflash.modulate.a = 0.4
	


func _on_i_frame_timer_timeout() -> void:
	if alive:
		i_frame_sound.playing = 1
