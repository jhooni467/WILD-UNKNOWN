extends Node

signal objective_changed(title: String, detail: String)
signal notification_requested(message: String)

var current_shift: int = 1
var current_camera_id: String = "CAM-01"
var signal_mode: String = "COLOR"
var current_season: String = "DRY"
var current_weather: String = "CLEAR"

var shift_started: bool = false
var briefing_read: bool = false
var water_point_checked: bool = false
var observed_animal_ids: Array[String] = []
var observation_log: Array[String] = []

var objective_title: String = "Lee el parte de turno"
var objective_detail: String = "Busca el portapapeles en la estación de campo."

var field_return_position: Vector3 = Vector3.ZERO
var field_return_rotation: float = 0.0
var field_return_pitch: float = 0.0
var has_field_return_state: bool = false

var observation_count: int:
	get:
		return observed_animal_ids.size()

func start_new_shift() -> void:
	shift_started = true
	briefing_read = false
	water_point_checked = false
	observed_animal_ids.clear()
	observation_log.clear()
	objective_title = "Lee el parte de turno"
	objective_detail = "Busca el portapapeles en la estación de campo."
	objective_changed.emit(objective_title, objective_detail)

func read_shift_briefing() -> void:
	if briefing_read:
		notify("El parte de turno ya está revisado.")
		return
	briefing_read = true
	objective_title = "Observa a los animales"
	objective_detail = "Registra la actividad de dos animales en la sabana. Acércate y usa OBSERVAR."
	objective_changed.emit(objective_title, objective_detail)
	notify("Turno iniciado. Primera ronda: observa dos animales.")

func record_animal_observation(animal_id: String, species: String) -> void:
	if not briefing_read:
		notify("Primero debes leer el parte de turno en la estación.")
		return
	if observed_animal_ids.has(animal_id):
		notify("Ya registraste a este animal.")
		return
	observed_animal_ids.append(animal_id)
	var readable_species := "jirafa" if species.to_lower() == "giraffe" else "cebra"
	observation_log.append("%s · %s" % [animal_id, readable_species.capitalize()])
	notify("Observación registrada: %s." % animal_id)
	if observed_animal_ids.size() >= 2:
		objective_title = "Revisa el punto de agua"
		objective_detail = "Comprueba el suministro junto a la charca oeste."
	else:
		objective_title = "Observa a los animales (1/2)"
		objective_detail = "Ya registraste un animal. Busca otro individuo y observa su comportamiento."
	objective_changed.emit(objective_title, objective_detail)

func check_water_point() -> void:
	if not briefing_read:
		notify("Consulta primero el parte de turno.")
		return
	if observed_animal_ids.size() < 2:
		notify("Completa primero dos observaciones de fauna.")
		return
	if water_point_checked:
		notify("El punto de agua ya está revisado.")
		return
	water_point_checked = true
	objective_title = "Ronda completada"
	objective_detail = "El sector A está revisado. Puedes volver a la estación y consultar las cámaras."
	objective_changed.emit(objective_title, objective_detail)
	notify("Ronda completada. Buen trabajo.")

func notify(message: String) -> void:
	notification_requested.emit(message)
