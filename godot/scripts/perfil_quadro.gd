extends RefCounted
## Apenas APK de depuração. Não grava o save, não altera o passo do motor.
## A fase final mede o intervalo do renderizador, não o tempo de GPU isolado.
var inicio := 0
var fim := 0
var pre := 0
var fase := ""
var titulo := false
var _amostras := {"titulo": [], "marcha": []}
const QUADROS_POR_LINHA := 12

func _init() -> void:
	RenderingServer.frame_pre_draw.connect(_antes)
	RenderingServer.frame_post_draw.connect(_depois)

func iniciar() -> void:
	fase = "titulo" if titulo else ""
	inicio = Time.get_ticks_usec()

func terminar() -> void:
	fim = Time.get_ticks_usec()

func _antes() -> void:
	if fase != "":
		pre = Time.get_ticks_usec()

func _depois() -> void:
	if fase == "":
		return
	var agora := Time.get_ticks_usec()
	if inicio <= fim and fim <= pre and pre <= agora and _amostras[fase].size() < 120:
		_amostras[fase].append([fim - inicio, pre - fim, agora - pre])
	fase = ""

func publicar(nome: String) -> void:
	# Publicar só depois do último intervalo. Uma linha com os 120 quadros
	# pode ser truncada no Android. Cada bloco declara posição e total.
	var janela: Array = _amostras[nome]
	var total := janela.size()
	for i in range(0, total, QUADROS_POR_LINHA):
		var bloco := janela.slice(i, mini(i + QUADROS_POR_LINHA, total))
		print("ILHA_VIVA_ETAPAS ", nome, " ", i, "/", total, " ", JSON.stringify(bloco))
	janela.clear()
