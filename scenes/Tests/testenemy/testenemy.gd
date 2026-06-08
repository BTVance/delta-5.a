extends Area2D

func _ready():
	print("TEST ENEMY READY")
	monitoring = true

func _on_body_entered(body):
	print("HIT TEST ENEMY:", body.name)
