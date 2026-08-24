extends Monster
class_name PS5

const PS5_ATTACK := preload("res://fighters/monsters/ps5/attacks/cockroach_crawl/cockroach_crawl.tscn")
const ROACH_ATTACK := preload("res://fighters/monsters/ps5/attacks/box_shuffle/box_shuffle.tscn")

enum Phase {
	PS5_BOX,
	ROACH
}

var phase := Phase.PS5_BOX

func _ready() -> void:
	super()
	$AnimationPlayer.play("ps5box_idle")

func update_phase() -> void:
	var new_phase := phase

	if mercy_percent >= 0.70 or current_hp <= get_max_hp() * 0.40:
		new_phase = Phase.ROACH
	else:
		new_phase = Phase.PS5_BOX

	if new_phase == phase:
		return

	phase = new_phase

	match phase:
		Phase.PS5_BOX:
			$AnimationPlayer.play("ps5box_idle")
		Phase.ROACH:
			$AnimationPlayer.play("final_form")

func increase_mercy(p_amount: float) -> void:
	super(p_amount)
	update_phase()

func take_damage(p_character: Character, p_damage: int) -> void:
	super(p_character, p_damage)
	update_phase()

func do_animation(p_animation: Animations) -> Signal:
	match p_animation:
		Animations.HURT:
			$AnimationPlayer.play("ps5_hit")
		Animations.SPARE:
			$AnimationPlayer.play("ps5_hit")
		Animations.FAINT:
			$AnimationPlayer.play("ps5_hit")

	return $AnimationPlayer.animation_finished

func start_attack() -> float:
	attacks.clear()

	match phase:
		Phase.PS5_BOX:
			instantiate_attack(ROACH_ATTACK)
			return 8.0

		Phase.ROACH:
			instantiate_attack(ROACH_ATTACK)
			instantiate_attack(PS5_ATTACK)
			return 8.0

	return 6.0
