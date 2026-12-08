extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func setup_game(game) -> void:
	game._new_game(42)
	game.simulation_fast = true
	game.phase = "웨이브"
	game.log_lines.clear()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame

	# A wounded healer prioritizes a wounded teammate and never heals itself.
	setup_game(game)
	game.card_defs["고블린"].attack = 0
	game.lanes[0].rooms[0].append({"name":"고블린", "hp":1, "max_hp":1})
	var healer = game._make_enemy("회복술사")
	healer.hp = 5
	var guard := {"name":"기사", "hp":10, "max_hp":18, "attack":1}
	await game._fight({"lane":0, "units":[healer, guard]}, 0)
	assert(healer.hp == 5 and guard.hp == 15)
	assert(game.log_lines.any(func(line): return line.begins_with("회복술사 → 기사 체력 5 회복")))

	# With only a full-health or healing-blocked companion, a healer attacks the front.
	for blocked in [false, true]:
		setup_game(game)
		game.card_defs["고블린"].attack = 0
		var front := {"name":"고블린", "hp":8, "max_hp":8}
		var rear := {"name":"고블린", "hp":1, "max_hp":1}
		game.lanes[0].rooms[0].append_array([front, rear])
		healer = game._make_enemy("회복술사")
		healer.hp = 8
		guard = {"name":"기사", "hp":10 if blocked else 18, "max_hp":18, "attack":1, "heal_blocked":blocked}
		await game._fight({"lane":0, "units":[healer, guard]}, 0)
		assert(front.hp == 0 and healer.hp == 8)
		assert(guard.hp == (10 if blocked else 18))
		assert(game.log_lines.any(func(line): return line.begins_with("회복술사 → 고블린 8 피해")))

	# A lone saint attacks every soldier instead of healing herself.
	setup_game(game)
	game.card_defs["고블린"].attack = 0
	var defenders := [{"name":"고블린", "hp":20, "max_hp":20}, {"name":"고블린", "hp":25, "max_hp":25}]
	game.lanes[0].rooms[0].append_array(defenders)
	var saint = game._make_enemy("성녀")
	saint.hp = 10
	await game._fight({"lane":0, "units":[saint]}, 0)
	assert(saint.hp == 10 and game.lanes[0].rooms[0].is_empty())
	assert(game.log_lines.any(func(line): return line.begins_with("성녀 → 고블린 20 피해")))
	assert(game.log_lines.any(func(line): return line.begins_with("성녀 → 고블린 25 피해")))

	# A wounded saint heals other wounded, unblocked allies instead of attacking.
	setup_game(game)
	game.card_defs["고블린"].attack = 0
	game.lanes[0].rooms[0].append({"name":"고블린", "hp":1, "max_hp":1})
	saint = game._make_enemy("성녀")
	saint.hp = 10
	guard = {"name":"기사", "hp":5, "max_hp":20, "attack":1}
	await game._fight({"lane":0, "units":[saint, guard]}, 0)
	assert(saint.hp == 10 and guard.hp == 20)
	assert(not game.log_lines.any(func(line): return line.begins_with("성녀 → 고블린")))

	# Attack reduction applies to fallback attacks, not the healer's healing value.
	setup_game(game)
	game.lanes[0].rooms[0].append({"name":"포자술사", "hp":20, "max_hp":20})
	healer = game._make_enemy("회복술사")
	await game._fight({"lane":0, "units":[healer]}, 0)
	assert(game.log_lines.any(func(line): return line.begins_with("회복술사 → 포자술사 8 피해")))

	# Healing another defender can still create a repeated state.
	setup_game(game)
	game.lanes[0].rooms[0].append_array([{"name":"포자술사", "hp":8, "max_hp":8}, {"name":"포자술사", "hp":8, "max_hp":8}])
	var shield = game._make_enemy("방패병")
	var healer2 = game._make_enemy("회복술사")
	healer = game._make_enemy("회복술사")
	await game._fight({"lane":0, "units":[shield, healer, healer2]}, 0)
	assert(game.phase == "교착")

	print("CHECK PASSED: healer fallback, targets, area attacks, attack reduction and remaining stalemates")
	quit()
