extends RigidBody2D
@onready var jumpcast: RayCast2D = $basic/jumpcast
const DAMAGE_PARTICLE = preload("uid://xsab7ftcldr")
@onready var basic_collision: CollisionShape2D = $basic_collision
@onready var basic: Node2D = $basic
@onready var drone: Node2D = $drone
@onready var healthbar: ProgressBar = $healthbar
@onready var tank_collision: CollisionShape2D = $tank_collision
@onready var tank: Node2D = $tank
@onready var dashtimer: Timer = $tank/dashtimer
@onready var wave_manager: Node = $"../wave manager"


signal enemy_death()

var player
var health = 100
var type = "basic"
var max_health

func _ready() -> void:
	player = get_parent().get_node("player")
	var manager =  get_parent().get_node("wave manager")
	enemy_death.connect(manager.enemy_death)
	
	basic.visible = false
	drone.visible = false
	tank.visible = false
	basic_collision.disabled = false
	tank_collision.disabled = true
	
	if type == "basic":
		basic.visible = true
	elif type == "drone":
		drone.visible = true
		health = 50
		gravity_scale = 0.0
		set_collision_mask_value(6,false) # drones dont collide with platforms
	elif type == "tank":
		tank.visible = true
		basic_collision.disabled = true
		tank_collision.disabled = false
		healthbar.size.x *= 1.5
		healthbar.size.y *= 1.1
		health = 500
		mass = 20
	
	healthbar.max_value = health
	max_health = health
	


func _process(_delta: float) -> void:
	# color
	modulate = Color(1,1,1,1)-(Color(1,1,1,1)-modulate)*0.9
	
	
	# healthbar stuff
	healthbar.value = health
	healthbar.global_position = global_position + Vector2(-healthbar.size.x/2,-25)
	if type == "tank":
		healthbar.global_position = global_position + Vector2(-healthbar.size.x/2,-40)
	healthbar.modulate = 1.5*Color.from_hsv((health/healthbar.max_value)*0.33,1,1)
	
	# movement thingies logic blahblahblahbla im so fucking tire dodho ym fukcing god 
	if type == "basic":
		var vec = (player.global_position - global_position)
		if not player.alive:
			vec = Vector2(0,0)
		vec = vec.normalized()
		apply_central_force(vec*200)
		# randomly jump up
		jumpcast.global_position = global_position
		jumpcast.force_raycast_update()
		var chance = 200
		if player.global_position.y < global_position.y-50: chance = 30
		if randi_range(1,chance) == 1 and jumpcast.is_colliding() and linear_velocity.y>= 0:
			apply_central_impulse(Vector2(0,-500))
	elif type == "drone":
		var target = player.global_position
		if not player.alive:
			target = global_position
		var vec = (target-global_position).normalized()
		apply_central_force(-linear_velocity + vec*500)
		var ang = vec.angle()
		var diff = angle_difference(rotation,ang)
		apply_torque(diff*5000 - angular_velocity*500)
	elif type == "tank":
		var vec = (player.global_position - global_position)
		if not player.alive:
			vec = Vector2(0,0)
		vec = vec.normalized()
		apply_central_force(vec*7000)
		tank.modulate = Color(1,1,1,1).lerp(Color(1,0.5,0.5),dashtimer.time_left/dashtimer.wait_time)
	if global_position.length() > 200000:
		take_damage(5389789,Vector2(0,0),"world")

func take_damage(dmg,knockback,dmgtype):
	modulate = Color(5,0,0,1)
	var resilience
	if (dmgtype == "player"):
		resilience = 3**floor(wave_manager.wave/10)
	else:
		resilience = 1
	health -= dmg/resilience
	if health <= 0:
		queue_free()
		
		enemy_death.emit()
	if type != "tank":
		linear_velocity = Vector2(0,0)
		apply_central_impulse(knockback)
	
	var closeround = func(num):
		return floor(num*100.0)/100.0
	
	var abbrev = func(num):
		if num < 1000:
			return str(closeround.call(num))
		if num < 1000**2:
			return str(closeround.call(num/1000.0)) + "K"
		if num < 1000**3:
			return str(closeround.call(num/(1000.0**2))) + "M"
		if num < 1000**4:
			return str(closeround.call(num/(1000.0**3))) + "B"
		if num < 1000**5:
			return str(closeround.call(num/(1000.0**4))) + "T"
		if num < 1000**6:
			return str(closeround.call(num/(1000.0**5))) + "Qa"
		
		return str(closeround.call(num/(1000.0**5))) + "Qa"
	
	# make damage particle and stufsf
	var damage_particle = DAMAGE_PARTICLE.instantiate()
	get_tree().current_scene.add_child(damage_particle)
	damage_particle.text = abbrev.call(dmg)
	damage_particle.velocity = knockback.normalized()*50 + 20*Vector2.from_angle(randf_range(0,360))*randf_range(-1,1)
	damage_particle.global_position = global_position
	


func _on_dashtimer_timeout() -> void:
	if type == "tank":
		# randomly dash towards player
		var vec = (player.global_position - global_position).normalized()
		apply_central_impulse(vec*15000)
		dashtimer.wait_time = randf_range(1,5)
		dashtimer.start()
