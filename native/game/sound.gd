extends Node
var loops = {}
var bank = {}
var effects = []
var cursor = 0
var enabled = true


func _ready():
	for label in [
		"pressure",
		"note0",
		"note1",
		"note2",
		"tick",
		"whale",
		"roar",
		"beam",
		"knock",
		"crush",
		"ping",
		"sea",
		"organ",
		"breath",
		"vent"
	]:
		bank[label] = load("res://media/" + label + ".ogg")
	for label in ["sea", "organ", "breath", "vent"]:
		var player = AudioStreamPlayer.new()
		player.stream = bank[label].duplicate()
		player.stream.loop = true
		player.volume_db = -70.
		add_child(player)
		player.play()
		loops[label] = player
	for i in 9:
		var player = AudioStreamPlayer.new()
		add_child(player)
		effects.append(player)


func play(sound):
	if not enabled or sound == "":
		return
	cursor = (cursor + 1) % effects.size()
	var p = effects[cursor]
	p.stream = bank[sound]
	p.volume_db = -12. if sound == "tick" else -6.
	p.play()


func update(dt, s, mode):
	var live = mode == "play"
	var breathing = live and not s.free_swim
	var rushing = (
		live
		and (
			s.time - s.vent < 5.
			or s.mode == "Burst"
			or (
				s.near
				and s.near.type == "home"
				and (Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_X))
			)
		)
	)
	var target = {
		"sea": -9. if live else -16.,
		"organ": -20. if live else -10.,
		"breath": -13. if breathing else -70.,
		"vent": -13. if rushing else -70.
	}
	for label in loops:
		var p = loops[label]
		p.volume_db = lerpf(p.volume_db, target[label] if enabled else -75., 1. - exp(-dt * 5.))
	loops.breath.pitch_scale = 1.46 if s.air < 18. or s.mode == "Burst" else 1.
	loops.sea.pitch_scale = clampf(1.05 - s.depth * .0017, .58, 1.1)


func silence():
	for player in get_children():
		player.stop()
		player.stream = null
