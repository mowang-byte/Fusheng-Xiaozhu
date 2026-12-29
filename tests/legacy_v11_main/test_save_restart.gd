# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
## Run two separate processes with -- write / -- read. Use dedicated test save.
func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var game := root.get_node_or_null("Game")
    if game == null:
        printerr("Missing Game autoload")
        quit(2)
        return
    game.save_path = "user://restart-isolated-test.save"
    var args := OS.get_cmdline_user_args()
    if args.size() == 1 and args[0] == "write":
        for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
            if FileAccess.file_exists(game.save_path+suffix):
                DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
        game.new_game(true)
        game.harvest(0)
        game.sell("cabbage")
        game.buy("cabbage_seed")
        game.fill_water()
        game.select_slot(2)
        game.use_field(4)
        game.chop_wood()
        game.minute=770
        game.player_position=Vector2(280,210)
        game.set_frozen(true)
        if not game.save_game():
            printerr("FAIL write")
            quit(1)
            return
        print("PASS restart-write: position/time/field/water/inventory/reward/stump")
        quit()
    elif args.size() == 1 and args[0] == "read":
        var ok: bool = game.load_game()
        ok = ok and game.player_position==Vector2(280,210) and game.minute==770 and game.day==3
        ok = ok and game.coins==396 and game.first_sale_rewarded and game.stump_chopped
        ok = ok and game.water==5 and game.stamina==93 and game.hunger==80 and game.health==100
        ok = ok and game.inventory.size()==24 and game.item_count("cabbage_seed")==6 and game.item_count("wood")==5
        ok = ok and game.fields[0]["stage"]=="tilled" and game.fields[4]["stage"]=="seedling" and game.fields[4]["watered"]
        ok = ok and game.selected_slot==2 and game.hotbar[2]=="watering_can"
        print("PASS restart-read: all state exact" if ok else "FAIL restart-read: state mismatch")
        for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
            if FileAccess.file_exists(game.save_path+suffix):
                DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
        quit(0 if ok else 1)
    else:
        printerr("Use -- write or -- read")
        quit(2)
