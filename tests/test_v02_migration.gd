extends SceneTree
## Migration is tested across SEPARATE processes. First extract the actual v0.1
## delivered project into a temporary directory, then run its test_save_restart.gd
## with "-- write". Use the identical isolated XDG_DATA_HOME for these v2 steps:
## "-- migrate", "-- read-v2", "-- recover". Never points at the production save.
var game: Node
var checks:=0
var failures:=0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool,label: String) -> void:
    checks+=1
    if ok: print("PASS ",label)
    else:
        failures+=1
        printerr("FAIL ",label)
func _legacy_equal() -> bool:
    return game.player_position==Vector2(280,210) and game.minute==770 and game.day==3 and game.coins==396 and game.first_sale_rewarded and game.stump_chopped and game.water==5 and game.stamina==93 and game.hunger==80 and game.health==100 and game.inventory.size()==24 and game.item_count("cabbage_seed")==6 and game.item_count("wood")==5 and game.fields[0]["stage"]=="tilled" and game.fields[4]["stage"]=="seedling" and game.fields[4]["watered"] and game.selected_slot==2 and game.hotbar[2]=="watering_can"
func _cleanup() -> void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run() -> void:
    game=root.get_node_or_null("Game")
    if game==null: quit(2);return
    game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=1: printerr("Use -- migrate, -- read-v2, or -- recover");quit(2);return
    match args[0]:
        "migrate":
            var source: Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(source.get("version")==1 and not source.has("thirst"),"source is actual v1 envelope")
            _check(game.load_game(),"v2 accepts v1")
            _check(_legacy_equal(),"all original fields match exact values")
            _check(game.thirst==100 and game.gathered.size()==5 and game.gathered.values().count(false)==5,"new fields initialized to defaults")
            _check(FileAccess.get_sha256(game.save_path)==digest and game._read_json(game.save_path)["version"]==1,"load does NOT rewrite old bytes")
            game.advance_minutes(60)
            _check(game.gather("herb") and game.gather("fiber") and game.craft("rope") and game.craft("fishing_rod") and game.gather("fishing"),"v2 gameplay after legacy load")
            _check(game.save_game(),"normal save writes v2")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"old v1 original retained byte-identical backup")
            _check(game._read_json(game.save_path)["version"]==2,"main schema version is two")
        "read-v2":
            _check(game.load_game(),"second independent v2 process loads upgraded save")
            _check(game.thirst==96 and game.hunger==77 and game.health==100 and game.minute==830 and game.day==3,"v2 restart restores clock and vitals")
            _check(game.gathered["herb"] and game.gathered["fiber"] and game.gathered["fishing"] and not game.gathered["stone"] and not game.gathered["berry"],"resource flags persist independently")
            _check(game.item_count("fishing_rod")==1 and game.item_count("fish")==2 and game.item_count("wood")==3 and game.item_count("herb")==2,"crafted rod and gathered inventory persist")
            _check(game.player_position==Vector2(280,210) and game.water==5 and game.coins==396 and game.first_sale_rewarded and game.stump_chopped and game.fields[4]["watered"],"legacy state stays intact with new fields")
            var original_digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.save_game(),"second valid v2 save rotates backup")
            _check(game._read_json(game.save_path+".bak")["version"]==2 and FileAccess.get_sha256(game.save_path+".bak")!=original_digest,"most recent valid v2 becomes backup")
        "recover":
            # Corrupt the main intentionally in this isolated test directory.
            var valid_backup:=FileAccess.get_sha256(game.save_path+".bak")
            var file:=FileAccess.open(game.save_path,FileAccess.WRITE)
            file.store_string("invalid-json")
            file.close()
            _check(game.load_game() and game.thirst==96 and game.gathered["fishing"] and game.item_count("fishing_rod")==1,"bad v2 main restores latest valid backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==valid_backup,"save after recovery preserves valid backup rather than corrupt main")
            _cleanup()
        _:
            printerr("Invalid phase");quit(2);return
    print("RESULT ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
