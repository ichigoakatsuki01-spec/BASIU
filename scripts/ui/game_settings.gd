extends Node
## Agente 3 — Configuración global (Autoload: GameSettings).
## Controla el toggle de screen-shake, efecto VHS y pista seleccionada.

signal screen_shake_changed(enabled: bool)
signal vhs_changed(enabled: bool)

var screen_shake_enabled: bool = true:
	set(value):
		screen_shake_enabled = value
		emit_signal("screen_shake_changed", value)

var vhs_effect_enabled: bool = true:
	set(value):
		vhs_effect_enabled = value
		emit_signal("vhs_changed", value)

var selected_track_path: String = "res://scenes/tracks/track_necro_highway.tscn"
var available_tracks: Array[Dictionary] = [
	{
		"name": "Autopista Necro (Fase 1)",
		"scene": "res://scenes/tracks/track_necro_highway.tscn",
		"boss": "Malakor"
	},
	{
		"name": "Puente del Abismo (Próximamente)",
		"scene": "res://scenes/tracks/track_necro_highway.tscn",
		"boss": "Vexis"
	}
]
