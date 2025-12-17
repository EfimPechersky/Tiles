extends Node2D

@onready var spawn:Marker2D = $Spawn
func _ready() -> void:
	GameWorld.egg_found=true
func _place_character(character:CharacterBody2D):
	character.global_position=spawn.global_position
