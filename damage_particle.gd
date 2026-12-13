extends Label

var velocity:Vector2

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position += velocity
	velocity *= 0.3
	self_modulate.a -= 0.01
	if (self_modulate.a <= 0):
		queue_free()
