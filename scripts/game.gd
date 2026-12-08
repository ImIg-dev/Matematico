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
@onready var global_run_list: RichTextLabel = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/RichTextLabel2
@onready var search_by_seed: LineEdit = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/SearchBySeed
@onready var search_by_player: LineEdit = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer2/SearchByPlayer
@onready var search_by_comp: LineEdit = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer3/SearchByComp
@onready var ongoing_runs: MarginContainer = $SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/OngoingRuns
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
var host_old_text := ""
var time_old_text := ""
var pointsI : int = 0
var pointsII : int = 0
var pointsIIIa : int = 0
var pointsIIIb : int = 0
var boardI : Array = []
var boardII : Array = []
var boardIIIa : Array = []
var boardIIIb : Array = []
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
var timed_moves : int = 0
var time : int = 10
var detail_pointsI : int = 0
var detail_pointsII : int = 0
var detail_pointsIIIa : int = 0
var detail_pointsIIIb : int = 0
var detail_data : Dictionary
var board_no : int = 0 #USED IN DETAIL SCREEN

##TODO LIST
#EXACT
#DAILY
#MICROMATICO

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
	if $SeedSelection/NewRunSeed.visible:
		if $SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/VBoxContainer/HSlider.value != 0:
			$SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time.visible = 1
		else:
			$SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time.visible = 0
	if $SeedSelection/Competition.visible:
		if $SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/TimedMoves/VBoxContainer/HSlider.value != 0:
			$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/Time.visible = 1
		else:
			$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/Time.visible = 0
	if $SeedSelection/PreviousRuns/details.visible and detail_pointsI != 0:
		match board_no:
			0:
				$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/pointsRounds.text = "[b]| %s |[/b] %s | %s | %s |" % [detail_pointsI, -2*detail_pointsII, detail_pointsIIIa, -2*detail_pointsIIIb]
			1:
				$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/pointsRounds.text = "| %s [b]| %s |[/b] %s | %s |" % [detail_pointsI, -2*detail_pointsII, detail_pointsIIIa, -2*detail_pointsIIIb]
			2:
				$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/pointsRounds.text = "| %s | %s [b]| %s |[/b] %s |" % [detail_pointsI, -2*detail_pointsII, detail_pointsIIIa, -2*detail_pointsIIIb]
			3:
				$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/pointsRounds.text = "| %s | %s | %s [b]| %s |[/b]" % [detail_pointsI, -2*detail_pointsII, detail_pointsIIIa, -2*detail_pointsIIIb]
			_:
				$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/pointsRounds.text = "| %s | %s | %s | %s |" % [detail_pointsI, -2*detail_pointsII, detail_pointsIIIa, -2*detail_pointsIIIb]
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
	$SeedSelection/Sprite2D2.global_position.y = get_viewport_rect().size.y-69-26
	$SeedSelection/PreviousRuns/Sprite2D3.global_position.y = get_viewport_rect().size.y-69-26
	$SeedSelection/NewRunSeed/Sprite2D2.global_position.y = get_viewport_rect().size.y-69-26
	$FinalScore/CenterContainer/Sprite2D3.global_position.y = get_viewport_rect().size.y-69-26
	$SeedSelection/Competition/Sprite2D2.global_position.y = get_viewport_rect().size.y-69-26
	if tried:
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 1
	else:
		$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 0
	seed_display.text = "seed: %s" % custom_seed
	if round_no == 1:
		mode.text = "I: MAXIMUM"
		$MarginContainer/VBoxContainer/Board.visible = 1
		$MarginContainer/VBoxContainer/Board2.visible = 0
		$MarginContainer/VBoxContainer/HUD2/CenterContainer/VBoxContainer/Label2.label_settings.set_shadow_color(Color("1c4350"))
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.label_settings.set_shadow_color(Color("1c4350"))
	elif round_no == 2:
		mode.text = "II: MINIMUM"
		$MarginContainer/VBoxContainer/Board.visible = 1
		$MarginContainer/VBoxContainer/Board2.visible = 0
		$MarginContainer/VBoxContainer/HUD2/CenterContainer/VBoxContainer/Label2.label_settings.set_shadow_color(Color("d64949"))
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.label_settings.set_shadow_color(Color("d64949"))
	elif round_no == 3 and not second_board_opened:
		mode.text = "IIIa: MAXIMUM"
		$MarginContainer/VBoxContainer/HUD2/CenterContainer/VBoxContainer/Label2.label_settings.set_shadow_color(Color("1c4350"))
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.label_settings.set_shadow_color(Color("1c4350"))
	elif round_no == 3 and second_board_opened:
		mode.text = "IIIb: MINIMUM"
		$MarginContainer/VBoxContainer/HUD2/CenterContainer/VBoxContainer/Label2.label_settings.set_shadow_color(Color("d64949"))
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.label_settings.set_shadow_color(Color("d64949"))
	if not seed_selection.visible and turn <= board_size*board_size+1:
		if not timed_moves == 2:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.text = str(number_sequence[turn-2])
		else:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.text = str(input_number)
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/RoundTurn.text = "%s\n%s/%s" % [round_greek, turn, board_size*board_size]
		if round_no == 1:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = "I +%s" % [board_points]
		elif round_no == 2:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = "<- %s\nII -2*%s" % [points, board_points]
		elif round_no == 3:
			$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = "<- %s\na +%s\nb -2*%s" % [points, board_points, second_board_points]
	if timed_moves != 0:
		if round_no == 3 and timed_moves == 2:
			$MarginContainer/VBoxContainer/HUD/TimeLeftBar.max_value = time*2
		else:
			$MarginContainer/VBoxContainer/HUD/TimeLeftBar.max_value = time
		$MarginContainer/VBoxContainer/HUD/TimeLeftBar.visible = 1
		$MarginContainer/VBoxContainer/HUD/TimeLeftBar.value = $TimedMovesTimer.time_left
	else:
		$MarginContainer/VBoxContainer/HUD/TimeLeftBar.visible = 0
	if turn == board_size*board_size+1:
		$TimedMovesTimer.stop()
		turn += 1
		round_over()
	if Input.is_anything_pressed() and waiting:
		new_round()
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
	board_points = 0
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
		boardI = board.duplicate(true)
		waiting = 1
		if not competition:
			Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting, boardI, boardII, boardIIIa, boardIIIb, timed_moves, time]
	elif round_no == 2:
		points -= 2*board_points
		pointsII = board_points
		boardII = board.duplicate(true)
		waiting = 1
		if not competition:
			Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting, boardI, boardII, boardIIIa, boardIIIb, timed_moves, time]
	else:
		points += board_points
		pointsIIIa = board_points
		boardIIIa = board.duplicate(true)
		points -= 2*second_board_points
		pointsIIIb = second_board_points
		boardIIIb = second_board.duplicate(true)
		final_score.visible = 1
		$FinalScore/CenterContainer/VBoxContainer/MarginContainer/VBoxContainer/Label.text = str(points)
		$FinalScore/CenterContainer/VBoxContainer/MarginContainer/VBoxContainer/RichTextLabel.text = "seed: %s" % custom_seed
		if Saves.username == "":
			await Talo.players.identify("unknown", Talo.players.generate_identifier())
		else:
			await Talo.players.identify("username", Saves.username)
		var id = Talo.current_player.id
		var options = Talo.leaderboards.GetEntriesOptions.new()
		options.prop_key = "run_seed"
		options.prop_value = str(custom_seed)
		options.player_id = id
		leaderboard = await Talo.leaderboards.get_entries("main", options)
		if not leaderboard.entries.is_empty():
			if leaderboard.entries[0].score > points:
				personal_best.text = "Your personal best on this seed is: %s" % int(leaderboard.entries[0].score)
			else:
				personal_best.text = "This is your personal best on this seed!"
		else:
			personal_best.text = "This is your personal best on this seed!"
		Saves.ongoing_runs = []
		Saves.save_data()
		Talo.leaderboards.add_entry("main", points, {run_seed = custom_seed, run_comp_code = str(comp_code), technical = false, name = Saves.username, timed_moves = timed_moves, pointsI = pointsI, pointsII = pointsII, pointsIIIa = pointsIIIa, pointsIIIb = pointsIIIb, boardI = boardI, boardII = boardII, boardIIIa = boardIIIa, boardIIIb = boardIIIb, time = time})
	$MarginContainer/VBoxContainer/HUD/HBoxContainer/CurrentNumber.text = str(points)
	if round_no == 2:
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = str(-2*board_points)
	else:
		$MarginContainer/VBoxContainer/HUD/HBoxContainer/Points.text = str(board_points)
	$MarginContainer/VBoxContainer/HUD/HBoxContainer/RoundTurn.text = str(round_greek)

func new_round() -> void:
	waiting = 0
	if not competition:
		Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting, boardI, boardII, boardIIIa, boardIIIb, timed_moves, time]
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	await tween.finished
	generate_numbers()
	if round_no == 3 and timed_moves == 2:
		$TimedMovesTimer.start(time*2)
		input_number = str(number_sequence[turn-1])
	else:
		$TimedMovesTimer.start(time)
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func _on_submit_pressed() -> void:
	match $SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/VBoxContainer/HSlider.value:
		0:
			timed_moves = 0
		1:
			timed_moves = 1
		2:
			timed_moves = 2
		_:
			timed_moves = 0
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
	time = int($SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time/timeInput.text)
	if timed_moves != 0:
		if $SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time/timeInput.text != "":
			time = int($SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time/timeInput.text)
		else:
			time = 10
	if timed_moves != 0:
		$TimedMovesTimer.start(time)
	if timed_moves == 2:
		input_number = str(number_sequence[turn-2])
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
	match $SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/VBoxContainer/HSlider.value:
		0.0:
			timed_moves = 0
		1.0:
			timed_moves = 1
		2.0:
			timed_moves = 2
		_:
			timed_moves = 0
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/NewRun/warning.visible = 0
	custom_seed = randi_range(0, 99999)
	tween_rect.color.a = 0; tween_rect.visible = 1; tween_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tween.tween_property(tween_rect, "color:a", 1, 1)
	await tween.finished
	seed_selection.visible = 0
	generate_numbers()
	time = int($SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time/timeInput.text)
	if timed_moves != 0:
		if $SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time/timeInput.text != "":
			time = int($SeedSelection/NewRunSeed/ScrollContainer/MarginContainer/VBoxContainer/TimedMoves/VBoxContainer/Time/timeInput.text)
		else:
			time = 10
	if timed_moves != 0:
		$TimedMovesTimer.start(time)
	if timed_moves == 2:
		input_number = str(number_sequence[turn-2])
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0


func _on_timer_timeout() -> void:
	timer.stop()

func _on_button_2_button_up() -> void:
	get_tree().reload_current_scene()

func _on_button_button_up() -> void:
	$SeedSelection/PreviousRuns/details.visible = 0
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 1
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 1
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
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 0
	show_results()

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
	boardI = Saves.ongoing_runs[14]
	boardII = Saves.ongoing_runs[15]
	boardIIIa = Saves.ongoing_runs[16]
	boardIIIb = Saves.ongoing_runs[17]
	timed_moves = Saves.ongoing_runs[18]
	time = Saves.ongoing_runs[19]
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
	if timed_moves == 1:
		$TimedMovesTimer.stop()
	if not second_board_opened:
		if not timed_moves == 2:
			board[board_position] = number_sequence[turn-2]
			board_grid.get_child(board_position).write_number_definite(number_sequence[turn-2])
		else:
			board[board_position] = int(input_number)
			board_grid.get_child(board_position).write_number_definite(int(input_number))
		count_points()
		if round_no == 3:
			second_board_opened = 1
		else:
			if not timed_moves == 2:
				turn += 1
			else:
				input_number = "X"
	else:
		if not timed_moves == 2:
			second_board_grid.get_child(board_position).write_number_definite(number_sequence[turn-2])
			second_board[board_position] = number_sequence[turn-2]
			turn += 1
		else:
			second_board_grid.get_child(board_position).write_number_definite(int(input_number))
			second_board[board_position] = int(input_number)
			input_number = "X"
		count_points_second()
		second_board_opened = 0
	if not competition:
		Saves.ongoing_runs = [custom_seed, board, second_board, pointsI, pointsII, pointsIIIa, pointsIIIb, points, board_points, second_board_points, turn, round_no, second_board_opened, waiting, boardI, boardII, boardIIIa, boardIIIb, timed_moves, time]
	Saves.save_data()
	if timed_moves == 1:
		$TimedMovesTimer.start(time)
	

func _on_new_run_button_up() -> void:
	if not tried and Saves.ongoing_runs != []:
		tried = true
		return
	$SeedSelection/NewRunSeed.visible = 1

func _on_button_competition_button_up() -> void:
	$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer.visible = 1
	$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/code.visible = 0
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
	leaderboard = await Talo.leaderboards.get_entries("competition")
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
				if score.get_prop("time", ""):
					time = int(score.get_prop("time", ""))
				else:
					time = 10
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
	timed_moves = int(comp_code[1])
	competition = true
	generate_numbers()
	if timed_moves != 0:
		$TimedMovesTimer.start(time)
	if timed_moves == 2:
		input_number = str(number_sequence[turn-2])
	tween_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tween_rect.color.a = 1
	var tween_2 = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween_2.tween_property(tween_rect, "color:a", 0, 1)
	await tween_2.finished
	tween_rect.visible = 0

func _on_host_button_up() -> void:
	await Talo.players.identify("host_tool", Talo.players.generate_identifier())
	host_code = "0"
	if $SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/HBoxContainer/SeedInputHost.text == "":
		host_code = str(randi_range(0, 99999))
	else:
		host_code = $SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/HBoxContainer/SeedInputHost.text
	custom_seed = int(host_code)
	var custom_id : int = $SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/CustomID/VBoxContainer/HSlider.value
	var timed_state : int = $SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/TimedMoves/VBoxContainer/HSlider.value
	host_code = str(custom_id)+str(timed_state)+host_code
	if timed_state != 0:
		if $SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/Time/timeInput.text != "":
			time = int($SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/Time/timeInput.text)
		else:
			time = 10
	
	await Talo.leaderboards.add_entry("competition", 0, {seed = custom_seed, competition = host_code, time = time})
	$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer.visible = 0
	$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/code.visible = 1
	$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/code.text = host_code
	
func refresh_leaderboard() -> void:
	pass

func _on_refresh_button_up() -> void:
	refresh_leaderboard()
	
func disqualify() -> void:
	if not competition:
		Saves.ongoing_runs = []
		Saves.save_data()
	$Disqualifier.visible = 1



func _on_reload_button_up() -> void:
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 1
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 1
	var options = Talo.leaderboards.GetEntriesOptions.new()
	options.prop_key = "technical"
	options.prop_value = "false"
	leaderboard = await Talo.leaderboards.get_entries("main", options)
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/SearchBySeed.text = ""
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer2/SearchByPlayer.text = ""
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer3/SearchByComp.text = ""
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 0
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 0
	show_results()

func show_results() -> void:
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/entry.visible = 1
	for i in range(1, $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer.get_child_count(), 1):
		$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer.get_child(i).queue_free()
	var pos := 0
	for i in leaderboard.entries:
		var approved : bool = true
		if search_by_seed.text != "" and i.get_prop("run_seed", "") != search_by_seed.text:
			approved = false
		if search_by_player.text != "" and i.player_alias.display_name != search_by_player.text:
			approved = false
		if search_by_comp.text != "" and i.get_prop("run_comp_code", "") != search_by_comp.text:
			approved = false
		if approved:
			pos += 1
			var player_name = i.player_alias.display_name if i.player_alias.service == "username" else "Unknown"
			var entry := $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/entry.duplicate()
			$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer.add_child(entry)
			entry.get_child(0).get_child(2).text = player_name+" | "+str(int(i.score))
			entry.get_child(0).get_child(0).get_child(0).text = str(pos)
			if i.get_prop("boardI", "") == "":
				entry.get_child(0).get_child(0).disabled = 1
				continue
			entry.connect("details_opened", _on_details_opened)
			var write_boardI : Array = str_to_var(i.get_prop("boardI", ""))
			var write_boardII : Array = str_to_var(i.get_prop("boardII", ""))
			var write_boardIIIa : Array = str_to_var(i.get_prop("boardIIIa", ""))
			var write_boardIIIb : Array = str_to_var(i.get_prop("boardIIIb", ""))
			entry.data["boardI"] = write_boardI
			entry.data["boardII"] = write_boardII
			entry.data["boardIIIa"] = write_boardIIIa
			entry.data["boardIIIb"] = write_boardIIIb
			entry.data["pointsI"] = int(i.get_prop("pointsI", ""))
			entry.data["pointsII"] = int(i.get_prop("pointsII", ""))
			entry.data["pointsIIIa"] = int(i.get_prop("pointsIIIa", ""))
			entry.data["pointsIIIb"] = int(i.get_prop("pointsIIIb", ""))
			entry.data["points"] = int(i.score)
			entry.data["timed_moves"] = int(i.get_prop("timed_moves", ""))
			entry.data["time"] = int(i.get_prop("time", ""))
			entry.data["run_seed"] = int(i.get_prop("run_seed", ""))
			entry.data["run_comp_code"] = int(i.get_prop("run_comp_code", ""))
			entry.data["name"] = i.get_prop("name", "")
			
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/entry.visible = 0

func _on_timed_moves_timer_timeout() -> void:
	if timed_moves == 1 or (timed_moves == 2 and input_number != "X"):
		disqualify()
	elif timed_moves == 2:
		turn += 1
		input_number = str(number_sequence[turn-2])
		if round_no != 3:
			$TimedMovesTimer.start(time)
		else:
			$TimedMovesTimer.start(time*2)

func _on_search_by_player_text_submitted(_new_text: String) -> void:
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 1
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 1
	var options = Talo.leaderboards.GetEntriesOptions.new()
	options.prop_key = "name"
	options.prop_value = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer2/SearchByPlayer.text
	leaderboard = await Talo.leaderboards.get_entries("main", options)
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 0
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 0
	show_results()
	
func _on_search_by_seed_text_submitted(_new_text: String) -> void:
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 1
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 1
	var options = Talo.leaderboards.GetEntriesOptions.new()
	options.prop_key = "run_seed"
	options.prop_value = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/SearchBySeed.text
	leaderboard = await Talo.leaderboards.get_entries("main", options)
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 0
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 0
	show_results()
	
func _on_search_by_comp_text_submitted(_new_text: String) -> void:
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 1
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 1
	var options = Talo.leaderboards.GetEntriesOptions.new()
	options.prop_key = "run_comp_code"
	options.prop_value = $SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer3/SearchByComp.text
	leaderboard = await Talo.leaderboards.get_entries("main", options)
	$SeedSelection/ScrollContainer/MarginContainer/VBoxContainer/Button.disabled = 0
	$SeedSelection/PreviousRuns/ScrollContainer/MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/reload.disabled = 0
	show_results()

func _on_seed_input_host_text_changed(new_text: String) -> void:
	if not new_text.is_valid_int() and not new_text == "":
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/HBoxContainer/SeedInputHost.text = host_old_text
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/HBoxContainer/SeedInputHost/Label.text = "SEEDS CONSIST OF NUMBERS ONLY!"
	else:
		host_old_text = new_text
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/HBoxContainer/SeedInputHost/Label.text = ""

func _on_details_opened(received_data : Dictionary) -> void:
	detail_data = received_data
	var run_name : String = "Unknown"
	if detail_data["name"] != "":
		run_name = detail_data["name"]
	$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/HBoxContainer2/name.text = "NAME: %s" % run_name
	var is_timed : String = "off"
	match detail_data["timed_moves"]:
		1:
			is_timed = "on"
		2:
			is_timed = "exact"
		_:
			pass
	$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/seed.text = "SEED: %s, COMP: %s\nTIMED: %s" % [detail_data["run_seed"], detail_data["run_comp_code"], is_timed]
	if not detail_data["timed_moves"] == 0: $SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/seed.text += ", TIME: %s sec" % detail_data["time"]
	$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/points.text = str(detail_data["points"])
	detail_pointsI = detail_data["pointsI"]; detail_pointsII = detail_data["pointsII"]; detail_pointsIIIa = detail_data["pointsIIIa"]; detail_pointsIIIb = detail_data["pointsIIIb"]
	board_no = 0
	detail_load_board()
	$SeedSelection/PreviousRuns/details.visible = 1
	$SeedSelection/PreviousRuns/details.offset_transform_position_ratio.y = 1.0
	var tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property($SeedSelection/PreviousRuns/details, "offset_transform_position_ratio:y", 0.0, 0.2)


func detail_load_board() -> void:
	if board_no > 3: board_no = 0
	if board_no < 0: board_no = 3
	var i := 0
	match board_no:
		0:
			$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/HBoxContainer/roundName.text = "I: MAXIMUM"
		1:
			$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/HBoxContainer/roundName.text = "II: MINIMUM"
		2:
			$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/HBoxContainer/roundName.text = "IIIa: MAXIMUM"
		3:
			$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/HBoxContainer/roundName.text = "IIIb: MINIMUM"
		_:
			$SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/HBoxContainer/roundName.text = "---"
	for cell in $SeedSelection/PreviousRuns/details/Panel/MarginContainer/VBoxContainer/GridContainer.get_children():
		cell.get_child(0).text = ""
		match board_no:
			0:
				cell.get_child(0).text = str(detail_data["boardI"][i])
			1:
				cell.get_child(0).text = str(detail_data["boardII"][i])
			2:
				cell.get_child(0).text = str(detail_data["boardIIIa"][i])
			3:
				cell.get_child(0).text = str(detail_data["boardIIIb"][i])
			_:
				pass
		i += 1

func _on_details_off_button_up() -> void:
	var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tween.tween_property($SeedSelection/PreviousRuns/details, "offset_transform_position_ratio:y", 1.0, 0.2)
	await tween.finished
	$SeedSelection/PreviousRuns/details.offset_transform_position_ratio.y = 0.0
	$SeedSelection/PreviousRuns/details.visible = 0
	detail_data = {}
	board_no = 0
	detail_pointsI = 0; detail_pointsII = 0; detail_pointsIIIa = 0; detail_pointsIIIb =  0

func _on_back_button_up() -> void:
	board_no -= 1
	detail_load_board()

func _on_fore_button_up() -> void:
	board_no += 1
	detail_load_board()

func _on_time_input_text_changed(new_text: String) -> void:
	if not new_text.is_valid_int() and not new_text == "":
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/Time/timeInput.text = time_old_text
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/Time/timeInput/Label.text = "TIME CONSISTS OF NUMBERS!"
	else:
		time_old_text = new_text
		$SeedSelection/Competition/ScrollContainer/MarginContainer/VBoxContainer/host/VBoxContainer/Time/timeInput/Label.text = ""
