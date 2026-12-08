extends Node

## Bus-based audio. Music, ambience and one-shots all route through the
## Master/Music/Ambience/SFX buses so the settings sliders own the mix.
## Looping cues are forced to sample-accurate forward loops here, because the
## .wav.import metadata shipped with loop_mode = 0.

const LOOPING := [
	"music_village", "music_school", "music_hope", "music_worry", "music_ending",
	"amb_village_day", "amb_school_yard", "amb_classroom", "amb_corridor",
	"amb_shed", "amb_warehouse", "sfx_conveyor_loop", "sfx_typing_loop",
	"ambience_rain",
]

const BUSES := ["Music", "Ambience", "SFX"]

var _music: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _sfx_pool: Array = []
var _sfx_index := 0

func _ready() -> void:
	_ensure_buses()
	_music = _make_player("MusicPlayer", "Music")
	_ambience = _make_player("AmbiencePlayer", "Ambience")
	for i in range(8):
		_sfx_pool.append(_make_player("SfxPlayer%d" % i, "SFX"))

func _ensure_buses() -> void:
	for bus_name in BUSES:
		if AudioServer.get_bus_index(bus_name) != -1:
			continue
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")

func _make_player(node_name: String, bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = node_name
	player.bus = bus_name
	add_child(player)
	return player

func set_bus_linear(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped := clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.001)))

## Loads a cue and guarantees a forward loop for the looping set.
func stream(cue: String) -> AudioStream:
	var loaded := VillageKit.audio(cue)
	if loaded == null:
		return null
	if loaded is AudioStreamWAV and LOOPING.has(cue.get_basename()):
		var wav := loaded as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		if wav.loop_end <= 0:
			wav.loop_end = wav.data.size() / 2
	return loaded

func play_music(cue: String, fade: float = 0.8) -> void:
	if _music.stream != null and _music.playing and _music.stream.resource_path.ends_with(cue + ".wav"):
		return
	var next := stream(cue)
	if next == null:
		return
	_music.stream = next
	_music.volume_db = -24.0
	_music.play()
	_fade(_music, 0.0, fade)

func stop_music(fade: float = 0.6) -> void:
	if _music.playing:
		_fade(_music, -40.0, fade, true)

func play_ambience(cue: String, fade: float = 0.9) -> void:
	if _ambience.stream != null and _ambience.playing and _ambience.stream.resource_path.ends_with(cue + ".wav"):
		return
	var next := stream(cue)
	if next == null:
		return
	_ambience.stream = next
	_ambience.volume_db = -24.0
	_ambience.play()
	_fade(_ambience, -2.0, fade)

func stop_ambience(fade: float = 0.6) -> void:
	if _ambience.playing:
		_fade(_ambience, -40.0, fade, true)

func play_sfx(cue: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var next := stream(cue)
	if next == null:
		return
	var player := _sfx_pool[_sfx_index % _sfx_pool.size()] as AudioStreamPlayer
	_sfx_index += 1
	player.stream = next
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()

func play_ui_blip() -> void:
	play_sfx("sfx_ui_blip", -8.0)

func play_ui_confirm() -> void:
	play_sfx("sfx_ui_confirm", -5.0)

func _fade(player: AudioStreamPlayer, target_db: float, duration: float, stop_after: bool = false) -> void:
	var tween := create_tween()
	tween.tween_property(player, "volume_db", target_db, maxf(duration, 0.01))
	if stop_after:
		tween.tween_callback(player.stop)

func stop_all() -> void:
	_music.stop()
	_ambience.stop()
	for player in _sfx_pool:
		(player as AudioStreamPlayer).stop()
