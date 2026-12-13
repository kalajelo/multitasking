extends CanvasLayer
@onready var base: MeshInstance2D = $base
@onready var player: CharacterBody2D = $"../player"
@onready var button: MeshInstance2D = $base/button
@onready var money_label: Label = $base/Label
@onready var strength_button: MeshInstance2D = $base/clickstrength
@onready var passive_button: MeshInstance2D = $"base/passive money"
@onready var strengthcost_label: Label = $base/strengthcost
@onready var strengthlevel_label: Label = $base/strengthlevel
@onready var passivecost_label: Label = $base/passivecost
@onready var passivelevel_label: Label = $base/passivelevel
@onready var corner_money: Label = $constant_money
@onready var weapon_upgrades: MeshInstance2D = $"weapon upgrades"
@onready var weapon_button: MeshInstance2D = $base/weapon_button
@onready var damage_firerate: MeshInstance2D = $"weapon upgrades/damage_firerate"
@onready var damage_spread: MeshInstance2D = $"weapon upgrades/damage_spread"
@onready var firerate_damage: MeshInstance2D = $"weapon upgrades/firerate_damage"
@onready var firerate_spread: MeshInstance2D = $"weapon upgrades/firerate_spread"
@onready var multishot_damage: MeshInstance2D = $"weapon upgrades/multishot_damage"
@onready var multishot_firerate: MeshInstance2D = $"weapon upgrades/multishot_firerate"
@onready var weapon_upgrade_cost_label: Label = $base/weapon_button/weapon_upgrade_cost_label
@onready var atk_stats: Label = $"weapon upgrades/ATK STATS"
@onready var spd_stats: Label = $"weapon upgrades/SPD STATS"
@onready var mult_stats: Label = $"weapon upgrades/MULT STATS"
@onready var spread_stats: Label = $"weapon upgrades/SPREAD STATS"
@onready var accuracy: MeshInstance2D = $"weapon upgrades/accuracy"
@onready var dash_button: MeshInstance2D = $base/dash
@onready var bomb_button: MeshInstance2D = $base/bomb
@onready var pop_button: MeshInstance2D = $base/pop
@onready var teleport_button: MeshInstance2D = $base/teleport
@onready var dashcost_label: Label = $base/dash/dashcost
@onready var bombcost_label: Label = $base/bomb/bombcost
@onready var popcost_label: Label = $base/pop/popcost
@onready var teleportcost_label: Label = $base/teleport/teleportcost
@onready var wave_manager: Node = $"../wave manager"
@onready var click: AudioStreamPlayer2D = $click
@onready var upgrade: AudioStreamPlayer2D = $upgrade
@onready var weapon_upgrade: AudioStreamPlayer2D = $"weapon upgrade"
@onready var ability_upgrade: AudioStreamPlayer2D = $"ability upgrade"
@onready var dimscreen: MeshInstance2D = $dimscreen
@onready var enemies_left: Label = $"enemies left"

var dash_cost = 1000
var bomb_cost = 7.5*1000
var pop_cost = 50*1000
var teleport_cost = 1000*1000

var start
var velocity = Vector2(0,0)
var weapon_velocity = Vector2(0,0)
var weapon_offset = Vector2(0,0)

var clickstrength = 1.0
var passivemoney = 0.0

var strengthcost = 20
var passivecost = 20

var strengthlevel = 0
var passivelevel = 0

var in_weapons = 0
var weapon_upgrade_cost = 50

var laser
var paused = 0

func _ready() -> void:
	start = base.position
	weapon_upgrades.visible = false
	laser = player.get_node("laser")
	dimscreen.visible = false
	
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# audio thing
	click.global_position = player.global_position
	upgrade.global_position = player.global_position
	weapon_upgrade.global_position = player.global_position
	ability_upgrade.global_position = player.global_position

	# come down if hovering
	var target
	if wave_manager.playing:
		if Rect2(-base.mesh.size*0.5,base.mesh.size).has_point(base.get_local_mouse_position()):
			target = start + Vector2(0,500)
			player.in_menu = true
		else:
			if not in_weapons:
				target = start
				player.in_menu = false
			else:
				if not Rect2(-weapon_upgrades.mesh.size*0.5,weapon_upgrades.mesh.size
				).has_point(weapon_upgrades.get_local_mouse_position()):
					target = start
					player.in_menu = false
					in_weapons = 0
					weapon_offset = Vector2(0,0)
					weapon_upgrades.visible = false
				else:
					target = start + Vector2(0,500)
					player.in_menu = true
					in_weapons = 1
					
		velocity = (target-base.position)/3
		base.position += velocity
	
	button.modulate = Color(1,1,1,1)-(Color(1,1,1,1)-button.modulate)*0.9
	
	if player.in_menu:
		# clicking main button
		if Input.is_action_just_pressed("primary") and (
			button.get_local_mouse_position().length() < button.mesh.radius):
				if not paused:
					player.money += clickstrength**2
					click.pitch_scale = randf_range(0.9,1.1)
					click.playing = 1
					button.modulate = Color(0.5,0.5,0.5,1)

		# clicking strength button
		if Input.is_action_just_pressed("primary") and (
		Rect2(-strength_button.mesh.size*0.5,strength_button.mesh.size
		).has_point(strength_button.get_local_mouse_position())):
			
			var loopcount = 1
			if Input.is_action_pressed("superbuy"):
				loopcount = 100000000
			
			if player.money >= strengthcost:
				upgrade.playing = 1
			for _i in range(loopcount):
				if player.money >= strengthcost:
					player.money -= strengthcost
					strengthlevel += 1
					clickstrength = 1 + strengthlevel/2.0
					strengthcost = floor(clickstrength*(20+strengthlevel*1.2))
				else:
					break
		# clicking passive button
		if Input.is_action_just_pressed("primary") and (
		Rect2(-passive_button.mesh.size*0.5,passive_button.mesh.size
		).has_point(passive_button.get_local_mouse_position())):
			var loopcount = 1
			if Input.is_action_pressed("superbuy"):
				loopcount = 100000000
				
			if player.money >= passivecost:
				upgrade.playing = 1
			for _i in range(loopcount):
				if player.money >= passivecost:
					player.money -= passivecost
					passivelevel += 1
					passivemoney = passivelevel/5.0
					passivecost = 10+floor(passivemoney*300)
				else:
					break
		
		# buying ability upgrades
		if Input.is_action_just_pressed("primary"):
			var buy_ability = func(button_node,cost):
				if Rect2(-button_node.mesh.size * 0.5, button_node.mesh.size
				).has_point(button_node.get_local_mouse_position()):
					if player.money >= cost:
						player.money -= cost
						button_node.queue_free()
						ability_upgrade.playing = 1
						return true
				return false
			
			if dash_button: if buy_ability.call(dash_button,dash_cost):
				player.can_dash = true
			if bomb_button: if buy_ability.call(bomb_button,bomb_cost):
				player.can_bomb = true
			if pop_button: if buy_ability.call(pop_button,pop_cost):
				player.can_pop = true
			if teleport_button: if buy_ability.call(teleport_button,teleport_cost):
				player.can_teleport = true
			
		# buying weapon upgrades
		if in_weapons and Input.is_action_just_pressed("primary"):
			var buy_upgrade = func(button_node):
				if Rect2(-button_node.mesh.size * 0.5, button_node.mesh.size
				).has_point(button_node.get_local_mouse_position()):
					if player.money >= weapon_upgrade_cost:
						weapon_upgrade.playing = 1
						player.money -= weapon_upgrade_cost
						weapon_upgrade_cost *= 2
						return true
				return false
				
			
			# dmg speed
			if buy_upgrade.call(damage_firerate):
				laser.damage *= 1.5
				laser.firetime *= 1.25
			# dmg spread
			if buy_upgrade.call(damage_spread):
				laser.damage *= 1.5
				laser.spread += 10
			# speed damage
			if buy_upgrade.call(firerate_damage):
				laser.firetime /= 1.5
				laser.damage /= 1.25
			# speed spread
			if buy_upgrade.call(firerate_spread):
				laser.firetime /= 1.5
				laser.spread += 10
			# multi damage
			if buy_upgrade.call(multishot_damage):
				laser.bulletspershot += 1
				laser.damage /= 1.25
				laser.spread += 10
			# multi firerate
			if buy_upgrade.call(multishot_firerate):
				laser.bulletspershot += 1
				laser.firetime *= 1.25
				laser.spread += 10
			# anti spread
			if buy_upgrade.call(accuracy):
				laser.spread -= 20
				laser.spread = max(0,laser.spread)
		
		# opening weapon tab
		if Input.is_action_just_pressed("primary") and (
		Rect2(-weapon_button.mesh.size*0.5,weapon_button.mesh.size
		).has_point(weapon_button.get_local_mouse_position())):
			in_weapons = 1 - in_weapons
			if in_weapons:
				weapon_offset = Vector2(-540,-10)
				weapon_upgrades.visible = true
			else:
				weapon_offset = Vector2(0,0)
				weapon_upgrades.visible = false
		
	
	# changing button colors
	var dim = func(node,cost):
		node.modulate = Color(0.5,0.5,0.5)
		if (player.money >= cost):
			node.modulate = Color(1,1,1)
	
	dim.call(strength_button, strengthcost)
	dim.call(passive_button, passivecost)
	dim.call(damage_firerate, weapon_upgrade_cost)
	dim.call(damage_spread, weapon_upgrade_cost)
	dim.call(firerate_damage, weapon_upgrade_cost)
	dim.call(firerate_spread, weapon_upgrade_cost)
	dim.call(multishot_damage, weapon_upgrade_cost)
	dim.call(multishot_firerate, weapon_upgrade_cost)
	dim.call(weapon_button,weapon_upgrade_cost)
	dim.call(accuracy,weapon_upgrade_cost)
	if dash_button: dim.call(dash_button,dash_cost)
	if bomb_button: dim.call(bomb_button,bomb_cost)
	if pop_button: dim.call(pop_button,pop_cost)
	if teleport_button: dim.call(teleport_button,teleport_cost)
	
	# move weapons tab
	target = base.global_position + weapon_offset
	weapon_velocity = (target - weapon_upgrades.global_position)/3
	weapon_upgrades.global_position += weapon_velocity
	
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
	
	# change labels
	strengthcost_label.text = "COST: " + abbrev.call(strengthcost)
	strengthlevel_label.text = abbrev.call(clickstrength**2)
	passivecost_label.text = "COST: " + abbrev.call(passivecost)
	passivelevel_label.text = abbrev.call(floor((passivemoney**2*60)*100)/100) + "/s"
	weapon_upgrade_cost_label.text = "$" + abbrev.call(floor(weapon_upgrade_cost*100)/100)
	atk_stats.text = "DAMAGE = " + abbrev.call(floor(laser.damage*100)/100)
	spd_stats.text = "FIRERATE = " + abbrev.call(floor((1/laser.firetime)*100)/100) + "/s"
	mult_stats.text = "BULLETS PER SHOT = " + abbrev.call(floor(laser.bulletspershot*100)/100)
	spread_stats.text = "SPREAD = " + abbrev.call(floor(laser.spread*100)/100)
	var enemy_count = get_tree().get_nodes_in_group("enemies").size()
	enemies_left.text = "ENEMIES LEFT: " + str(enemy_count)
	
	if dashcost_label: dashcost_label.text = "$" + abbrev.call(floor(dash_cost*100)/100)
	if bombcost_label: bombcost_label.text = "$ " + abbrev.call(floor(bomb_cost*100)/100)
	if popcost_label: popcost_label.text = "$" + abbrev.call(floor(pop_cost*100)/100)
	if teleportcost_label: teleportcost_label.text = "$" + abbrev.call(floor(teleport_cost*100)/100)
	
	
	# update money
	player.money += passivemoney**2*delta*60
	money_label.text = "$" + abbrev.call(floor(player.money*100)/100)
	corner_money.text = "$" + abbrev.call(floor(player.money*100)/100)
	
	if Input.is_action_just_pressed("pause"):
		paused = 1-paused
		if paused:
			Engine.time_scale = 0.0
			dimscreen.visible = true
		else:
			Engine.time_scale = 1.0
			dimscreen.visible = false
