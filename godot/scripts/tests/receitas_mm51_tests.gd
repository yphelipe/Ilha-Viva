extends SceneTree
## Os seis circuitos produtivos deixam técnicas permanentes no fogão da casa.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const D = preload("res://scripts/sim/defs.gd")
const Prog = preload("res://scripts/sim/progresso.gd")
const R = preload("res://scripts/sim/receitas.gd")
const Tela = preload("res://scripts/ui/cozinha.gd")
const MARCOS := {
	"colheu_nabo":1, "colheu_milho":1, "colheu_abobora":1,
	"horto_abertura":1, "horto_primeira":2, "horto_ultima":2, "horto_entregas":1,
	"mares_primeiro":3, "mares_ultimo":3, "mares_ciclos":1, "mares_memoria":2,
	"redes_obra":1, "redes_primeira":3, "redes_ultima":3, "redes_total":1,
	"frutos_fim":2, "frutos_modo":1, "secador_base":1, "secador_cobertura":1,
	"secador_ultimo":2, "secador_ciclos":1, "queijaria_obra":1, "queijaria_ultima":3,
	"queijaria_destino":2, "queijaria_total":1,
}
var checks := 0
var falhas := 0
var misturas := 0

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		if falhas <= 5:
			push_error(msg)

func nova(modo: String, dificuldade: String) -> Object:
	var s = F.nova_carreira_configurada(P.criar(modo,dificuldade,true))
	s.day = 4
	s.loc = "casa"
	s.pos = F._centro(Vector2i(12,6))
	s.facing = "cima"
	s.tool_idx = D.TOOLS.find("mao")
	for m in Prog.MISSOES:
		s.prog.missoes_ok.append(String(m.id))
	return s

func preparos(r: Dictionary) -> Array:
	var mistos := [r.ing.duplicate()]
	for g in r.grupos:
		var lista := []
		for ing in mistos:
			for item in g.opcoes:
				var parte: Dictionary = ing.duplicate()
				parte[item] = int(g.qtd)
				lista.append(parte)
		mistos = lista
	return mistos

func economia(r: Dictionary, insumos: Dictionary) -> void:
	misturas += 1
	for dificuldade in P.DIFICULDADES:
		var s = nova("vida_livre", dificuldade)
		s.prog.stats.merge(MARCOS,true)
		s.inv.merge(insumos,true)
		if r.cat=="cozinhar":
			for dia in range(1,113):
				s.day=dia
				var q: Dictionary = s.cotacao_receita(r.id)
				var teto := 100 if s.feira_do_dia().is_empty() else 125
				exigir(q.cotavel and q.venda*100 <= teto*q.insumos and q.energia*q.qtd > q.energia_insumos, "%s dia %d %s %s" % [r.id,dia,dificuldade,insumos])
		else:
			exigir(s.valor_item(r.saida,int(r.qtd))==0,"insumo sem revenda")
		s.day=4
		var ouro: int = s.gold
		var feito: Dictionary = s.cozinhar(r.id)
		exigir(feito.ok and feito.saida==r.saida and feito.qtd==r.qtd and ouro==s.gold,r.id+" produção")
		for k in insumos:
			exigir(s.inv.get(k,0)==0,r.id+" débito "+k)

func provar(r: Dictionary, pagina: int, modo: String) -> void:
	var s = nova(modo,"classico")
	var ing: Dictionary = preparos(r)[0]
	s.inv.merge(ing,true)
	var tela = Tela.new()
	root.add_child(tela)
	tela.abrir(s,ThemeDB.fallback_font)
	tela.find_child("cat_variantes",true,false).pressed.emit()
	for i in range(pagina):
		tela.seguinte.pressed.emit()
	await process_frame
	exigir(tela.pagina==pagina and tela.botoes.has(r.id) and tela.seguinte.disabled==(pagina==4),r.id+" página")
	if not tela.botoes.has(r.id):
		tela.queue_free()
		return
	tela.botoes[r.id].pressed.emit()
	exigir(tela.find_child("flex_confirmar",true,false).disabled,r.id+" requer marco")
	tela.find_child("flex_voltar",true,false).pressed.emit()
	for c in r.condicoes:
		s.prog.stats.merge(MARCOS,true)
		s.prog.stats.erase(c.id)
		var antes: Dictionary = s.para_dict().duplicate(true)
		exigir(s.cozinhar(r.id).motivo=="receita_bloqueada" and s.para_dict()==antes,r.id+" exige "+c.id)
	s.prog.stats.merge(MARCOS,true)
	tela.botoes[r.id].pressed.emit()
	await process_frame
	for l in tela.lista.get_children():
		if l is Label and l.position.y>=26 and l.position.y<88:
			var fim := 144 if l.position.x<146 else (244 if l.position.x<246 else 410)
			exigir(l.position.x+l.size.x<=fim,"largura "+l.text)
	var bt: Button = tela.find_child("flex_confirmar",true,false)
	exigir(not bt.disabled and s.inv.get(r.saida,0)==0,r.id+" prévia")
	bt.pressed.emit()
	await process_frame
	exigir(s.inv.get(r.saida,0)==r.qtd and tela.pagina==pagina,r.id+" confirmado")
	var novo = F.new()
	var erro: String = novo.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
	exigir(erro=="" and R.disponivel(novo,r.id) and novo.prog.stats.get("variacao_"+r.id,0)==1 and novo.inv.get(r.saida,0)==r.qtd,r.id+" recarga "+erro)
	tela.queue_free()
	await process_frame

func rodar() -> void:
	var todas := R.variantes()
	var excedente: Array = todas.duplicate(true)
	var extra: Dictionary = todas.back().duplicate(true)
	extra.id = "tecnica_excedente"
	excedente.append(extra)
	exigir(R.validar_variantes({"schema":1,"receitas":excedente})!="","teto de técnicas")
	exigir(todas.size()==30 and Tela.POR_PAG==6,"cinco páginas completas")
	for i in range(15,todas.size()):
		var r: Dictionary = todas[i]
		for mistura in preparos(r):
			economia(r,mistura)
		for modo in P.MODOS:
			root.content_scale_size=Vector2i(480 if modo=="historia" else 585,270)
			root.size=root.content_scale_size
			await provar(r,i/Tela.POR_PAG,modo)
	print("RECEITAS_MM51 checks=%d misturas=%d falhas=%d" % [checks,misturas,falhas])
	if falhas==0:
		print("RECEITAS_MM51_OK")
	quit(int(falhas>0))
