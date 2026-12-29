extends CharacterBody3D
class_name MalakorBoss
## Agente 4 — Jefe Malakor: duelo en pista, modo Posesión y resistencia a takedowns.

signal boss_taunt(message: String)
signal possession_toggled(active: bool)

@export var cruise_speed: float = 44.0
@export var possession_interval: float = 14.0
@export var possession_duration: float = 3.5

var target_player: ArcadeCarController = null
var _possession_cd: float = 9.0
var _possession_active_timer: float = 0.0
var _stunned_timer: float = 0.0


func _ready() -> void:
	add_to_group("rival_vehicle")
	_build_placeholder_mesh()


func _build_placeholder_mesh() -> void:
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.4, 1.1, 4.9)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.02, 0.18)
	mat.emission_enabled = true
	mat.emission = Color(0.9, 0.08, 0.25)
	mat.emission_energy_multiplier = 1.4
	box.material = mat
	mesh_inst.mesh = box
	add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	col.shape = shape
	add_child(col)


func _physics_process(delta: float) -> void:
	if _stunned_timer > 0.0:
		_stunned_timer -= delta
		velocity = velocity.move_toward(Vector3.ZERO, 22.0 * delta)
		move_and_slide()
		return

	# Avance agresivo de Malakor por la pista (-Z)
	var desired_x := 0.0
	if target_player:
		desired_x = clampf(target_player.global_position.x * 0.7, -9.0, 9.0)
	var steer_x := clampf(desired_x - global_position.x, -6.0, 6.0)
	velocity = Vector3(steer_x * 2.2, 0.0, -cruise_speed)
	move_and_slide()

	# Ciclo de Modo Posesión
	if _possession_active_timer > 0.0:
		_possession_active_timer -= delta
		if _possession_active_timer <= 0.0:
			_end_possession()
	else:
		_possession_cd -= delta
		if _possession_cd <= 0.0 and target_player:
			_start_possession()


func _start_possession() -> void:
	_possession_active_timer = possession_duration
	_possession_cd = possession_interval
	if target_player:
		target_player.set_possessed(true)
	emit_signal("possession_toggled", true)
	emit_signal("boss_taunt", "MALAKOR: ¡MODO POSESIÓN! Tus controles me pertenecen...")
	if ProceduralAudio:
		ProceduralAudio.play_horror_sting()


func _end_possession() -> void:
	if target_player:
		target_player.set_possessed(false)
	emit_signal("possession_toggled", false)


func apply_takedown(impulse: Vector3) -> void:
	_stunned_timer = 1.8
	velocity = impulse
	emit_signal("boss_taunt", "MALAKOR: ¡Maldición! ¡Ese impacto no me detendrá!")
