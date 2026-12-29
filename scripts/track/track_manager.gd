extends Node3D
class_name TrackManager
## Agente 2 — Gestor modular de pista, saltos en carreteras rotas,
## límites fuera de pista (para el Monstruo Devorador) y portales al Inframundo.

signal player_went_offtrack(player: Node3D)
signal player_returned_to_track(player: Node3D)
signal underworld_portal_entered(player: Node3D)

@export var track_name: String = "Autopista Necro"
@export var track_half_width: float = 13.0
@export var ramp_up_boost: float = 15.5
@export var ramp_forward_boost: float = 12.0

var _is_in_underworld: bool = false
var _player_offtrack: bool = false

@onready var player_car: ArcadeCarController = $PlayerCar
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var devourer: DevourerMonster = $DevourerMonster
@onready var malakor: MalakorBoss = $MalakorBoss
@onready var race_hud: RaceHUD = $RaceHUD


func _ready() -> void:
	if player_car and race_hud:
		race_hud.bind_vehicle(player_car)
	if devourer and race_hud:
		devourer.devour_taunt.connect(race_hud.show_horror_message)
	if malakor and race_hud:
		malakor.boss_taunt.connect(race_hud.show_horror_message)
		malakor.possession_toggled.connect(race_hud.set_haunted_mirror)
	if malakor and player_car:
		malakor.target_player = player_car


func _physics_process(_delta: float) -> void:
	if not player_car:
		return

	# Comprobación rápida de fuera de pista (eje X respecto al trazado principal)
	var offtrack_now := absf(player_car.global_position.x) > track_half_width
	if offtrack_now and not _player_offtrack:
		_player_offtrack = true
		emit_signal("player_went_offtrack", player_car)
		if devourer:
			devourer.trigger_hunt(player_car)
	elif not offtrack_now and _player_offtrack:
		_player_offtrack = false
		emit_signal("player_returned_to_track", player_car)
		if devourer:
			devourer.cancel_hunt()
	elif not offtrack_now and player_car.is_on_floor():
		# Registrar último punto seguro dentro de la pista
		player_car.mark_safe_checkpoint(player_car.global_transform)


func _on_broken_ramp_body_entered(body: Node3D) -> void:
	if body is ArcadeCarController:
		body.launch_ramp(ramp_up_boost, ramp_forward_boost)
		if race_hud:
			race_hud.show_event_banner("¡SALTO EN CARRETERA ROTA! Pulsa [E] para truco aéreo")


func _on_underworld_portal_body_entered(body: Node3D) -> void:
	if body is ArcadeCarController:
		_is_in_underworld = not _is_in_underworld
		emit_signal("underworld_portal_entered", body)
		_apply_underworld_atmosphere(_is_in_underworld)
		if race_hud:
			var msg := "🔥 HAS ENTRADO AL INFRAMUNDO — ¡CUIDADO CON MALAKOR!" if _is_in_underworld else "🌑 REGRESASTE A LA AUTOPISTA NECRO"
			race_hud.show_event_banner(msg)
		if ProceduralAudio:
			ProceduralAudio.play_horror_sting()


func _apply_underworld_atmosphere(in_underworld: bool) -> void:
	if not world_env or not world_env.environment:
		return
	var env := world_env.environment
	if in_underworld:
		env.fog_light_color = Color(0.55, 0.06, 0.08)
		env.ambient_light_color = Color(0.65, 0.12, 0.15)
	else:
		env.fog_light_color = Color(0.08, 0.09, 0.16)
		env.ambient_light_color = Color(0.2, 0.24, 0.36)
