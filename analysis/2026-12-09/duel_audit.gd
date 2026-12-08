extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://simulation_game.gd").new()
	root.add_child(game)
	await process_frame
	game.simulation_fast = true
	var matchups := [["기사"], ["도적"], ["방패병"], ["언데드 사냥꾼"], ["기사", "회복술사"], ["방패병", "회복술사"]]
	var data := {}
	for card_name in game.CARDS:
		var definition: Dictionary = game.CARDS[card_name]
		if definition.type != "soldier": continue
		var records := []
		for opponent_names in matchups:
			game._new_game(42)
			game.simulation_fast = true
			game.phase = "웨이브"
			game.dealt.clear()
			game.actions.clear()
			game.anomalies.clear()
			var stats: Dictionary = game._soldier_stats(card_name)
			var soldier := {"name":card_name, "hp":stats.hp, "max_hp":stats.hp}
			game.lanes[0].rooms[0].append(soldier)
			var enemies := []
			for name_value in opponent_names: enemies.append(game._make_enemy(name_value))
			var party := {"lane":0,"units":enemies}
			await game._fight(party, 0)
			var result: String = "교착" if game.phase == "교착" else ("승리" if game._live_enemies(party).is_empty() else ("패배" if game.lanes[0].rooms[0].is_empty() else game.phase))
			records.append({"enemies":opponent_names, "result":result, "soldier_hp":soldier.hp, "enemy_hp":enemies.map(func(e): return maxi(0,e.hp)), "actions":game.actions.get(card_name, 0), "damage":game.dealt.get(card_name, 0)})
		data[card_name]={"cost":definition.cost,"hp":definition.hp,"attack":definition.attack,"rarity":definition.get("rarity","미정"),"matches":records}
	var file := FileAccess.open("res://duel_results.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"  "))
	print("DUELS COMPLETE soldiers=",data.size()," battles=",data.size()*matchups.size())
	quit()
