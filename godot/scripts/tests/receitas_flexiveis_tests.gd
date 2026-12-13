extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const R = preload("res://scripts/sim/receitas.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Prog = preload("res://scripts/sim/progresso.gd")
const C = preload("res://scripts/ui/cozinha.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		falhas+=1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func nova() -> Object:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.loc="casa"
	s.pos=F._centro(Vector2i(12,6))
	s.facing="cima"
	s.tool_idx=D.TOOLS.find("mao")
	for m in Prog.MISSOES:
		s.prog.missoes_ok.append(String(m.id))
	return s

func rodar() -> void:
	# Cobertura combinatória de estoques e lotes; oráculo independente pela soma.
	for a in range(5):
		for b in range(5):
			for c in range(5):
				for usar in [false,true]:
					for lotes in [1,2,3]:
						var inv := {"bagre":a,"carpa":b,"truta":c,"nabo":3}
						var desp := {"bagre":2,"carpa":1,"truta":1}
						var plano := R.planejar("caldo_da_mare",lotes,inv,desp,usar)
						var esperado: int = mini(3,(a+b+c+(4 if usar else 0))/2)
						check(plano.maximo==esperado and plano.ok==(lotes<=esperado),"capacidade exata por grupo")
						if plano.ok:
							var peixe: int = 0
							for src in [plano.mochila,plano.despensa]:
								for k in ["bagre","carpa","truta"]:
									peixe+=int(src.get(k,0))
							check(peixe==lotes*2 and int(plano.mochila.nabo)==lotes,"não duplica nem subtrai categoria fictícia")
							check(usar or plano.despensa.is_empty(),"despensa depende de escolha")
							for k in plano.mochila:
								check(plano.mochila[k]<=inv[k],"débito mochila limitado")
							for k in plano.despensa:
								check(plano.despensa[k]<=desp[k],"débito despensa limitado")
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R.ARQUIVO))
	check(R.validar_variantes(raw)=="" and R.variantes().filter(func(r): return not r.get("grupos",[]).is_empty()).size()==5,"catálogo com cinco técnicas flexíveis")
	for mut in ["sobrepoe","duplicado","saida","quantidade"]:
		var ruim: Dictionary = raw.duplicate(true)
		var grupo: Dictionary = ruim.receitas[7].grupos[0]
		match mut:
			"sobrepoe": grupo.opcoes.append("nabo")
			"duplicado": grupo.opcoes.append("bagre")
			"saida": grupo.opcoes.append("caldo_peixe")
			"quantidade": grupo.qtd=0
		check(R.validar_variantes(ruim)!="","rejeita "+mut)
	var s=nova()
	s.inv.nabo=2
	s.inv.bagre=1
	s.inv.carpa=1
	s.despensa.truta=2
	s.remessa.truta=9
	var antes: Dictionary=s.para_dict().duplicate(true)
	check(not s.cozinhar("caldo_da_mare",2,true).ok and s.para_dict()==antes,"perícia obrigatória")
	s.xp.culinaria=D.XP_NIVEL[3]
	antes=s.para_dict().duplicate(true)
	check(not s.cozinhar("caldo_da_mare",2,false).ok and s.para_dict()==antes,"remessa e despensa não autorizada não entram")
	check(not s.cotacao_receita("caldo_da_mare",2,false).cotavel,"não inventar custo sem todos os insumos")
	var cot: Dictionary=s.cotacao_receita("caldo_da_mare",2,true)
	check(cot.cotavel and cot.insumos==s.valor_item("nabo",2)+s.valor_item("bagre",1)+s.valor_item("carpa",1)+s.valor_item("truta",2),"cotação exata da mistura")
	check(s.para_dict()==antes,"planejar e cotar não mutam")
	s.selecionados={"inv":{"nabo":{"selecionado":1}}}
	var r: Dictionary=s.cozinhar("caldo_da_mare",2,true)
	check(r.ok and r.qtd==2 and s.inv.get("caldo_peixe",0)==2,"dois pratos reais")
	check(s.inv.bagre==0 and s.inv.carpa==0 and s.inv.nabo==0 and s.despensa.is_empty() and s.remessa.truta==9 and s.selecionados.is_empty(),"conservação de estoques e graus")
	check(s.prog.stats.get("variacao_caldo_da_mare",0)==2 and s.prog.stats.get("cozinhou_caldo_peixe",0)==2,"contadores preservados")
	var salvo: Dictionary=JSON.parse_string(JSON.stringify(s.para_dict()))
	var novo=F.new()
	check(novo.de_dict(salvo)=="" and novo.prog.stats.get("variacao_caldo_da_mare",0)==2,"save preserva técnica")
	s.xp.coleta=D.XP_NIVEL[3]
	s.inv.ovo=1
	s.inv.flor=1
	s.inv.aloe=1
	check(s.cozinhar("adubo_da_mata").ok and s.inv.adubo==2 and s.inv.flor==0 and s.inv.aloe==0,"fabricação com alternativas")
	s.xp.culinaria=D.XP_NIVEL[4]
	s.inv.ovo=1
	s.inv.nabo=1
	s.inv.mandioca=1
	s.inv.ensopado=R.MAX_PILHA
	antes=s.para_dict().duplicate(true)
	check(not s.cozinhar("ensopado_raizes").ok and s.para_dict()==antes,"saída cheia impede débito")
	s.inv.ensopado=0
	check(s.cozinhar("ensopado_raizes").ok and s.inv.ensopado==1,"raízes combinadas")
	# Interface real: só o segundo toque confirmado produz. Mudança de estoque exige nova leitura.
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(480,270)
	var u=nova()
	u.xp.culinaria=D.XP_NIVEL[3]
	u.inv.nabo=1
	u.inv.bagre=2
	var tela=C.new()
	root.add_child(tela)
	tela.abrir(u,ThemeDB.fallback_font)
	await process_frame
	tela.find_child("cat_variantes",true,false).pressed.emit()
	tela.seguinte.pressed.emit()
	await process_frame
	var b: Button=tela.find_child("cozinhar_caldo_da_mare",true,false)
	check(b!=null and not b.disabled,"técnica na lista real")
	antes=u.para_dict().duplicate(true)
	if b!=null:
		b.pressed.emit()
	await process_frame
	check(tela.flex_id=="caldo_da_mare" and u.para_dict()==antes,"primeiro toque é consulta")
	var bt: Button=tela.find_child("flex_confirmar",true,false)
	check(bt!=null and not bt.disabled,"confirmação disponível")
	u.inv.bagre=1
	u.inv.carpa=1
	if bt!=null:
		bt.pressed.emit()
	await process_frame
	check(u.inv.bagre==1 and u.inv.carpa==1 and u.inv.get("caldo_peixe",0)==0,"plano obsoleto não consome")
	bt=tela.find_child("flex_confirmar",true,false)
	if bt!=null:
		bt.pressed.emit()
	await process_frame
	check(u.inv.bagre==0 and u.inv.carpa==0 and u.inv.get("caldo_peixe",0)==1 and tela.flex_id=="","segundo plano confirmado produz")
	tela.queue_free()
	await process_frame
	print("RECEITAS_FLEXIVEIS checks=",checks," falhas=",falhas)
	if falhas==0:
		print("RECEITAS_FLEXIVEIS_OK")
	quit(int(falhas>0))
