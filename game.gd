extends Node2D

# used for the card art.
const CARD_SCENE = preload("res://card.tscn")
const CARD_BACK_FRAME := 54

@onready var btn_hit: TextureButton = $btn_hit
@onready var btn_stay: Button = $btn_stay
@onready var blind: Label = $blind
@onready var score: Label = $score
@onready var deck: AnimatedSprite2D = $deck
@onready var hand: Node2D = $hand
@onready var money: Label = $money
@onready var d_hand: Node2D = $d_hand
@onready var bet_size_input: LineEdit = $bet_size_input

var deck_l: Array[int] = []
var total := 0
var rng := RandomNumberGenerator.new()
var blind_num := 0
var coins := 100
var bet_size := 20
var hidden_card := 0
var is_resolving := false

## complete reset at game load
func _ready() -> void:
	rng.randomize()
	coins = 100
	bet_size_input.text = str(bet_size)
	reset()

## inputs
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("hit"):
		_on_btn_hit_button_down()
	if Input.is_action_just_pressed("stay"):
		_on_btn_stay_button_down()

## clamps bet size from 1 to coins
func sync_bet_size() -> int:
	if coins <= 0:
		bet_size = 0
		return 0
	var parsed := bet_size_input.text.strip_edges().to_int()
	if parsed <= 0:
		parsed = 20
	bet_size = clampi(parsed, 1, coins)
	bet_size_input.text = str(bet_size)
	return bet_size

## used to clear all cards from a hand
func clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

## aces are 11, face cards are 10
func get_rank(id: int) -> int:
	var r := (id % 13) + 1
	if r == 1:
		return 11
	elif r > 10:
		return 10
	return r

## blind is 1d11 * 11
func gen_blind() -> int:
	var dr := rng.randi_range(1, 11)
	var dm := 11
	blind_num = dr * dm
	blind.text = "Current Blind: " + str(blind_num)
	return blind_num

## updates player total and money
func update_hud() -> void:
	score.text = "Current Total: " + str(total)
	money.text = "money: " + str(coins) + "$"

## used to toggle hit,stay,and bet_size input
func set_controls_enabled(enabled: bool) -> void:
	btn_hit.disabled = not enabled
	btn_stay.disabled = not enabled
	bet_size_input.editable = enabled

## resets hands inbetween rounds
func reset() -> void:
	is_resolving = false
	clear_children(hand)
	clear_children(d_hand)

	deck_l.clear()
	for i in range(52):
		deck_l.append(i)

	total = 0
	gen_blind()
	sync_bet_size()
	update_hud()
	set_controls_enabled(coins > 0)

	if coins <= 0:
		score.text = "Out of money!"
		return

	draw_dealer()
	draw_dealer()

## gets and removes a random card from the deck
func draw_card_id() -> int:
	if deck_l.is_empty():
		push_warning("Deck is empty!")
		return -1
	var idx := rng.randi_range(0, deck_l.size() - 1)
	var card_id: int = deck_l[idx]
	deck_l.remove_at(idx)
	return card_id

## places a card in a hand at a postion
func spawn_card(parent: Node2D, frame_id: int, pos: Vector2) -> Node2D:
	var card_i: Node2D = CARD_SCENE.instantiate()
	var sprite := card_i.get_node_or_null("card") as AnimatedSprite2D
	if sprite != null:
		sprite.frame = frame_id
	else:
		push_error("You need to make sure card.tsn has a child 'card' (AnimatedSprite2D)")
	card_i.position = pos
	parent.add_child(card_i)
	return card_i

## [todo] shows outcome
func finish_round(outcome_text: String, delta_coins: int) -> void:
	is_resolving = true
	set_controls_enabled(false)
	coins += delta_coins
	update_hud()
	score.text = outcome_text + " (" + str(total) + "/" + str(blind_num) + ")"
	await get_tree().create_timer(1.2).timeout
	reset()

<<<<<<< Updated upstream
## draws a card, and has bust logic
=======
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

>>>>>>> Stashed changes
func _on_btn_hit_button_down() -> void:
	if is_resolving or coins <= 0:
		return
	var wager := sync_bet_size()
	var card_drawn := draw_card_id()
	if card_drawn == -1:
		return
	
	var card_index := hand.get_child_count()
	var pos := Vector2(card_index * 30.0, 260.0)
	spawn_card(hand, card_drawn, pos)
	
	total += get_rank(card_drawn)
	update_hud()
	
	if total > blind_num:
		finish_round("Bust!", -wager)

func _on_btn_stay_button_down() -> void:
<<<<<<< Updated upstream
	if is_resolving or coins <= 0:
		return
	if d_hand.get_child_count() == 0:
		reset()
=======
	print("pass")
	pass # Replace with function body.


# -- dealer stuff --
var hidden_card = 0

func draw_dealer() -> void:
	if deck_l.is_empty():
		# shouldn't happen
		print("Deck is empty!")
>>>>>>> Stashed changes
		return
	
	var wager := sync_bet_size()
	is_resolving = true
	set_controls_enabled(false)
	
	# Reveal dealer's hidden first card
	var first_card_node := d_hand.get_child(0)
	var first_sprite := first_card_node.get_node_or_null("card") as AnimatedSprite2D
	if first_sprite != null:
		first_sprite.frame = hidden_card
	
	var dealer_total := get_rank(hidden_card)
	for i in range(1, d_hand.get_child_count()):
		var c_sprite := d_hand.get_child(i).get_node_or_null("card") as AnimatedSprite2D
		if c_sprite != null:
			dealer_total += get_rank(c_sprite.frame)
	
	# draw until dealer wins, or busts
	var dealer_stop := mini(blind_num, maxi(total, 17))
	while dealer_total < dealer_stop and not deck_l.is_empty():
		var drawn_id := draw_card_id()
		if drawn_id == -1:
			break
		var card_index := d_hand.get_child_count()
		spawn_card(d_hand, drawn_id, Vector2(card_index * 30.0 + 150.0, 70.0))
		dealer_total += get_rank(drawn_id)
	
	# result logic
	if dealer_total > blind_num:
		finish_round("Dealer bust! You win", wager)
	elif total > dealer_total:
		finish_round("You win!", wager)
	elif dealer_total > total:
		finish_round("Dealer wins", -wager)
	else:
		finish_round("Push (Tie)", 0)


## draws a card for the dealer
func draw_dealer() -> int:
	var card_drawn := draw_card_id()
	if card_drawn == -1:
		return -1
	
	var card_index := d_hand.get_child_count()
	var frame_to_show := card_drawn
	if card_index == 0:
		frame_to_show = CARD_BACK_FRAME
		hidden_card = card_drawn
	
<<<<<<< Updated upstream
	var pos := Vector2(card_index * 30.0 + 150.0, 70.0)
	spawn_card(d_hand, frame_to_show, pos)
	return card_drawn
=======
	var x_offset = 150.0 # ammount to the right of deck
	var x_step = 30.0 # overlap effect, 30 works best, in my opinion.
	var y_offset = 70.0 # how far below the cards are from the deck.

	card_i.position = Vector2(card_index * x_step + x_offset, y_offset)
	d_hand.add_child(card_i)


func _on_stand_area_mouse_entered() -> void:
	$StandArea/CollisionShape2D/Stand.play("Glow")
func _on_stand_area_mouse_exited() -> void:
	$StandArea/CollisionShape2D/Stand.play("Fade")


func _on_hit_area_2d_mouse_entered() -> void:
	$HitArea2D/CollisionShape2D/Hit.play("Glow")
func _on_hit_area_2d_mouse_exited() -> void:
	$HitArea2D/CollisionShape2D/Hit.play("Fade")
>>>>>>> Stashed changes
