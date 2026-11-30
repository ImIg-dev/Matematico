extends Button
@export var board_position : int = 0
@onready var label: Label = $Label

func _ready() -> void:
	label.text = ""
	disabled = 0

func _process(_delta: float) -> void:
	pass

func _on_self_button_up() -> void:
	if not label.text == "":
		return
	if get_parent().get_parent().get_parent().get_parent().get_parent().competition == true and (get_parent().get_parent().get_parent().get_parent().get_parent().input_number == "0" or get_parent().get_parent().get_parent().get_parent().get_parent().input_number == "X"):
		return
	disabled = 1
	get_parent().get_parent().get_parent().get_parent().get_parent().cell_pressed(board_position)
func write_number(second : bool) -> void:
	if not second:
		if get_parent().get_parent().get_parent().get_parent().get_parent().board[board_position] == 0:
			return
		label.text = str(get_parent().get_parent().get_parent().get_parent().get_parent().board[board_position])
	else:
		if get_parent().get_parent().get_parent().get_parent().get_parent().second_board[board_position] == 0:
			return
		label.text = str(get_parent().get_parent().get_parent().get_parent().get_parent().second_board[board_position])
	disabled = 1

func write_number_definite(input) -> void:
	label.text = str(input)
