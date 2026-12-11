extends Node2D

const card = preload("res://card.tscn")

@onready var btn_hit: Button = $btn_hit
@onready var btn_stay: Button = $btn_stay
@onready var blind: Label = $blind
@onready var score: Label = $score
@onready var deck: AnimatedSprite2D = $deck
@onready var hand: Node2D = $hand
@onready var money: Label = $money
@onready var d_hand: Node2D = $d_hand

var deck_l = range(52)
var total = 0
var rng = RandomNumberGenerator.new()
var dr = 0
var dm = 11
var blind_num = 0
var coins = 0

func remove_children(parent) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func getRank(id:int) -> int:
	var r = (id % 13) + 1
	if r == 1:
		r = 11
	elif r > 10:
		r = 10
	return r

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
	# removes all the cards from both your hand and dealer hand
	remove_children(hand)
	remove_children(d_hand) 
	# resets deck, total, and randomizes rng
	deck_l = range(52)
	total = 0
	score.text = "Current Total: " + str(total)
	rng.randomize()
	gen_blind()
	# draws the 2 dealer cards
	draw_dealer()
	draw_dealer()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_btn_hit_button_down() -> void:
	if deck_l.is_empty():
		# shouldn't happen
		print("Deck is empty!")
		return
	
	# gets random card
	var idx = rng.randi_range(0, deck_l.size() - 1)
	var card_drawn = deck_l[idx]
	print(card_drawn)
	deck_l.remove_at(idx)
	
	# puts card from card.tsn in hand.
	var card_i = card.instantiate()
	var sprite: AnimatedSprite2D = card_i.get_node("card")
	sprite.frame = card_drawn
	total += getRank(card_drawn)
	score.text = "Current Total: " + str(total)

	var card_index = hand.get_child_count()
	var x_step = 30.0 # overlap effect, 30 works best, in my opinion.
	var y_offset = 260.0 # how far below the cards are from the deck.

	card_i.position = Vector2(card_index * x_step, y_offset)
	hand.add_child(card_i)
	
	if total > blind_num:
		print("you busted!")
		reset()

func _on_btn_stay_button_down() -> void:
	pass # Replace with function body.


# -- dealer stuff --
var hidden_card = 0

func draw_dealer() -> void:
	if deck_l.is_empty():
		# shouldn't happen
		print("Deck is empty!")
		return
	
	# gets random card
	var idx = rng.randi_range(0, deck_l.size() - 1)
	var card_drawn = deck_l[idx]
	print(card_drawn)
	deck_l.remove_at(idx)
	
	# puts card from card.tsn in d_hand.
	var card_i = card.instantiate()
	var sprite: AnimatedSprite2D = card_i.get_node("card")
	var card_index = d_hand.get_child_count()
	if (card_index > 0):
		sprite.frame = card_drawn
	else:
		sprite.frame = 54 # back of card
		hidden_card = card_drawn
	
	var x_offset = 150.0 # ammount to the right of deck
	var x_step = 30.0 # overlap effect, 30 works best, in my opinion.
	var y_offset = 70.0 # how far below the cards are from the deck.

	card_i.position = Vector2(card_index * x_step + x_offset, y_offset)
	d_hand.add_child(card_i)
