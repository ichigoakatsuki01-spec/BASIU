extends CanvasLayer
class_name RaceHUD
## Agente 3 — HUD de carrera en español: velocímetro, barra de nitro,
## espejo retrovisor embrujado, subtítulos del Monstruo Devorador,
## overlay VHS y menú de pausa con toggle de screen-shake.

@onready var speed_label: Label = $Root/BottomRight/SpeedLabel
@onready var nitro_bar: ProgressBar = $Root/BottomRight/NitroBar
@onready var mirror_panel: PanelContainer = $Root/HauntedMirror
@onready var mirror_label: Label = $Root/HauntedMirror/MirrorLabel
@onready var horror_label: Label = $Root/HorrorBanner
@onready var vhs_overlay: ColorRect = $VHSOverlay
@onready var pause_menu: PanelContainer = $Root/PauseMenu
@onready var pause_shake_toggle: CheckButton = $Root/PauseMenu/VBox/ShakeToggle

var _banner_timer: float = 0.0
var _haunted_active: bool = false


func _ready() -> void:
	if pause_menu:
		pause_menu.visible = false
	if horror_label:
		horror_label.text = ""
	if GameSettings:
		if vhs_overlay:
			vhs_overlay.visible = GameSettings.vhs_effect_enabled
		if pause_shake_toggle:
			pause_shake_toggle.button_pressed = GameSettings.screen_shake_enabled


func bind_vehicle(car: ArcadeCarController) -> void:
	car.speed_changed.connect(_on_speed_changed)
	car.nitro_changed.connect(_on_nitro_changed)
	car.air_trick_performed.connect(_on_air_trick)
	car.takedown_scored.connect(_on_takedown)


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause_game"):
		_toggle_pause()

	if _banner_timer > 0.0:
		_banner_timer -= delta
		if _banner_timer <= 0.0 and horror_label:
			horror_label.text = ""

	if _haunted_active and mirror_label:
		mirror_label.modulate = Color(1.0, 0.25, 0.25) if int(Time.get_ticks_msec() / 160) % 2 == 0 else Color(0.85, 0.85, 0.95)


func _on_speed_changed(kmh: float) -> void:
	if speed_label:
		speed_label.text = "%d KM/H" % int(round(kmh))


func _on_nitro_changed(nitro_pct: float, is_active: bool) -> void:
	if nitro_bar:
		nitro_bar.value = nitro_pct
		nitro_bar.modulate = Color(1.0, 0.45, 0.15) if is_active else Color(0.2, 0.85, 1.0)


func _on_air_trick(trick_name: String, bonus_nitro: float) -> void:
	show_event_banner("✨ %s (+%d%% NITRO)" % [trick_name, int(bonus_nitro)])


func _on_takedown(target_name: String) -> void:
	show_event_banner("💥 ¡TAKEDOWN A %s! (+35%% NITRO)" % target_name.to_upper())


func show_event_banner(msg: String) -> void:
	if horror_label:
		horror_label.text = msg
		_banner_timer = 3.2


func show_horror_message(msg: String) -> void:
	show_event_banner("👁️ " + msg)


func set_haunted_mirror(possessed: bool) -> void:
	_haunted_active = possessed
	if mirror_label:
		mirror_label.text = "👁️ ESPEJO EMBRUJADO: ¡MALAKOR TE POSEE!" if possessed else "ESPEJO RETROVISOR — PISTA DESPEJADA"
	if vhs_overlay and vhs_overlay.material is ShaderMaterial:
		(vhs_overlay.material as ShaderMaterial).set_shader_parameter("glitch_intensity", 0.75 if possessed else 0.05)


func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	if pause_menu:
		pause_menu.visible = paused


func _on_resume_pressed() -> void:
	_toggle_pause()


func _on_shake_toggled(toggled_on: bool) -> void:
	if GameSettings:
		GameSettings.screen_shake_enabled = toggled_on


func _on_back_to_lobby_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/lobby/lobby_main.tscn")
