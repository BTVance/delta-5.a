extends Monster
class_name PS5

#const BOX_ATTACK := preload("res://fighters/monsters/ps5/attacks/box_rumble/box_rumble.tscn")
#const PS5_ATTACK := preload("res://fighters/monsters/ps5/attacks/roach_swarm/roach_swarm.tscn")
#const ROACH_ATTACK := preload("res://fighters/monsters/ps5/attacks/spinning_roach/spinning_roach.tscn")

enum Phase {
	BOX,
	PS5,
	ROACH
}

var phase := Phase.BOX

func _ready() -> void:
	super()
	$AnimationPlayer.play("box_idle")

func update_phase() -> void:
	var new_phase := phase

	if mercy_percent >= 0.70 or current_hp <= get_max_hp() * 0.40:
		new_phase = Phase.ROACH
	elif mercy_percent >= 0.30 or current_hp <= get_max_hp() * 0.75:
		new_phase = Phase.PS5
	else:
		new_phase = Phase.BOX

	if new_phase == phase:
		return

	phase = new_phase

	match phase:
		Phase.BOX:
			$AnimationPlayer.play("box_idle")
		Phase.PS5:
			$AnimationPlayer.play("ps5_idle")
		Phase.ROACH:
			$AnimationPlayer.play("roach_spin")

func increase_mercy(p_amount: float) -> void:
	super(p_amount)
	update_phase()

func take_damage(p_character: Character, p_damage: int) -> void:
	super(p_character, p_damage)
	update_phase()

func do_animation(p_animation: Animations) -> Signal:
	match p_animation:
		Animations.HURT:
			$AnimationPlayer.play("hurt")
		Animations.SPARE:
			$AnimationPlayer.play("spare")
		Animations.FAINT:
			$AnimationPlayer.play("die")

	return $AnimationPlayer.animation_finished

func start_attack() -> float:
	attacks.clear()

	match phase:
		Phase.BOX:
			#instantiate_attack(BOX_ATTACK)
			return 6.0

		Phase.PS5:
			#instantiate_attack(PS5_ATTACK)
			return 8.0

		Phase.ROACH:
			#instantiate_attack(ROACH_ATTACK)
			return 8.0

	return 6.0
