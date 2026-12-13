extends Camera2D
@onready var player: CharacterBody2D = $".."

var aimpos
var velocity = Vector2(0,0)

func _ready() -> void:
	aimpos = player.global_position

func _process(delta: float) -> void:
	var target = player.global_position
	target += player.velocity/2
	
	velocity += (target-aimpos)*delta*0.4
	velocity *= 0.8
	aimpos += velocity
	global_position = aimpos + get_local_mouse_position()/2 + Vector2(0,-50)
	var Z = (1.3**(-player.velocity.length()/50)/2)+0.6
	var target_zoom = Vector2(Z,Z)
	zoom = (zoom*150 + target_zoom)/151
