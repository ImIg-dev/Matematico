extends Control
var board : Array = []
var second_board : Array = []
@onready var board_grid: GridContainer = $MarginContainer/VBoxContainer/Board/GridContainer
@onready var second_board_grid: GridContainer = $MarginContainer/VBoxContainer/Board2/GridContainer
@onready var tween_rect: ColorRect = $TweenRect
const board_size := 5 #THIS SHOULD BE 5!
const max_number := 13 #THIS SHOULD BE 13!
var no_of_number_sets := 4 #THIS SHOULD BE 4!
@export var number_sequence : Array[int] = []
@onready var timer: Timer = $Timer
@onready var mode: Label = $MarginContainer/VBoxContainer/HUD2/CenterContainer/VBoxContainer/Label2
@onready var seed_display: Label = $MarginContainer/VBoxContainer/HUD2/CenterContainer/VBoxContainer/Label
@onready var seed_selection: ColorRect = $SeedSelection
@onready var final_score: ColorRect = $FinalScore
@onready var personal_best: Label = $FinalScore/CenterContainer/VBoxContainer/MarginContainer2/MarginContainer/Label2
@onready var previous_runs: ColorRect = $SeedSelection/PreviousRuns
@onready var global_run_list: RichTextLabel = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/RichTextLabel2
@onready var personal_run_list: RichTextLabel = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/RichTextLabel
@onready var search_by_seed: LineEdit = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/SearchBySeed
@onready var ongoing_runs: MarginContainer = $SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/OngoingRuns
@onready var receiver_timer: Timer = $ReceiverClient
var round_no : int = 0
var turn : int = 0
var round_greek : String = "I"
var board_cell := preload("res://scenes/board_cell.tscn")
@export var custom_seed : int
var board_points : int = 0
var second_board_points : int = 0
var points : int = 0
var waiting : bool = 0
var second_board_opened : bool = 0
var old_text := ""
var comp_old_text := ""
var results_old_text := ""
var pointsI : int = 0
var pointsII : int = 0
var pointsIIIa : int = 0
var pointsIIIb : int = 0
var old_second_board : bool = 0
var tried : bool = 0
var leaderboard
var input
var competition : bool = 0
var comp_code : String = "0"
var hosting : bool = 0
var host_code : String = "0"
var ami_joinable : bool = 0
var host
var finished : bool = 0
var input_number : String = ""
var turned : bool = false
var overturned : bool = false

func _ready() -> void:
	$Disqualifier.visible = 0
	Saves.load_data()
	seed_selection.visible = 1
	final_score.visible = 0
	timer.stop()
	previous_runs.visible = 0
	tween_rect.visible = 1
	tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	$SeedSelection/NewRunSeed.visible = 0
	$SeedSelection/Competition.visible = 0
	$Host.visible = 0
	ongoing_runs.visible = 1; $SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/HSeparator3.visible = 1
	if Saves.ongoing_runs == []: ongoing_runs.visible = 0; $SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/HSeparator3.visible = 0
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 0
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Username/VBoxContainer/UsernameInputField.text = Saves.username
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0
	
func _process(_delta: float) -> void:
	if Saves.ongoing_runs != [] and seed_selection.visible:
		var rounds_greek_temporary : String = "I"
		match Saves.ongoing_runs[11]:
			1:
				rounds_greek_temporary = "I"
			2:
				rounds_greek_temporary = "II"
			3:
				rounds_greek_temporary = "III"
			_:
				rounds_greek_temporary = "I"
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/OngoingRuns/Run1/CenterContainer/info.text = "%s | %s | %s/%s" % [Saves.ongoing_runs[0], Saves.ongoing_runs[7], rounds_greek_temporary, Saves.ongoing_runs[10]]
	$SeedSelection/Parallax2D/Sprite2D.global_position.y = get_viewport_rect().size.y-34.5
	$SeedSelection/PreviousRuns/Parallax2D2/Sprite2D.global_position.y = get_viewport_rect().size.y-34.5
	$FinalScore/CenterContainer/Parallax2D2/Sprite2D.global_position.y = get_viewport_rect().size.y-34.5
	$SeedSelection/NewRunSeed/Parallax2D/Sprite2D.global_position.y = get_viewport_rect().size.y-34.5
	$SeedSelection/Competition/Parallax2D/Sprite2D.global_position.y = get_viewport_rect().size.y-34.5
	$Host/Parallax2D/Sprite2D.global_position.y = get_viewport_rect().size.y-34.5
	$SeedSelection/Sprite2D2.global_position.y = get_viewport_rect().size.y-69-26
	$SeedSelection/PreviousRuns/Sprite2D3.global_position.y = get_viewport_rect().size.y-69-26
	$SeedSelection/NewRunSeed/Sprite2D2.global_position.y = get_viewport_rect().size.y-69-26
	$FinalScore/CenterContainer/Sprite2D3.global_position.y = get_viewport_rect().size.y-69-26
	$SeedSelection/Competition/Sprite2D2.global_position.y = get_viewport_rect().size.y-69-26
	$Host/Sprite2D2.global_position.y = get_viewport_rect().size.y-69-26
	if tried:
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 1
	else:
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 0
	if not Saves.timed_moves:
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel.visible = 1
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel2.visible = 0
	else:
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel.visible = 0
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel2.visible = 1
	seed_display.text = "seed: %s" % custom_seed
	if round_no == 1:
		mode.text = "I: MAXIMUM"
		$MarginContainer/VBoxContainer/Board.visible = 1
		$MarginContainer/VBoxContainer/Board2.visible = 0
	elif round_no == 2:
		mode.text = "II: MINIMUM"
		$MarginContainer/VBoxContainer/Board.visible = 1
		$MarginContainer/VBoxContainer/Board2.visible = 0
	elif round_no == 3 and not second_board_opened:
		mode.text = "IIIa: MAXIMUM"
	elif round_no == 3 and second_board_opened:
		mode.text = "IIIb: MINIMUM"
	if not seed_selection.visible and turn <= board_size*board_size+1:
		if not competition:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.text = str(number_sequence[turn-2])
		else:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.text = str(input_number)
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/RoundTurn.text = "%s\n%s/%s" % [round_greek, turn, board_size*board_size]
		if round_no == 1:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = "%s+%s" % [points, board_points]
		elif round_no == 2:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = "%s-2*%s" % [points, board_points]
		elif round_no == 3:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = "%s+%s-2*%s" % [points, board_points, second_board_points]
	if turn == board_size*board_size+1:
		turn += 1
		round_over()
	if Input.is_anything_pressed() and waiting:
		new_round()
	if previous_runs.visible:
		personal_run_list.text = ""
		personal_run_list.visible = 1; $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/Label.visible = 1
		global_run_list.visible = 1; $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/Label2.visible = 1
		global_run_list.text = ""
		if search_by_seed.text != "":
			global_run_list.visible = 1; $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/Label2.visible = 1
			for i in leaderboard.entries:
				if i.get_prop("run_seed", "") == search_by_seed.text:
					var player_name = i.player_alias.display_name if i.player_alias.service == "username" else "Unknown"
					global_run_list.text += "[font=res://assets/fonts/Anonymous_Pro_B.ttf]%s | %s | %s[/font]\n" % [player_name, int(i.get_prop("run_seed", "")), int(i.score)]
			for i in Saves.seeds.size():
				if Saves.seeds[i] == int(search_by_seed.text):
					personal_run_list.text = "[font=res://assets/fonts/Anonymous_Pro_B.ttf]%s[/font]|%s|%s|%s|%s|[font=res://assets/fonts/Anonymous_Pro_B.ttf]%s[/font]\n" % [Saves.seeds[i], Saves.points_I[i], -2*Saves.points_II[i], Saves.points_IIIa[i], -2*Saves.points_IIIb[i], Saves.points[i]] + personal_run_list.text
			if global_run_list.text == "": global_run_list.visible = 0; $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/Label2.visible = 0
			if personal_run_list.text == "": personal_run_list.text = "[font_size=25]No records of you playing with this seed.[/font_size]"
		else:
			for i in leaderboard.entries:
				var player_name = i.player_alias.display_name if i.player_alias.service == "username" else "Unknown"
				global_run_list.text += "[font=res://assets/fonts/Anonymous_Pro_B.ttf]%s | %s | %s[/font]\n" % [player_name, int(i.get_prop("run_seed", "")), int(i.score)]
			if global_run_list.text == "": global_run_list.visible = 0; $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/Label2.visible = 0
			for i in Saves.seeds.size():
				personal_run_list.text = "[font=res://assets/fonts/Anonymous_Pro_B.ttf]%s[/font]|%s|%s|%s|%s|[font=res://assets/fonts/Anonymous_Pro_B.ttf]%s[/font]\n" % [Saves.seeds[i], Saves.points_I[i], -2*Saves.points_II[i], Saves.points_IIIa[i], -2*Saves.points_IIIb[i], Saves.points[i]] + personal_run_list.text
		if personal_run_list.text == "":
			personal_run_list.visible = 0; $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/VBoxContainer/Label.visible = 0
	if not old_second_board and second_board_opened:
		$MarginContainer/VBoxContainer/Board.visible = 0
		$MarginContainer/VBoxContainer/Board2.visible = 1
	elif old_second_board and not second_board_opened:
		$MarginContainer/VBoxContainer/Board.visible = 1
		$MarginContainer/VBoxContainer/Board2.visible = 0
	old_second_board = second_board_opened

func generate_numbers() -> void:
	board = []
	second_board = []
	number_sequence = []
	var amplifier : int = (round_no)*10000
	while 1==1:
		if no_of_number_sets*13 >= board_size*board_size:
			break
		no_of_number_sets += 1
	var number_usage : Array[int] = []
	var overuse_index : int = 1
	for i in max_number:
		number_usage.append(0)
	for i in board_size*board_size:
		seed(custom_seed+i+amplifier)
		board.append(0)
		second_board.append(0)
		while 1==1:
			var rand_no := randi_range(1, max_number)
			if number_usage[rand_no-1] < no_of_number_sets:
				number_usage[rand_no-1] += 1
				number_sequence.append(rand_no)
				break
			seed(custom_seed+(board_size*board_size)+overuse_index+amplifier)
			overuse_index += 1
	if not hosting:
		start_round()

func start_round() -> void:
	if Saves.timed_moves:
		timer.start(15)
	board_points = 0
	if not competition:
		turn = 1
		round_no += 1
	if round_no <= 1:
		round_greek = "I"
	elif round_no == 2:
		round_greek = "II"
	elif round_no >= 3:
		round_greek = "III"
	if round_no == 3:
		second_board = board.duplicate(true)
	for i in board_grid.get_child_count():
		board_grid.get_child(i).queue_free()
	for i in second_board_grid.get_child_count():
		second_board_grid.get_child(i).queue_free()
	board_grid.columns = board_size
	second_board_grid.columns = board_size
	for i in board_size*board_size:
		var new_cell = board_cell.instantiate()
		board_grid.add_child(new_cell)
		new_cell.name = "Cell " + str(i+1)
		new_cell.board_position = i
	for i in board_size*board_size:
		var new_cell = board_cell.instantiate()
		second_board_grid.add_child(new_cell)
		new_cell.name = "Cell" + str(i+1)
		new_cell.board_position = i
		
func count_points() -> void:
	board_points = 0
	var numbers_to_count : Array[int] = []
	var pairs : int = 0
	var threes : int = 0
	var heatmap : Array[int] = []
	var nos_in_row : int = 0
	for i in board_size+board_size+2:
		pairs = 0; threes = 0; heatmap = []; numbers_to_count = []; nos_in_row = 0
		if i < board_size: #ROWS
			for j in board_size:
				numbers_to_count.append(board[(i*5)+j])
		elif i < 2*board_size: #COLUMNS
			for j in board_size:
				numbers_to_count.append(board[(i-board_size)+j*5])
		elif i == 2*board_size: #TOP-LEFT DIAGONAL
			for j in board_size:
				numbers_to_count.append(board[j*6])
		else: #TOP-RIGHT DIAGONAL
			for j in board_size:
				numbers_to_count.append(board[4+j*4])
		for j in max_number+1:
			heatmap.append(0)
		for cell in numbers_to_count.size():
			heatmap[numbers_to_count[cell]] += 1
		for number in heatmap.size():
			if number == 0:
				nos_in_row = 0
				continue
			if heatmap[number] > 0:
				nos_in_row += 1
			elif nos_in_row == 3:
				board_points += 1
				nos_in_row = 0
			elif nos_in_row == 4:
				board_points += 3
				nos_in_row = 0
			elif nos_in_row >= 5:
				board_points += 6
				nos_in_row = 0
			else:
				nos_in_row = 0
			if heatmap[number] == 2:
				pairs += 1
			if heatmap[number] == 3:
				threes += 1
			if heatmap[number] >= 4:
				board_points += 5
		if pairs == 1 and threes == 1:
			board_points += 4
		elif threes == 1:
			board_points += 2
		elif pairs == 2:
			board_points += 3
		elif pairs == 1:
			board_points += 1
		if nos_in_row == 3:
			board_points += 1
		elif nos_in_row == 4:
			board_points += 3
		elif nos_in_row >= 5:
			board_points += 6

func count_points_second() -> void:
	second_board_points = 0
	var numbers_to_count : Array[int] = []
	var pairs : int = 0
	var threes : int = 0
	var heatmap : Array[int] = []
	var nos_in_row : int = 0
	for i in board_size+board_size+2:
		pairs = 0; threes = 0; heatmap = []; numbers_to_count = []; nos_in_row = 0
		if i < board_size: #ROWS
			for j in board_size:
				numbers_to_count.append(second_board[(i*5)+j])
		elif i < 2*board_size: #COLUMNS
			for j in board_size:
				numbers_to_count.append(second_board[(i-board_size)+j*5])
		elif i == 2*board_size: #TOP-LEFT DIAGONAL
			for j in board_size:
				numbers_to_count.append(second_board[j*6])
		else: #TOP-RIGHT DIAGONAL
			for j in board_size:
				numbers_to_count.append(second_board[4+j*4])
		for j in max_number+1:
			heatmap.append(0)
		for cell in numbers_to_count.size():
			heatmap[numbers_to_count[cell]] += 1
		for number in heatmap.size():
			if number == 0:
				nos_in_row = 0
				continue
			if heatmap[number] > 0:
				nos_in_row += 1
			elif nos_in_row == 3:
				second_board_points += 1
				nos_in_row = 0
			elif nos_in_row == 4:
				second_board_points += 3
				nos_in_row = 0
			elif nos_in_row >= 5:
				second_board_points += 6
				nos_in_row = 0
			else:
				nos_in_row = 0
			if heatmap[number] == 2:
				pairs += 1
			if heatmap[number] == 3:
				threes += 1
			if heatmap[number] >= 4:
				second_board_points += 5
		if pairs == 1 and threes == 1:
			second_board_points += 4
		elif threes == 1:
			second_board_points += 2
		elif pairs == 2:
			second_board_points += 3
		elif pairs == 1:
			second_board_points += 1
		if nos_in_row == 3:
			second_board_points += 1
		elif nos_in_row == 4:
			second_board_points += 3
		elif nos_in_row >= 5:
			second_board_points += 6

func round_over() -> void:
	if hosting:
		return
	count_points()
	if round_no == 1:
		points += board_points
		pointsI = board_points
		if not competition:
			waiting = 1
			Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting]
	elif round_no == 2:
		points -= 2*board_points
		pointsII = board_points
		if not competition:
			waiting = 1
			Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting]
	else:
		points += board_points
		pointsIIIa = board_points
		points -= 2*second_board_points
		pointsIIIb = second_board_points
		final_score.visible = 1
		$FinalScore/CenterContainer/VBoxContainer/MarginContainer/VBoxContainer/Label.text = str(points)
		$FinalScore/CenterContainer/VBoxContainer/MarginContainer/VBoxContainer/RichTextLabel.text = "seed: %s" % custom_seed
		if Saves.best_scores.keys().has(custom_seed):
			if Saves.best_scores[custom_seed] > points:
				personal_best.text = "Your personal best on this seed is: %s" % Saves.best_scores[custom_seed]
			else:
				Saves.best_scores[custom_seed] = points
				personal_best.text = "This is your personal best on this seed!"
		else:
			Saves.best_scores[custom_seed] = points
			personal_best.text = "This is your personal best on this seed!"
		Saves.seeds.append(custom_seed)
		Saves.points.append(points)
		Saves.points_I.append(pointsI)
		Saves.points_II.append(pointsII)
		Saves.points_IIIa.append(pointsIIIa)
		Saves.points_IIIb.append(pointsIIIb)
		Saves.ongoing_runs = []
		Saves.save_data()
		if Saves.username == "":
			await Talo.players.identify("unknown", Talo.players.generate_identifier())
		else:
			await Talo.players.identify("username", Saves.username)
		Talo.leaderboards.add_entry("main", points, {run_seed = custom_seed, run_comp_code = str(comp_code), technical = false, name = Saves.username})
	$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.text = str(points)
	if round_no == 2:
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = str(-2*board_points)
	else:
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = str(board_points)
	$MarginContainer/VBoxContainer/HUD/HBoxContainer/RoundTurn.text = str(round_greek)

func new_round() -> void:
	if not competition:
		Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting]
	waiting = 0
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	await tween.finished
	generate_numbers()
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func _on_submit_pressed() -> void:
	tried = false
	$SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/SeedInputField/Label.text = ""
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 0
	custom_seed = int($SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/SeedInputField.text)
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	await tween.finished
	seed_selection.visible = 0
	generate_numbers()
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func _on_seed_input_field_text_changed(new_text: String) -> void:
	if not new_text.is_valid_int() and not new_text == "":
		$SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/SeedInputField.text = old_text
		$SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/SeedInputField/Label.text = "SEEDS CONSIST OF NUMBERS ONLY!"
	else:
		old_text = new_text
		$SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/SeedInputField/Label.text = ""

func _on_random_pressed() -> void:
	tried = false
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 0
	custom_seed = randi_range(0, 99999)
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	await tween.finished
	seed_selection.visible = 0
	generate_numbers()
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func _on_timed_moves_button_up() -> void:
	if Saves.timed_moves:
		Saves.timed_moves = 0
		$SeedSelection/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel.visible = 1
		$SeedSelection/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel2.visible = 0
	else:
		Saves.timed_moves = 1
		$SeedSelection/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel.visible = 0
		$SeedSelection/MarginContainer/VBoxContainer/TimedMoves/HBoxContainer/Panel2.visible = 1
	Saves.save_data()

func _on_timer_timeout() -> void:
	timer.stop()

func _on_button_2_button_up() -> void:
	get_tree().reload_current_scene()

func _on_button_button_up() -> void:
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 1
	if Saves.username == "":
		await Talo.players.identify("unknown", Talo.players.generate_identifier())
	else:
		await Talo.players.identify("username", Saves.username)
	var options = Talo.leaderboards.GetEntriesOptions.new()
	options.prop_key = "technical"
	options.prop_value = "false"
	leaderboard = await Talo.leaderboards.get_entries("main", options)
	previous_runs.visible = 1
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 0

func _on_back_to_menu_button_up() -> void:
	previous_runs.visible = 0
	$SeedSelection/NewRunSeed.visible = 0
	$SeedSelection/Competition.visible = 0

func _on_username_input_field_text_changed(new_text: String) -> void:
	Saves.username = new_text
	Saves.save_data()

func _on_run_1_button_up() -> void:
	custom_seed = Saves.ongoing_runs[0]
	round_no = Saves.ongoing_runs[11]-1
	tried = false
	$SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/SeedInputField/Label.text = ""
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 0
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	await tween.finished
	seed_selection.visible = 0
	generate_numbers()
	board = Saves.ongoing_runs[1]
	second_board = Saves.ongoing_runs[2]
	pointsI = Saves.ongoing_runs[3]
	pointsII = Saves.ongoing_runs[4]
	pointsIIIa = Saves.ongoing_runs[5]
	pointsIIIb = Saves.ongoing_runs[6]
	points = Saves.ongoing_runs[7]
	board_points = Saves.ongoing_runs[8]
	second_board_points = Saves.ongoing_runs[9]
	turn = Saves.ongoing_runs[10]
	second_board_opened = Saves.ongoing_runs[12]
	waiting = Saves.ongoing_runs[13]
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	for cell in board_grid.get_children():
		cell.write_number(false)
	for cell in second_board_grid.get_children():
		cell.write_number(true)
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func cell_pressed(board_position : int) -> void:
	if not second_board_opened:
		if not competition:
			board[board_position] = number_sequence[turn-2]
			board_grid.get_child(board_position).write_number_definite(number_sequence[turn-2])
		else:
			board[board_position] = int(input_number)
			board_grid.get_child(board_position).write_number_definite(int(input_number))
		count_points()
		if round_no == 3:
			second_board_opened = 1
		else:
			if not competition:
				turn += 1
			else:
				input_number = "X"
	else:
		if not competition:
			second_board_grid.get_child(board_position).write_number_definite(number_sequence[turn-2])
			second_board[board_position] = number_sequence[turn-2]
			turn += 1
		else:
			second_board_grid.get_child(board_position).write_number_definite(int(input_number))
			second_board[board_position] = int(input_number)
			input_number = "X"
		count_points_second()
		second_board_opened = 0
	if Saves.timed_moves:
		timer.start(15)
	if not competition:
		Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting]
	Saves.save_data()

func _on_new_run_button_up() -> void:
	if not tried and Saves.ongoing_runs != []:
		tried = true
		return
	$SeedSelection/NewRunSeed.visible = 1


func _on_button_competition_button_up() -> void:
	$SeedSelection/Competition.visible = 1
	$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField/Label.text = ""

func _on_comp_input_field_text_changed(new_text: String) -> void:
	if not new_text.is_valid_int() and not new_text == "":
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField.text = comp_old_text
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField/Label.text = "THE CODE CONSISTS OF NUMBERS ONLY!"
	else:
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField/Label.text = ""
		comp_old_text = new_text

func _on_join_button_up() -> void:
	if Saves.username == "":
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField/Label.text = "SET YOUR USERNAME FIRST"
		return
	Talo.players.identify("client_tool", Talo.players.generate_identifier())
	var options = Talo.leaderboards.GetEntriesOptions.new()
	options.prop_key = "hosting"
	options.prop_value = "true"
	leaderboard = await Talo.leaderboards.get_entries("competition", options)
	var joinable : bool = true
	var exists : bool = false
	for score in leaderboard.entries:
		if score.get_prop("competition", "") == str($SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField.text):
			exists = true
			if score.score != 0:
				joinable = false
			elif joinable:
				custom_seed = int(score.get_prop("seed", ""))
				comp_code = str(score.get_prop("competition", ""))
				host = score.player_alias.id
			break
	if not exists:
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField/Label.text = "No competition uses this code"
		return
	if not joinable:
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/CompInputField/Label.text = "You can't join this competition"
		return
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	await tween.finished
	seed_selection.visible = 0
	generate_numbers()
	competition = true
	$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.text = "X"
	$MarginContainer/VBoxContainer/HUD/HBoxContainer/RoundTurn.text = "0\n0"
	$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = "0"
	input_number = "X"
	await Talo.leaderboards.add_entry("competition", 0, {seed = custom_seed, competition = comp_code, number = 0, hosting = false, name = Saves.username})
	receiver_timer.start(0.1)
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func _on_host_button_up() -> void:
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.disabled = 0
	$Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text = ""
	$Host/ScrollContainer/MarginContainer/VBoxContainer/Results.visible = 1
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HSeparator3.visible = 1
	$Host/ScrollContainer/MarginContainer/VBoxContainer/Results.custom_minimum_size.y = 261.0
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/code.visible = 1
	await Talo.players.identify("host_tool", Talo.players.generate_identifier())
	host_code = "0"
	var indexed : String = "999"
	var highest_index : String = "1"
	host_code = str(randi_range(0, 99999))
	var current_page : int = 0
	var options = Talo.leaderboards.GetEntriesOptions.new()
	var done : bool = 0
	options.prop_key = "seed"
	options.prop_value = host_code
	while !done:
		options.page = current_page
		leaderboard = await Talo.leaderboards.get_entries("main", options)
		for score in leaderboard.entries:
			if score.get_prop("competition", "") == "0":
				continue
			indexed = "999"
			var resolved : bool = false
			while !resolved:
				if int(indexed) < 10:
					indexed = "00"+indexed
				elif int(indexed) < 100:
					indexed = "0"+indexed
				if int(score.get_prop("competition", "")) != int(indexed+host_code):
					indexed = str(int(indexed)-1)
				else:
					indexed = str(int(indexed)+1)
					resolved = true
				if int(indexed) <= 0:
					indexed = str(int(indexed)+1)
					resolved = true
			highest_index = indexed if int(indexed) > int(highest_index) else highest_index
		if leaderboard.is_last_page:
			done = true
		else:
			current_page += 1
	if int(highest_index) < 10:
		highest_index = "00"+highest_index
	elif int(indexed) < 100:
		highest_index = "0"+highest_index
	custom_seed = int(host_code)
	host_code = highest_index+host_code
	await Talo.leaderboards.add_entry("competition", 0, {seed = custom_seed, competition = host_code, number = 0, hosting = true, name = Saves.username})
	hosting = 1
	round_no = 0
	generate_numbers()
	seed_selection.visible = 0
	$Host.visible = 1
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/number.text = "X"
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/round.text = "0"
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/turn.text = "0"
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.text = "start"
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/code.text = "CODE: "+host_code
	turn = 0
	round_no += 1
	ami_joinable = 1
	finished = 0
	refresh_leaderboard()
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func _on_next_button_up() -> void:
	ami_joinable = 0
	if turn > 26:
		if round_no == 3:
			$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer.visible = 0
			$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.disabled = 0
			finished = 1
			$Host/ScrollContainer/MarginContainer/VBoxContainer/Results.visible = 1
			$Host/ScrollContainer/MarginContainer/VBoxContainer/Results.custom_minimum_size.y = 631.0
			refresh_leaderboard()
			return
		generate_numbers()
		turn = 0
		round_no += 1
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HSeparator3.visible = 0
	$Host/ScrollContainer/MarginContainer/VBoxContainer/Results.custom_minimum_size.y = 321.0
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/code.visible = 0
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.disabled = 1
	if turn == 25:
		turn += 1
		$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/number.text = "X"
		$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/turn.text = ""
		if not round_no >= 3:
			$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.text = "start next round"
		else:
			$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.text = "show results"
		$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.disabled = 0
		await Talo.leaderboards.add_entry("competition", turn+((round_no-1)*27), {seed = custom_seed, competition = host_code, number = 0, hosting = true})
		return
	turn += 1
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.text = "next number"
	if round_no <= 1:
		round_greek = "I"
	elif round_no == 2:
		round_greek = "II"
	elif round_no >= 3:
		round_greek = "III"
	if turn == 25:
		$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.text = "end round"
	var number : int = number_sequence[turn-2]
	await Talo.leaderboards.add_entry("competition", turn+((round_no-1)*27), {seed = custom_seed, competition = host_code, number = number, hosting = true})
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/number.text = str(number)
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/round.text = round_greek
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/Panel/HBoxContainer/turn.text = str(turn)
	$Host/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/next.disabled = 0
	refresh_leaderboard()

func _on_back_to_menu_host_button_up() -> void:
	if not tried:
		tried = 1
		return
	tried = 0
	previous_runs.visible = 0
	$SeedSelection/NewRunSeed.visible = 0
	$SeedSelection/Competition.visible = 0
	hosting = 0
	host_code = "0"
	$Host.visible = 0
	seed_selection.visible = 1

func refresh_leaderboard() -> void:
	if not finished:
		var no_of_players : int = 0
		if not ami_joinable:
			$Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text = ""
			$Host/ScrollContainer/MarginContainer/VBoxContainer/Results.visible = 0
			return
		else:
			$Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text = ""
			var options = Talo.leaderboards.GetEntriesOptions.new()
			options.prop_key = "competition"
			options.prop_value = host_code
			leaderboard = await Talo.leaderboards.get_entries("competition", options)
			for score in leaderboard.entries:
				if score.get_prop("hosting", "") == "true":
					continue
				$Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text = "%s\n" % score.get_prop("name", "") + $Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text
				no_of_players += 1
			$Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text = "[font=res://assets/fonts/Anonymous_Pro_B.ttf]%s PLAYERS[/font]\n" % no_of_players + $Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text
	else:
		$Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text = ""
		var options = Talo.leaderboards.GetEntriesOptions.new()
		options.prop_key = "run_comp_code"
		options.prop_value = host_code
		var comp_leaderboard = await Talo.leaderboards.get_entries("main", options)
		for score in comp_leaderboard.entries:
			$Host/ScrollContainer/MarginContainer/VBoxContainer/Results/results.text += "%s. %s | %s\n" % [score.position+1, score.get_prop("name", ""), int(score.score)]

func _on_refresh_button_up() -> void:
	refresh_leaderboard()

func _on_client_receiver_timeout() -> void:
	receiver_timer.stop()
	var options = Talo.leaderboards.GetEntriesOptions.new()
	options.alias_id = str(host)
	options.prop_key = "hosting"
	options.prop_value = "true"
	input = await Talo.leaderboards.get_entries("competition", options)
	if input == null:
		seed_selection.visible = 1
		return
	var index : int = 0
	if input.entries.size() > 1:
		var highest_entry : int = 0
		for entry in input.entries.size():
			if int(input.entries[entry].score) > highest_entry: highest_entry = int(input.entries[entry].score); index = entry
	print(input.entries[index].score)
	if turn != int(input.entries[index].score)%27:
		if int(input.entries[index].score)%27 <= 1:
			overturned = false
			turn = int(input.entries[index].score)%27
		if turn < 27 and not overturned:
			turn = int(input.entries[index].score)%27
			prints(input_number, input_number != "X")
			if not (input_number == "0" or input_number == "X" or input_number == ""):
				disqualify()
		else:
			overturned = true
		round_no = floor(input.entries[index].score/27)+1
		input_number = input.entries[index].get_prop("number", "") if input.entries[index].get_prop("number", "") != "0" else "X"
	if turn <= 1 and round_no != 1 and not turned:
		new_round()
		turned = 1
	elif turn >= 2:
		turned = 0
	receiver_timer.start(0.6)
	
func disqualify() -> void:
	$Disqualifier.visible = 1
	
