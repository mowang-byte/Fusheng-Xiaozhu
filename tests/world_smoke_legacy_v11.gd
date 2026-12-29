extends Node
## Runs real CharacterBody2D physics through the same World node used by main.
var world
var failures := 0

func _ready() -> void:
	call_deferred("_run")

func _check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: ",label)
	else:
		failures+=1
		push_error("FAIL: "+label)

func _move(actions: Array[String],frames: int) -> void:
	for action in actions: Input.action_press(action)
	for i in frames: await get_tree().physics_frame
	for action in actions: Input.action_release(action)
	await get_tree().physics_frame

func _run() -> void:
	Game.new_game(true)
	Game.active_game=true
	Game.set_frozen(false)
	world=load("res://scripts/world.gd").new()
	add_child(world)
	await get_tree().physics_frame
	_check(world.player is CharacterBody2D,"CharacterBody2D runtime player")
	_check(world.tiles is TileMapLayer and world.tiles.tile_set.tile_size==Vector2i(32,32),"32px TileMapLayer")
	world.player.position=Vector2(330,240)
	await _move(["move_right"],16)
	var distance: float=world.player.position.distance_to(Vector2(330,240))
	_check(distance>19.0,"rightward walking")
	world.player.position=Vector2(330,240)
	await _move(["move_right","move_up"],16)
	var diagonal: float=world.player.position.distance_to(Vector2(330,240))
	_check(absf(diagonal-distance)<2.0,"normalized diagonal")
	world.player.position=Vector2(455,196)
	await _move(["move_right"],65)
	_check(world.player.position.x<480,"river collision")
	world.player.position=Vector2(456,129)
	await _move(["move_right"],96)
	_check(world.player.position.x>585,"bridge crosses river")
	world.player.position=Vector2(123,170)
	await _move(["move_up"],40)
	_check(world.player.position.y>151,"house collision")
	world.player.position=Vector2(320,214)
	Game.set_frozen(true)
	await _move(["move_right"],20)
	_check(world.player.position.distance_to(Vector2(320,214))<0.1,"frozen world")
	Game.set_frozen(false)
	print("WORLD SMOKE: ",failures," failures")
	get_tree().quit(failures)
