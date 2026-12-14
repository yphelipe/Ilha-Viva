extends SceneTree
# godot --headless --path godot --script res://tests/qa_corredor_bento.gd
const Layout = preload("res://scripts/sim/layout.gd")
var erros := 0

func verificar(ok: bool, descricao: String) -> void:
	if not ok:
		erros += 1
		push_error(descricao)

func _init() -> void:
	var mapa = Layout.carregar()
	var sala := "oficina"
	var rota := [Vector2i(11,8), Vector2i(10,8), Vector2i(10,7), Vector2i(10,6), Vector2i(10,5), Vector2i(10,4), Vector2i(11,4)]
	for sentido in range(2):
		for c in rota:
			verificar(not mapa.sala_bloqueada(c, sala), "Passagem bloqueada em " + str(c))
		rota.reverse()
	for y in [5,6]:
		verificar(mapa.sala_bloqueada(Vector2i(9,y), sala), "Bancada atravessável")
		verificar(mapa.sala_leitura(Vector2i(10,y), sala) == "", "Leitura sobre piso vazio")
	for x in [5,6]:
		verificar(mapa.sala_leitura(Vector2i(x,6), sala).begins_with("Bancada"), "Leitura ausente")
	for x in [7,8,9]:
		verificar(mapa.sala_conversar(Vector2i(x,6), sala), "Conversa ausente")
	verificar(mapa.sala_encomendas(Vector2i(12,4), sala), "Encomendas ausentes")
	verificar(mapa.sala_saida(Vector2i(11,9), sala), "Saída ausente")
	print("QA_CORREDOR_BENTO erros=", erros)
	quit(1 if erros else 0)
