extends CharacterBody2D

enum State {IDLE,WALK}

@onready var animation_player:AnimationPlayer = $AnimationPlayer
var current_state:State = State.IDLE
var speed:float = 200.0
var DIR="DOWN"
func handle_idle(delta):
	var direction = Input.get_vector("LEFT","RIGHT", "UP", "DOWN")
	match DIR:
		"DOWN":animation_player.play("idle_down")
		"UP":animation_player.play("idle_up")
		"LEFT":animation_player.play("idle_left")
		"RIGHT":animation_player.play("idle_right")
	if direction != Vector2.ZERO:
		current_state = State.WALK

func handle_walk(delta):
	var direction = Input.get_vector("LEFT","RIGHT", "UP", "DOWN")
	if (Input.is_action_pressed("RIGHT") || Input.is_action_pressed("LEFT")):
		direction.y=0
	if (Input.is_action_pressed("UP") || Input.is_action_pressed("DOWN")):
		direction.x=0
	if direction == Vector2.ZERO:
		current_state = State.IDLE
	velocity=direction.normalized()*speed
	if direction==Vector2.DOWN:
		animation_player.play("go_down")
		DIR="DOWN"
	elif direction==Vector2.UP:
		animation_player.play("go_up")
		DIR="UP"
	elif direction==Vector2.LEFT:
		animation_player.play("go_left")
		DIR="LEFT"
	elif direction==Vector2.RIGHT:
		animation_player.play("go_right")
		DIR="RIGHT"
	
func _physics_process(delta: float) -> void:
	match current_state:
		State.IDLE:
			handle_idle(delta)
		State.WALK:
			handle_walk(delta)
	move_and_slide()
