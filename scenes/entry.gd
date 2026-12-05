extends Button

var boardI : Array = []
var boardII : Array = []
var boardIIIa : Array = []
var boardIIIb : Array = []
var pointsI : int = 0
var pointsII : int = 0
var pointsIIIa : int = 0
var pointsIIIb : int = 0
var points : int = 0
var timed_moves : int = 0
var run_seed : int = 0
var run_comp : int

func write(index : String, input : Variant) -> void:
	match index:
		"boardI":
			boardI = input
		"boardII":
			boardII = input
		"boardIIIa":
			boardIIIa = input
		"boardIIIb":
			boardIIIb = input
		"pointsI":
			pointsI = input
		"pointsII":
			pointsII = input
		"pointsIIIa":
			pointsIIIa = input
		"pointsIIIb":
			pointsIIIb = input
		"timed_moves":
			timed_moves = input
		"seed":
			run_seed = input
		"comp":
			run_comp = input
		"points":
			points = input
		_:
			pass

func read(index : String) -> Variant:
	match index:
		"boardI":
			return boardI
		"boardII":
			return boardII
		"boardIIIa":
			return boardIIIa
		"boardIIIb":
			return boardIIIb
		"pointsI":
			return pointsI
		"pointsII":
			return pointsII
		"pointsIIIa":
			return pointsIIIa
		"pointsIIIb":
			return pointsIIIb
		"timed_moves":
			return timed_moves
		"seed":
			return run_seed
		"comp":
			return run_comp
		"points":
			return points
		_:
			return
