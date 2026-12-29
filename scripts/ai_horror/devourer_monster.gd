extends Node3D
class_name DevourerMonster
## Agente 4 — Monstruo Devorador fuera de pista.
## SOLO ataca y devora autos que salen del trazado, lanzando burlas en español.

signal devour_taunt(message: String)

@export var grace_time_offtrack: float = 1.65

const TAUNTS: Array[String] = [
	"¿Te saliste del asfalto? ¡Tu chasis sabe a miedo!",
	"Sin asistencias y sin pista... ¡delicioso!",
	"El asfalto era tu única salvación, piloto.",
	"¡Jajaja! Otro auto tragado por la oscuridad fuera de pista."
]

var _hunting_target: ArcadeCarController = null
var _offtrack_timer: float = 0.0


func trigger_hunt(player: ArcadeCarController) -> void:
	_hunting_target = player
	_offtrack_timer = 0.0
	emit_signal("devour_taunt", "¡FUERA DE PISTA! El Monstruo Devorador te está acechando...")
	if ProceduralAudio:
		ProceduralAudio.play_horror_sting()


func cancel_hunt() -> void:
	_hunting_target = null
	_offtrack_timer = 0.0


func _process(delta: float) -> void:
	if not _hunting_target:
		return
	_offtrack_timer += delta
	if _offtrack_timer >= grace_time_offtrack:
		_devour_target()


func _devour_target() -> void:
	var taunt := TAUNTS[randi() % TAUNTS.size()]
	emit_signal("devour_taunt", "MONSTRUO DEVORADOR: \"%s\"" % taunt)
	if ProceduralAudio:
		ProceduralAudio.play_horror_sting()
	_hunting_target.request_shake(0.55, 0.45)
	_hunting_target.respawn_on_track()
	cancel_hunt()
