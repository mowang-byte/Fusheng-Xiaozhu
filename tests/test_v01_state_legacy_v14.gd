extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Run with: godot --headless --path . --script res://tests/test_game_state.gd
var game: Node
var failures := 0
var checks := 0
var original_save_path := ""

func _initialize() -> void:
    call_deferred("_run")

func _check(condition: bool, label: String) -> void:
    checks += 1
    if condition:
        print("PASS ", label)
    else:
        failures += 1
        printerr("FAIL ", label)

func _cleanup() -> void:
    for suffix in ["", ".bak",".tmp",".bak.tmp"]:
        var path: String = game.save_path+suffix
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _run() -> void:
    game = root.get_node_or_null("Game")
    if game == null:
        printerr("Missing Game autoload")
        quit(2)
        return
    original_save_path = game.save_path
    game.save_path = "user://game-state-test-%d.save" % OS.get_process_id()
    _cleanup()
    game.new_game(true)
    _check(game.day==3 and game.minute==500 and game.coins==368,"initial time and coins")
    _check(game.inventory.size()==24 and game.hotbar.size()==8 and game.item_count("cabbage_seed")==5,"24 slots and stable hotbar references")
    _check(game.fields.size()==12 and game.fields[0]["stage"]=="mature" and game.fields[4]["stage"]=="seedling" and game.fields[8]["stage"]=="wild","12 plots in initial phases")
    game.select_slot(2)
    _check(not game.use_field(4) and game.water==0 and game.stamina==100,"empty watering can rejected without cost")
    _check(game.fill_water() and game.water==6,"well fills 6")
    _check(game.use_field(4) and game.stamina==98 and game.water==5,"watering one seedling costs 2 stamina and 1 water")
    _check(not game.use_field(4) and game.stamina==98 and game.water==5,"same plot cannot water twice")
    game.set_frozen(true)
    _check(not game.use_field(5) and game.water==5,"frozen menu blocks world actions")
    game.advance_minutes(60)
    _check(game.minute==500,"frozen time does not advance")
    game.set_frozen(false)
    game._process(3.0)
    _check(game.minute==500,"three seconds does not tick")
    game._process(3.0)
    _check(game.minute==510,"six seconds advances ten minutes")
    game.minute=500
    _check(game.harvest(0) and game.item_count("cabbage")==1,"harvest creates exactly one cabbage")
    _check(game.sell("cabbage") and game.coins==400 and game.first_sale_rewarded,"sell first cabbage and get reward once")
    game.player_position=Vector2(300,220)
    _check(game.save_game(),"first save")
    game.new_game(true)
    _check(game.load_game() and game.coins==400 and game.first_sale_rewarded and game.player_position==Vector2(300,220),"load exact saved state and reward flag")
    _check(game.harvest(1) and game.sell("cabbage") and game.coins==412,"second sale gives 12 only")
    _check(game.buy("cabbage_seed") and game.coins==408 and game.item_count("cabbage_seed")==6,"seed purchase gives correct price")
    game.select_slot(0)
    _check(game.use_field(8) and game.fields[8]["stage"]=="tilled" and game.stamina==96,"hoe transforms wild plot")
    game.select_slot(3)
    _check(game.use_field(8) and game.fields[8]["stage"]=="seed" and game.item_count("cabbage_seed")==5,"seed consumes one")
    game.select_slot(2)
    _check(game.use_field(8) and game.fields[8]["watered"],"water new seed")
    game.fill_water()
    _check(game.sleep_day() and game.day==4 and game.minute==360 and game.stamina==100,"sleep settles and saves")
    _check(game.fields[8]["stage"]=="seedling" and game.fields[4]["stage"]=="mature" and game.fields[5]["stage"]=="seedling","watered crop advances one stage, dry crop unchanged")
    _check(not game.fields.any(func(plot):return plot["watered"]),"every watered mark clears")
    _check(game.use_field(8),"water seedling on next day")
    _check(game.sleep_day() and game.fields[8]["stage"]=="mature","seedling becomes mature on next day")
    _check(game.harvest(8),"grown crop harvested")
    game.minute=1430
    var old_day: int = game.day
    game.advance_minutes(10)
    _check(game.day==old_day+1 and game.minute==360,"midnight rollover once")
    game.advance_minutes(10)
    _check(game.day==old_day+1 and game.minute==370,"next tick does not repeat rollover")
    _check(game.chop_wood(),"first chop per day")
    var wood: int=game.item_count("wood")
    var energy: int=game.stamina
    _check(not game.chop_wood() and game.item_count("wood")==wood and game.stamina==energy,"duplicate chop rejected without cost")
    _check(game.sleep_day() and game.chop_wood() and game.item_count("wood")==wood+2,"next day stump replenishes")
    game.hunger=90
    game.stamina=97
    _check(game.eat_bun() and game.hunger==100 and game.stamina==100 and game.item_count("bun")==1,"bun recovery caps both attributes")
    game.hunger=0
    game.stamina=3
    game.select_slot(0)
    _check(not game.use_field(9) and game.stamina==3 and game.fields[9]["stage"]=="wild","zero hunger doubles cost; insufficient energy rejects")
    game.stamina=4
    _check(game.use_field(9) and game.stamina==0,"double energy applies")
    _check(game.harvest(2),"harvest works at zero stamina")
    game.stamina=100
    game.hunger=80
    game.minute=500
    game.advance_minutes(60)
    _check(game.hunger==77 and game.minute==560,"food reduced by three per hour")
    # Fill all empty inventory slots with wood and leave cabbage absent.
    game.remove_item("cabbage",game.item_count("cabbage"))
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":
            game.inventory[i]={"id":"wood","count":99}
    var plot_before: Dictionary=game.fields[3].duplicate()
    _check(not game.harvest(3) and game.fields[3]==plot_before,"full inventory cannot lose mature crop")
    game.coins=0
    _check(not game.buy("cabbage_seed") and game.coins==0,"unaffordable purchase does not charge")
    game.new_game(true)
    game.coins=123
    game.player_position=Vector2(301,222)
    _check(game.save_game(),"write test archive for backup")
    game.coins=222
    _check(game.save_game(),"rotate valid backup before replacing")
    var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
    f.store_string("{corrupt")
    f.close()
    _check(game.load_game() and game.coins==123 and game.player_position==Vector2(301,222),"corrupt main restored from previous valid backup")
    _check(game.save_game(),"valid recovered state can replace corrupt main")
    _cleanup()
    game.save_path = original_save_path
    print("RESULT ", checks-failures,"/",checks," passed")
    quit(1 if failures>0 else 0)
