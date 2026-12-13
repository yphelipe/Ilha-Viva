extends RefCounted
## MM57 | Encontro opcional na Ponta da Costa.
## Usa Teo, o Diario e os tres marcos fisicos da MM56. Sem itens ou arte novos.
## Um unico bonus de amizade; progresso persiste nas stats do save atual.
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const CHAVE := "pc_teo_encontro"
const VISITA := "especial:teo_ponta"
const NOTAS := ["pc_placa_ponta", "pc_placa_mirante", "pc_placa_bosque"]

static func lidas(stats: Dictionary) -> int:
	var n := 0
	for id in NOTAS:
		if stats.has("memoria_lugar_" + id):
			n += 1
	return n

static func presente(s: Object) -> bool:
	if s.loc != "fazenda" or not s.vizinhos.estado.has("teo"):
		return false
	if not s.vizinhos.presente("teo") or s.vizinhos.andando("teo"):
		return false
	if s.vizinhos.estado.teo.get("tipo_rotina", "") != VISITA or not s._perto_do_morador("teo"):
		return false
	return s.lay.regiao(s.vizinhos.celula("teo")).get("id", "") == "costa"

static func conversar(s: Object) -> String:
	if not presente(s):
		return ""
	var st: Dictionary = s.prog.stats
	var n := lidas(st)
	if n < 3:
		return "Teo aponta a trilha: \"Meu pai vinha até a ponta para ouvir as marés. Leia as três placas, do caminho, do mirante e do bosque. Faltam %d.\"" % (3 - n)
	if st.has(CHAVE):
		return "Teo observa as ondas: \"Quando a pesca enfraquece, deixo a margem descansar. O bosque também precisa do seu tempo.\""
	st[CHAVE] = s.day
	s.vizinhos._ganha("teo", 15)
	return "Teo abre o antigo caderno do pai: \"Você encontrou os três caminhos. Agora temos como cuidar da costa sem esgotar tudo num só lugar.\" Vocês ganham 15 pontos de amizade."

static func validar(st: Dictionary, dia: int) -> bool:
	if not st.has(CHAVE):
		return true
	if not Solo.inteiro(st[CHAVE], 1, dia):
		return false
	for id in NOTAS:
		var k: String = "memoria_lugar_" + id
		if not st.has(k) or not Solo.inteiro(st[k], 1, int(st[CHAVE])):
			return false
	return true
