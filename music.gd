extends Node2D
@onready var hihat: AudioStreamPlayer2D = $hihat
@onready var chords: AudioStreamPlayer2D = $"chords and bass"
@onready var snare: AudioStreamPlayer2D = $"snare and kick"
@onready var melody: AudioStreamPlayer2D = $melody
@onready var player: CharacterBody2D = $"../player"
@onready var wave_manager: Node = $"../wave manager"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	chords.volume_db = -50
	snare.volume_db = -50
	melody.volume_db = -50


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	global_position = player.global_position
	
	var wave = wave_manager.wave
	var volume = -4
	
	if player.alive:
		hihat.volume_db = volume
		if (wave >= 3):
			chords.volume_db = move_toward(chords.volume_db,volume,1)
		if (wave >= 6):
			snare.volume_db = move_toward(snare.volume_db,volume,1)
		if (wave >= 14):
			melody.volume_db = move_toward(melody.volume_db,volume,1)
	else:
		hihat.volume_db = move_toward(hihat.volume_db,-50,0.5) 
		chords.volume_db = move_toward(chords.volume_db,-50,0.5) 
		snare.volume_db = move_toward(snare.volume_db,-50,0.5) 
		melody.volume_db = move_toward(melody.volume_db,-50,0.5) 
		
