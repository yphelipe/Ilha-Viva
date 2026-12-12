extends RefCounted
## Registros de campo opcionais. Cada ecossistema pode ser observado uma vez por estação.
const D = preload("res://scripts/sim/defs.gd")
const PONTOS := {
	"clareira":["Lêmures",420,660,"Ao sol, comem tamarindo e deixam sementes pela trilha."],
	"pomar":["Camaleões",780,1020,"Entre as folhas, uma língua rápida apanha os insetos."],
	"nascente":["Alevinos",360,1080,"Sob as raízes, os filhotes encontram larvas e abrigo."]
}
const MARCA := "campo_ria_"
const RELATO := "campo_ria_relato"
const FEIRA := "campo_ria_feira"
const ROTACAO := "campo_ria_rotacao"

static func ciclo(dia: int) -> int:
	return (dia-1)/D.DIAS_ESTACAO

static func feito(s: Object, chave: String) -> bool:
	var data := int(s.prog.stats.get(chave,0))
	return data > 0 and ciclo(data) == ciclo(s.day)

static func total(s: Object) -> int:
	var n := 0
	for id in PONTOS:
		if feito(s,MARCA+id):
			n += 1
	return n

static func perto(s: Object, id: String) -> bool:
	if s.loc != "fazenda" or not s.lay.mundo.destinos.has(id):
		return false
	var xy: Array = s.lay.mundo.destinos[id]
	return s.celula().distance_squared_to(Vector2i(xy[0],xy[1])) <= 2

static func condicao(s: Object, id: String) -> String:
	if feito(s,MARCA+id):
		return "Registrado"
	var p: Array = PONTOS[id]
	if id != "nascente" and s.clima in ["chuva","neve"]:
		return "Aguarde tempo seco"
	if s.minute < p[1] or s.minute >= p[2]:
		return "Das %dh às %dh" % [p[1]/60,p[2]/60]
	return "Observar" if perto(s,id) else "Seguir trilha"

static func observar(s: Object, id: String) -> bool:
	if s.carreira.is_empty() or not PONTOS.has(id) or condicao(s,id) != "Observar":
		return false
	s.prog.stats[MARCA+id] = s.day
	s.vizinhos._ganha("ria",15)
	if s.guia.destino == id:
		s.guia.definir(s,"")
	return true

static func contexto(s: Object) -> Dictionary:
	var id: String = s.guia.destino
	if not s.carreira.is_empty() and PONTOS.has(id) and condicao(s,id) == "Observar":
		return {"tipo":"observar_ria","ok":true,"rotulo":"Observar "+PONTOS[id][0],"habitat":id}
	return {}

## A ficha é enviada mesmo fora da feira. Não obriga o jogador a perder uma estação.
static func enviar(s: Object) -> String:
	if s.carreira.is_empty() or total(s) != PONTOS.size() or feito(s,RELATO):
		return ""
	s.prog.stats[RELATO] = s.day
	s.vizinhos._ganha("ria",55)
	if not s.prog.stats.has(ROTACAO):
		s.prog.stats[ROTACAO] = s.day
		return "Ria ensinou rotação. Alterne culturas para poupar o solo."
	return "Ria arquivou os três registros da estação. +55 amizade"

static func feira(s: Object) -> bool:
	if s.carreira.is_empty() or not s.feira_aberta() or not perto(s,"praca") or total(s)==0 or feito(s,FEIRA):
		return false
	s.prog.stats[FEIRA] = s.day
	s.vizinhos._ganha("ria",30)
	return true

static func validar(st: Dictionary, dia: int) -> bool:
	for k in st:
		if not String(k).begins_with(MARCA):
			continue
		if not (k in [RELATO,FEIRA,ROTACAO] or String(k).trim_prefix(MARCA) in PONTOS):
			return false
		if not (st[k] is int or st[k] is float) or int(st[k]) != st[k] or st[k] < 1 or st[k] > dia:
			return false
	if st.has(RELATO) != st.has(ROTACAO) or st.get(RELATO,0) < st.get(ROTACAO,0):
		return false
	if st.has(RELATO):
		for id in PONTOS:
			var data := int(st.get(MARCA+id,0))
			if data < 1 or (data > st[RELATO] and ciclo(data)==ciclo(st[RELATO])) or ciclo(data)<ciclo(st[RELATO]):
				return false
	return true
