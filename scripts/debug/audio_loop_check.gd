extends Node

## Headless QA: every cue in AudioManager.LOOPING must arrive as an
## AudioStreamWAV with LOOP_FORWARD, so music and ambience never stop at the
## end of the file. Run: godot --headless --path . scenes/debug/audio_loop_check.tscn

func _ready() -> void:
	var failures := 0
	for cue in AudioManager.LOOPING:
		var wav := AudioManager.stream(String(cue)) as AudioStreamWAV
		if wav == null:
			print("AUDIO FAIL missing " + String(cue))
			failures += 1
			continue
		var ok := wav.loop_mode == AudioStreamWAV.LOOP_FORWARD and wav.loop_end > 0
		print("AUDIO %s loop_mode=%d loop_begin=%d loop_end=%d" % [String(cue), wav.loop_mode, wav.loop_begin, wav.loop_end])
		if not ok:
			failures += 1
	if failures == 0:
		print("AUDIO LOOP OK")
	else:
		print("AUDIO LOOP FAILED %d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
