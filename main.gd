extends Control

# Prototype values; see README for the assumptions behind them.
const CARDS = {
	"가시": {"type":"trap", "slot":"바닥", "targeting":"front", "cost":1, "damage":6, "consumable":false, "description":"선두 1명 6 피해"},
	"화살": {"type":"trap", "slot":"벽", "targeting":"rear", "cost":1, "damage":7, "consumable":true, "description":"#소모성\n후방 2명 각 7 피해"},
	"낙석": {"type":"trap", "slot":"천장", "targeting":"all", "cost":2, "damage":8, "consumable":true, "description":"#소모성\n적 전체 각 8 피해"},
	"독가스 함정": {"type":"trap", "slot":"천장", "targeting":"all", "cost":2, "poison":3, "consumable":true, "rarity":"상급", "description":"#소모성\n지나는 적 전체에 #중독3"},
	"폭발 룬": {"type":"trap", "slot":"바닥", "targeting":"front_two", "cost":1, "damage":7, "consumable":true, "rarity":"일반", "rarity_provisional":true, "description":"#소모성\n선두부터 2명 각 7 피해"},
	"가시 그물": {"type":"trap", "slot":"천장", "targeting":"front", "cost":1, "damage":4, "bleed":3, "consumable":true, "rarity":"일반", "rarity_provisional":true, "description":"#소모성\n선두 1명 4 피해 · #출혈3"},
	"작살함정": {"type":"trap", "slot":"벽", "targeting":"second", "cost":1, "damage":6, "consumable":false, "rarity":"일반", "rarity_provisional":true, "description":"두 번째 적 1명 6 피해\n적이 혼자면 그 적에게 피해"},
	"마법전이진": {"type":"trap", "slot":"바닥", "targeting":"lowest_hp", "cost":2, "teleport_next_room":true, "consumable":false, "rarity":"상급", "rarity_provisional":true, "description":"체력이 가장 낮은 적 1명\n경로의 다음 방으로 전이"},
	"치유 봉인 룬": {"type":"trap", "slot":"벽", "targeting":"all", "cost":2, "heal_block":true, "consumable":true, "rarity":"상급", "rarity_provisional":true, "description":"#소모성\n적 전체에게 이번 웨이브 회복 봉인"},
	"고블린": {"type":"soldier", "cost":1, "hp":14, "attack":3, "description":"HP 14 · 선두 3 피해"},
	"고블린 궁수": {"type":"soldier", "cost":1, "hp":8, "attack":6, "description":"HP 8 · 선두 6 피해"},
	"언데드 골렘": {"type":"soldier", "cost":3, "hp":30, "attack":4, "regen":10, "description":"HP 30 · 공격 4\n#재생10"},
	"오크": {"type":"soldier", "cost":2, "hp":30, "attack":5, "front_only":true, "rarity":"일반", "rarity_provisional":true, "description":"HP 30 · 공격 5\n선두 고정"},
	"녹티스": {"type":"soldier", "cost":2, "hp":20, "attack":8, "unique":true, "lifesteal":3, "description":"HP 20 · 공격 8\n#고유 #흡혈3"},
	"마법사": {"type":"soldier", "cost":2, "hp":14, "attack":4, "area_attack":true, "description":"HP 14 · 전체 4 피해"},
	"모험가": {"type":"soldier", "cost":1, "hp":15, "attack":5, "unique":true, "event_only":true, "versatile":true, "rarity":"특급", "description":"HP 15 · 공격 5\n#이벤트 #고유 #만능 · 방 이동 무료"},
	"용인전사": {"type":"soldier", "cost":1, "hp":15, "attack":5, "rarity":"상급", "description":"HP 15 · 공격 5"},
	"서큐버스": {"type":"soldier", "cost":2, "hp":15, "attack":8, "targeting":"rear", "charm":true, "rarity":"상급", "description":"HP 15 · 공격 8\n#매혹 · 후방 공격 후 선두로 이동"},
	"스켈레톤": {"type":"soldier", "cost":2, "hp":10, "attack":8, "revive":true, "rarity":"상급", "rarity_provisional":true, "description":"HP 10 · 공격 8\n#부활 · 전사 후 다음 라운드 부활"},
	"동굴박쥐": {"type":"soldier", "cost":1, "hp":5, "attack":5, "blur":true, "rarity":"일반", "description":"HP 5 · 공격 5\n#흐릿함"},
	"포자술사": {"type":"soldier", "cost":1, "hp":8, "attack":3, "battle_start_attack_down":2, "rarity":"상급", "rarity_provisional":true, "description":"HP 8 · 공격 3\n방 전투 시작 시 적 전체 공격력 -2"},
	"코볼트 정비사": {"type":"soldier", "cost":1, "hp":12, "attack":3, "rearm_adjacent":true, "rarity":"일반", "rarity_provisional":true, "description":"HP 12 · 공격 3\n#재장전 · 생존 시 인접 함정 무료 재장전"},
	"치명적인 독소": {"type":"skill", "cost":2, "toxins":5, "rarity":"특급", "description":"이번 웨이브의 모든 병사와 적에게 #중독5"},
	"유연한 사고": {"type":"skill", "cost":1, "draw":2, "discard":1, "rarity":"상급", "description":"카드 2장 드로우 후 1장 버리기"},
	"생존 본능": {"type":"skill", "cost":1, "hand_soldier_hp":10, "rarity":"특급", "event_only":true, "description":"손패의 병사 카드 체력 +10 (영구)\n#이벤트"},
	"리트라이": {"type":"skill", "cost":1, "retry":true, "rarity":"상급", "rarity_provisional":true, "description":"손패와 버린 더미를 드로우 더미에 섞고 4장 드로우"},
	"융자신청": {"type":"skill", "cost":0, "loan":true, "rarity":"상급", "rarity_provisional":true, "description":"이번 라운드 코스트 +1 · 다음 라운드 -1"},
	"환경보호자금": {"type":"skill", "cost":1, "recycle_cost":true, "rarity":"상급", "rarity_provisional":true, "description":"손패 한 장을 버리고 해당 카드의 비용만큼 코스트 획득"},
	"임프": {"type":"soldier", "cost":0, "hp":4, "attack":3, "rarity":"일반", "description":"HP 4 · 공격 3"},
	"슬라임": {"type":"soldier", "cost":1, "hp":13, "attack":5, "regen":4, "rarity":"상급", "description":"HP 13 · 공격 5\n#재생4"},
	"가고일": {"type":"soldier", "cost":2, "hp":26, "attack":7, "rarity":"일반", "description":"HP 26 · 공격 7"},
	"드래곤": {"type":"soldier", "cost":3, "hp":30, "attack":12, "area_attack":true, "rarity":"특급", "description":"HP 30 · 적 전체 12 피해"},
	"하피": {"type":"soldier", "cost":1, "hp":7, "attack":3, "targeting":"rear", "rarity":"일반", "description":"HP 7 · 후열 3 피해"},
	"사령술사": {"type":"soldier", "cost":6, "hp":25, "attack":5, "area_attack":true, "death_discount":true, "rarity":"상급", "description":"HP 25 · 전체 5 피해\n직전 아군 전사당 비용 -1"},
	"아라크네": {"type":"soldier", "cost":2, "hp":25, "attack":11, "targeting":"highest_attack", "rarity":"상급", "description":"HP 25 · 공격력 최고 적에게 11 피해"},
}
const ENEMY_TYPES = {
	"기사": {"hp":18, "attack":6, "enemy_cost":1, "targeting":"front", "description":"선두 병사 공격"},
	"저격수": {"hp":6, "attack":12, "enemy_cost":1, "targeting":"highest_attack", "requires_party":true, "description":"공격력이 가장 높은 병사 우선 공격 · 혼자 등장 불가"},
	"도적": {"hp":8, "attack":11, "enemy_cost":1, "targeting":"rear", "description":"후열 병사 우선 공격"},
	"방패병": {"hp":42, "attack":4, "enemy_cost":2, "targeting":"front", "taunt":true, "description":"각 방 첫 공격에 도발 · 방 전투 동안 자신에게 단일 공격 유도"},
	"동국의 검사": {"hp":60, "attack":10, "enemy_cost":3, "targeting":"front", "boss_only":true, "attack_count":0, "attack_boost_interval":3, "attack_boost":5, "description":"보스 파티 전용 · 세 번째 공격마다 공격력 +5 후 공격"},
	"마법사": {"hp":15, "attack":9, "enemy_cost":2, "area_attack":true, "requires_party":true, "min_round":6, "description":"모든 병사 범위 공격 · 6라운드부터 · 혼자 등장 불가"},
	"회복술사": {"hp":10, "attack":10, "enemy_cost":1, "heal":true, "heal_amount":5, "requires_party":true, "description":"다른 아군 1명 5 회복 · 회복 대상이 없으면 선두 10 공격 · 혼자 등장 불가"},
	"언데드 사냥꾼": {"hp":34, "attack":8, "enemy_cost":2, "targeting":"front", "blocks_revive":true, "description":"살아서 방 통과 시 그 방 전투에서 전사한 #부활 병사의 부활 차단"},
	"그림자 사수": {"hp":18, "attack":8, "enemy_cost":2, "rear_two":true, "requires_party":true, "min_round":6, "description":"후열 병사 최대 2명에게 각 8 피해 · 6라운드부터 · 혼자 등장 불가"},
	"피에 굶주린자": {"hp":70, "attack":15, "enemy_cost":4, "targeting":"front", "boss_only":true, "inflicts_bleed":5, "description":"선두 병사 공격 · 공격 시 #출혈5"},
	"피를 원하는자": {"hp":40, "attack":20, "enemy_cost":4, "targeting":"rear", "boss_only":true, "inflicts_bleed":5, "description":"후열 병사 우선 공격 · 공격 시 #출혈5"},
	"검신 알론드": {"hp":200, "attack":40, "enemy_cost":10, "targeting":"front", "boss_only":true, "cleanse_every":3, "attacks_since_cleanse":0, "description":"3회 공격 후 다음 행동 전, 또는 방의 병사 전멸 시 상태 이상 회복"},
	"용사": {"hp":90, "attack":60, "boss_only":true, "description":"선두 병사 공격"},
	"전사": {"hp":100, "attack":50, "boss_only":true, "taunt":true, "description":"각 방 첫 공격에 도발"},
	"궁수": {"hp":80, "attack":70, "boss_only":true, "targeting":"highest_attack", "description":"공격력이 가장 높은 병사 우선 공격"},
	"성녀": {"hp":50, "attack":30, "boss_only":true, "heal":true, "heal_all":true, "description":"다른 아군 전체 30 회복 · 회복 대상이 없으면 병사 전체 30 공격"},
}
const ENEMY_BUDGETS := [1, 2, 2, 2, 5, 3, 3, 4, 4, 8, 5, 5, 6, 6, 10, 7, 7, 8, 8, 20]
const BOSS_PARTIES = {5:[["기사", "동국의 검사", "저격수"]], 10:[["피에 굶주린자", "피를 원하는자"]], 15:[["검신 알론드"]], 20:[["전사", "용사", "성녀", "궁수"]]}
const COST_DRAW_RELIC = "유물(임시): 최대 코스트 +1 · 드로우 -1"
const REWARDS = ["최대 코스트 +1", "모든 병사 공격력 +2", "모든 함정 피해 +2", "골드 +12", "모든 병사 체력 10 회복", "언데드 골렘 카드 획득", "최대 코스트 +2", "모든 병사 공격력 +1", COST_DRAW_RELIC]
const STARTER_ONLY_CARDS = ["고블린", "고블린 궁수", "가시", "화살", "낙석"]
const ROUND_CARD_POOL = ["오크", "임프", "슬라임", "가고일", "드래곤", "하피", "사령술사", "아라크네", "용인전사", "서큐버스", "스켈레톤", "동굴박쥐", "포자술사", "코볼트 정비사", "독가스 함정", "폭발 룬", "가시 그물", "작살함정", "마법전이진", "치유 봉인 룬", "치명적인 독소", "유연한 사고", "리트라이", "융자신청", "환경보호자금"]
const CARD_RARITY_WEIGHTS = {"일반":65, "상급":30, "특급":5}
const TEST_EVENTS = ["가능성 연구", "강화 의식", "넌 필요없어!!", "그냥 처음에 보여준거로 해주세요"]
const MADNESS_EVENT = "살을주고 목을친다"
const VAMPIRE_EVENT = "흡혈귀와의 만남"
const WOUNDED_EVENT = "상처입은 모험가"
const DRAGON_EVENT = "용족의 비술"
const CHAOS_EVENT = "새로운 역사를 만들어 가는데"
const EVOLUTION_EVENT = "진화를 위한 준비"
const MERCHANT_EVENT = "수상한 상인"
const COUNT_EVENT = "소수를 새는거다"
const EARLY_EVENTS = ["맞춤 준비", "작전 회의", "긴급 보급", "덱 정리"]
const WISDOM_RELIC = "진정한 깨달음"
const RELIC_POOL = ["광기의 집념", "혼돈의 가면", "용족의 팬던트", COST_DRAW_RELIC, WISDOM_RELIC, "증원", "응원", "염원"]
const NOCTIS_PRICE := 30
const RITUAL_KEYWORDS = {"regen":5, "lifesteal":2, "blur":0, "poison":5, "bleed":3}
const KEYWORD_NAMES = {"regen":"재생", "lifesteal":"흡혈", "blur":"흐릿함", "poison":"중독", "bleed":"출혈"}
const RESEARCH_PRICE := 70
const RITUAL_PRICE := 30
const BAIT_PRICE := 10
const REST_HEAL_RATE := 0.30
const MAP_STAGES = [
	{"type":"trap", "slot":0}, {"type":"room", "slot":0},
	{"type":"trap", "slot":1}, {"type":"trap", "slot":2},
	{"type":"room", "slot":1}, {"type":"trap", "slot":3},
	{"type":"room", "slot":2}, {"type":"trap", "slot":4},
]
var rng := RandomNumberGenerator.new()
var simulation_fast := false
var early_event_after := 2
var next_bonus_draw := 0
var seed_rng := RandomNumberGenerator.new()
var chaos_rng := RandomNumberGenerator.new()
var card_defs: Dictionary = CARDS.duplicate(true)
var research_selected: Array = []
var selected_event_card := -1
var madness_relic := false
var chaos_mask := false
var draw_penalty := 0
var dragon_pendant := false
var wisdom_relic := false
var evolution_rounds_remaining := 0
var evolution_reward := ""
var merchant_purchase_count := 0
var toxin_power := 0
var pending_skill_discards := 0
var pending_recycle_cost := false
var loan_debt := 0
var fallen_revivable: Array = []
var extra_relics: Array = []
var bonus_reward_remaining := 0
var bonus_reward_return := ""
var deck: Array = []
var hand: Array = []
var draw_pile: Array = []
var discard_pile: Array = []
var lanes: Array = []
var map_seed := 0
var map_crossings: Array = []
var parties: Array = []
var reserves: Array = []
var moving_soldier: Dictionary = {}
var selected_order: Dictionary = {}
var phase := "준비"
var round_number := 1
var max_cost := 3
var cost := 3
var gold := 30
var soldier_bonus := 0
var trap_bonus := 0
var damage_total := 0
var cards_used := 0
var deaths_this_wave := 0
var previous_wave_deaths := 0
var selected_card := -1
var mode := "card"
var selected_party := 0
var previous_parties: Array = []
var previous_round := 0
var selected_previous_party := 0
var showing_previous := false
var offered_cards: Array = []
var speed := 0.4
var played_rounds := 0
var rewards_used: Array = []
var event_index := 0
var seen_events: Array = []
var pending_event := false
var current_event := ""
var next_card_id := 0
var wave_token := 0
var record_path := "user://runs.json"
var battle_notice := ""
var card_icons: Dictionary = {}
var sprite_icons: Dictionary = {}
var music_player: AudioStreamPlayer
var music_button: Button
var music_enabled := true
var background_texture: Texture2D
var summary: Label
var status_label: Label
var seed_input: LineEdit
var party_box: VBoxContainer
var enemy_detail_box: VBoxContainer
var deck_view_box: VBoxContainer
var showing_deck := false
var hand_box: HBoxContainer
var board_box: VBoxContainer
var reserves_box: VBoxContainer
var log_box: RichTextLabel
var action_box: HBoxContainer
var options_box: HBoxContainer
var start_button: Button
var menu_layer: Control
var menu_main: VBoxContainer
var menu_options: VBoxContainer
var log_lines: Array[String] = []

func _ready() -> void:
	rng.randomize()
	seed_rng.randomize()
	_load_art()
	_start_music()
	_build_ui()
	_new_game()
	_build_main_menu()

func _load_art() -> void:
	var names := {"가시":"spike", "화살":"arrow", "낙석":"rock"}
	for card_name in names:
		var svg := FileAccess.get_file_as_string("res://assets/%s.svg" % names[card_name])
		var image := Image.new()
		if image.load_svg_from_string(svg) == OK:
			card_icons[card_name] = ImageTexture.create_from_image(image)
	var pixel_art = preload("res://pixel_characters.gd")
	for kind in ["마법사", "고블린", "고블린 궁수", "언데드 골렘", "오크", "녹티스", "임프", "슬라임", "가고일", "드래곤", "하피", "사령술사", "아라크네", "모험가", "용인전사", "서큐버스", "스켈레톤", "동굴박쥐", "포자술사", "코볼트 정비사", "독가스 함정", "폭발 룬", "가시 그물", "작살함정", "마법전이진", "치유 봉인 룬", "치명적인 독소", "유연한 사고", "생존 본능", "리트라이", "융자신청", "환경보호자금"]:
		card_icons[kind] = pixel_art.make_card(kind)
		sprite_icons[kind] = pixel_art.make_sprite(kind)
	for kind in ["도적", "방패병", "저격수", "기사", "동국의 검사", "검신 알론드", "마법사", "회복술사", "언데드 사냥꾼", "그림자 사수", "보스", "용사", "전사", "궁수", "성녀"]:
		sprite_icons["enemy_" + kind] = pixel_art.make_sprite(kind, true)
	sprite_icons["enemy_피에 굶주린자"] = pixel_art.make_sprite("피에 굶주린자", true)
	sprite_icons["enemy_피를 원하는자"] = pixel_art.make_sprite("피를 원하는자", true)

func _start_music() -> void:
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	var file := FileAccess.open("res://assets/dungeon_theme.wav", FileAccess.READ)
	if not file or file.get_length() <= 44: return
	file.seek(44)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = file.get_buffer(file.get_length() - 44)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = stream.data.size() / 2
	music_player.stream = stream
	music_player.volume_db = -14.0
	if DisplayServer.get_name() != "headless":
		music_player.play()

func _toggle_music() -> void:
	if not music_player or not music_player.stream: return
	music_enabled = not music_enabled
	music_player.stream_paused = not music_enabled
	music_button.text = "배경음: 켬" if music_enabled else "배경음: 끔"

func _exit_tree() -> void:
	if music_player:
		music_player.stop()
		music_player.stream = null

func _label(value: String, size := 16) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("f5e7c9"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _panel_style(color: Color, border: Color, padding := 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	return style

func _button(value: String, callback: Callable, draggable := false) -> Button:
	var button: Button = preload("res://hand_card.gd").new() if draggable else Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(105, 44)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var normal := _panel_style(Color("30302b"), Color("8f7650"), 6)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color("55503b")
	hover.border_color = Color("e7bc70")
	var pressed: StyleBoxFlat = normal.duplicate()
	pressed.bg_color = Color("665238")
	pressed.border_color = Color("f1ce80")
	var disabled: StyleBoxFlat = normal.duplicate()
	disabled.bg_color = Color("292a29")
	disabled.border_color = Color("56534a")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", Color("f7e7c6"))
	button.add_theme_color_override("font_hover_color", Color("fff2c7"))
	button.add_theme_color_override("font_disabled_color", Color("96928a"))
	button.pressed.connect(callback)
	return button

func _style_card(button: Button, kind: String, selected: bool) -> void:
	var colors := {"soldier": Color("3b5849"), "trap": Color("654a37"), "skill": Color("454d67")}
	var border := Color("f1cc78") if selected else Color("b49662")
	var normal := _panel_style(colors.get(kind, Color("4d4940")), border, 8)
	normal.set_corner_radius_all(9)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = normal.bg_color.lightened(0.16)
	hover.border_color = Color("ffe5a2")
	var pressed: StyleBoxFlat = hover.duplicate()
	pressed.bg_color = normal.bg_color.darkened(0.12)
	var disabled: StyleBoxFlat = normal.duplicate()
	disabled.bg_color = Color("303332")
	disabled.border_color = Color("676153")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_font_size_override("font_size", 15)

func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("241e1c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var background_image := Image.new()
	if background_image.load("res://assets/dungeon_command_background.png") == OK:
		var background := TextureRect.new()
		background_texture = ImageTexture.create_from_image(background_image)
		background.texture = background_texture
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(background)
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.035, 0.03, 0.62)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_bottom = -200
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	scroll.add_child(margin)
	var root := VBoxContainer.new()
	root.custom_minimum_size.x = 1280
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 5)
	margin.add_child(root)
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", _panel_style(Color(0.11, 0.10, 0.09, 0.9), Color("92744d"), 6))
	root.add_child(header)
	var header_content := VBoxContainer.new()
	header_content.add_theme_constant_override("separation", 4)
	header.add_child(header_content)
	var heading := _label("던전 방어선   ◆   덱빌딩 디펜스", 20)
	heading.add_theme_color_override("font_color", Color("f5d899"))
	header_content.add_child(heading)
	summary = _label("", 17)
	header_content.add_child(summary)
	status_label = _label("", 14)
	status_label.add_theme_color_override("font_color", Color("d1c3a7"))
	header_content.add_child(status_label)
	var seed_row := HBoxContainer.new()
	root.add_child(seed_row)
	var seed_label := _label("게임 시드:", 15)
	seed_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	seed_label.custom_minimum_size.x = 85
	seed_row.add_child(seed_label)
	seed_input = LineEdit.new()
	seed_input.placeholder_text = "숫자 시드"
	seed_input.custom_minimum_size = Vector2(160, 36)
	seed_row.add_child(seed_input)
	var seed_button := _button("시드로 새 게임", _start_seeded_game)
	seed_button.custom_minimum_size.x = 145
	seed_row.add_child(seed_button)
	root.add_child(_label("적 파티 · 클릭하면 경로를 강조합니다", 16))
	party_box = VBoxContainer.new()
	root.add_child(party_box)
	root.add_child(_label("방어선 · 손패를 끌어 병사는 방에, 함정은 통로에 배치하세요", 16))
	board_box = VBoxContainer.new()
	root.add_child(board_box)
	action_box = HBoxContainer.new()
	root.add_child(action_box)
	action_box.add_child(_button("회수 모드", _set_mode.bind("remove")))
	action_box.add_child(_button("병사 이동", _set_mode.bind("move")))
	action_box.add_child(_button("병사 순서", _set_mode.bind("order")))
	action_box.add_child(_button("병사 휴식", _set_mode.bind("rest")))
	action_box.add_child(_button("함정 재장전", _set_mode.bind("rearm")))
	action_box.add_child(_button("함정 순서", _set_mode.bind("trap_order")))
	start_button = _button("웨이브 시작", _start_wave)
	var start_style := _panel_style(Color("77532e"), Color("dfb96f"), 6)
	start_button.add_theme_stylebox_override("normal", start_style)
	action_box.add_child(start_button)
	action_box.add_child(_button("속도 변경", _toggle_speed))
	action_box.add_child(_button("전체 덱 보기", _toggle_deck_view))
	music_button = _button("배경음: 켬", _toggle_music)
	action_box.add_child(music_button)
	action_box.add_child(_button("새 게임", _new_game))
	var details_row := HBoxContainer.new()
	root.add_child(details_row)
	var left_details := VBoxContainer.new()
	left_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_row.add_child(left_details)
	var enemy_panel := PanelContainer.new()
	enemy_panel.custom_minimum_size = Vector2(320, 260)
	enemy_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.11, 0.10, 0.09, 0.92), Color("92744d"), 12))
	details_row.add_child(enemy_panel)
	enemy_detail_box = VBoxContainer.new()
	enemy_detail_box.add_theme_constant_override("separation", 5)
	enemy_panel.add_child(enemy_detail_box)
	reserves_box = VBoxContainer.new()
	left_details.add_child(reserves_box)
	options_box = HBoxContainer.new()
	left_details.add_child(options_box)
	deck_view_box = VBoxContainer.new()
	left_details.add_child(deck_view_box)
	var hand_dock := PanelContainer.new()
	hand_dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hand_dock.offset_left = 16
	hand_dock.offset_right = -16
	hand_dock.offset_top = -195
	hand_dock.offset_bottom = -6
	hand_dock.add_theme_stylebox_override("panel", _panel_style(Color(0.11, 0.10, 0.09, 0.96), Color("92744d"), 4))
	add_child(hand_dock)
	var hand_row := HBoxContainer.new()
	hand_row.add_theme_constant_override("separation", 8)
	hand_dock.add_child(hand_row)
	var hand_label := _label("손패\n끌어서\n배치", 14)
	hand_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hand_label.custom_minimum_size.x = 48
	hand_row.add_child(hand_label)
	var hand_scroll := ScrollContainer.new()
	hand_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hand_row.add_child(hand_scroll)
	var hand_center := CenterContainer.new()
	hand_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_scroll.add_child(hand_center)
	hand_box = HBoxContainer.new()
	hand_box.add_theme_constant_override("separation", 8)
	hand_center.add_child(hand_box)
	root.add_child(_label("진행 및 전투 기록", 19))
	log_box = RichTextLabel.new()
	log_box.custom_minimum_size = Vector2(0, 230)
	log_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_box.scroll_following = true
	log_box.add_theme_color_override("default_color", Color("f5e7c9"))
	log_box.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.09, 0.08, 0.92), Color("796344"), 10))
	root.add_child(log_box)

func _build_main_menu() -> void:
	menu_layer = Control.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(menu_layer)
	var base := ColorRect.new()
	base.color = Color("241e1c")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_layer.add_child(base)
	if background_texture:
		var menu_background := TextureRect.new()
		menu_background.texture = background_texture
		menu_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		menu_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		menu_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		menu_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_layer.add_child(menu_background)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.025, 0.025, 0.40)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440, 0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.09, 0.08, 0.94), Color("b69a69"), 24))
	center.add_child(panel)
	var container := VBoxContainer.new()
	container.add_theme_constant_override("separation", 12)
	panel.add_child(container)
	var title := _label("던전 방어선", 36)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("f5d899"))
	container.add_child(title)
	var subtitle := _label("덱을 만들고 던전 코어를 지켜내세요", 16)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	container.add_child(subtitle)
	menu_main = VBoxContainer.new()
	menu_main.add_theme_constant_override("separation", 10)
	container.add_child(menu_main)
	menu_main.add_child(_button("게임 시작", _start_from_menu))
	menu_main.add_child(_button("옵션", _show_menu_options))
	menu_main.add_child(_button("게임 종료", _quit_game))
	menu_options = VBoxContainer.new()
	menu_options.add_theme_constant_override("separation", 10)
	container.add_child(menu_options)
	menu_options.add_child(_label("옵션", 22))
	var music_toggle := CheckButton.new()
	music_toggle.text = "배경음 켜기"
	music_toggle.button_pressed = music_enabled
	music_toggle.toggled.connect(_set_menu_music)
	menu_options.add_child(music_toggle)
	menu_options.add_child(_label("배경음 크기", 16))
	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 100
	volume.step = 1
	volume.value = 50
	volume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	volume.value_changed.connect(_set_music_volume)
	menu_options.add_child(volume)
	menu_options.add_child(_button("돌아가기", _hide_menu_options))
	menu_options.hide()

func _start_from_menu() -> void:
	menu_layer.hide()

func _show_menu_options() -> void:
	menu_main.hide()
	menu_options.show()

func _hide_menu_options() -> void:
	menu_options.hide()
	menu_main.show()

func _set_menu_music(enabled: bool) -> void:
	music_enabled = enabled
	if music_player: music_player.stream_paused = not enabled
	if music_button: music_button.text = "배경음: 켬" if enabled else "배경음: 끔"

func _set_music_volume(value: float) -> void:
	if music_player: music_player.volume_db = linear_to_db(maxf(0.001, value / 100.0)) - 8.0

func _quit_game() -> void:
	get_tree().quit()

func _hand_index_by_id(card_id: int) -> int:
	for i in range(hand.size()):
		if hand[i].get("id", -1) == card_id: return i
	return -1

func _starter_only(name_value: String) -> bool:
	if name_value in STARTER_ONLY_CARDS: return true
	return card_defs.has(name_value) and card_defs[name_value].get("unique_group", name_value) in STARTER_ONLY_CARDS

func _add_card(name_value: String, initial := false) -> void:
	if not initial and _starter_only(name_value):
		_log("%s은(는) 시작 덱 전용 카드입니다." % name_value)
		return
	var card := {"id":next_card_id, "name":name_value}
	deck.append(card)
	if initial: draw_pile.append(card)
	else: discard_pile.append(card)
	next_card_id += 1

func _soldier_stats(name_value: String, card: Dictionary = {}) -> Dictionary:
	var data: Dictionary = card_defs[name_value]
	var hp: int = data.hp + card.get("hp_bonus", 0)
	var attack: int = data.attack
	if madness_relic:
		var reduced_hp := maxi(1, ceili(hp / 2.0))
		attack += int((hp - reduced_hp) / 2.0)
		hp = reduced_hp
	if extra_relics.has("응원"): hp += 10
	return {"hp":hp, "attack":attack}

func _card_cost(name_value: String, card: Dictionary = {}) -> int:
	var data: Dictionary = card_defs[name_value]
	var base_cost: int = card.get("chaos_cost", data.cost) if chaos_mask else data.cost
	return maxi(0, base_cost - previous_wave_deaths) if data.get("death_discount", false) else base_cost

func _display_card_description(name_value: String, card: Dictionary = {}) -> String:
	var data: Dictionary = card_defs[name_value]
	var description: String = data.description
	if card.get("hp_bonus", 0) > 0: description += "\n생존 본능: 기본 체력 +%d" % card.hp_bonus
	if data.has("rarity"): description = "#%s%s\n%s" % [data.rarity, " (임시)" if data.get("rarity_provisional", false) else "", description]
	if data.get("death_discount", false):
		description += "\n기본 %d · 직전 전사 %d" % [data.cost, previous_wave_deaths]
	if data.type == "soldier" and extra_relics.has("응원"): description += "\n응원: 최대 체력 +10"
	if data.type != "soldier" or not madness_relic: return description
	var stats := _soldier_stats(name_value, card)
	return "유물 적용: HP %d · 공격 %d\n기본: %s" % [stats.hp, stats.attack, description]

func _gain_madness_relic() -> void:
	if madness_relic: return
	madness_relic = true
	for lane in lanes:
		for room in lane.rooms:
			for soldier in room: _apply_madness_to_unit(soldier)
	for entry in reserves: _apply_madness_to_unit(entry.soldier)
	_log("유물 획득: 광기의 집념")

func _has_relic(relic: String) -> bool:
	match relic:
		"광기의 집념": return madness_relic
		"혼돈의 가면": return chaos_mask
		"용족의 팬던트": return dragon_pendant
		COST_DRAW_RELIC: return draw_penalty > 0
		WISDOM_RELIC: return wisdom_relic
		"증원", "응원", "염원": return extra_relics.has(relic)
	return false

func _gain_relic(relic: String) -> bool:
	if _has_relic(relic) or not RELIC_POOL.has(relic): return false
	match relic:
		"광기의 집념": _gain_madness_relic()
		"혼돈의 가면": chaos_mask = true
		"용족의 팬던트": dragon_pendant = true
		COST_DRAW_RELIC:
			max_cost += 1
			draw_penalty += 1
			if not rewards_used.has(relic): rewards_used.append(relic)
		WISDOM_RELIC:
			wisdom_relic = true
			max_cost += 1
		"증원":
			extra_relics.append(relic)
			bonus_reward_remaining = 2
		"응원":
			extra_relics.append(relic)
			for lane in lanes:
				for room in lane.rooms:
					for soldier in room:
						soldier.max_hp += 10
						soldier.hp += 10
			for entry in reserves:
				entry.soldier.max_hp += 10
				entry.soldier.hp += 10
			for entry in fallen_revivable: entry.soldier.max_hp += 10
		"염원": extra_relics.append(relic)
	_log("유물 획득: " + relic)
	return true

func _apply_madness_to_unit(soldier: Dictionary) -> void:
	var cheer := 10 if extra_relics.has("응원") else 0
	var new_max := maxi(1, ceili((soldier.max_hp - cheer) / 2.0)) + cheer
	soldier.max_hp = new_max
	soldier.hp = mini(soldier.hp, new_max)

func _shuffle_draw_pile() -> void:
	for i in range(draw_pile.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = draw_pile[i]
		draw_pile[i] = draw_pile[j]
		draw_pile[j] = tmp

func _start_seeded_game() -> void:
	var value := seed_input.text.strip_edges()
	if not value.is_valid_int() or value.to_int() < 0:
		_log("0 이상의 정수 시드를 입력하세요.")
		return
	_new_game(value.to_int())

func _generate_map(seed_value: int) -> void:
	map_seed = seed_value
	var map_rng := RandomNumberGenerator.new()
	map_rng.seed = map_seed
	var lane_count := map_rng.randi_range(2, 3)
	map_crossings.clear()
	# Crossings start only at rooms.
	var available_boundaries := [1, 4, 6] if lane_count == 2 else [1, 4]
	var crossing_count := map_rng.randi_range(2, available_boundaries.size())
	for i in range(crossing_count):
		var boundary: int = available_boundaries.pop_at(map_rng.randi_range(0, available_boundaries.size() - 1))
		map_crossings.append({"after":boundary, "top":map_rng.randi_range(0, lane_count - 2)})
	map_crossings.sort_custom(func(a, b): return a.after < b.after)
	lanes.clear()
	var extra_trap_lane := map_rng.randi_range(0, lane_count - 1) if lane_count == 3 else -1
	for lane in range(lane_count):
		if lane_count == 2:
			lanes.append({"traps":[[], [], [], [], []], "rooms":[[], [], []], "stages":MAP_STAGES.duplicate(true)})
		else:
			# Across three lanes: six rooms and ten corridors.
			var extra := lane == extra_trap_lane
			var stages := [
				{"type":"trap", "slot":0}, {"type":"room", "slot":0},
				{"type":"trap", "slot":1}, {"type":"trap", "slot":2} if extra else {"type":"path"},
				{"type":"room", "slot":1}, {"type":"trap", "slot":3 if extra else 2},
				{"type":"path"}, {"type":"path"},
			]
			var traps := [[], [], [], []] if extra else [[], [], []]
			lanes.append({"traps":traps, "rooms":[[], []], "stages":stages})

func _map_stage(lane: int, step: int) -> Dictionary:
	return lanes[lane].stages[step]

func _crossing_destination(lane: int, after: int) -> int:
	for crossing in map_crossings:
		if crossing.after == after:
			if lane == crossing.top: return lane + 1
			if lane == crossing.top + 1: return lane - 1
	return lane

func _seeded_rng(domain: String, round_value: int) -> RandomNumberGenerator:
	var stream := RandomNumberGenerator.new()
	stream.seed = ("%d:%s:%d" % [map_seed, domain, round_value]).hash()
	return stream

func _sample_options(pool: Array, count: int, stream: RandomNumberGenerator) -> Array:
	var remaining := pool.duplicate()
	var result: Array = []
	for i in range(mini(count, remaining.size())):
		result.append(remaining.pop_at(stream.randi_range(0, remaining.size() - 1)))
	return result

func _sample_reward_cards(pool: Array, count: int, stream: RandomNumberGenerator) -> Array:
	var remaining := pool.duplicate()
	var result := []
	while result.size() < count:
		var groups := {"일반":[], "상급":[], "특급":[]}
		for card_name in remaining:
			if not card_defs.has(card_name): continue
			var rarity: String = card_defs[card_name].get("rarity", "")
			if groups.has(rarity): groups[rarity].append(card_name)
		var total := 0
		for rarity in CARD_RARITY_WEIGHTS:
			if not groups[rarity].is_empty(): total += CARD_RARITY_WEIGHTS[rarity]
		if total == 0: break
		var roll := stream.randi_range(1, total)
		var chosen_rarity := ""
		for rarity in CARD_RARITY_WEIGHTS:
			if groups[rarity].is_empty(): continue
			roll -= CARD_RARITY_WEIGHTS[rarity]
			if roll <= 0:
				chosen_rarity = rarity
				break
		var choices: Array = groups[chosen_rarity]
		var selected = choices[stream.randi_range(0, choices.size() - 1)]
		result.append(selected)
		remaining.erase(selected)
	return result

func _make_party_route(start_lane: int, route_rng: RandomNumberGenerator = null) -> Array:
	var route: Array = []
	var current := start_lane
	var stream: RandomNumberGenerator = route_rng if route_rng else rng
	for stage in range(MAP_STAGES.size()):
		route.append(current)
		var neighbor := _crossing_destination(current, stage)
		if neighbor != current and stream.randi_range(0, 1) == 1: current = neighbor
	return route

func _lane_name(index: int) -> String:
	if lanes.size() == 2: return "위" if index == 0 else "아래"
	return ["위", "가운데", "아래"][clampi(index, 0, 2)]

func _new_game(seed_value: int = -1) -> void:
	wave_token += 1
	map_seed = int(seed_rng.randi()) if seed_value < 0 else seed_value
	rng.seed = ("%d:game:0" % map_seed).hash()
	early_event_after = 2 if _seeded_rng("early_event_round", 0).randi_range(0, 1) == 0 else 4
	next_bonus_draw = 0
	chaos_rng.seed = ("%d:chaos_draw:0" % map_seed).hash()
	battle_notice = ""
	phase = "준비"
	round_number = 1
	max_cost = 3
	cost = 3
	gold = 30
	soldier_bonus = 0
	trap_bonus = 0
	madness_relic = false
	chaos_mask = false
	draw_penalty = 0
	dragon_pendant = false
	wisdom_relic = false
	evolution_rounds_remaining = 0
	evolution_reward = ""
	merchant_purchase_count = 0
	toxin_power = 0
	pending_skill_discards = 0
	pending_recycle_cost = false
	loan_debt = 0
	fallen_revivable.clear()
	extra_relics.clear()
	bonus_reward_remaining = 0
	bonus_reward_return = ""
	selected_event_card = -1
	damage_total = 0
	cards_used = 0
	deaths_this_wave = 0
	previous_wave_deaths = 0
	played_rounds = 0
	selected_card = -1
	selected_party = 0
	previous_parties.clear()
	previous_round = 0
	selected_previous_party = 0
	showing_previous = false
	showing_deck = false
	offered_cards.clear()
	mode = "card"
	rewards_used.clear()
	event_index = 0
	seen_events.clear()
	pending_event = false
	current_event = ""
	for card_name in card_defs:
		if not CARDS.has(card_name):
			card_icons.erase(card_name)
			sprite_icons.erase(card_name)
	card_defs = CARDS.duplicate(true)
	research_selected.clear()
	deck.clear()
	hand.clear()
	draw_pile.clear()
	discard_pile.clear()
	reserves.clear()
	moving_soldier.clear()
	selected_order.clear()
	next_card_id = 0
	for card_name in ["가시", "화살", "낙석", "고블린", "고블린", "고블린", "고블린 궁수", "고블린 궁수"]:
		_add_card(card_name, true)
	_shuffle_draw_pile()
	_generate_map(map_seed)
	if seed_input: seed_input.text = str(map_seed)
	log_lines.clear()
	_clear(options_box)
	_prepare_round()
	_log("새 게임 · 게임 시드 %d. 적 경로를 확인하고 방어선을 배치하세요." % map_seed)

func _draw_hand(amount := 5) -> void:
	for i in range(amount):
		if draw_pile.is_empty():
			if discard_pile.is_empty(): break
			draw_pile.append_array(discard_pile)
			discard_pile.clear()
			_shuffle_draw_pile()
		var drawn: Dictionary = draw_pile.pop_back()
		if chaos_mask: drawn["chaos_cost"] = chaos_rng.randi_range(1, 3)
		else: drawn.erase("chaos_cost")
		hand.append(drawn)

func _discard_hand() -> void:
	discard_pile.append_array(hand)
	hand.clear()

func _regenerate_soldiers() -> void:
	for lane in lanes:
		for room in lane.rooms:
			for soldier in room:
				var amount: int = card_defs[soldier.name].get("regen", 0)
				if amount > 0:
					var restored: int = mini(amount, soldier.max_hp - soldier.hp)
					soldier.hp += restored
					if restored > 0: _log("%s #재생: 체력 %d 회복" % [soldier.name, restored])

func _prepare_round() -> void:
	phase = "준비"
	toxin_power = 0
	pending_skill_discards = 0
	pending_recycle_cost = false
	for entry in fallen_revivable.duplicate():
		var room: Array = lanes[entry.lane].rooms[entry.slot]
		if room.size() >= 4:
			_log("%s 부활 대기: 원래 방이 가득 찼습니다." % entry.soldier.name)
			continue
		var revived: Dictionary = entry.soldier
		revived.hp = revived.max_hp
		revived.erase("poison")
		revived.erase("bleed")
		room.insert(mini(entry.index, room.size()), revived)
		fallen_revivable.erase(entry)
		_log("%s #부활: 원래 방에 최대 체력으로 복귀" % revived.name)
	for lane in lanes:
		for room in lane.rooms:
			for soldier in room:
				soldier.erase("poison")
				soldier.erase("bleed")
	for entry in reserves:
		entry.soldier.erase("poison")
		entry.soldier.erase("bleed")
	cost = maxi(0, max_cost + (1 if extra_relics.has("염원") and round_number % 5 == 0 else 0) - (2 if evolution_rounds_remaining > 0 else 0) - loan_debt)
	loan_debt = 0
	selected_card = -1
	mode = "card"
	_regenerate_soldiers()
	_draw_hand(maxi(0, 5 - draw_penalty) + next_bonus_draw)
	next_bonus_draw = 0
	_generate_parties()
	if dragon_pendant:
		for party in parties:
			for enemy in _live_enemies(party): _damage_enemy(enemy, 4, "용족의 팬던트")
			if _live_enemies(party).is_empty(): party.done = true
	showing_previous = false
	_refresh()

func _make_enemy(role: String) -> Dictionary:
	var enemy: Dictionary = ENEMY_TYPES[role].duplicate(true)
	enemy["name"] = role
	enemy["max_hp"] = enemy.hp
	return enemy

func _max_regular_enemy_cost() -> int:
	var maximum := 0
	for data in ENEMY_TYPES.values():
		if not data.get("boss_only", false) and round_number >= data.get("min_round", 1):
			maximum = maxi(maximum, data.enemy_cost)
	return maximum

func _generate_enemy_group(budget: int, slots: int, stream: RandomNumberGenerator, has_companion := false) -> Array:
	var units: Array = []
	var remaining := budget
	var max_unit_cost := _max_regular_enemy_cost()
	while remaining > 0 and units.size() < slots:
		var candidates: Array = []
		var slots_after: int = slots - units.size() - 1
		for role in ENEMY_TYPES:
			var data: Dictionary = ENEMY_TYPES[role]
			if data.get("boss_only", false) or round_number < data.get("min_round", 1): continue
			var price: int = data.enemy_cost
			if price > remaining or remaining - price > slots_after * max_unit_cost: continue
			if data.get("requires_party", false) and units.is_empty() and not has_companion and remaining - price < 1: continue
			if role == "회복술사" and not has_companion and units.all(func(unit): return unit.name == "회복술사") and (remaining == price or slots_after == 0): continue
			candidates.append(role)
		if candidates.is_empty(): break
		var role: String = candidates[stream.randi_range(0, candidates.size() - 1)]
		var unit := _make_enemy(role)
		units.append(unit)
		remaining -= unit.enemy_cost
	return units

func _order_enemy_group(units: Array, stream: RandomNumberGenerator) -> Array:
	# Shuffle first so ties and the middle positions are seeded but varied.
	var pool := units.duplicate()
	for i in range(pool.size() - 1, 0, -1):
		var j := stream.randi_range(0, i)
		var temp = pool[i]
		pool[i] = pool[j]
		pool[j] = temp
	if pool.size() <= 1: return pool
	var first := 0
	for i in range(1, pool.size()):
		if pool[i].max_hp > pool[first].max_hp: first = i
	var front: Dictionary = pool.pop_at(first)
	var last := 0
	for i in range(1, pool.size()):
		if pool[i].attack > pool[last].attack: last = i
	var rear: Dictionary = pool.pop_at(last)
	return [front] + pool + [rear]

func _append_enemy_party(units: Array, stream: RandomNumberGenerator) -> void:
	var initial_lane := stream.randi_range(0, lanes.size() - 1)
	parties.append({"lane":initial_lane, "start_lane":initial_lane, "route":_make_party_route(initial_lane, stream), "units":units, "pos":-1, "done":false})

func _generate_parties() -> void:
	parties.clear()
	var encounter_rng := _seeded_rng("enemy", round_number)
	var budget: int = ENEMY_BUDGETS[clampi(round_number, 1, 20) - 1]
	if BOSS_PARTIES.has(round_number):
		var choices: Array = BOSS_PARTIES[round_number]
		var names: Array = choices[encounter_rng.randi_range(0, choices.size() - 1)]
		var boss_units: Array = []
		for role in names: boss_units.append(_make_enemy(role))
		_append_enemy_party(boss_units, encounter_rng)
	elif round_number % 5 == 0:
		# The round 20 boss party remains a placeholder.
		var boss := {"name":"보스", "hp":24 + round_number * 2, "max_hp":24 + round_number * 2, "attack":5 + int(round_number / 5), "enemy_cost":4, "description":"임시 보스"}
		var units := [boss]
		units.append_array(_generate_enemy_group(mini(budget - 4, 3 * _max_regular_enemy_cost()), 3, encounter_rng, true))
		_append_enemy_party(_order_enemy_group(units, encounter_rng), encounter_rng)
	else:
		var remaining := budget
		var max_party_cost := 4 * _max_regular_enemy_cost()
		while remaining > 0 and parties.size() < 3:
			var parties_after: int = 2 - parties.size()
			var minimum := maxi(1, remaining - parties_after * max_party_cost)
			var maximum := mini(remaining, max_party_cost)
			var party_budget := encounter_rng.randi_range(minimum, maximum)
			var units := _generate_enemy_group(party_budget, 4, encounter_rng)
			if units.is_empty(): break
			var spent := 0
			for unit in units: spent += unit.enemy_cost
			remaining -= spent
			_append_enemy_party(_order_enemy_group(units, encounter_rng), encounter_rng)
	selected_party = 0

func _set_mode(value: String) -> void:
	if phase != "준비": return
	moving_soldier.clear()
	selected_order.clear()
	mode = value
	selected_card = -1
	_refresh()

func _unique_in_play(name_value: String) -> bool:
	var data: Dictionary = card_defs[name_value]
	var group: String = data.get("unique_group", name_value)
	for lane in lanes:
		for room in lane.rooms:
			for soldier in room:
				var other: Dictionary = card_defs[soldier.name]
				if soldier.hp > 0 and other.get("unique_group", soldier.name) == group and (data.get("unique", false) or other.get("unique", false)): return true
	for entry in reserves:
		var other: Dictionary = card_defs[entry.soldier.name]
		if entry.soldier.hp > 0 and other.get("unique_group", entry.soldier.name) == group and (data.get("unique", false) or other.get("unique", false)): return true
	return false

func _front_allowed(name_value: String, room: Array) -> bool:
	return not card_defs[name_value].get("front_only", false) or room.is_empty() or not card_defs[room[0].name].get("front_only", false)

func _put_soldier(room: Array, soldier: Dictionary) -> void:
	if card_defs[soldier.name].get("front_only", false): room.push_front(soldier)
	else: room.append(soldier)

func _select_card(index: int) -> void:
	if phase != "준비" or index < 0 or index >= hand.size(): return
	if pending_skill_discards > 0:
		var discarded: Dictionary = hand.pop_at(index)
		if pending_recycle_cost:
			var gained := _card_cost(discarded.name, discarded)
			cost += gained
			pending_recycle_cost = false
			_log("환경보호자금: %s 버림 · 코스트 +%d" % [discarded.name, gained])
		else:
			_log("유연한 사고: %s 버림" % discarded.name)
		discard_pile.append(discarded)
		pending_skill_discards -= 1
		_refresh()
		return
	if card_defs[hand[index].name].type == "skill":
		_play_skill(index)
		return
	if _unique_in_play(hand[index].name):
		_log("#고유: %s이(가) 이미 배치 또는 휴식 중입니다." % hand[index].name)
		return
	moving_soldier.clear()
	selected_order.clear()
	mode = "card"
	selected_card = index
	_refresh()

func _play_skill(index: int) -> void:
	if phase != "준비" or index < 0 or index >= hand.size(): return
	var card: Dictionary = hand[index]
	var data: Dictionary = card_defs[card.name]
	if data.type != "skill": return
	if data.get("recycle_cost", false) and hand.size() < 2:
		_log("버릴 카드가 필요합니다.")
		return
	if data.get("draw", 0) <= 0 and data.get("toxins", 0) <= 0 and data.get("hand_soldier_hp", 0) <= 0 and not data.get("retry", false) and not data.get("loan", false) and not data.get("recycle_cost", false):
		_log("%s: 아직 사용할 수 없는 스킬 효과입니다." % card.name)
		return
	var skill_cost := _card_cost(card.name, card)
	if cost < skill_cost:
		_log("코스트가 부족합니다.")
		return
	moving_soldier.clear()
	selected_order.clear()
	selected_card = -1
	mode = "card"
	hand.remove_at(index)
	cost -= skill_cost
	cards_used += 1
	if data.get("retry", false):
		draw_pile.append_array(hand)
		draw_pile.append_array(discard_pile)
		hand.clear()
		discard_pile.clear()
		_shuffle_draw_pile()
		_draw_hand(4)
		discard_pile.append(card)
		_log("리트라이: 손패와 버린 더미를 섞고 4장 드로우")
		_refresh()
		return
	if data.get("loan", false):
		cost += 1
		loan_debt += 1
		_log("융자신청: 코스트 +1 · 다음 라운드 -1")
	if data.get("recycle_cost", false): pending_recycle_cost = not hand.is_empty()
	var hand_before := hand.size()
	_draw_hand(data.get("draw", 0))
	discard_pile.append(card)
	if data.get("toxins", 0) > 0:
		toxin_power += data.toxins
		_log("%s 사용: 이번 웨이브 모든 유닛에게 #중독%d" % [card.name, data.toxins])
	elif data.get("hand_soldier_hp", 0) > 0:
		var affected := 0
		for target_card in hand:
			if card_defs[target_card.name].type == "soldier":
				target_card["hp_bonus"] = target_card.get("hp_bonus", 0) + data.hand_soldier_hp
				affected += 1
		_log("%s 사용: 손패 병사 %d장의 체력 영구 +%d" % [card.name, affected, data.hand_soldier_hp])
	elif data.get("recycle_cost", false):
		_log("환경보호자금: 버릴 카드를 선택하세요.")
	elif data.get("loan", false):
		pass
	else:
		_log("%s 사용: 카드 %d장 드로우" % [card.name, hand.size() - hand_before])
	pending_skill_discards = 1 if pending_recycle_cost else mini(data.get("discard", 0), hand.size())
	if pending_skill_discards > 0: _log("손패에서 버릴 카드 %d장을 선택하세요." % pending_skill_discards)
	_refresh()

func _select_party(index: int) -> void:
	selected_party = index
	showing_previous = false
	_refresh()

func _select_previous_party(index: int) -> void:
	if index < 0 or index >= previous_parties.size(): return
	selected_previous_party = index
	showing_previous = true
	_refresh()

func _show_current_party() -> void:
	showing_previous = false
	_refresh()

func _move_trap_order(lane: int, slot: int, index: int, direction: int) -> void:
	if phase != "준비" or mode != "trap_order": return
	var traps: Array = lanes[lane].traps[slot]
	var target := index + direction
	if index < 0 or index >= traps.size() or target < 0 or target >= traps.size(): return
	var trap: Dictionary = traps.pop_at(index)
	traps.insert(target, trap)
	_log("%s 함정 발동 순서 변경" % trap.name)
	_refresh()

func _soldier_pressed(lane: int, slot: int, index: int) -> void:
	if phase != "준비" or mode not in ["move", "rest", "order", "remove"]: return
	var soldiers: Array = lanes[lane].rooms[slot]
	if index < 0 or index >= soldiers.size(): return
	var soldier: Dictionary = soldiers[index]
	if mode == "remove":
		_remove_soldier(lane, slot, index)
		return
	if mode == "order":
		if selected_order.is_empty() or selected_order.lane != lane or selected_order.slot != slot:
			selected_order = {"lane":lane, "slot":slot, "index":index}
			_log("%s 선택: 같은 방에서 원하는 순서의 병사를 선택하세요." % soldier.name)
		else:
			var old_index: int = selected_order.index
			if old_index != index:
				if (old_index == 0 or index == 0) and card_defs[soldiers[0].name].get("front_only", false):
					_log("%s은(는) 선두에 고정됩니다." % soldiers[0].name)
					selected_order.clear()
					_refresh()
					return
				var moved: Dictionary = soldiers.pop_at(old_index)
				soldiers.insert(index, moved)
				_log("%s 순서 변경: %d번 → %d번" % [moved.name, old_index + 1, index + 1])
			else:
				_log("병사 순서 선택을 취소했습니다.")
			selected_order.clear()
	elif mode == "rest":
		if soldier.placed_round == round_number:
			_log("이번 라운드에 새로 배치한 병사는 회수 모드로 취소할 수 있습니다.")
			return
		soldiers.remove_at(index)
		reserves.append({"soldier":soldier, "ready_round":round_number + 1, "healed":false, "origin_lane":lane, "origin_slot":slot})
		_log("%s 휴식: 이번 웨이브 종료 후 최대 체력의 30%% 회복" % soldier.name)
	else:
		moving_soldier = {"source":"room", "lane":lane, "slot":slot, "index":index}
		_log("%s 선택: 이동할 방을 클릭하세요." % soldier.name)
	_refresh()

func _reserve_pressed(index: int) -> void:
	if phase != "준비" or index < 0 or index >= reserves.size(): return
	var entry: Dictionary = reserves[index]
	if not entry.healed and entry.ready_round != round_number + 1: return
	mode = "move"
	selected_order.clear()
	selected_card = -1
	moving_soldier = {"source":"reserve", "index":index}
	_log("%s 선택: 배치할 방을 클릭하세요." % entry.soldier.name)
	_refresh()

func _remove_soldier(lane: int, slot: int, index: int) -> void:
	if phase != "준비" or mode != "remove": return
	var soldiers: Array = lanes[lane].rooms[slot]
	if index < 0 or index >= soldiers.size(): return
	var soldier: Dictionary = soldiers.pop_at(index)
	if soldier.placed_round == round_number:
		cost += soldier.get("paid_cost", card_defs[soldier.name].cost)
		discard_pile.erase(soldier.card)
		draw_pile.erase(soldier.card)
		if not hand.has(soldier.card): hand.append(soldier.card)
		cards_used -= 1
		_log("%s 배치 취소: 카드와 코스트 반환" % soldier.name)
	else:
		_log("%s 제거: 병사 개체만 사라지고 카드는 덱에 유지됩니다." % soldier.name)
	_refresh()

func _remove_trap(lane: int, slot: int, index: int) -> void:
	if phase != "준비" or mode != "remove": return
	var traps: Array = lanes[lane].traps[slot]
	if index < 0 or index >= traps.size(): return
	var trap: Dictionary = traps.pop_at(index)
	if trap.placed_round == round_number:
		cost += trap.get("paid_cost", card_defs[trap.name].cost)
		discard_pile.erase(trap.card)
		draw_pile.erase(trap.card)
		if not hand.has(trap.card): hand.append(trap.card)
		cards_used -= 1
		_log("%s 배치 취소: 카드와 코스트 반환" % trap.name)
	else:
		_log("%s 철거: 이전 라운드 배치로 환급 없음 (덱은 유지)" % trap.name)
	_refresh()

func _slot_pressed(lane: int, slot: int, is_room: bool) -> void:
	if phase != "준비": return
	var placements: Array = lanes[lane]["rooms" if is_room else "traps"][slot]
	if mode == "move":
		if not is_room:
			_log("병사는 방에만 이동할 수 있습니다.")
			return
		if moving_soldier.is_empty():
			_log("방 아래의 병사 버튼을 먼저 선택하세요.")
			return
		var source: Array
		if moving_soldier.source == "room":
			source = lanes[moving_soldier.lane].rooms[moving_soldier.slot]
			if moving_soldier.lane == lane and moving_soldier.slot == slot:
				moving_soldier.clear()
				_refresh()
				return
		else:
			source = reserves
		if placements.size() >= 4:
			_log("방에는 최대 4명을 배치할 수 있습니다.")
			return
		var entry: Dictionary = source[moving_soldier.index]
		var soldier: Dictionary = entry.soldier if moving_soldier.source == "reserve" else entry
		if not _front_allowed(soldier.name, placements):
			_log("선두 고정 병사는 같은 방에 둘 수 없습니다.")
			return
		var changed_room := true
		if moving_soldier.source == "reserve":
			changed_room = entry.get("origin_lane", lane) != lane or entry.get("origin_slot", slot) != slot
		var move_cost := 1 if soldier.placed_round < round_number and changed_room and not card_defs[soldier.name].get("versatile", false) else 0
		if cost < move_cost:
			_log("이전 라운드 병사를 다른 방으로 옮기려면 코스트 1이 필요합니다.")
			return
		cost -= move_cost
		source.pop_at(moving_soldier.index)
		if moving_soldier.source == "reserve": soldier.placed_round = round_number - 1
		_put_soldier(placements, soldier)
		moving_soldier.clear()
		_log("%s 이동: 코스트 %d · 체력 %d/%d" % [soldier.name, move_cost, soldier.hp, soldier.max_hp])
	elif mode == "rest":
		_log("방 아래의 병사 버튼을 선택하면 휴식시킬 수 있습니다.")
	elif mode == "order":
		_log("지도 아래의 병사 버튼을 선택해 순서를 바꾸세요.")
	elif mode == "trap_order":
		_log("지도 아래에서 함정의 화살표 버튼으로 순서를 바꾸세요.")
	elif mode == "remove":
		if placements.is_empty(): return
		if not is_room:
			_remove_trap(lane, slot, placements.size() - 1)
			return
		var target_index := -1
		for i in range(placements.size() - 1, -1, -1):
			if placements[i].placed_round == round_number:
				target_index = i
				break
		if target_index < 0:
			_log("지도 아래에서 제거할 기존 병사를 직접 선택하세요.")
			return
		_remove_soldier(lane, slot, target_index)
		return
	elif mode == "rearm":
		if is_room or placements.is_empty(): return
		# Rearm the first inactive trap on this tile; repeat for other slots.
		for trap in placements:
			if not trap.active and card_defs[trap.name].get("consumable", false):
				var price: int = 5 * maxi(1, trap.hits)
				if gold < price:
					_log("골드가 부족합니다. 재장전 비용 %dG" % price)
					return
				gold -= price
				trap.active = true
				trap.hits = 0
				_log("%s 재장전: %dG" % [trap.name, price])
				_refresh()
				return
		_log("재장전할 함정이 없습니다.")
	else:
		if selected_card < 0 or selected_card >= hand.size():
			_log("먼저 손패의 카드를 선택하세요.")
			return
		var card: Dictionary = hand[selected_card]
		var data: Dictionary = card_defs[card.name]
		if data.type == "skill":
			_log("스킬 카드는 손패에서 클릭해 사용하세요.")
			return
		if _unique_in_play(card.name):
			_log("#고유: 같은 병사를 중복 배치할 수 없습니다.")
			return
		if (data.type == "soldier") != is_room:
			_log("병사는 방에, 함정은 통로에 배치합니다.")
			return
		var placement_cost := _card_cost(card.name, card)
		if cost < placement_cost:
			_log("코스트가 부족합니다.")
			return
		if is_room and placements.size() >= 4:
			_log("방에는 최대 4명을 배치합니다.")
			return
		if is_room and not _front_allowed(card.name, placements):
			_log("선두 고정 병사는 같은 방에 둘 수 없습니다.")
			return
		if not is_room:
			for existing in placements:
				if card_defs[existing.name].slot == data.slot:
					_log("같은 설치면에는 함정을 하나만 놓을 수 있습니다.")
					return
		var placed := {"name":card.name, "card":card, "placed_round":round_number, "paid_cost":placement_cost}
		if is_room:
			var stats := _soldier_stats(card.name, card)
			placed["base_hp_bonus"] = card.get("hp_bonus", 0)
			placed["hp"] = stats.hp
			placed["max_hp"] = stats.hp
		else:
			placed["active"] = true
			placed["hits"] = 0
		if is_room: _put_soldier(placements, placed)
		else: placements.append(placed)
		cost -= placement_cost
		cards_used += 1
		hand.remove_at(selected_card)
		discard_pile.append(card)
		selected_card = -1
		_log("%s 배치" % card.name)
	_refresh()

func _log(value: String) -> void:
	log_lines.append(value)
	if log_lines.size() > 250: log_lines.pop_front()
	if log_box: log_box.text = "\n".join(log_lines)

func _refresh() -> void:
	if not summary: return
	var displayed_round := round_number + 1 if phase == "이벤트" else round_number
	var displayed_phase := "대기 · 이벤트" if phase == "이벤트" else phase
	summary.text = "%d / 20 라운드   |   %s   |   코스트 %d / %d   |   골드 %d   |   드로우 %d장 · 버린 더미 %d장" % [displayed_round, displayed_phase, cost, max_cost, gold, draw_pile.size(), discard_pile.size()]
	if madness_relic: summary.text += "   |   유물: 광기의 집념"
	if chaos_mask: summary.text += "   |   유물: 혼돈의 가면"
	if dragon_pendant: summary.text += "   |   유물: 용족의 팬던트"
	if wisdom_relic: summary.text += "   |   유물: 진정한 깨달음"
	if not extra_relics.is_empty(): summary.text += "   |   유물: " + ", ".join(extra_relics)
	if evolution_rounds_remaining > 0: summary.text += "   |   진화 시련: %d라운드 코스트 -2" % evolution_rounds_remaining
	if draw_penalty > 0: summary.text += "   |   턴 드로우 %d장" % maxi(0, 5 - draw_penalty)
	var instructions := {"card":"손패를 끌어 배치 · 스킬은 클릭", "remove":"아래 병사·함정 선택: 기존 제거 / 새 배치는 환급", "move":"병사 선택 → 이동할 방 클릭 · 기존 병사는 코스트 1", "order":"병사 선택 → 같은 방의 원하는 순서 선택", "rest":"병사 선택 → 한 웨이브 휴식", "rearm":"재장전 모드: 비활성 함정 클릭", "trap_order":"함정 순서: 아래 화살표로 조정 · 적 2명 이상이면 선두 함정 우선"}
	status_label.text = "%s   |   속도 %s   |   방 정원 4명 · 소모성 재장전 발동당 5G · 휴식 시 최대 체력의 30%% 회복" % [instructions[mode], "빠름" if speed < 0.4 else "보통"]
	if pending_skill_discards > 0: status_label.text = "버릴 카드 선택 · 해당 카드의 현재 코스트 획득" if pending_recycle_cost else "손패에서 버릴 카드 %d장을 선택하세요" % pending_skill_discards
	start_button.disabled = phase != "준비" or pending_skill_discards > 0
	_clear(party_box)
	if phase in ["이벤트", "카드 보상", "보스 보상"]:
		party_box.add_child(_label("다음 라운드 준비 시 적 정보가 표시됩니다.", 16))
	for i in range(0 if phase in ["이벤트", "카드 보상", "보스 보상"] else parties.size()):
		var party: Dictionary = parties[i]
		var descriptions: Array[String] = []
		for unit in party.units:
			var detail: String = " · " + unit.description if unit.has("description") else ""
			if unit.get("_warp_detached", false): detail += " · 전이 중"
			descriptions.append("%s HP%d 공격%d%s" % [unit.name, unit.hp, _effective_enemy_attack(unit), detail])
		var location := "처치" if party.done else "입구 대기"
		if not party.done and party.pos >= MAP_STAGES.size(): location = "코어 도달"
		if not party.done and party.pos >= 0 and party.pos < MAP_STAGES.size():
			var stage: Dictionary = _map_stage(party.lane, party.pos)
			location = "이동 중" if stage.type == "path" else "%s %d" % ["통로" if stage.type == "trap" else "방", stage.slot + 1]
		var label_value := "%s파티 %d → %s 경로 · %s | %s" % ["▶ " if i == selected_party else "", i + 1, _lane_name(party.lane), location, " / ".join(descriptions)]
		party_box.add_child(_button(label_value, _select_party.bind(i)))
	_refresh_enemy_details()
	_refresh_deck_view()
	_clear(board_box)
	var map_view = preload("res://map_art.gd").new()
	map_view.game = self
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_box.add_child(map_view)
	if mode in ["move", "rest", "order", "remove"]:
		for lane in range(lanes.size()):
			for slot in range(lanes[lane].rooms.size()):
				if lanes[lane].rooms[slot].is_empty(): continue
				var unit_row := HBoxContainer.new()
				board_box.add_child(unit_row)
				var unit_label := _label("%s 방%d 병사:" % [_lane_name(lane), slot + 1])
				unit_label.custom_minimum_size.x = 125
				unit_row.add_child(unit_label)
				for i in range(lanes[lane].rooms[slot].size()):
					var soldier: Dictionary = lanes[lane].rooms[slot][i]
					var picked: bool = mode == "order" and not selected_order.is_empty() and selected_order.lane == lane and selected_order.slot == slot and selected_order.index == i
					var removal_note := ("\n새 배치 취소" if soldier.placed_round == round_number else "\n기존 병사 제거") if mode == "remove" else ""
					var soldier_button := _button("%s방%d · %d번\n%s HP%d/%d%s" % ["▶ " if picked else "", slot + 1, i + 1, soldier.name, soldier.hp, soldier.max_hp, removal_note], _soldier_pressed.bind(lane, slot, i))
					soldier_button.custom_minimum_size.x = 130
					unit_row.add_child(soldier_button)
	if mode == "remove":
		for lane in range(lanes.size()):
			for slot in range(lanes[lane].traps.size()):
				if lanes[lane].traps[slot].is_empty(): continue
				var trap_row := HBoxContainer.new()
				board_box.add_child(trap_row)
				var trap_label := _label("%s 통로%d 함정:" % [_lane_name(lane), slot + 1])
				trap_label.custom_minimum_size.x = 125
				trap_row.add_child(trap_label)
				for i in range(lanes[lane].traps[slot].size()):
					var trap: Dictionary = lanes[lane].traps[slot][i]
					var state := "이번 배치·환급" if trap.placed_round == round_number else "기존·환급 없음"
					trap_row.add_child(_button("통로%d %s\n%s" % [slot + 1, trap.name, state], _remove_trap.bind(lane, slot, i)))
	if mode == "trap_order":
		for lane in range(lanes.size()):
			for slot in range(lanes[lane].traps.size()):
				var trap_list: Array = lanes[lane].traps[slot]
				if trap_list.is_empty(): continue
				var trap_row := HBoxContainer.new()
				board_box.add_child(trap_row)
				trap_row.add_child(_label("%s 통로%d:" % [_lane_name(lane), slot + 1], 14))
				for i in range(trap_list.size()):
					var trap: Dictionary = trap_list[i]
					var priority := "선두 우선" if card_defs[trap.name].get("targeting", "front") == "front" else "일반"
					trap_row.add_child(_label("%d. %s (%s)" % [i + 1, trap.name, priority], 14))
					var earlier := _button("←", _move_trap_order.bind(lane, slot, i, -1))
					earlier.custom_minimum_size = Vector2(36, 36)
					earlier.disabled = i == 0
					trap_row.add_child(earlier)
					var later := _button("→", _move_trap_order.bind(lane, slot, i, 1))
					later.custom_minimum_size = Vector2(36, 36)
					later.disabled = i == trap_list.size() - 1
					trap_row.add_child(later)
	_clear(reserves_box)
	reserves_box.add_child(_label("휴식 병사 · 같은 방 무료 / 다른 방 코스트 1", 16))
	var reserve_row := HBoxContainer.new()
	reserves_box.add_child(reserve_row)
	if reserves.is_empty():
		var empty_label := _label("없음", 14)
		empty_label.custom_minimum_size.x = 60
		reserve_row.add_child(empty_label)
	for i in range(reserves.size()):
		var entry: Dictionary = reserves[i]
		var state := "회복 완료" if entry.healed else "이번 웨이브 휴식 예정"
		reserve_row.add_child(_button("%s %d/%d · %s" % [entry.soldier.name, entry.soldier.hp, entry.soldier.max_hp, state], _reserve_pressed.bind(i)))
	_clear(hand_box)
	for i in range(hand.size()):
		var card: Dictionary = hand[i]
		var data: Dictionary = card_defs[card.name]
		var text_value: String = "%s%s\n비용 %d\n%s" % ["▶" if selected_card == i else "", card.name, _card_cost(card.name, card), _display_card_description(card.name, card)]
		if chaos_mask: text_value += "\n가면 기본 %d" % card.get("chaos_cost", data.cost)
		if data.type == "trap": text_value += "\n함정 · " + data.slot
		elif data.type == "soldier": text_value += "\n병사"
		elif data.type == "skill": text_value += "\n스킬 · 클릭해 사용"
		var card_button := _button(text_value, _select_card.bind(i), true)
		card_button.set("game", self)
		card_button.set("card_id", card.get("id", -1))
		_style_card(card_button, data.type, selected_card == i)
		card_button.add_theme_font_size_override("font_size", 13)
		var keyword_help := _display_card_description(card.name, card) + "\n"
		if data.get("consumable", false): keyword_help += "#소모성: 발동 후 재장전 전까지 다시 발동하지 않습니다.\n"
		if data.get("regen", 0) > 0: keyword_help += "#재생: 매 라운드 준비 시작 시 표시된 만큼 회복합니다.\n"
		if data.get("revive", false): keyword_help += "#부활: 전사 후 다음 라운드에 원래 방과 자리에서 최대 체력으로 부활합니다.\n"
		if data.get("rearm_adjacent", false): keyword_help += "#재장전: 생존 시 인접 통로의 소모성 함정을 무료로 재장전합니다.\n"
		if data.get("lifesteal", 0) > 0: keyword_help += "#흡혈: 공격할 때 표시된 만큼 회복합니다.\n"
		if data.get("blur", false): keyword_help += "#흐릿함: 다른 병사가 있으면 단일 공격의 대상이 되지 않습니다.\n"
		if data.get("poison", 0) > 0: keyword_help += "#중독: 대상이 행동할 때 표시된 만큼 피해를 입습니다.\n"
		if data.get("charm", false): keyword_help += "#매혹: 공격 대상이 생존하면 적 진영의 선두로 이동합니다.\n"
		if data.get("bleed", 0) > 0: keyword_help += "#출혈: 대상이 피해를 입을 때 표시된 만큼 추가 피해를 입습니다.\n"
		if data.get("unique", false): keyword_help += "#고유: 같은 병사가 배치 또는 휴식 중이면 배치할 수 없습니다.\n"
		card_button.tooltip_text = keyword_help
		if pending_skill_discards == 0 and _unique_in_play(card.name):
			card_button.disabled = true
		card_button.custom_minimum_size = Vector2(140, 160)
		if card_icons.has(card.name):
			card_button.icon = card_icons[card.name]
			card_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			card_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			card_button.add_theme_constant_override("icon_max_width", 55)
		hand_box.add_child(card_button)

func _toggle_deck_view() -> void:
	showing_deck = not showing_deck
	_refresh()

func _refresh_deck_view() -> void:
	_clear(deck_view_box)
	deck_view_box.visible = showing_deck
	if not showing_deck: return
	deck_view_box.add_child(_label("전체 덱 · 총 %d장 (손패·드로우·버린 더미 포함)" % deck.size(), 16))
	if chaos_mask: deck_view_box.add_child(_label("혼돈의 가면: 드로우 시 기본 코스트 1~3 · 아래는 원래 코스트", 14))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 180)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	deck_view_box.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	var counts := {}
	for card in deck:
		var group_key := "%s|%d" % [card.name, card.get("hp_bonus", 0)]
		if not counts.has(group_key): counts[group_key] = {"card":card, "count":0}
		counts[group_key].count += 1
	for group_key in counts:
		var card: Dictionary = counts[group_key].card
		var card_name: String = card.name
		var data: Dictionary = card_defs[card_name]
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(245, 75)
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(panel)
		panel.add_child(_label("%s × %d · 코스트 %d\n%s" % [card_name, counts[group_key].count, data.cost if chaos_mask else _card_cost(card_name), _display_card_description(card_name, card)], 14))

func _refresh_enemy_details() -> void:
	_clear(enemy_detail_box)
	enemy_detail_box.add_child(_label("적 파티 정보", 18))
	if phase in ["이벤트", "카드 보상", "보스 보상"]:
		enemy_detail_box.add_child(_label("다음 라운드 준비 시 적 파티가 표시됩니다.", 14))
		return
	if parties.is_empty() or selected_party < 0 or selected_party >= parties.size():
		enemy_detail_box.add_child(_label("표시할 적 파티가 없습니다.", 14))
		return
	var party: Dictionary = parties[selected_party]
	var party_title := "현재 · 파티 %d · %s 경로" % [selected_party + 1, _lane_name(party.lane)]
	enemy_detail_box.add_child(_label(party_title, 14))
	for unit in party.units:
		var row := HBoxContainer.new()
		enemy_detail_box.add_child(row)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(38, 38)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = sprite_icons.get("enemy_" + str(unit.name), sprite_icons.get("enemy_보스"))
		row.add_child(icon)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var hp: int = maxi(0, unit.hp)
		var max_hp: int = maxi(1, unit.get("max_hp", unit.hp))
		var state := " · 처치" if hp <= 0 else (" · 전이 중" if unit.get("_warp_detached", false) else "")
		info.add_child(_label("%s · 공격 %d%s" % [unit.name, _effective_enemy_attack(unit), state], 14))
		var ability: String = unit.get("description", "선두 병사 공격")
		if unit.get("heal_blocked", false): ability += " · 회복 봉인 중"
		var ability_label := _label("능력: " + ability, 13)
		ability_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(ability_label)
		var health_row := HBoxContainer.new()
		info.add_child(health_row)
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(110, 14)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.max_value = max_hp
		bar.value = hp
		bar.show_percentage = false
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("dc716e")
		bar.add_theme_stylebox_override("fill", fill)
		health_row.add_child(bar)
		var hp_label := _label("%d/%d" % [hp, max_hp], 13)
		hp_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		hp_label.custom_minimum_size.x = 62
		health_row.add_child(hp_label)

func _toggle_speed() -> void:
	speed = 0.04 if speed >= 0.4 else 0.4
	_refresh()

func _damage_enemy(unit: Dictionary, amount: int, source: String) -> void:
	var actual: int = mini(unit.hp, amount)
	unit.hp -= actual
	damage_total += actual
	battle_notice = "%s → %s · %d 피해" % [source, unit.name, actual]
	_log("%s → %s %d 피해 (HP %d)" % [source, unit.name, actual, unit.hp])
	if actual > 0 and unit.hp > 0 and unit.get("bleed", 0) > 0:
		var extra: int = mini(unit.hp, unit.bleed)
		unit.hp -= extra
		damage_total += extra
		_log("%s #출혈 %d 피해 (HP %d)" % [unit.name, extra, unit.hp])

func _damage_soldier(unit: Dictionary, amount: int, source: String, soldiers: Array) -> void:
	var actual: int = mini(unit.hp, amount)
	unit.hp -= actual
	battle_notice = "%s → %s · %d 피해" % [source, unit.name, actual]
	_log("%s → %s %d 피해 (HP %d)" % [source, unit.name, actual, unit.hp])
	if actual > 0 and unit.hp > 0 and unit.get("bleed", 0) > 0:
		var extra: int = mini(unit.hp, unit.bleed)
		unit.hp -= extra
		_log("%s #출혈 %d 피해 (HP %d)" % [unit.name, extra, unit.hp])
	if unit.hp <= 0:
		if phase == "웨이브" and card_defs.get(unit.name, {}).get("revive", false):
			for lane_index in range(lanes.size()):
				for room_index in range(lanes[lane_index].rooms.size()):
					if is_same(lanes[lane_index].rooms[room_index], soldiers):
						fallen_revivable.append({"soldier":unit, "lane":lane_index, "slot":room_index, "index":soldiers.find(unit)})
		soldiers.erase(unit)
		if phase == "웨이브": deaths_this_wave += 1
		_log("%s 전사" % unit.name)

func _soldier_hit_enemy(unit: Dictionary, amount: int, ally: Dictionary) -> void:
	_damage_enemy(unit, amount, ally.name)
	if unit.hp <= 0 or amount <= 0: return
	var data: Dictionary = card_defs[ally.name]
	for keyword in ["poison", "bleed"]:
		var strength: int = data.get(keyword, 0)
		if strength > 0:
			unit[keyword] = unit.get(keyword, 0) + strength
			_log("%s에게 #%s%d 적용" % [unit.name, KEYWORD_NAMES[keyword], unit[keyword]])

func _live_enemies(party: Dictionary) -> Array:
	return party.units.filter(func(unit): return unit.hp > 0 and (party.get("warp_combat", false) or not unit.get("_warp_detached", false)))

func _party_has_warp_survivors(party: Dictionary) -> bool:
	return party.get("warps", []).any(func(warp): return warp.unit.hp > 0)

func _next_route_room(party: Dictionary) -> Dictionary:
	var start: int = party.get("pos", -1) + 1
	for step in range(start, MAP_STAGES.size()):
		var lane: int = party.route[step] if party.has("route") else party.lane
		var stage: Dictionary = _map_stage(lane, step)
		if stage.type == "room": return {"pos":step, "lane":lane, "slot":stage.slot}
	return {}

func _cell_occupied(lane: int, pos: int, own_party: Dictionary) -> bool:
	for other in parties:
		if not is_same(other, own_party) and not other.done and other.lane == lane and other.pos == pos: return true
	return false

func _erase_warp(party: Dictionary, target: Dictionary) -> void:
	for index in range(party.get("warps", []).size()):
		if is_same(party.warps[index], target):
			party.warps.remove_at(index)
			return

func _resolve_warp(party: Dictionary, warp: Dictionary, token: int) -> void:
	if warp.state != "pending" or _cell_occupied(warp.lane, warp.pos, party): return
	var enemy: Dictionary = warp.unit
	warp.state = "fighting"
	_log("마법전이진: %s → %s 경로 방 %d" % [enemy.name, _lane_name(warp.lane), warp.slot + 1])
	await _fight({"lane":warp.lane, "units":[enemy], "warp_combat":true}, warp.slot)
	if token != wave_token or phase != "웨이브": return
	if enemy.hp <= 0:
		enemy.erase("_warp_detached")
		_erase_warp(party, warp)
		_log("전이된 %s 처치" % enemy.name)
	else:
		warp.state = "waiting"
		_log("전이된 %s: 원래 파티를 기다림" % enemy.name)

func _merge_warps_at(party: Dictionary, lane: int, pos: int) -> void:
	for warp in party.get("warps", []).duplicate():
		if warp.state == "waiting" and warp.lane == lane and warp.pos == pos:
			warp.unit.erase("_warp_detached")
			_erase_warp(party, warp)
			_log("전이된 %s: 원래 파티와 합류" % warp.unit.name)

func _promote_waiting_warps(party: Dictionary) -> bool:
	var first: Dictionary = {}
	for warp in party.get("warps", []):
		if warp.state == "waiting" and warp.unit.hp > 0 and (first.is_empty() or warp.pos < first.pos): first = warp
	if first.is_empty() or _cell_occupied(first.lane, first.pos, party): return false
	for warp in party.get("warps", []):
		if warp.state == "pending" and warp.pos <= first.pos: return false
	party.pos = first.pos
	party.lane = first.lane
	_merge_warps_at(party, first.lane, first.pos)
	_log("남은 파티가 없어 전이된 적이 단독으로 진행")
	return true

func _effective_enemy_attack(enemy: Dictionary) -> int:
	return maxi(0, int(enemy.attack) - int(enemy.get("room_attack_down", 0)))

func _clear_room_attack_down(party: Dictionary) -> void:
	for enemy in party.units: enemy.erase("room_attack_down")

func _single_target_soldier(soldiers: Array, targeting := "front") -> Dictionary:
	var candidates: Array = []
	for soldier in soldiers:
		if not card_defs[soldier.name].get("blur", false): candidates.append(soldier)
	if candidates.is_empty(): candidates = soldiers
	if targeting == "rear": return candidates.back()
	if targeting == "highest_attack":
		var selected: Dictionary = candidates.front()
		for soldier in candidates:
			if _soldier_stats(soldier.name, {"hp_bonus":soldier.get("base_hp_bonus", 0)}).attack > _soldier_stats(selected.name, {"hp_bonus":selected.get("base_hp_bonus", 0)}).attack: selected = soldier
		return selected
	return candidates.front()

func _single_target_enemy(enemies: Array, targeting: String, taunters: Array) -> Dictionary:
	var forced: Dictionary = {}
	for taunter in taunters:
		if taunter.hp > 0 and enemies.has(taunter): forced = taunter
	if not forced.is_empty(): return forced
	if targeting == "rear": return enemies.back()
	var chosen: Dictionary = enemies.front()
	if targeting == "highest_attack":
		for enemy in enemies:
			if _effective_enemy_attack(enemy) > _effective_enemy_attack(chosen): chosen = enemy
	return chosen

func _trap_hit_enemy(unit: Dictionary, damage: int, trap_name: String, trap_data: Dictionary) -> void:
	_damage_enemy(unit, damage, trap_name)
	if damage > 0 and unit.hp > 0 and trap_data.get("bleed", 0) > 0:
		unit["bleed"] = unit.get("bleed", 0) + trap_data.bleed
		_log("%s → %s #출혈%d 적용" % [trap_name, unit.name, unit.bleed])

func _apply_traps(party: Dictionary, slot: int) -> void:
	var traps: Array = lanes[party.lane].traps[slot]
	var ordered: Array = []
	if _live_enemies(party).size() >= 2:
		for trap in traps:
			if card_defs[trap.name].get("targeting", "front") == "front": ordered.append(trap)
		for trap in traps:
			if card_defs[trap.name].get("targeting", "front") != "front": ordered.append(trap)
	else:
		ordered = traps.duplicate()
	for trap in ordered:
		if not trap.active: continue
		var targets := _live_enemies(party)
		if targets.is_empty(): break
		var trap_data: Dictionary = card_defs[trap.name]
		var destination := {}
		if trap_data.get("teleport_next_room", false):
			destination = _next_route_room(party)
			if destination.is_empty(): continue
		trap.hits += 1
		if trap_data.get("consumable", false):
			trap.active = false
		var damage: int = trap_data.get("damage", 0) + (trap_bonus if trap_data.has("damage") else 0)
		var targeting: String = trap_data.get("targeting", "front")
		if trap_data.get("teleport_next_room", false):
			var selected: Dictionary = targets[0]
			for candidate in targets:
				if candidate.hp < selected.hp: selected = candidate
			selected["_warp_detached"] = true
			var warp := {"unit":selected, "pos":destination.pos, "lane":destination.lane, "slot":destination.slot, "state":"pending"}
			if not party.has("warps"): party["warps"] = []
			party.warps.append(warp)
			var token := wave_token
			await _resolve_warp(party, warp, token)
			if token != wave_token or phase != "웨이브": return
			continue
		if trap_data.get("poison", 0) > 0:
			for unit in targets:
				unit["poison"] = unit.get("poison", 0) + trap_data.poison
				_log("%s → %s #중독%d 적용" % [trap.name, unit.name, unit.poison])
			continue
		if trap_data.get("heal_block", false):
			for unit in targets:
				unit["heal_blocked"] = true
				_log("%s → %s 회복 봉인" % [trap.name, unit.name])
			continue
		if targeting == "all":
			for unit in targets: _trap_hit_enemy(unit, damage, trap.name, trap_data)
		elif targeting == "front_two":
			for unit in targets.slice(0, 2): _trap_hit_enemy(unit, damage, trap.name, trap_data)
		elif targeting == "second":
			_trap_hit_enemy(targets[mini(1, targets.size() - 1)], damage, trap.name, trap_data)
		elif targeting == "rear":
			for i in range(maxi(0, targets.size() - 2), targets.size()):
				_trap_hit_enemy(targets[i], damage, trap.name, trap_data)
		else:
			_trap_hit_enemy(targets.front(), damage, trap.name, trap_data)

func _clear_enemy_status(enemy: Dictionary) -> void:
	enemy.erase("poison")
	enemy.erase("bleed")
	enemy.erase("heal_blocked")
	enemy["attacks_since_cleanse"] = 0
	_log("%s 상태 이상 회복" % enemy.name)

func _soldier_attack(ally: Dictionary, party: Dictionary, taunters: Array) -> void:
	var attack: int = _soldier_stats(ally.name, {"hp_bonus":ally.get("base_hp_bonus", 0)}).attack + soldier_bonus
	var charm_target: Dictionary = {}
	if card_defs[ally.name].get("area_attack", false):
		var living := _live_enemies(party)
		if card_defs[ally.name].get("charm", false) and not living.is_empty(): charm_target = living.back()
		for enemy in living: _soldier_hit_enemy(enemy, attack, ally)
	else:
		var living := _live_enemies(party)
		var target := _single_target_enemy(living, card_defs[ally.name].get("targeting", "front"), taunters)
		_soldier_hit_enemy(target, attack, ally)
		if card_defs[ally.name].get("charm", false): charm_target = target
	if not charm_target.is_empty() and charm_target.hp > 0:
		for index in range(party.units.size()):
			if is_same(party.units[index], charm_target):
				party.units.remove_at(index)
				party.units.push_front(charm_target)
				break
		_log("%s #매혹: %s 선두로 이동" % [ally.name, charm_target.name])
	var lifesteal: int = card_defs[ally.name].get("lifesteal", 0)
	if lifesteal > 0:
		var restored: int = mini(lifesteal, ally.max_hp - ally.hp)
		ally.hp += restored
		if restored > 0: _log("%s #흡혈: 체력 %d 회복" % [ally.name, restored])

func _fight(party: Dictionary, slot: int) -> void:
	var soldiers: Array = lanes[party.lane].rooms[slot]
	if soldiers.is_empty() or _live_enemies(party).is_empty(): return
	var fallen_before_fight := fallen_revivable.size()
	var fight_token := wave_token
	_log("%s 경로 방 %d 전투 시작" % [_lane_name(party.lane), slot + 1])
	var attack_down := 0
	for soldier in soldiers:
		if soldier.hp > 0: attack_down += int(card_defs[soldier.name].get("battle_start_attack_down", 0))
	if attack_down > 0:
		for enemy in _live_enemies(party): enemy["room_attack_down"] = attack_down
		_log("포자술사: 이번 방 전투에서 적 전체 공격력 -%d" % attack_down)
	var taunters: Array = []
	var seen_states := {}
	var has_charm := soldiers.any(func(unit): return card_defs[unit.name].get("charm", false))
	# Snapshot both sides once per cycle; a unit killed before its slot cannot act.
	while not soldiers.is_empty() and not _live_enemies(party).is_empty():
		var state := JSON.stringify([soldiers, party.units, taunters])
		if seen_states.has(state):
			_log("전투 교착: 회복과 공격이 반복되어 전투를 진행할 수 없습니다.")
			_clear_room_attack_down(party)
			if phase == "웨이브":
				phase = "교착"
				battle_notice = "전투 교착 · 새 게임으로 다시 시작"
				_refresh()
			return
		seen_states[state] = true
		var allies := soldiers.duplicate()
		var enemies := _live_enemies(party).duplicate()
		var acted_enemies: Array = []
		for i in range(maxi(allies.size(), enemies.size())):
			if i < allies.size() and allies[i].hp > 0 and not _live_enemies(party).is_empty():
				var ally: Dictionary = allies[i]
				if ally.get("poison", 0) > 0:
					_damage_soldier(ally, ally.poison, "#중독", soldiers)
				if ally.hp > 0:
					_soldier_attack(ally, party, taunters)
				if phase == "웨이브":
					_refresh()
					if not simulation_fast: await get_tree().create_timer(speed * 0.7).timeout
					if fight_token != wave_token:
						_clear_room_attack_down(party)
						return
			var enemy: Dictionary = {}
			if i < enemies.size():
				if has_charm:
					var waiting_enemies := _live_enemies(party).filter(func(unit): return not acted_enemies.any(func(acted): return is_same(acted, unit)))
					if not waiting_enemies.is_empty(): enemy = waiting_enemies.front()
				elif enemies[i].hp > 0: enemy = enemies[i]
			if not enemy.is_empty() and not soldiers.is_empty():
				acted_enemies.append(enemy)
				if enemy.get("cleanse_every", 0) > 0 and enemy.get("attacks_since_cleanse", 0) >= enemy.cleanse_every:
					_clear_enemy_status(enemy)
				if enemy.get("poison", 0) > 0:
					_damage_enemy(enemy, enemy.poison, "#중독")
					if enemy.hp <= 0: continue
				var interval: int = enemy.get("attack_boost_interval", 0)
				if interval > 0:
					enemy["attack_count"] = enemy.get("attack_count", 0) + 1
					if enemy.attack_count % interval == 0:
						enemy.attack += enemy.get("attack_boost", 0)
						_log("%s 공격력 +%d (공격력 %d)" % [enemy.name, enemy.attack_boost, _effective_enemy_attack(enemy)])
				var heals_all: bool = enemy.get("heal_all", false)
				var is_healer: bool = heals_all or enemy.get("heal", false)
				var healing_targets: Array = []
				if is_healer:
					for friend in _live_enemies(party):
						if not is_same(friend, enemy) and friend.hp < friend.get("max_hp", friend.hp) and not friend.get("heal_blocked", false):
							healing_targets.append(friend)
				if not healing_targets.is_empty():
					var selected: Array = healing_targets if heals_all else [healing_targets.front()]
					for friend in selected:
						var heal_amount: int = enemy.attack if heals_all else enemy.get("heal_amount", enemy.attack)
						var restored: int = mini(heal_amount, friend.max_hp - friend.hp)
						friend.hp += restored
						_log("%s → %s 체력 %d 회복 (HP %d)" % [enemy.name, friend.name, restored, friend.hp])
						battle_notice = "%s → %s · %d 회복" % [enemy.name, friend.name, restored]
					if heals_all: battle_notice = "%s · 파티 전체 회복" % enemy.name
				else:
					if is_healer: _log("%s: 회복할 다른 아군 없음 · 공격" % enemy.name)
					if enemy.get("taunt", false) and not taunters.has(enemy):
						taunters.append(enemy)
						_log("%s #도발: 이 방의 병사가 자신을 우선 공격" % enemy.name)
					if enemy.get("cleanse_every", 0) > 0:
						enemy["attacks_since_cleanse"] = enemy.get("attacks_since_cleanse", 0) + 1
					var targets: Array = soldiers.duplicate() if heals_all or enemy.get("area_attack", false) else (soldiers.slice(maxi(0, soldiers.size() - 2)) if enemy.get("rear_two", false) else [_single_target_soldier(soldiers, "front" if is_healer else enemy.get("targeting", "front"))])
					for target in targets:
						var attack_value := _effective_enemy_attack(enemy)
						_damage_soldier(target, attack_value, enemy.name, soldiers)
						if target.hp > 0 and attack_value > 0 and enemy.get("inflicts_bleed", 0) > 0:
							target["bleed"] = target.get("bleed", 0) + enemy.inflicts_bleed
							_log("%s에게 #출혈%d 적용" % [target.name, target.bleed])
				if phase == "웨이브":
					_refresh()
					if not simulation_fast: await get_tree().create_timer(speed * 0.7).timeout
					if fight_token != wave_token:
						_clear_room_attack_down(party)
						return
			if soldiers.is_empty() or _live_enemies(party).is_empty(): break
	if soldiers.is_empty():
		if phase == "웨이브" and _live_enemies(party).any(func(enemy): return enemy.get("blocks_revive", false)):
			for index in range(fallen_revivable.size() - 1, fallen_before_fight - 1, -1):
				var entry: Dictionary = fallen_revivable[index]
				if entry.lane == party.lane and entry.slot == slot:
					fallen_revivable.remove_at(index)
					_log("언데드 사냥꾼: %s 부활 차단" % entry.soldier.name)
		for enemy in _live_enemies(party):
			if enemy.get("cleanse_every", 0) > 0: _clear_enemy_status(enemy)
	_clear_room_attack_down(party)

func _start_wave() -> void:
	if phase != "준비" or pending_skill_discards > 0: return
	if toxin_power > 0:
		for lane in lanes:
			for room in lane.rooms:
				for soldier in room: soldier["poison"] = soldier.get("poison", 0) + toxin_power
		for entry in reserves: entry.soldier["poison"] = entry.soldier.get("poison", 0) + toxin_power
		for party in parties:
			for enemy in _live_enemies(party): enemy["poison"] = enemy.get("poison", 0) + toxin_power
	showing_previous = false
	_discard_hand()
	deaths_this_wave = 0
	moving_soldier.clear()
	selected_order.clear()
	phase = "웨이브"
	selected_card = -1
	wave_token += 1
	var my_token := wave_token
	_log("=== %d라운드 웨이브 시작 ===" % round_number)
	_refresh()
	while true:
		var remaining := false
		for p in range(parties.size()):
			var party: Dictionary = parties[p]
			if party.done: continue
			remaining = true
			for warp in party.get("warps", []).duplicate():
				if warp.state == "pending":
					await _resolve_warp(party, warp, my_token)
					if my_token != wave_token or phase != "웨이브": return
			if _live_enemies(party).is_empty():
				if _promote_waiting_warps(party):
					_refresh()
					continue
				if _party_has_warp_survivors(party): continue
				party.done = true
				_log("파티 %d 격파" % (p + 1))
				continue
			# Parties merging onto the same cell queue without overlapping.
			var next_pos: int = party.pos + 1
			if party.get("warps", []).any(func(warp): return warp.state == "pending" and warp.pos <= next_pos): continue
			if next_pos >= MAP_STAGES.size():
				party.pos = next_pos
				_finish(false)
				return
			var next_lane: int = party.route[next_pos] if party.has("route") else party.lane
			if _cell_occupied(next_lane, next_pos, party): continue
			party.pos = next_pos
			party.lane = next_lane
			var stage: Dictionary = _map_stage(next_lane, next_pos)
			if stage.type != "path":
				_log("파티 %d: %s 경로 %s %d" % [p + 1, _lane_name(next_lane), "통로" if stage.type == "trap" else "방", stage.slot + 1])
			if stage.type == "trap":
				await _apply_traps(party, stage.slot)
				if my_token != wave_token or phase != "웨이브": return
			elif stage.type == "room":
				_merge_warps_at(party, next_lane, next_pos)
				await _fight(party, stage.slot)
				if my_token != wave_token or phase != "웨이브": return
			if _live_enemies(party).is_empty() and not _party_has_warp_survivors(party):
				party.done = true
				_log("파티 %d 격파" % (p + 1))
			_refresh()
			if not simulation_fast: await get_tree().create_timer(speed).timeout
			if my_token != wave_token: return
		if not remaining: break
	_wave_won()

func _wave_won() -> void:
	previous_wave_deaths = deaths_this_wave
	played_rounds = round_number
	if evolution_rounds_remaining > 0:
		evolution_rounds_remaining -= 1
		if evolution_rounds_remaining == 0:
			if evolution_reward == "wisdom": _gain_relic(WISDOM_RELIC)
			elif evolution_reward == "instinct": _add_card("생존 본능")
			_log("진화를 위한 준비 완료: %s 획득" % (WISDOM_RELIC if evolution_reward == "wisdom" else "생존 본능"))
			evolution_reward = ""
	previous_parties = parties.duplicate(true)
	previous_round = round_number
	selected_previous_party = clampi(selected_party, 0, maxi(0, previous_parties.size() - 1))
	showing_previous = not previous_parties.is_empty()
	gold += 10
	_log("%d라운드 방어 성공 · 수입 10G" % round_number)
	_rearm_adjacent_traps()
	for entry in reserves:
		if not entry.healed and entry.ready_round == round_number + 1:
			var soldier: Dictionary = entry.soldier
			var restored: int = mini(ceili(soldier.max_hp * REST_HEAL_RATE), soldier.max_hp - soldier.hp)
			soldier.hp += restored
			entry.healed = true
			_log("%s 휴식 완료 · 체력 %d 회복" % [soldier.name, restored])
	for lane in lanes:
		for tile in lane.traps:
			for trap in tile:
				if not card_defs[trap.name].get("consumable", false):
					trap.active = true
					trap.hits = 0
	if round_number == 20:
		_finish(true)
		return
	pending_event = round_number % 2 == 0 and round_number < 20
	if round_number % 5 == 0 and round_number < 20:
		_show_rewards()
	else:
		_show_card_reward()

func _show_card_reward() -> void:
	phase = "카드 보상"
	offered_cards.clear()
	var candidates: Array = ROUND_CARD_POOL.filter(func(card_name): return card_defs.has(card_name) and not _starter_only(card_name))
	var reward_rng := _seeded_rng("reinforcement_reward", round_number * 10 + bonus_reward_remaining) if bonus_reward_remaining > 0 else _seeded_rng("card_reward", round_number)
	offered_cards = _sample_reward_cards(candidates, 3, reward_rng)
	_clear(options_box)
	var heading := "증원 카드 보상 (%d회 남음)" % bonus_reward_remaining if bonus_reward_remaining > 0 else "라운드 카드 보상"
	var reward_heading := _label(heading + ("\n%d장 중 하나 선택" % offered_cards.size() if not offered_cards.is_empty() else "\n선택할 카드 없음"), 16)
	reward_heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	reward_heading.custom_minimum_size.x = 150
	options_box.add_child(reward_heading)
	for card_name in offered_cards:
		var data: Dictionary = card_defs[card_name]
		var cost_text := "드로우 시 코스트 1~3" if chaos_mask else "코스트 %d" % _card_cost(card_name)
		var reward_button := _button("%s\n%s\n%s" % [card_name, cost_text, _display_card_description(card_name)], _choose_card_reward.bind(card_name))
		_style_card(reward_button, data.type, false)
		reward_button.custom_minimum_size = Vector2(145, 155)
		if card_icons.has(card_name):
			reward_button.icon = card_icons[card_name]
			reward_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			reward_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			reward_button.add_theme_constant_override("icon_max_width", 48)
		options_box.add_child(reward_button)
	options_box.add_child(_button("카드 받지 않기", _choose_card_reward.bind("")))
	_log("라운드 보상: 카드 %d장 중 선택하거나 건너뛰세요." % offered_cards.size())
	_refresh()

func _choose_card_reward(card_name: String) -> void:
	if phase != "카드 보상" or (not card_name.is_empty() and not offered_cards.has(card_name)): return
	if card_name.is_empty(): _log("카드 보상을 건너뛰었습니다.")
	else:
		_add_card(card_name)
		_log("카드 보상: %s 획득 · 버린 더미에 추가" % card_name)
	offered_cards.clear()
	_clear(options_box)
	if bonus_reward_remaining > 0:
		bonus_reward_remaining -= 1
		if bonus_reward_remaining > 0:
			_show_card_reward()
		elif bonus_reward_return == "merchant":
			bonus_reward_return = ""
			phase = "이벤트"
			_show_merchant_choices()
			_refresh()
		else:
			bonus_reward_return = ""
			_next_round()
		return
	if pending_event: _show_event()
	else: _next_round()

func _show_rewards() -> void:
	phase = "보스 보상"
	_clear(options_box)
	var choices := []
	for reward in REWARDS:
		if not rewards_used.has(reward): choices.append(reward)
	var selected_rewards := _sample_options(choices, 3, _seeded_rng("boss_reward", round_number))
	for reward in selected_rewards:
		options_box.add_child(_button(reward, _choose_reward.bind(reward)))
	_log("보스 격파! 보상 하나를 선택하세요.")
	_refresh()

func _choose_reward(reward: String) -> void:
	if phase != "보스 보상": return
	rewards_used.append(reward)
	match reward:
		"최대 코스트 +1": max_cost += 1
		COST_DRAW_RELIC:
			_gain_relic(COST_DRAW_RELIC)
		"최대 코스트 +2": max_cost += 2
		"모든 병사 공격력 +2": soldier_bonus += 2
		"모든 병사 공격력 +1": soldier_bonus += 1
		"모든 함정 피해 +2": trap_bonus += 2
		"골드 +12": gold += 12
		"모든 병사 체력 10 회복": _heal_all(10)
		"언데드 골렘 카드 획득": _add_card("언데드 골렘")
	_log("보상 선택: " + reward)
	_clear(options_box)
	_show_card_reward()

func _heal_all(amount: int) -> void:
	for lane in lanes:
		for room in lane.rooms:
			for soldier in room:
				soldier.hp = mini(soldier.max_hp, soldier.hp + amount)
	for entry in reserves:
		var soldier: Dictionary = entry.soldier
		soldier.hp = mini(soldier.max_hp, soldier.hp + amount)

func _rearm_adjacent_traps() -> void:
	for lane_index in range(lanes.size()):
		for step in range(MAP_STAGES.size()):
			var stage: Dictionary = _map_stage(lane_index, step)
			if stage.type != "room": continue
			var room: Array = lanes[lane_index].rooms[stage.slot]
			if not room.any(func(unit): return unit.hp > 0 and card_defs[unit.name].get("rearm_adjacent", false)): continue
			var neighbors := [{"lane":lane_index, "step":step - 1}, {"lane":lane_index, "step":step + 1}]
			var cross := _crossing_destination(lane_index, step)
			if cross != lane_index: neighbors.append({"lane":cross, "step":step + 1})
			for neighbor in neighbors:
				if neighbor.step < 0 or neighbor.step >= MAP_STAGES.size(): continue
				var adjacent: Dictionary = _map_stage(neighbor.lane, neighbor.step)
				if adjacent.type != "trap": continue
				for trap in lanes[neighbor.lane].traps[adjacent.slot]:
					if not trap.active and card_defs[trap.name].get("consumable", false):
						trap.active = true
						trap.hits = 0
						_log("#재장전: %s 무료 재장전" % trap.name)

func _eligible_events(event_round: int) -> Array:
	var eligible: Array = []
	for event_name in TEST_EVENTS:
		if not seen_events.has(event_name): eligible.append(event_name)
	if event_round >= 1 and event_round <= 10 and not seen_events.has(WOUNDED_EVENT): eligible.append(WOUNDED_EVENT)
	if event_round >= 1 and event_round <= 20 and not seen_events.has(DRAGON_EVENT): eligible.append(DRAGON_EVENT)
	if event_round >= 1 and event_round <= 20 and not seen_events.has(CHAOS_EVENT): eligible.append(CHAOS_EVENT)
	if event_round >= 1 and event_round <= 20 and not seen_events.has(MERCHANT_EVENT): eligible.append(MERCHANT_EVENT)
	var field_count := 0
	for lane in lanes:
		for room in lane.rooms:
			for soldier in room:
				if soldier.hp > 0: field_count += 1
	if event_round >= 7 and field_count <= 3 and not seen_events.has(COUNT_EVENT): eligible.append(COUNT_EVENT)
	if event_round >= 11 and event_round + 1 <= 20 and event_round % 5 != 0 and (event_round + 1) % 5 != 0 and not seen_events.has(EVOLUTION_EVENT):
		eligible.append(EVOLUTION_EVENT)
	if event_round >= 1 and event_round <= 10 and not seen_events.has(VAMPIRE_EVENT):
		eligible.append(VAMPIRE_EVENT)
	if event_round >= 10 and event_round <= 20 and not seen_events.has(MADNESS_EVENT):
		eligible.append(MADNESS_EVENT)
	return eligible

func _random_event(eligible: Array, event_rng: RandomNumberGenerator = null):
	if eligible.is_empty(): return null
	var stream: RandomNumberGenerator = event_rng if event_rng else rng
	return eligible[stream.randi_range(0, eligible.size() - 1)]

func _start_card_event() -> void:
	if phase != "이벤트" or current_event not in ["넌 필요없어!!", "그냥 처음에 보여준거로 해주세요", "강화 의식", DRAGON_EVENT, "맞춤 준비", "덱 정리"]: return
	if current_event == "강화 의식" and gold < RITUAL_PRICE:
		_log("골드가 부족합니다. 강화 의식에는 30G가 필요합니다.")
		return
	if current_event == DRAGON_EVENT and not deck.any(func(card): return card_defs[card.name].get("unique_group", card.name) == "용인전사"):
		_log("덱에 용인전사가 없습니다.")
		return
	if deck.is_empty() or (current_event == "강화 의식" and _research_candidates().is_empty()):
		_log("덱에 선택할 카드가 없습니다.")
		return
	selected_event_card = -1
	_show_card_event_choices()

func _show_card_event_choices() -> void:
	_clear(options_box)
	var panel := VBoxContainer.new()
	options_box.add_child(panel)
	panel.add_child(_label("강화할 병사 카드를 선택하세요" if current_event == "강화 의식" else "덱에서 카드 한 장을 선택하세요", 16))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(450, 180)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for card in deck:
		if current_event == "강화 의식" and card_defs[card.name].type != "soldier": continue
		if current_event == DRAGON_EVENT and card_defs[card.name].get("unique_group", card.name) != "용인전사": continue
		var label := "%s%s · 코스트 %d\n%s" % ["✓ " if card.id == selected_event_card else "", card.name, card_defs[card.name].cost, _display_card_description(card.name, card)]
		list.add_child(_button(label, _select_event_card.bind(card.id)))
	if selected_event_card >= 0:
		var action := "다음 손패에 확보" if current_event == "맞춤 준비" else ("용인전사 제거 · 드래곤 획득" if current_event == DRAGON_EVENT else ("선택한 카드 제거" if current_event in ["넌 필요없어!!", "덱 정리"] else ("선택한 병사 강화 (30G)" if current_event == "강화 의식" else "선택한 카드 무작위 변환")))
		panel.add_child(_button(action, _finish_card_event))
	panel.add_child(_button("취소", _cancel_card_event))

func _select_event_card(card_id: int) -> void:
	if phase != "이벤트" or current_event not in ["넌 필요없어!!", "그냥 처음에 보여준거로 해주세요", "강화 의식", DRAGON_EVENT, "맞춤 준비", "덱 정리"]: return
	if not deck.any(func(card): return card.id == card_id): return
	if current_event == "강화 의식" and not _research_candidates().any(func(card): return card.id == card_id): return
	if current_event == DRAGON_EVENT and not deck.any(func(card): return card.id == card_id and card_defs[card.name].get("unique_group", card.name) == "용인전사"): return
	selected_event_card = card_id
	_show_card_event_choices()

func _cancel_card_event() -> void:
	selected_event_card = -1
	if current_event == DRAGON_EVENT:
		_show_dragon_choices()
		return
	if current_event in ["맞춤 준비", "덱 정리"]:
		_show_early_choices()
		return
	_clear(options_box)
	var action := "카드 한 장 제거" if current_event == "넌 필요없어!!" else ("병사 한 장 선택해 강화 (30G)" if current_event == "강화 의식" else "카드 한 장 무작위 변환")
	options_box.add_child(_button(action, _start_card_event))
	options_box.add_child(_button("돌아가기", _choose_event.bind("leave")))

func _card_transform_candidates(old_name: String) -> Array:
	return card_defs.keys().filter(func(name_value): return name_value != old_name and not _starter_only(name_value) and not card_defs[name_value].get("event_only", false) and card_defs[name_value].type in ["soldier", "trap", "skill"])

func _finish_card_event() -> void:
	if phase != "이벤트" or current_event not in ["넌 필요없어!!", "그냥 처음에 보여준거로 해주세요", "강화 의식", DRAGON_EVENT, "맞춤 준비", "덱 정리"]: return
	var selected: Array = deck.filter(func(card): return card.id == selected_event_card)
	if selected.size() != 1: return
	var card: Dictionary = selected[0]
	var old_name: String = card.name
	if current_event == "맞춤 준비":
		selected_event_card = -1
		_clear(options_box)
		_next_round()
		if not hand.has(card):
			var source: Array = draw_pile if draw_pile.has(card) else discard_pile
			if source.has(card):
				source.erase(card)
				if not hand.is_empty(): source.push_front(hand.pop_back())
				if chaos_mask: card["chaos_cost"] = chaos_rng.randi_range(1, 3)
				hand.append(card)
		_log("맞춤 준비: %s 손패에 확보" % card.name)
		_refresh()
		return
	if current_event == DRAGON_EVENT:
		if card_defs[card.name].get("unique_group", card.name) != "용인전사": return
		deck.erase(card)
		hand.erase(card)
		draw_pile.erase(card)
		discard_pile.erase(card)
		_add_card("드래곤")
		_log("용족의 비술: 용인전사 제거 · 드래곤 획득")
	elif current_event == "강화 의식":
		if gold < RITUAL_PRICE:
			_log("골드가 부족합니다. 강화 의식에는 30G가 필요합니다.")
			return
		if not _apply_ritual(card.id): return
		gold -= RITUAL_PRICE
	elif current_event in ["넌 필요없어!!", "덱 정리"]:
		deck.erase(card)
		hand.erase(card)
		draw_pile.erase(card)
		discard_pile.erase(card)
		_log("카드 제거: %s" % old_name)
	else:
		var choices := _card_transform_candidates(old_name)
		if choices.is_empty():
			_log("변환할 카드 후보가 없습니다.")
			return
		card.name = choices[rng.randi_range(0, choices.size() - 1)]
		_log("카드 변환: %s → %s" % [old_name, card.name])
	selected_event_card = -1
	_clear(options_box)
	_next_round()

func _research_candidates() -> Array:
	return deck.filter(func(card): return card_defs[card.name].type == "soldier")

func _start_research() -> void:
	if phase != "이벤트" or current_event != "가능성 연구": return
	if gold < RESEARCH_PRICE:
		_log("골드가 부족합니다. 가능성 연구에는 70G가 필요합니다.")
		return
	if _research_candidates().size() < 2:
		_log("덱에 병사 카드가 2장 이상 필요합니다.")
		return
	research_selected.clear()
	_show_research_choices()

func _show_research_choices() -> void:
	_clear(options_box)
	var panel := VBoxContainer.new()
	options_box.add_child(panel)
	panel.add_child(_label("덱에서 병사 카드 2장 선택 (%d/2)" % research_selected.size(), 16))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(450, 180)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for card in _research_candidates():
		var data: Dictionary = card_defs[card.name]
		var selected := research_selected.has(card.id)
		var label := "%s%s · 코스트 %d\n%s" % ["✓ " if selected else "", card.name, data.cost, _display_card_description(card.name, card)]
		list.add_child(_button(label, _select_research_card.bind(card.id)))
	if research_selected.size() == 2:
		panel.add_child(_button("선택한 두 장 합성 (70G)", _finish_research))
	panel.add_child(_button("취소", _cancel_research))

func _select_research_card(card_id: int) -> void:
	if phase != "이벤트" or current_event != "가능성 연구": return
	if research_selected.has(card_id): research_selected.erase(card_id)
	elif research_selected.size() < 2 and _research_candidates().any(func(card): return card.id == card_id): research_selected.append(card_id)
	_show_research_choices()

func _cancel_research() -> void:
	research_selected.clear()
	_clear(options_box)
	options_box.add_child(_button("병사 카드 2장 합성 (70G)", _start_research))
	options_box.add_child(_button("돌아가기", _choose_event.bind("leave")))

func _finish_research() -> void:
	if phase != "이벤트" or current_event != "가능성 연구" or gold < RESEARCH_PRICE or research_selected.size() != 2: return
	var materials: Array = _research_candidates().filter(func(card): return research_selected.has(card.id))
	if materials.size() != 2: return
	var a: Dictionary = card_defs[materials[0].name]
	var b: Dictionary = card_defs[materials[1].name]
	var name_value := "키메라 #%d" % next_card_id
	var result := {"type":"soldier", "cost":roundi((a.cost + b.cost) / 2.0), "hp":a.hp + b.hp + materials[0].get("hp_bonus", 0) + materials[1].get("hp_bonus", 0), "attack":a.attack + b.attack}
	for keyword in ["regen", "lifesteal", "poison", "bleed"]:
		var amount: int = a.get(keyword, 0) + b.get(keyword, 0)
		if amount > 0: result[keyword] = amount
	if a.get("versatile", false) or b.get("versatile", false): result["versatile"] = true
	if a.get("front_only", false) or b.get("front_only", false): result["front_only"] = true
	if a.get("blur", false) or b.get("blur", false): result["blur"] = true
	if a.get("area_attack", false) or b.get("area_attack", false): result["area_attack"] = true
	if a.get("death_discount", false) or b.get("death_discount", false): result["death_discount"] = true
	if a.get("charm", false) or b.get("charm", false): result["charm"] = true
	if a.get("revive", false) or b.get("revive", false): result["revive"] = true
	if a.get("rearm_adjacent", false) or b.get("rearm_adjacent", false): result["rearm_adjacent"] = true
	var attack_down: int = int(a.get("battle_start_attack_down", 0)) + int(b.get("battle_start_attack_down", 0))
	if attack_down > 0: result["battle_start_attack_down"] = attack_down
	var targets := [a.get("targeting", "front"), b.get("targeting", "front")]
	if "highest_attack" in targets: result["targeting"] = "highest_attack"
	elif "rear" in targets: result["targeting"] = "rear"
	var description := "HP %d · 공격 %d" % [result.hp, result.attack]
	if result.get("regen", 0) > 0: description += "\n#재생%d" % result.regen
	if result.get("lifesteal", 0) > 0: description += " #흡혈%d" % result.lifesteal
	if result.get("blur", false): description += " #흐릿함"
	if result.get("poison", 0) > 0: description += " #중독%d" % result.poison
	if result.get("bleed", 0) > 0: description += " #출혈%d" % result.bleed
	if result.get("front_only", false): description += " 선두 고정"
	if result.get("versatile", false): description += " #만능 · 방 이동 무료"
	if result.get("area_attack", false): description += "\n적 전체 공격"
	if result.get("targeting", "") == "highest_attack": description += "\n최고 공격력 적 공격"
	elif result.get("targeting", "") == "rear": description += "\n후열 적 공격"
	if result.get("death_discount", false): description += "\n직전 아군 전사당 비용 -1"
	if result.get("charm", false): description += "\n#매혹 · 공격한 적을 선두로 이동"
	if result.get("revive", false): description += "\n#부활 · 전사 후 다음 라운드 부활"
	if result.get("rearm_adjacent", false): description += "\n#재장전 · 생존 시 인접 함정 무료 재장전"
	if attack_down > 0: description += "\n방 전투 시작 시 적 전체 공격력 -%d" % attack_down
	result["description"] = description
	card_defs[name_value] = result
	card_icons[name_value] = card_icons["고블린"]
	sprite_icons[name_value] = sprite_icons["고블린"]
	for card in materials:
		deck.erase(card)
		hand.erase(card)
		draw_pile.erase(card)
		discard_pile.erase(card)
	gold -= RESEARCH_PRICE
	_add_card(name_value)
	research_selected.clear()
	_log("가능성 연구: %s + %s → %s · 70G" % [materials[0].name, materials[1].name, name_value])
	_clear(options_box)
	_next_round()

func _ritual_keyword_candidates(data: Dictionary) -> Array:
	var missing: Array = []
	for keyword in RITUAL_KEYWORDS:
		if not data.get(keyword, false if keyword == "blur" else 0): missing.append(keyword)
	if not missing.is_empty(): return missing
	return ["regen", "lifesteal", "poison", "bleed"]

func _apply_ritual(card_id: int) -> bool:
	var candidates := _research_candidates()
	var selected: Array = candidates.filter(func(card): return card.id == card_id)
	if selected.size() != 1:
		_log("덱에 강화할 병사 카드가 없습니다.")
		return false
	var card: Dictionary = selected[0]
	var old_name: String = card.name
	var data: Dictionary = card_defs[old_name].duplicate(true)
	var choices := _ritual_keyword_candidates(data)
	var keyword: String = choices[rng.randi_range(0, choices.size() - 1)]
	var amount: int = RITUAL_KEYWORDS[keyword]
	if keyword == "blur": data[keyword] = true
	else: data[keyword] = data.get(keyword, 0) + amount
	data["unique_group"] = data.get("unique_group", old_name)
	var new_name := "%s [강화 #%d]" % [old_name, card.id]
	var keyword_label: String = "#%s%s" % [KEYWORD_NAMES[keyword], str(amount) if keyword != "blur" else ""]
	data["description"] += "\n추가 " + keyword_label
	card_defs[new_name] = data
	if card_icons.has(old_name): card_icons[new_name] = card_icons[old_name]
	if sprite_icons.has(old_name): sprite_icons[new_name] = sprite_icons[old_name]
	card.name = new_name
	_log("강화 의식: %s 카드에 %s 부여" % [old_name, keyword_label])
	return true

func _show_dragon_choices() -> void:
	_clear(options_box)
	options_box.add_child(_label("용족이 거래를 제안합니다. 동족이 있다면 도와줄지도 모릅니다.", 15))
	options_box.add_child(_button("용인전사를 드래곤으로 교환", _start_card_event))
	options_box.add_child(_button("용족의 팬던트 획득 (50G)", _choose_event.bind("pendant")))
	options_box.add_child(_button("돌아가기", _choose_event.bind("leave")))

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
		_log("등장 가능한 시험 이벤트가 없어 다음 라운드로 진행합니다.")
		_next_round()
		return
	elif eligible.has(COUNT_EVENT) and event_stream.randi_range(0, 1) == 0:
		event_name = COUNT_EVENT
	else:
		eligible.erase(COUNT_EVENT)
		if eligible.is_empty():
			_log("등장 가능한 시험 이벤트가 없어 다음 라운드로 진행합니다.")
			_next_round()
			return
		event_name = _random_event(eligible, event_stream)
	seen_events.append(event_name)
	current_event = event_name
	event_index += 1
	_clear(options_box)
	if current_event in EARLY_EVENTS:
		_show_early_choices()
	elif current_event == WOUNDED_EVENT:
		options_box.add_child(_label("상처 입은 모험가가 진짜인지 골드로 시험합니다.", 15))
		options_box.add_child(_button("10G 미끼 · 50% 모험가 획득", _choose_event.bind("bait")))
		options_box.add_child(_button("처치하고 30G 획득", _choose_event.bind("kill")))
	elif current_event == DRAGON_EVENT:
		_show_dragon_choices()
	elif current_event == CHAOS_EVENT:
		options_box.add_child(_button("모든 카드 무작위 변환 · 혼돈의 가면 획득\n드로우할 때 기본 코스트 1~3", _choose_event.bind("chaos")))
		options_box.add_child(_button("그냥 간다", _choose_event.bind("leave")))
	elif current_event == EVOLUTION_EVENT:
		options_box.add_child(_button("두 라운드 코스트 -2\n이후 진정한 깨달음", _choose_event.bind("wisdom")))
		options_box.add_child(_button("두 라운드 코스트 -2\n이후 생존 본능", _choose_event.bind("instinct")))
		options_box.add_child(_button("진행하지 않는다", _choose_event.bind("leave")))
	elif current_event == MERCHANT_EVENT:
		_show_merchant_choices()
	elif current_event == COUNT_EVENT:
		for relic in ["증원", "응원", "염원"]:
			var option := _button(relic + {"증원":" · 카드 보상 2회", "응원":" · 병사 최대 체력 +10", "염원":" · 보스 라운드 코스트 +1"}[relic], _choose_event.bind(relic))
			option.disabled = _has_relic(relic)
			options_box.add_child(option)
		if ["증원", "응원", "염원"].all(func(relic): return _has_relic(relic)):
			options_box.add_child(_button("돌아가기", _choose_event.bind("leave")))
	elif current_event == VAMPIRE_EVENT:
		options_box.add_child(_button("녹티스 카드 영입 (30G · 임시)", _choose_event.bind("noctis")))
		options_box.add_child(_button("돌아가기", _choose_event.bind("leave")))
	else:
		match current_event:
			"가능성 연구": options_box.add_child(_button("병사 카드 2장 합성 (70G)", _start_research))
			"강화 의식": options_box.add_child(_button("병사 한 장 선택해 강화 (30G)", _choose_event.bind("ritual")))
			"넌 필요없어!!": options_box.add_child(_button("카드 한 장 제거", _start_card_event))
			"그냥 처음에 보여준거로 해주세요": options_box.add_child(_button("카드 한 장 무작위 변환", _start_card_event))
			MADNESS_EVENT: options_box.add_child(_button("광기의 집념 획득\n병사 체력 절반 · 줄어든 체력의 절반만큼 공격력 증가", _choose_event.bind("madness")))
		options_box.add_child(_button("돌아가기", _choose_event.bind("leave")))
	_log("%d라운드 대기 이벤트: %s · 선택지 하나를 고르세요." % [round_number + 1, event_name])
	_refresh()

func _show_early_choices() -> void:
	_clear(options_box)
	match current_event:
		"맞춤 준비": options_box.add_child(_button("덱의 카드 1장 · 다음 손패에 확보", _choose_event.bind("early_choose")))
		"덱 정리": options_box.add_child(_button("덱에서 카드 1장 제거", _choose_event.bind("early_remove")))
		"작전 회의": options_box.add_child(_button("다음 라운드 카드 2장 추가 드로우", _choose_event.bind("early_draw")))
		"긴급 보급": options_box.add_child(_button("카드 보상 1회 추가", _choose_event.bind("early_reward")))
	options_box.add_child(_button("골드 10 획득", _choose_event.bind("early_gold")))
	_refresh()

func _show_merchant_choices() -> void:
	_clear(options_box)
	options_box.add_child(_label("수상한 상인 · 반복 구매 가능", 15))
	options_box.add_child(_button("무작위 미보유 유물 (50G)", _choose_event.bind("buy_relic")))
	options_box.add_child(_button("무작위 카드 (30G)", _choose_event.bind("buy_card")))
	options_box.add_child(_button("충분히 산 것 같다", _choose_event.bind("leave")))

func _merchant_buy(choice: String) -> void:
	var price := 50 if choice == "buy_relic" else 30
	if gold < price:
		_log("골드가 부족합니다. %dG가 필요합니다." % price)
		return
	var stream := _seeded_rng("merchant_%s" % choice, (round_number + 1) * 1000 + merchant_purchase_count)
	if choice == "buy_relic":
		var candidates: Array = RELIC_POOL.filter(func(relic): return not _has_relic(relic))
		if candidates.is_empty():
			_log("구매 가능한 미보유 유물이 없습니다.")
			return
		var relic: String = candidates[stream.randi_range(0, candidates.size() - 1)]
		_gain_relic(relic)
	else:
		var cards := _sample_reward_cards(ROUND_CARD_POOL, 1, stream)
		if cards.is_empty():
			_log("구매 가능한 카드가 없습니다.")
			return
		_add_card(cards[0])
		_log("상인에게 카드 획득: " + cards[0])
	gold -= price
	merchant_purchase_count += 1
	if bonus_reward_remaining > 0:
		bonus_reward_return = "merchant"
		_show_card_reward()
		return
	_show_merchant_choices()
	_refresh()

func _choose_event(choice: String) -> void:
	if phase != "이벤트": return
	if current_event in EARLY_EVENTS:
		var allowed := {"맞춤 준비":"early_choose", "덱 정리":"early_remove", "작전 회의":"early_draw", "긴급 보급":"early_reward"}
		if choice != "early_gold" and choice != allowed[current_event]: return
		if choice in ["early_choose", "early_remove"]:
			_start_card_event()
			return
		if choice == "early_draw": next_bonus_draw += 2
		elif choice == "early_gold": gold += 10
		elif choice == "early_reward":
			bonus_reward_remaining = 1
			bonus_reward_return = "event"
			_show_card_reward()
			return
		_log("초반 보완 이벤트 선택: " + choice)
		_clear(options_box)
		_next_round()
		return
	if current_event == WOUNDED_EVENT and choice not in ["bait", "kill"]: return
	if current_event == DRAGON_EVENT and choice not in ["pendant", "leave"]: return
	if current_event == VAMPIRE_EVENT and choice not in ["noctis", "leave"]: return
	if current_event == CHAOS_EVENT and choice not in ["chaos", "leave"]: return
	if current_event == EVOLUTION_EVENT and choice not in ["wisdom", "instinct", "leave"]: return
	if current_event == MERCHANT_EVENT and choice not in ["buy_relic", "buy_card", "leave"]: return
	if current_event == COUNT_EVENT and choice not in ["증원", "응원", "염원", "leave"]: return
	if current_event == COUNT_EVENT and choice == "leave" and not ["증원", "응원", "염원"].all(func(relic): return _has_relic(relic)): return
	if current_event == COUNT_EVENT and choice != "leave" and _has_relic(choice): return
	if current_event not in [VAMPIRE_EVENT, WOUNDED_EVENT, DRAGON_EVENT, CHAOS_EVENT, EVOLUTION_EVENT, MERCHANT_EVENT, COUNT_EVENT]:
		var allowed := {"강화 의식":"ritual", MADNESS_EVENT:"madness"}
		if choice != "leave" and choice != allowed.get(current_event, ""): return
	if choice == "bait" and gold < BAIT_PRICE:
		_log("골드가 부족합니다. 미끼에는 10G가 필요합니다.")
		return
	if choice == "pendant" and gold < 50:
		_log("골드가 부족합니다. 용족의 팬던트에는 50G가 필요합니다.")
		return
	if choice == "pendant" and dragon_pendant:
		_log("이미 용족의 팬던트를 보유하고 있습니다.")
		return
	if choice == "wisdom" and wisdom_relic:
		_log("이미 진정한 깨달음을 보유하고 있습니다. 다른 선택지를 고르세요.")
		return
	if choice == "noctis" and gold < NOCTIS_PRICE:
		_log("골드가 부족합니다. 돌아가기를 선택하세요.")
		return
	if choice == "ritual":
		_start_card_event()
		return
	if choice in ["buy_relic", "buy_card"]:
		_merchant_buy(choice)
		return
	match choice:
		"noctis":
			gold -= NOCTIS_PRICE
			_add_card("녹티스")
		"madness": _gain_madness_relic()
		"증원", "응원", "염원": _gain_relic(choice)
		"chaos":
			var candidates := _card_transform_candidates("").filter(func(name_value): return card_defs[name_value].get("unique_group", name_value) != "녹티스")
			if candidates.is_empty():
				_log("변환할 수 있는 카드가 없습니다.")
				return
			var transform_rng := _seeded_rng("chaos_transform", round_number + 1)
			for card in deck:
				card.name = candidates[transform_rng.randi_range(0, candidates.size() - 1)]
				card.erase("chaos_cost")
			chaos_mask = true
			_log("모든 카드 변환 · 유물 획득: 혼돈의 가면")
		"bait":
			gold -= BAIT_PRICE
			if _seeded_rng("wounded_outcome", round_number + 1).randi_range(0, 1) == 0:
				_add_card("모험가")
				_log("상처입은 모험가: 시험 성공 · 모험가 카드 획득")
			else: _log("상처입은 모험가: 시험 실패 · 10G 소모")
		"kill": gold += 30
		"pendant":
			gold -= 50
			_gain_relic("용족의 팬던트")
		"wisdom", "instinct":
			evolution_rounds_remaining = 2
			evolution_reward = choice
	_log("이벤트 선택: " + {"noctis":"녹티스 카드 획득", "ritual":"강화 의식", "madness":"광기의 집념 획득", "chaos":"모든 카드 변환 · 혼돈의 가면 획득", "bait":"10G 미끼 사용", "kill":"30G 획득", "pendant":"용족의 팬던트 획득", "wisdom":"진정한 깨달음 시련", "instinct":"생존 본능 시련", "증원":"증원 획득", "응원":"응원 획득", "염원":"염원 획득", "leave":"돌아가기"}[choice])
	_clear(options_box)
	if bonus_reward_remaining > 0:
		bonus_reward_return = "event"
		_show_card_reward()
		return
	_next_round()

func _next_round() -> void:
	round_number += 1
	_prepare_round()
	_log("%d라운드 준비. 발동한 #소모성 함정은 골드로 재장전하세요." % round_number)

func _finish(won: bool) -> void:
	if not won:
		previous_parties = parties.duplicate(true)
		previous_round = round_number
		selected_previous_party = clampi(selected_party, 0, maxi(0, previous_parties.size() - 1))
		showing_previous = not previous_parties.is_empty()
	phase = "클리어" if won else "패배"
	var score: int = played_rounds * 100 + damage_total + gold * 2 + cards_used * 5
	_log("%s · 점수 %d | 클리어 %d라운드 · 피해 %d · 골드 %d · 사용 카드 %d" % [phase, score, played_rounds, damage_total, gold, cards_used])
	var record := {"result":phase, "score":score, "rounds":played_rounds, "damage":damage_total, "gold":gold, "cards":cards_used, "time":Time.get_datetime_string_from_system()}
	var records := []
	if FileAccess.file_exists(record_path):
		var file := FileAccess.open(record_path, FileAccess.READ)
		if file:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Array: records = parsed
	records.append(record)
	var out := FileAccess.open(record_path, FileAccess.WRITE)
	if out:
		out.store_string(JSON.stringify(records, "\t"))
		_log("플레이 기록 저장 완료 (%d회)" % records.size())
	else:
		_log("플레이 기록 저장 실패")
	_refresh()
