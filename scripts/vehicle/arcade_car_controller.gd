extends CharacterBody3D
class_name ArcadeCarController
## Agente 1 — Controlador arcade 3D sin asistencias de conducción.
## Incluye manejo ajustado (tighter handling), drift para cargar nitro,
## saltos en carreteras rotas, trucos aéreos y detección de takedowns.

signal speed_changed(speed_kmh: float)
signal nitro_changed(nitro_pct: float, is_active: bool)
signal air_trick_performed(trick_name: String, bonus_nitro: float)
signal takedown_scored(target_name: String)
signal shake_requested(intensity: float, duration: float)

@export_group("Conducción Sin Asistencias")
@export var max_speed: float = 52.0
@export var nitro_max_speed: float = 74.0
@export var acceleration: float = 34.0
@export var brake_force: float = 48.0
@export var reverse_max_speed: float = 18.0
@export var steer_speed: float = 2.65
@export var drift_steer_multiplier: float = 1.48
@export var lateral_grip: float = 8.5
@export var drift_grip: float = 2.4
@export var gravity_force: float = 30.0

@export_group("Nitro y Trucos")
@export var nitro_charge_rate: float = 26.0
@export var nitro_drain_rate: float = 28.0
@export var takedown_min_speed: float = 28.0

var current_nitro: float = 35.0
var is_drifting: bool = false
var is_nitro_active: bool = false
var is_possessed: bool = false
var air_time: float = 0.0
var spin_angle: float = 0.0
var is_performing_trick: bool = false
var last_safe_transform: Transform3D

@onready var chassis_visual: Node3D = $ChassisVisual
@onready var camera_rig: Node3D = $CameraRig
@onready var chase_camera: Camera3D = $CameraRig/ChaseCamera

var _shake_timer: float = 0.0
var _shake_intensity: float = 0.0
var _base_cam_pos: Vector3


func _ready() -> void:
	add_to_group("player_vehicle")
	last_safe_transform = global_transform
	if chase_camera:
		_base_cam_pos = chase_camera.position


func _physics_process(delta: float) -> void:
	var throttle := Input.get_axis("brake", "accelerate")
	var steer_input := Input.get_axis("steer_right", "steer_left")
	if is_possessed:
		# Modo Posesión de Malakor: inversión sutil de dirección temporal
		steer_input = -steer_input

	var want_drift := Input.is_action_pressed("drift")
	var want_nitro := Input.is_action_pressed("nitro")

	# Guardar posición segura en pista cuando toca suelo estable
	if is_on_floor():
		if air_time > 0.45:
			_on_landing()
		air_time = 0.0
		_handle_ground_movement(delta, throttle, steer_input, want_drift, want_nitro)
	else:
		air_time += delta
		_handle_air_movement(delta, steer_input)

	move_and_slide()
	_check_takedown_collisions()
	_update_visuals_and_camera(delta, steer_input)

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var kmh := horiz_speed * 3.6
	emit_signal("speed_changed", kmh)
	emit_signal("nitro_changed", current_nitro, is_nitro_active)

	if ProceduralAudio:
		ProceduralAudio.update_engine(kmh, is_nitro_active)


func _handle_ground_movement(delta: float, throttle: float, steer_input: float, want_drift: bool, want_nitro: bool) -> void:
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var forward_speed := velocity.dot(forward)
	var lateral_speed := velocity.dot(right)

	# Sin asistencias: si el jugador gira fuerte o mantiene drift a velocidad, derrapa
	is_drifting = want_drift and absf(forward_speed) > 12.0 and absf(steer_input) > 0.05

	# Activación de Nitro
	is_nitro_active = want_nitro and current_nitro > 1.0 and throttle >= 0.0
	if is_nitro_active:
		current_nitro = maxf(0.0, current_nitro - nitro_drain_rate * delta)
		request_shake(0.08, 0.1)
	elif is_drifting:
		current_nitro = minf(100.0, current_nitro + nitro_charge_rate * delta)

	# Giro ajustado (tighter handling)
	var speed_factor := clampf(absf(forward_speed) / 14.0, 0.0, 1.0)
	var steer_dir := 1.0 if forward_speed >= -0.5 else -1.0
	var turn_rate := steer_speed * (drift_steer_multiplier if is_drifting else 1.0)
	rotate_y(steer_input * turn_rate * speed_factor * steer_dir * delta)

	# Recalcular ejes tras rotar
	forward = -global_transform.basis.z
	right = global_transform.basis.x

	# Aceleración / Frenado
	var target_max := nitro_max_speed if is_nitro_active else max_speed
	var accel_val := acceleration * (1.55 if is_nitro_active else 1.0)

	if throttle > 0.0:
		forward_speed = move_toward(forward_speed, target_max * throttle, accel_val * delta)
	elif throttle < 0.0:
		if forward_speed > 1.5:
			forward_speed = move_toward(forward_speed, 0.0, brake_force * delta)
		else:
			forward_speed = move_toward(forward_speed, -reverse_max_speed, acceleration * 0.7 * delta)
	else:
		forward_speed = move_toward(forward_speed, 0.0, 14.0 * delta)

	# Fricción lateral (baja en drift, alta en manejo normal)
	var grip := drift_grip if is_drifting else lateral_grip
	lateral_speed = move_toward(lateral_speed, 0.0, grip * delta * 6.0)

	var new_horiz := forward * forward_speed + right * lateral_speed
	velocity.x = new_horiz.x
	velocity.z = new_horiz.z
	velocity.y = -2.0


func _handle_air_movement(delta: float, steer_input: float) -> void:
	is_drifting = false
	velocity.y -= gravity_force * delta

	if Input.is_action_just_pressed("air_trick") and not is_performing_trick and air_time > 0.12:
		is_performing_trick = true
		spin_angle = 0.0
		current_nitro = minf(100.0, current_nitro + 22.0)
		emit_signal("air_trick_performed", "GIRO 360° INFERNAL", 22.0)

	if is_performing_trick and chassis_visual:
		var step := TAU * 2.2 * delta
		spin_angle += step
		chassis_visual.rotation.y += step
		if spin_angle >= TAU:
			chassis_visual.rotation.y = 0.0
			is_performing_trick = false
	else:
		rotate_y(steer_input * 0.85 * delta)


func _on_landing() -> void:
	is_performing_trick = false
	if chassis_visual:
		chassis_visual.rotation.y = 0.0
	request_shake(0.22, 0.22)


func _check_takedown_collisions() -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed < takedown_min_speed:
		return

	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider and collider.is_in_group("rival_vehicle"):
			if collider.has_method("apply_takedown"):
				collider.apply_takedown(velocity.normalized() * 26.0)
			current_nitro = minf(100.0, current_nitro + 35.0)
			emit_signal("takedown_scored", collider.name)
			request_shake(0.32, 0.3)


func launch_ramp(boost_up: float, boost_forward: float) -> void:
	var forward := -global_transform.basis.z
	velocity.y = boost_up
	velocity.x += forward.x * boost_forward
	velocity.z += forward.z * boost_forward
	request_shake(0.16, 0.18)


func mark_safe_checkpoint(xform: Transform3D) -> void:
	last_safe_transform = xform


func respawn_on_track() -> void:
	global_transform = last_safe_transform
	velocity = Vector3.ZERO
	is_performing_trick = false
	if chassis_visual:
		chassis_visual.rotation = Vector3.ZERO


func set_possessed(active: bool) -> void:
	is_possessed = active


func request_shake(intensity: float, duration: float) -> void:
	emit_signal("shake_requested", intensity, duration)
	if GameSettings and not GameSettings.screen_shake_enabled:
		return
	_shake_intensity = maxf(_shake_intensity, intensity)
	_shake_timer = maxf(_shake_timer, duration)


func _update_visuals_and_camera(delta: float, steer_input: float) -> void:
	if chassis_visual and not is_performing_trick:
		var target_roll := -steer_input * (0.18 if is_drifting else 0.08)
		chassis_visual.rotation.z = lerpf(chassis_visual.rotation.z, target_roll, delta * 9.0)

	if chase_camera:
		var target_fov := 86.0 if is_nitro_active else 72.0
		chase_camera.fov = lerpf(chase_camera.fov, target_fov, delta * 6.0)
		if _shake_timer > 0.0 and (not GameSettings or GameSettings.screen_shake_enabled):
			_shake_timer -= delta
			chase_camera.position = _base_cam_pos + Vector3(
				randf_range(-_shake_intensity, _shake_intensity),
				randf_range(-_shake_intensity, _shake_intensity),
				0.0
			)
		else:
			_shake_intensity = 0.0
			chase_camera.position = chase_camera.position.lerp(_base_cam_pos, delta * 12.0)
