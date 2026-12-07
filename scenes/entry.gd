extends Panel

signal details_opened(stored_data : Dictionary)

@export var data : Dictionary = {
	"boardI" : [],
	"boardII" : [],
	"boardIIIa" : [],
	"boardIIIb" : [],
	"pointsI" : 0,
	"pointsII" : 0,
	"pointsIIIa" : 0,
	"pointsIIIb" : 0,
	"points" : 0,
	"timed_moves" : 0,
	"time" : 0,
	"run_seed" : 0,
	"run_comp_code" : 0,
	"name" : ""
}

func _on_self_child_entered_tree(_node: Node) -> void:
	get_child(0).get_child(0).connect("button_up", on_info_up)

func on_info_up() -> void:
	details_opened.emit(data)
