extends SceneTree
## Cinco técnicas de carreira, quinze combinações. Usa o fogão real e a UI de toque.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const R = preload("res://scripts/sim/receitas.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = preload("res://scripts/ui/cozinha.gd")
const Prog = preload("res://scripts/sim/progresso.gd")
const CASOS := {
	"truta_pomar": ["molho_peixe","pesca",2,["truta","laranja"],["milho","mandioca","abobora"]],
	"sopa_cremosa": ["sopa_tomate","culinaria",3,["tomate","leite"],["milho","mandioca","batata_doce"]],
	"omelete_roca": ["omelete","agricultura",1,["ovo"],["nabo","tomate","milho"]],
	"caldo_canoa": ["caldo_peixe","pesca",3,["carpa"],["milho","mandioca","batata_doce"]],
	"bolinho_raiz": ["bolinho_bagre","culinaria",2,["bagre"],["mandioca","batata_doce","milho"]]
}
var checks := 0
var falhas := 0

func _init() -> void:
	call_deferred("rodar")

func verificar(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(msg)

func nova(dificuldade: String = "classico") -> Object:
	var s = F.nova_carreira_configurada(P.criar("vida_livre",dificuldade))
	s.loc = "casa"
	s.pos = F._centro(Vector2i(12,6))
	s.facing = "cima"
	s.tool_idx = D.TOOLS.find("mao")
	for m in Prog.MISSOES:
		s.prog.missoes_ok.append(String(m.id))
	return s

func calendario(id: String, caso: Array) -> void:
	for dificuldade in P.DIFICULDADES:
		for opcao in caso[4]:
			var s = nova(dificuldade)
			for item in caso[3]:
				s.inv[item] = 1
			s.inv[opcao] = 1
			s.xp[caso[1]] = D.XP_NIVEL[caso[2]]
			for dia in range(1,113):
				s.day = dia
				var q: Dictionary = s.cotacao_receita(id)
				var custo: int = s.valor_item(opcao,1)
				for item in caso[3]:
					custo += s.valor_item(item,1)
				var limite := 100 if s.feira_do_dia().is_empty() else 125
				verificar(q.cotavel and q.insumos==custo and q.venda==s.valor_item(caso[0],1) and q.energia>q.energia_insumos and q.venda*100<=limite*custo,"%s %s %s dia %d" % [id, opcao, dificuldade, dia])
			var resultado: Dictionary = s.cozinhar(id)
			verificar(resultado.ok and resultado.saida==caso[0] and s.inv[caso[0]]==1 and s.inv[opcao]==0,"alternativa individual "+opcao)

func lotes(id: String, caso: Array) -> void:
	var s = nova()
	var op: Array = caso[4]
	for item in caso[3]:
		s.inv[item] = 5
	s.inv[op[2]] = 2
	s.inv[op[0]] = 1
	s.despensa[op[1]] = 3
	s.remessa[op[0]] = 8
	s.xp[caso[1]] = D.XP_NIVEL[caso[2]]-1
	var antes: Dictionary = s.para_dict().duplicate(true)
	verificar(s.cozinhar(id,5,true).motivo=="receita_bloqueada" and s.para_dict()==antes,"bloqueio até o nível correto")
	s.ganha_xp(caso[1],1)
	antes = s.para_dict().duplicate(true)
	verificar(not s.cozinhar(id,5,false).ok and s.para_dict()==antes,"sem despensa nem remessa por padrão")
	var plano: Dictionary = s.plano_receita(id,5,true)
	verificar(plano.ok and plano.maximo==5 and plano.mochila[op[2]]==2 and plano.despensa=={op[1]:2},"mistura de estoques")
	var xp: int = s.xp.culinaria
	var ouro: int = s.gold
	var producao: Dictionary = s.cozinhar(id,5,true)
	verificar(producao.ok and s.inv[caso[0]]==5 and s.gold==ouro and s.xp.culinaria==xp+25,"rendimento, ouro e experiência")
	verificar(s.despensa[op[1]]==1 and s.remessa[op[0]]==8 and s.inv[op[2]]==0 and s.inv[op[0]]==0,"conservação")
	for item in caso[3]:
		verificar(s.inv[item]==0,"débito exato de "+item)
	var salvo: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var novo = F.new()
	verificar(novo.de_dict(salvo)=="" and novo.prog.stats.get("variacao_"+id,0)==5 and R.disponivel(novo,id),"reabertura mantém técnica e contagem")

func interface(id: String, caso: Array) -> void:
	var s = nova()
	var tela = C.new()
	root.add_child(tela)
	tela.abrir(s, ThemeDB.fallback_font)
	tela.find_child("cat_variantes",true,false).pressed.emit()
	tela.seguinte.pressed.emit()
	await process_frame
	var pagina := 1 if id in ["truta_pomar","sopa_cremosa"] else 2
	verificar(tela.pagina==1 and not tela.seguinte.disabled,"acesso às novas técnicas")
	if pagina==2:
		tela.seguinte.pressed.emit()
		await process_frame
	verificar(tela.pagina==pagina and tela.botoes.has(id) and tela.seguinte.disabled==(pagina==2),"paginação de Técnicas")
	if not tela.botoes.has(id):
		tela.queue_free()
		return
	tela.botoes[id].pressed.emit()
	await process_frame
	verificar(tela.find_child("flex_confirmar",true,false).disabled,"consulta bloqueada")
	tela.find_child("flex_voltar",true,false).pressed.emit()
	for item in caso[3]:
		s.inv[item] = 1
	s.xp[caso[1]] = D.XP_NIVEL[caso[2]]
	s.inv[caso[4][0]] = 1
	tela.botoes[id].pressed.emit()
	await process_frame
	verificar(s.inv.get(caso[0],0)==0 and not tela.find_child("flex_confirmar",true,false).disabled,"nenhum consumo na prévia")
	for l in tela.lista.get_children():
		if l is Label:
			var limite := 410.0
			if l.position.y>=26 and l.position.y<88:
				limite = 144.0 if l.position.x<146 else (244.0 if l.position.x<246 else 410.0)
			verificar(l.position.x+l.size.x<=limite,"texto cabe na coluna "+l.text)
	s.inv[caso[4][0]] = 0
	s.inv[caso[4][1]] = 1
	tela.find_child("flex_confirmar",true,false).pressed.emit()
	await process_frame
	verificar(s.inv.get(caso[0],0)==0 and s.inv[caso[4][1]]==1,"mudança de ingrediente exige novo aceite")
	tela.find_child("flex_confirmar",true,false).pressed.emit()
	await process_frame
	verificar(s.inv.get(caso[0],0)==1 and s.inv[caso[4][1]]==0 and tela.pagina==pagina,"receita pronta, página preservada")
	tela.queue_free()
	await process_frame

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	verificar(R.variantes().size()==15,"catálogo carregado")
	for id in CASOS:
		var caso: Array = CASOS[id]
		calendario(id,caso)
		lotes(id,caso)
		await interface(id,caso)
	print("RECEITAS_MM42 checks=%d falhas=%d" % [checks,falhas])
	if falhas==0:
		print("RECEITAS_MM42_OK")
	quit(int(falhas>0))
