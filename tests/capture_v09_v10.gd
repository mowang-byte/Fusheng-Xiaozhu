extends SceneTree
## Actual Godot rendered V0.9 story progression. No injected money/items;
## resource acquisition uses the real harvest, gathering, sale, quest, shop and estate rules.
var game:Node
var main:Node
var captures:=0
var output_dir:String
func _initialize()->void:call_deferred("_run")
func _capture(name:String)->void:
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    if img==null or img.is_empty():printerr("ERROR empty viewport");return
    var err:=img.save_png(output_dir.path_join(name+".png"))
    print("CAPTURE ",name," viewport ",img.get_size()," window ",DisplayServer.window_get_size()," result ",err)
    if err==OK:captures+=1
    if OS.has_feature("linux") and FileAccess.file_exists("/usr/bin/import"):
        var out:Array=[]
        var handle:=DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
        var result:=OS.execute("/usr/bin/import",["-window",str(handle),output_dir.path_join(name+"-window.png")],out,true)
        print("WINDOW_CAPTURE ",name," status ",result)
func _settle()->void:
    for i in range(5):await process_frame
func _travel(map_id:String)->void:
    main.world.request_travel.emit(map_id)
    await _settle()
    if game.current_map!=map_id:
        printerr("ERROR capture travel: ",map_id)
        quit(1)
func _at(p:Vector2)->void:
    main.world.player.position=p
    game.player_position=p
    await _settle()
func _key(code:int)->void:
    var e:=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=true
    root.push_input(e,true)
    await _settle()
    e=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=false
    root.push_input(e,true)
    await _settle()
func _choose(id:String)->void:
    main.hud.story_choice_buttons[id].pressed.emit()
    await _settle()
    main.hud.story_confirm.pressed.emit()
    await _settle()
func _time(minutes:int)->void:
    game.minute=minutes
    game.changed.emit()
    await _settle()
func _encounter(id:String,p:Vector2,minutes:int,prefix:String)->void:
    await _time(minutes)
    await _at(p)
    await _key(KEY_E)
    assert(main.hud.modal=="encounter")
    await _capture(prefix)
    main.hud.encounter_confirm.pressed.emit()
    await _settle()
    assert(game.encounter_status(id).get("claimed",false))
    main.hud.close_modal()
    await _settle()
func _run()->void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v09-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    await _settle()
    for i in range(4): assert(game.harvest(i))
    assert(game.sell("cabbage",game.item_count("cabbage")))
    assert(game.chop_wood() and game.gather("stone") and game.gather("herb"))
    assert(game.sleep_day())
    assert(game.chop_wood() and game.gather("stone"))
    await _key(KEY_N)
    await _capture("01-story-journal")
    main.hud.close_modal()
    await _settle()
    await _travel("village")
    game.talk_to("yue")
    await _at(Vector2(450,265))
    await _capture("02-storyteller")
    await _key(KEY_E)
    assert(main.hud.modal=="story")
    await _capture("03-chapter1")
    await _choose("root_farmer")
    assert(game.story.chapter==1)
    main.hud.close_modal()
    await _settle()
    assert(game.accept_quest("q_yue_herb") and game.complete_quest("q_yue_herb"))
    await _travel("shop")
    assert(game.open_business())
    await _travel("village")
    await _at(Vector2(450,265))
    await _key(KEY_E)
    await _capture("04-chapter2")
    await _choose("prosperity")
    assert(game.story.chapter==2)
    main.hud.close_modal()
    await _settle()
    await _travel("forest")
    await _travel("estate")
    assert(game.buy_estate())
    await _at(Vector2(555,315))
    await _key(KEY_E)
    assert(game.current_map=="shrine" and game.story.visited_shrine)
    await _time(510)
    await _capture("05-shrine-day")
    await _at(Vector2(320,177))
    await _key(KEY_E)
    assert(main.hud.modal=="story")
    await _capture("06-chapter3")
    await _choose("protect_mountains")
    assert(game.story.chapter==3)
    await _capture("07-chapter3-ending")
    main.hud.close_modal()
    await _settle()
    await _encounter("spring_water",Vector2(145,179),510,"08-spring-water")
    await _encounter("forgotten_letter",Vector2(478,179),780,"09-forgotten-letter")
    await _time(1110)
    await _at(Vector2(490,276))
    await _capture("10-traveler-dusk")
    await _encounter("traveler",Vector2(490,276),1110,"11-traveler-encounter")
    await _key(KEY_N)
    await _capture("12-completed-journal")
    main.hud.story_tabs.encounters.pressed.emit()
    await _settle()
    await _capture("13-encounter-journal")
    main.hud.close_modal()
    await _settle()
    game.day=91
    game.minute=510
    game.refresh_calendar()
    await create_timer(.8).timeout
    await _capture("14-shrine-winter")
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    await create_timer(.8).timeout
    await _capture("15-shrine-winter-1920x1080")
    print("CAPTURES ",captures,"/16")
    await root.get_node("Soundscape").shutdown_audio()
    quit(0 if captures==16 else 1)
