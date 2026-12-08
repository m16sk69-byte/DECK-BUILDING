extends "res://main.gd"

var dealt := {}
var actions := {}
var deployments := {}
var deaths_by_name := {}
var enemy_damage := {}
var anomalies := []

func _put_soldier(room: Array, soldier: Dictionary) -> void:
	super._put_soldier(room, soldier)
	deployments[soldier.name] = deployments.get(soldier.name, 0) + 1

func _damage_soldier(unit: Dictionary, amount: int, source: String, soldiers: Array) -> void:
	var before_hp: int = unit.hp
	var soldier_name: String = unit.name
	super._damage_soldier(unit, amount, source, soldiers)
	enemy_damage[source] = enemy_damage.get(source, 0) + before_hp - maxi(0, unit.hp)
	if unit.hp <= 0:
		deaths_by_name[soldier_name] = deaths_by_name.get(soldier_name, 0) + 1

func _fight(party: Dictionary, slot: int) -> void:
	await super._fight(party, slot)
	if phase in ["교착", "전투한도"]:
		anomalies.append({"phase":phase, "round":round_number, "room":slot, "allies":lanes[party.lane].rooms[slot].duplicate(true), "enemies":party.units.duplicate(true)})


func _refresh() -> void:
	pass

func _start_music() -> void:
	pass

func _log(_value: String) -> void:
	pass

func _finish(won: bool) -> void:
	phase = "클리어" if won else "패배"

func _soldier_attack(ally: Dictionary, party: Dictionary, taunters: Array) -> void:
	var before := damage_total
	super._soldier_attack(ally, party, taunters)
	var name_value: String = ally.name
	dealt[name_value] = dealt.get(name_value, 0) + damage_total - before
	actions[name_value] = actions.get(name_value, 0) + 1

# Test-only presentation suppression. Game state transitions and seeded choices match main.gd.
func _ready() -> void:
	options_box = HBoxContainer.new()
	card_icons["고블린"] = null
	sprite_icons["고블린"] = null

func _clear(_node: Node) -> void:
	pass

func _show_card_event_choices() -> void:
	pass

func _show_merchant_choices() -> void:
	pass

func _show_research_choices() -> void:
	pass

func _show_card_reward() -> void:
	phase = "카드 보상"
	offered_cards.clear()
	var candidates: Array = ROUND_CARD_POOL.filter(func(card_name): return card_defs.has(card_name) and not _starter_only(card_name))
	var reward_rng := _seeded_rng("reinforcement_reward", round_number * 10 + bonus_reward_remaining) if bonus_reward_remaining > 0 else _seeded_rng("card_reward", round_number)
	offered_cards = _sample_reward_cards(candidates, 3, reward_rng)

func _show_rewards() -> void:
	phase = "보스 보상"

func _show_event() -> void:
	var eligible := _eligible_events(round_number + 1)
	pending_event = false
	phase = "이벤트"
	var event_stream := _seeded_rng("event", round_number + 1)
	var event_name: String
	var early_stream := _seeded_rng("early_event_choice", round_number)
	if round_number == early_event_after and early_stream.randi_range(0, 99) < 80:
		event_name = EARLY_EVENTS[early_stream.randi_range(0, EARLY_EVENTS.size() - 1)]
	elif eligible.is_empty():
		_next_round()
		return
	elif eligible.has(COUNT_EVENT) and event_stream.randi_range(0, 1) == 0:
		event_name = COUNT_EVENT
	else:
		eligible.erase(COUNT_EVENT)
		if eligible.is_empty():
			_next_round()
			return
		event_name = _random_event(eligible, event_stream)
	seen_events.append(event_name)
	current_event = event_name
	event_index += 1
