extends SceneTree
## Main-entry test: real WASD / E / Space / B / Escape routed through Viewport,
## actual physics, AI and Game. Fixtures position combat participants or fill
## inventory, but all tested battle/loot/map actions use keyboard input.
var app:Node
var game:Node
var world:Node2D
var checks:=0
var failed:=0
var old_path:=""
var notices:Array[String]=[]

func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
	checks+=1
	if ok: print("PASS "+label)
	else:
		failed+=1
		printerr("FAIL "+label)

func _physics(n:int=1)->void:
	for i in n:
		await physics_frame
		await process_frame

func _key(code:int,down:bool)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func _tap(code:int)->void:
	_key(code,true)
	await process_frame
	_key(code,false)
	await _physics(2)

func _hold(code:int,count:int)->void:
	_key(code,true)
	await _physics(count)
	_key(code,false)
	await _physics(2)

func _place(pos:Vector2)->void:
	world.player.position=pos
	world.player.velocity=Vector2.ZERO
	await _physics(1)

func _near(id:String,offset:Vector2=Vector2(-33,0))->void:
	await _place(world.enemy_bodies[id].position+offset)

func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))

func _run()->void:
	create_timer(90,true).timeout.connect(func():printerr("V04 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	if game==null:
		printerr("Missing Game singleton")
		quit(2)
		return
	old_path=game.save_path
	game.save_path="user://world-v04-%d.save"%OS.get_process_id()
	_cleanup()
	game.notice.connect(func(message:String):notices.append(message))
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	world=app.world
	_check(game.current_map=="home","Main initially home")
	var first_wood:int=game.item_count("wood")
	await _place(Vector2(455,124))
	await _hold(KEY_D,94)
	await _hold(KEY_W,14)
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="village","walk home bridge and E to village")
	await _hold(KEY_W,38)
	await _hold(KEY_D,320)
	_check(world.player.position.distance_to(world.FOREST_SIGN_POS)<45,"walk village lane into forest sign reach")
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="forest" and world.player.position.distance_to(Vector2(80,289))<.2,"E enters actual forest at safe spawn")
	if game.current_map!="forest":
		_cleanup()
		game.save_path=old_path
		quit(2)
		return
	_check(world.tiles is TileMapLayer and world.enemy_bodies.size()==2 and world.enemy_bodies.boar is CharacterBody2D and world.enemy_sprites.spirit is AnimatedSprite2D,"actual forest tile map and animated physical enemies")
	var hp_start:int=game.health
	var boar_start:Vector2=world.enemy_bodies.boar.position
	await _physics(100)
	_check(game.health==hp_start and world.enemy_bodies.boar.position.distance_to(boar_start)>3,"safe spawn while boar patrols")
	var stamina_start:int=game.stamina
	var boar_hp:int=game.enemy_hp.boar
	await _tap(KEY_SPACE)
	_check(game.stamina==stamina_start and game.enemy_hp.boar==boar_hp,"Space far away does not spend stamina or enemy HP")
	await _place(Vector2(515,195))
	await _hold(KEY_D,64)
	_check(world.player.position.x<576 and world.player.position.x>515,"creek obstacle blocks physical east movement")
	await _place(Vector2(115,226))
	await _hold(KEY_W,40)
	_check(world.player.position.y>204 and world.player.position.y<226,"pine root blocks physical north movement")
	# Chase and contact from a fixture within reach of boar.
	await _near("boar",Vector2(-68,0))
	var distance:float=world.enemy_bodies.boar.position.distance_to(world.player.position)
	await _physics(30)
	_check(world.enemy_bodies.boar.position.distance_to(world.player.position)<distance-8,"boar chases player in reachable clearing")
	# A close contact should damage once, then respect contact cooldown.
	var health_before:int=game.health
	await _near("boar",Vector2(-14,0))
	await _physics(3)
	_check(game.health==health_before-8,"actual enemy contact applies boar damage")
	var wounded:int=game.health
	await _physics(18)
	_check(game.health==wounded,"contact cooldown prevents rapid repeated damage")
	await _tap(KEY_B)
	var frozen_enemy:Vector2=world.enemy_bodies.boar.position
	var frozen_player:Vector2=world.player.position
	var frozen_health:int=game.health
	var frozen_hp:int=game.enemy_hp.boar
	var frozen_minute:int=game.minute
	await _hold(KEY_D,45)
	await _tap(KEY_SPACE)
	_check(game.world_frozen and world.enemy_bodies.boar.position.distance_to(frozen_enemy)<.1 and world.player.position.distance_to(frozen_player)<.1 and game.health==frozen_health and game.enemy_hp.boar==frozen_hp and game.minute==frozen_minute,"actual bag freezes player, enemy, clock and combat input")
	await _tap(KEY_ESCAPE)
	_check(not game.world_frozen,"Esc resumes forest combat")
	# Base attack, cooldown, equipped attack and one-time auto drop.
	await _near("boar")
	var stamina_before:int=game.stamina
	await _tap(KEY_SPACE)
	_check(game.enemy_hp.boar==28 and game.stamina==stamina_before-2 and int(world.enemy_bars.boar.value)==28,"Space unarmed damage 7, stamina 2, live bar")
	_check(world.slash.visible and not world.weapon_sprite.visible,"unarmed attack arc does not show farm tool")
	await _tap(KEY_SPACE)
	_check(game.enemy_hp.boar==28 and game.stamina==stamina_before-2,"Space attack cooldown")
	game.add_item("wooden_blade",1)
	game.equip_item("wooden_blade")
	await _physics(29)
	await _near("boar")
	await _tap(KEY_SPACE)
	_check(game.enemy_hp.boar==13 and world.weapon_sprite.visible and world.weapon_sprite.texture.resource_path.ends_with("wooden_blade.png"),"Space equipped wooden-blade 15 damage, correct independent visual")
	await _physics(29)
	await _near("boar")
	await _tap(KEY_SPACE)
	_check(game.enemy_hp.boar==0 and not world.enemy_bodies.boar.visible and game.item_count("wild_hide")==2 and game.pending_loot.boar==0,"defeat auto-adds exactly two hide, hides enemy")
	await _physics(29)
	await _tap(KEY_SPACE)
	_check(game.item_count("wild_hide")==2,"dead enemy cannot reward again")
	# Exercise full-inventory pending bag using a controlled inventory fixture.
	var original_inventory:Array=game.inventory.duplicate(true)
	for i in game.inventory.size():
		if str(game.inventory[i]["id"]).is_empty():game.inventory[i]={"id":"wood","count":99}
	game.changed.emit()
	await _near("spirit")
	await _tap(KEY_SPACE)
	await _physics(29)
	await _near("spirit")
	await _tap(KEY_SPACE)
	_check(game.enemy_hp.spirit==0 and int(game.pending_loot.spirit)==1 and world.loot_sprites.spirit.visible,"full bag defeat leaves real pending-loot sprite")
	await _place(world.loot_sprites.spirit.position)
	await _tap(KEY_E)
	_check(int(game.pending_loot.spirit)==1 and world.loot_sprites.spirit.visible,"E while full preserves drop")
	game.inventory=original_inventory
	game.changed.emit()
	# Return/re-enter before pickup: HP and pending bag survive as Game state.
	await _place(Vector2(80,299))
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="village" and world.player.position.distance_to(Vector2(596,235))<.2,"E returns to correct village east spawn")
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="forest" and game.enemy_hp.boar==0 and game.enemy_hp.spirit==0 and world.loot_sprites.spirit.visible,"reenter preserves dead enemies and pending bag")
	await _place(world.loot_sprites.spirit.position)
	await _tap(KEY_E)
	_check(int(game.pending_loot.spirit)==0 and not world.loot_sprites.spirit.visible and game.item_count("spirit_herb")==1,"E collects pending drop exactly once")
	await _tap(KEY_E)
	_check(game.item_count("spirit_herb")==1,"cannot recollect empty bag")
	# Advance to morning, verify resurrection, then real contact faint.
	var day_before:int=game.day
	game.sleep_day()
	await _physics(3)
	_check(game.day==day_before+1 and game.current_map=="forest" and game.enemy_hp.boar==35 and game.enemy_hp.spirit==28 and world.enemy_bodies.boar.visible,"new day restores enemy health and actual sprites")
	game.health=1
	var hide_before:int=game.item_count("wild_hide")
	var wood_before:int=game.item_count("wood")
	day_before=game.day
	await _near("boar",Vector2(-10,0))
	await _physics(6)
	world=app.world
	_check(game.current_map=="home" and game.day==day_before+1 and game.health>=50 and world.player.position.distance_to(Vector2(320,214))<.2,"actual enemy contact faint returns safely home next day")
	_check(game.item_count("wood")==wood_before and wood_before==first_wood and game.item_count("wild_hide")==hide_before and game.has_save(),"faint preserves inventory and writes save")
	_cleanup()
	game.save_path=old_path
	print("V0.4 WORLD ",checks-failed,"/",checks," passed")
	quit(0 if failed==0 else 1)
