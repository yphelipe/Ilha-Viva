extends RefCounted
## Restauração ribeirinha. A visita ao rancho apresenta o projeto, sem cobrança.
## Cada trecho recuperado reduz parte do déficit do estoque costeiro.
const Lagoa = preload("res://scripts/sim/lagoa_peixes.gd")
const INICIO := "vale_visita"
const TRECHOS := {"nascente":"Fonte do vale","curva":"Curva do rio","foz":"Foz"}
const PREFIXO := "vale_plantio_"
const RECUPERACAO := 0.01

static func validar(st: Dictionary, dia: int) -> bool:
	var inicio := int(st.get(INICIO,0))
	if st.has(INICIO) and (inicio < 1 or inicio > dia):
		return false
	for k in st:
		if k.begins_with(PREFIXO):
			if not k.trim_prefix(PREFIXO) in TRECHOS or inicio == 0 or int(st[k]) < inicio or int(st[k]) > dia:
				return false
	return true

static func maduro(st: Dictionary, dia: int, trecho: String) -> bool:
	return st.has(PREFIXO+trecho) and int(st[PREFIXO+trecho]) < dia

static func total(st: Dictionary, dia: int) -> int:
	var n := 0
	for t in TRECHOS:
		if maduro(st,dia,t):
			n += 1
	return n

static func recuperar(estoque: Dictionary, st: Dictionary, dia: int) -> void:
	var taxa := RECUPERACAO * total(st,dia)
	if taxa == 0:
		return
	for especie in Lagoa.ESPECIES:
		var teto := Lagoa.capacidade(especie,0)
		estoque[especie] = lerpf(float(estoque[especie]),teto,taxa)

static func contexto(s: Object, obj: String) -> Dictionary:
	var st: Dictionary = s.prog.stats
	if obj == "vs_posto":
		if not st.has(INICIO):
			return {"tipo":"conhecer_vale","rotulo":"Projeto das margens","ok":true}
		for t in TRECHOS:
			if not st.has(PREFIXO+t):
				return leitura("Próxima placa: %s. Use o regador e 2 madeiras." % TRECHOS[t])
		return leitura("Margens recuperadas: %d/3. A enseada se recupera à noite." % total(st,s.day))
	var trecho := obj.trim_prefix("vs_")
	if not obj.begins_with("vs_") or not trecho in TRECHOS:
		return {}
	if not st.has(INICIO):
		return leitura("Procure o varal de peixes no Rancho da Foz.")
	if st.has(PREFIXO+trecho):
		return leitura("Os juncos protegem os peixes jovens." if maduro(st,s.day,trecho) else "Amanhã as mudas estarão firmes.")
	if s.tool_name() != "regador":
		return leitura("Equipe o regador. Duas madeiras protegem as mudas.")
	var agua := 0 if s.clima == "chuva" else 3
	var texto := "Plantar: 2 madeiras + %d água" % agua if agua else "Plantar: 2 madeiras"
	if s.estacao() == 3:
		return {"tipo":"recuperar_margem","rotulo":"Solo congelado","ok":false}
	if int(s.inv.get("madeira",0)) < 2 or s.water < agua:
		return {"tipo":"recuperar_margem","rotulo":"Precisa: 2 madeiras, %d água" % agua,"ok":false}
	return {"tipo":"recuperar_margem","rotulo":texto,"ok":true,"trecho":trecho,"agua":agua}

static func leitura(texto: String) -> Dictionary:
	return {"tipo":"ler","rotulo":"Ver margem","ok":true,"texto":texto}
