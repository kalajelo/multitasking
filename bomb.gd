extends RigidBody2D
@onready var timer: Timer = $Timer
@onready var aoe: Area2D = $aoe
@onready var explosion: MeshInstance2D = $explosion
@onready var epxlode_soudn: AudioStreamPlayer2D = $epxlode_soudn
@onready var player: CharacterBody2D = $"../player"

var exploded = 0

func _ready() -> void:
	explosion.modulate.a = 0
	explosion.visible = true



func explode():
	timer.stop()
	exploded = 1
	epxlode_soudn.playing = 1
	var bodies = aoe.get_overlapping_bodies()
	for body in bodies:
		if body.has_method("take_damage"):
			if (body.is_in_group("enemies")):
				var vec = (body.global_position - global_position.normalized())	
				body.take_damage( randf_range(30,600) , vec*50000 ,"bomb")
			else:
				body.take_damage(20)
	explosion.modulate.a = 0.8
	explosion.global_position = global_position
	global_position = Vector2(42412389,5892723)

func _process(_delta: float) -> void:
	epxlode_soudn.global_position = player.global_position
	explosion.modulate.a *= 0.97
	if (explosion.modulate.a < 0.01) and exploded:
		queue_free()
		print("ba")


func _on_timer_timeout() -> void:
	explode()
