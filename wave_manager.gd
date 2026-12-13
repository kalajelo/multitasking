extends Node
@onready var spawn_timer: Timer = $spawn_timer
const BASE_ENEMY = preload("uid://by4r6mmhagy6v")
@onready var wave_num: Label = $"../UI/wave_num"
@onready var player: CharacterBody2D = $"../player"
@onready var wave_time_left: Label = $"../UI/wave time left"
@onready var wave_timer: Timer = $wave_timer
@onready var start: MeshInstance2D = $"../UI/start"
@onready var constant_money: Label = $"../UI/constant_money"
@onready var healthbar: ProgressBar = $"../UI/healthbar"
@onready var base: MeshInstance2D = $"../UI/base"
@onready var wave_tips: MeshInstance2D = $"../UI/wave_tips"
@onready var tip_timer: Timer = $tip
@onready var tip_text: Label = $"../UI/wave_tips/tip_text"
@onready var background_stu: MeshInstance2D = $"../UI/background stu"
@onready var enemies_left: Label = $"../UI/enemies left"

var playing = 0
var tip_offset = Vector2(0,0)

var waves = {
	1: {
		"spawndelay": 1,
		"wavelength": 60,
		"basic": 1,
		"drone": 0,
		"tank": 0,
		"tip": "welcome to multitasking !! wasd to move, left click to shoot, space to jump :3"
	},
	2: {
		"spawndelay": 3,
		"wavelength" :60,
		"basic": 3,
		"tip": "see that tab up there? that the shop, hover over it and click the mint button, get tons of money, youll need it"
	},
	3: {
		"spawndelay": 1,
		"wavelength" :60,
		"basic": 0,
		"drone":3,
		"tip": "for weapon upgrades, click the gray tab on the left of the shop! oh, and watch out for the drones btw"
	},
	4: {
		"spawndelay": 0.5,
		"wavelength" :60,
		"basic": 3,
		"drone":4,
		"tip": "for each catagory, you choose a con! (ATK boosts attack, at the cost of firerate or spread)"
	},
	5: {
		"spawndelay": 0.5,
		"wavelength" :120,
		"basic": 0,
		"drone":13,
		"tip": "drone time :3"
	},
	6: {
		"spawndelay": 1,
		"wavelength" :60,
		"basic": 7,
		"tip": "after each wave, you heal a little, and waves progress automatically if you try to stall"
	},
	7: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 7,
		"drone": 10,
		"tip": "alright lets step the game up"
	},
	8: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"tank": 1,
		"tip": "terrifying boss fight incoming"
	},
	9: {
		"spawndelay": 3,
		"wavelength" :60,
		"basic": 8,
		"tip": "every 10 waves, enemies get 3x the health, ill give you time to prepare :3"
	},
	10: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 20,
		"tip": "these guys outta be stronger now...."
	},
	11: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 40,
		"drone": 20,
		"tip": "got dash yet? better hope you do now"
	},
	12: {
		"spawndelay": 1,
		"wavelength" :60,
		"basic": 15,
		"drone": 0,
		"tip": "ill give you time to gather some money :3"
	},
	13: {
		"spawndelay": 2,
		"wavelength" :60,
		"basic": 0,
		"drone": 0,
		"tank": 10,
		"tip": "youll need it >;3"
	},
	14: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 0,
		"drone": 30,
		"tank": 0,
		"tip": "more drones why not"
	},
	15: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 20,
		"drone": 20,
		"tank": 3,
		"tip": ""
	},
	16: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 25,
		"drone": 25,
		"tank": 4,
		"tip": ""
	},
	17: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 20,
		"drone": 20,
		"tank": 3,
		"tip": "i wish there were more enemy types, but i only had 5 days and im a procrastinator"
	},
	18: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 10,
		"drone": 10,
		"tank": 15,
		"tip": "im pretty proud of this for my first game jam though :3"
	},
	19: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 20,
		"drone": 20,
		"tank": 5,
		"tip": "ooo the enemies are gonna get stronger againn get readyyy :3"
	},
	20: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 0,
		"drone": 0,
		"tank": 20,
		"tip": "9 times the health as normal ! insane..."
	},
	21: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 30,
		"drone": 10,
		"tank": 5,
		"tip": "fun fact, every sound effect and song in this game was made in beepbox!"
	},
	22: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 35,
		"drone": 0,
		"tank": 10,
		"tip": "its been a while without another drone wave..."
	},
	23: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 50,
		"drone": 0,
		"tank": 15,
		"tip": "actually, where were the drones last wave?"
	},
	24: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 0,
		"drone": 150,
		"tank": 0,
		"tip": "i hear them."
	},
	25: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 0,
		"drone": 150,
		"tank": 0,
		"tip": "aand theres more. great."
	},
	26: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 40,
		"drone": 0,
		"tank": 20,
		"tip": "okay okay no more drones thats enough of that"
	},
	27: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 70,
		"drone": 50,
		"tank": 30,
		"tip": "yknow, theres only a few more waves before we go into endless mode"
	},
	28: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 70,
		"drone": 60,
		"tank": 50,
		"tip": "i could hardcode all these waves up to wave 110, but err... no!"
	},
	29: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 90,
		"drone": 30,
		"tank": 0,
		"tip": "final wave coming up next! .... where are the tanks?"
	},
	30: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 0,
		"drone": 0,
		"tank": 70,
		"tip": "you guessed it"
	},
	31: {
		"spawndelay": 0.2,
		"wavelength" :60,
		"basic": 150,
		"drone": 50,
		"tank": 20,
		"tip": "youre in endless mode now, congrats! you basically beat the game! thanks for playing !!! :DDD :333"
	},
	
	
	
}

var spawning = true
var wave = 1 - 1
var to_spawn = []

func _ready() -> void:
	start.visible = true
	wave_num.visible = false
	constant_money.visible = false
	healthbar.visible = false
	wave_time_left.visible = false
	base.visible = false
	background_stu.visible = false
	enemies_left.visible = false

func update_wave():
	player.health += 15
	player.health = max(0,min(100,player.health))
	wave += 1
	spawning = true
	# build list of enemies
	to_spawn = []
	if (wave > waves.size()):
		# endless waves
		waves[wave] = {
			"spawndelay": 0.01,
			"wavelength" :wave*3,
			"basic": wave,
			"drone": round(wave*1.5),
			"tank": round(wave/3.0),
			"tip": "enemy health tripled!" if wave%10 == 0 else ""
		}
		
	# hardcoded waves
	for _i in range(waves[wave].get("basic",0)):
		var enemy = BASE_ENEMY.instantiate()
		enemy.type = "basic"
		to_spawn.append(enemy)
	for _i in range(waves[wave].get("drone",0)):
		var enemy = BASE_ENEMY.instantiate()
		enemy.type = "drone"
		to_spawn.append(enemy)
	for _i in range(waves[wave].get("tank",0)):
		var enemy = BASE_ENEMY.instantiate()
		enemy.type = "tank"
		to_spawn.append(enemy)
	
	var tip = waves[wave].get("tip","")
	if tip != "":
		show_tip(tip)
	
	# start time and start spawning shi
	spawn_timer.wait_time = waves[wave].get("spawndelay",1)
	spawn_timer.start()
	wave_num.text = "WAVE = " + str(wave)
	# wave timer
	wave_timer.wait_time = waves[wave].get("wavelength",30)
	wave_timer.start()

func show_tip(tip):
	tip_text.text = tip
	tip_offset = Vector2(0,-150)
	tip_timer.start()

func _on_tip_timeout() -> void:
	tip_offset = Vector2(0,0)



func enemy_death():
	print("enemy death")
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.size() == 1 and not spawning:
		print("wave complete!")
		#update_wave()
		
func _process(_delta: float) -> void:
	wave_time_left.text = "TIME UNTIL NEXT WAVE: " + str(round(wave_timer.time_left*100)/100)
	if not playing and Input.is_action_just_pressed("jump"):
		playing = 1
		update_wave()
		start.visible = false
		wave_num.visible = true
		constant_money.visible = true
		healthbar.visible = true
		wave_time_left.visible = true
		base.visible = true
		background_stu.visible = true
		enemies_left.visible = true
	
	wave_tips.global_position = (wave_tips.global_position*15 + (tip_offset+Vector2(1000,800)))/16
	print(wave_tips.global_position)
	
	if not spawning and get_tree().get_nodes_in_group("enemies").size() == 0 :
		update_wave()
	

	
func _on_timer_timeout() -> void:
	
	print("spawning enemy")
	# pick a random enemy from the spawn list
	var enemy = to_spawn.pick_random()
	to_spawn.erase(enemy)
	# dont continue spawning if thats the last one
	if to_spawn.is_empty():
		spawning = false
	
	# find all enemy spawners and pick a random one to spawn the enemy on
	var spawners = get_tree().get_nodes_in_group("spawner")
	var spawner = spawners.pick_random()
	# spawn enemy on that one
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = spawner.global_position

	if spawning:
		spawn_timer.start()
		print("time restarted",spawning)


func _on_wave_timer_timeout() -> void:
	update_wave()
