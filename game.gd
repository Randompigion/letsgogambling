extends Node2D

const card = preload("res://card.tscn")

@onready var btn_hit: Button = $btn_hit
@onready var btn_stay: Button = $btn_stay
@onready var blind: Label = $blind
@onready var score: Label = $score
@onready var deck: AnimatedSprite2D = $deck
@onready var hand: Node2D = $hand
@onready var money: Label = $money

var deck_l = range(52)
var total = 0
var rng = RandomNumberGenerator.new()
var dr = 0
var dm = 11
var blind_num = 0
var coins = 0


func gen_blind() -> int:
	# die result and die mult, so could be 11, 22, 33, 44, 55, 66, 77, 88, 99, or 121
	dr = rng.randi_range(1, 11)
	dm = 11
	blind_num = dr * dm
	blind.text = "Current Blind: " + str(blind_num)
	return blind_num

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	coins = 100
	reset()

func reset() -> void:
	deck_l = range(52)
	total = 0
	gen_blind()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_btn_hit_button_down() -> void:
	var card_drawn = rng.randi_range(1, len(deck_l))
	print(card_drawn)
	var card_i = card.instantiate()
	# error on next line, try to figure out how to make it work! gl!
	card_i.frame = card_drawn
	hand.add_child(card_i)

func _on_btn_stay_button_down() -> void:
	pass # Replace with function body.
