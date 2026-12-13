extends Node2D
@onready var laser: Node2D = $"."
@onready var raycast: RayCast2D = $RayCast2D
@onready var player: CharacterBody2D = $".."
@onready var fire_rate_timer: Timer = $fire_rate_timer
@onready var wave_manager: Node = $"../../wave manager"
@onready var laser_sound: AudioStreamPlayer2D = $"../laser sound"


var firetime = 0.8
var damage = 10
var bulletspershot = 1
var spread = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if player.alive and wave_manager.playing:
		look_at(get_global_mouse_position())
		fire_rate_timer.wait_time = firetime
		if Input.is_action_pressed("primary") and not player.in_menu and fire_rate_timer.time_left == 0:
			fire_rate_timer.start()
			
			laser_sound.pitch_scale = randf_range(0.9,1.1)
			laser_sound.playing = 1
			# raytrackthingthing
			for _i in range(bulletspershot):
				raycast.target_position = Vector2(10000,0) + Vector2.from_angle(randf_range(0,360))*spread*10
				raycast.force_raycast_update()
				if (raycast.is_colliding()):
					var hit_ent = raycast.get_collider()
					if hit_ent.is_in_group("enemies"):
						@warning_ignore("confusable_local_declaration")
						var vec = raycast.global_transform.basis_xform(raycast.target_position).normalized() # what
						hit_ent.take_damage(damage,vec*200 + Vector2(0,-100),"player")
					if hit_ent.has_method("explode"):
						hit_ent.explode()
				
				# make line
				var line = Line2D.new()
				line.width = 3
				line.default_color = Color(1.0, 1.0, 0.0)
				line.top_level = true
				line.show_behind_parent = true
				line.z_index = -100
				var vec = raycast.global_transform.basis_xform(raycast.target_position).normalized() # wtf is that even
				line.add_point(raycast.global_position + 10*vec)
				
				var end = raycast.to_global(raycast.target_position)
				if raycast.is_colliding():
					end = raycast.get_collision_point()
				line.add_point(end)
				get_tree().current_scene.add_child(line)
				
				# stupid tweening
				var tween = create_tween()
				tween.tween_property(line, "modulate:a", 0.0, 0.1)
				tween.tween_callback(line.queue_free)
