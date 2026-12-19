extends Node
## Piloto opcional para a estrada da fazenda. Coordenadas em células do terreno.
## Chamar observar após mover o jogador. Reiniciar em carga, porta ou teleporte.
signal cruzou(origem: StringName, destino: StringName)
var anterior := Vector2.INF
var lado := 0
var efeito: Tween
var camada: CanvasItem
var cor_base := Color.WHITE

func reiniciar(pos: Vector2, mundo: CanvasItem = null) -> void:
	_restaurar()
	camada = mundo
	anterior = pos
	lado = -1 if pos.x < 40.0 else 1

func observar(pos: Vector2) -> void:
	if anterior == Vector2.INF or anterior.distance_to(pos) > 1.5:
		reiniciar(pos, camada)
		return
	var prox := -1 if pos.x <= 39.5 else (1 if pos.x >= 40.5 else lado)
	var estrada := pos.y >= 19 and pos.y < 23 and anterior.y >= 19 and anterior.y < 23
	anterior = pos
	if prox == lado:
		return
	lado = prox
	if not estrada:
		return
	var origem := &"fazenda" if lado > 0 else &"vila"
	var destino := &"vila" if lado > 0 else &"fazenda"
	_restaurar()
	if is_instance_valid(camada):
		cor_base = camada.modulate
		efeito = create_tween()
		efeito.tween_property(camada, "modulate", cor_base.darkened(0.65), 0.12)
		efeito.tween_property(camada, "modulate", cor_base, 0.16)
		efeito.tween_callback(func(): efeito = null)
	cruzou.emit(origem, destino)

func _restaurar() -> void:
	if efeito != null:
		efeito.kill()
		efeito = null
		if is_instance_valid(camada):
			camada.modulate = cor_base

func _exit_tree() -> void:
	_restaurar()
