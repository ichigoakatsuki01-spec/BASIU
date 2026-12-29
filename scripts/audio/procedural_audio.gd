extends Node
## Agente 4 — Generador de audio procedural (Autoload: ProceduralAudio).
## Sintetiza motor V8 según velocidad, silbido de nitro y golpes graves de horror
## sin depender de archivos de audio externos.

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _phase: float = 0.0
var _engine_freq: float = 65.0
var _nitro_boost: bool = false
var _horror_sting_timer: float = 0.0
var _sample_rate: float = 22050.0


func _ready() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	gen.buffer_length = 0.12

	_player = AudioStreamPlayer.new()
	_player.stream = gen
	_player.volume_db = -14.0
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback()


func update_engine(speed_kmh: float, nitro_active: bool) -> void:
	_engine_freq = clampf(55.0 + speed_kmh * 1.15, 55.0, 290.0)
	_nitro_boost = nitro_active


func play_horror_sting() -> void:
	_horror_sting_timer = 0.65


func _process(delta: float) -> void:
	if not _playback:
		return
	if _horror_sting_timer > 0.0:
		_horror_sting_timer = maxf(0.0, _horror_sting_timer - delta)

	var frames_available := _playback.get_frames_available()
	for i in range(frames_available):
		var freq := _engine_freq * (1.32 if _nitro_boost else 1.0)
		var inc := freq / _sample_rate
		_phase = fmod(_phase + inc, 1.0)

		# Onda diente de sierra suavizada para motor arcade
		var sample := ((_phase * 2.0) - 1.0) * 0.28
		if _nitro_boost:
			sample += randf_range(-0.08, 0.08)
		if _horror_sting_timer > 0.0:
			sample += sin(_phase * TAU * 0.45) * 0.45 * _horror_sting_timer

		_playback.push_frame(Vector2(sample, sample))
