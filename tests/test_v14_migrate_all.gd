extends SceneTree
## Independent original release schema1–12 fixtures. Business catalog is additive; all prior entries preserved.
var game: Node
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func check(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS ", label)
	else: failures += 1; printerr("FAIL ", label)
func normalized() -> Dictionary:
	return JSON.parse_string(JSON.stringify(game._state(game.player_position)))
func _run() -> void:
	game = root.get_node("Game")
	game.save_path = "user://restart-isolated-test.save"
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		quit(2); return
	var version := int(args[1])
	var prior: Dictionary = game._read_json(game.save_path if args[0] == "migrate" else game.save_path + ".bak")
	var old_path: String = game.save_path if args[0] == "migrate" else game.save_path + ".bak"
	var hash_before := FileAccess.get_sha256(old_path)
	check(prior.get("version") == version, "genuine schema %s file" % version)
	check(game.load_game(), "load successful")
	var current := normalized()
	var matches := true
	for key in prior:
		if key == "version": continue
		if key in ["npc_relations","npc_talked","npc_gifted","social_claims","quest_states"]:
			for id in prior[key]:
				if not current[key].has(id) or current[key][id]!=prior[key][id]:matches=false;print("NPC/social field mismatch ",key," ",id)
			continue
		if key == "business":
			for k in prior.business:
				if k in ["stock","prices","warehouse"]:
					for id in prior.business[k]:
						if not current.business[k].has(id) or current.business[k][id]!=prior.business[k][id]:matches=false;print("Business mismatch ",k," ",id)
				else:
					if current.business[k]!=prior.business[k]:matches=false;print("Business mismatch ",k)
			continue
		if not current.has(key) or current[key] != prior[key]:
			print("mismatch ", key, ": ", current.get(key), " vs ", prior[key])
			matches = false
	check(matches, "every old persisted field preserved")
	check(current.get("version") == 13, "new schema thirteen")
	check(bool(game.progression_status().get("legacy", false)) == (version<10 or bool(prior.get("progression",{}).get("legacy",false))), "previous player cohort remains correct")
	if version>=11:
		check(current["market"]==prior["market"],"actual V1.2 market state and old fulfilled order exact")
	else:
		check(game.market.get("reputation")==0 and game.market.get("total_contracts")==0 and not game.market.get("supply",{}).is_empty(), "additive market defaults")
	if version==12:
		check(current.life==prior.life,"genuine V1.3 exploration and all branch choices exact")
		check(current.homestead==prior.homestead,"genuine V1.3 investments exact")
		check(current.npc_relations==prior.npc_relations,"genuine V1.3 resident relations exact")
	else:
		check(current.has("life") and current.life.discoveries.is_empty() and current.life.gathered_ever.is_empty(),"additive V1.3 life state")
		check(current.has("homestead") and int(current.homestead.get("tools",-1))==0 and int(current.homestead.get("reservoir",-1))==0,"old player unpurchased investment defaults")
		check(current.npc_relations.get("tea_master")==0 and current.npc_relations.get("boatman")==0 and current.npc_relations.get("herbalist")==0,"new residents not artificially befriended")
	check(current.has("garden"),"additive V1.4 garden state")
	check(game.business.stock.size()>=prior.get("business",{}).get("stock",{}).size() and game.business.stock.values().count(0)>0,"new catalog entries default")
	check(FileAccess.get_sha256(old_path) == hash_before, "old bytes unchanged after loading")
	if args[0] == "migrate":
		check(game.save_game(), "first normal save")
		check(FileAccess.get_sha256(game.save_path + ".bak") == hash_before, "original bytes archived")
		var after: Dictionary = game._read_json(game.save_path)
		check(after == normalized(), "every new and old field persisted")
	else:
		check(game._read_json(game.save_path) == current, "exact continuation from schema thirteen")
		var file := FileAccess.open(game.save_path, FileAccess.WRITE)
		file.store_string("intentional isolated corruption"); file.close()
		check(game.load_game(), "corrupt upgraded main recovers old genuine backup")
		check(normalized() == current, "recovery equals migration")
		check(FileAccess.get_sha256(game.save_path + ".bak") == hash_before, "backup bytes still unchanged")
		check(game.save_game() and game._read_json(game.save_path) == current, "normal re-save unchanged")
	print("RESULT v14 migration schema", version, " ", args[0], ": ", checks - failures, "/", checks, " passed")
	quit(0 if failures == 0 else 1)
