extends Node3D
## Agente 3 — Controlador del Lobby 3D horizontal.
## Auto girando en el centro, meteoritos cayendo, jefes frente a frente,
## selector de pistas y toggle para desactivar el screen-shake.

@onready var showcase_car: Node3D = $ShowcaseCar
@onready var meteor_container: Node3D = $Meteors
@onready var track_option: OptionButton = $LobbyUI/MainPanel/VBox/TrackSelector
@onready var shake_check: CheckButton = $LobbyUI/MainPanel/VBox/ScreenShakeToggle
@onready var vhs_check: CheckButton = $LobbyUI/MainPanel/VBox/VHSToggle
@onready var vhs_overlay: ColorRect = $LobbyUI/VHSOverlay

var _meteors: Array[Dictionary] = []


func _ready() -> void:
	_setup_ui()
	_spawn_meteors()


func _setup_ui() -> void:
	if track_option and GameSettings:
		track_option.clear()
		for t in GameSettings.available_tracks:
			track_option.add_item("%s — Jefe: %s" % [t["name"], t["boss"]])
	if shake_check and GameSettings:
		shake_check.button_pressed = GameSettings.screen_shake_enabled
	if vhs_check and GameSettings:
		vhs_check.button_pressed = GameSettings.vhs_effect_enabled
	if vhs_overlay and GameSettings:
		vhs_overlay.visible = GameSettings.vhs_effect_enabled


func _spawn_meteors() -> void:
	if not meteor_container:
		return
	var mesh := SphereMesh.new()
	mesh.radius = 0.45
	mesh.height = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.32, 0.12)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.25, 0.05)
	mat.emission_energy_multiplier = 2.5
	mesh.material = mat

	for i in range(14):
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.position = Vector3(randf_range(-24.0, 24.0), randf_range(8.0, 28.0), randf_range(-26.0, -6.0))
		meteor_container.add_child(m)
		_meteors.append({
			"node": m,
			"speed": randf_range(9.0, 17.0),
			"drift_x": randf_range(-5.5, -2.5)
		})


func _process(delta: float) -> void:
	if showcase_car:
		showcase_car.rotate_y(0.65 * delta)

	for item in _meteors:
		var node: Node3D = item["node"]
		node.position.y -= item["speed"] * delta
		node.position.x += item["drift_x"] * delta
		if node.position.y < -2.0:
			node.position = Vector3(randf_range(-16.0, 28.0), randf_range(18.0, 30.0), randf_range(-26.0, -6.0))


func _on_play_button_pressed() -> void:
	var idx := track_option.selected if track_option else 0
	var path := "res://scenes/tracks/track_necro_highway.tscn"
	if GameSettings and idx >= 0 and idx < GameSettings.available_tracks.size():
		path = GameSettings.available_tracks[idx]["scene"]
		GameSettings.selected_track_path = path
	get_tree().change_scene_to_file(path)


func _on_screen_shake_toggled(toggled_on: bool) -> void:
	if GameSettings:
		GameSettings.screen_shake_enabled = toggled_on


func _on_vhs_toggled(toggled_on: bool) -> void:
	if GameSettings:
		GameSettings.vhs_effect_enabled = toggled_on
	if vhs_overlay:
		vhs_overlay.visible = toggled_on


func _on_quit_button_pressed() -> void:
	get_tree().quit()
