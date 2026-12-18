extends "soleiras_m05.gd"
## Geometria de execução e obras condicionais, sem arquivos de usuário.
## godot --headless --path godot -s "$PWD/tools/qa_propriedade19.gd"
const Mundo = preload("res://scripts/world/world_view.gd")
const Painel = preload("res://scripts/ui/obra_ui.gd")
var s := F.new()
var w := Mundo.new()
var alvos := 0

func _init() -> void:
	call_deferred("rodar")

func acesso(x: int, y: int, tipo: String) -> void:
	var c := Vector2i(x,y)
	conferir(s.lay.gatilho(c).get("tipo","")==tipo,"uso em "+str(c))
	conferir(not s._pe_livre(F._centro(c if tipo=="obra" else c+Vector2i.UP)), "parede sem colisão "+str(c))
	conferir(s._pe_livre(F._centro(c+Vector2i.DOWN)), "frente sem circulação "+str(c))
	alvos += 1

func comparar(arte: String, obra: String, lote: String, eixo: int) -> void:
	var p := Painel.new()
	p.sim = s
	p.lote = lote
	p._previa(F.ObrasProp.projeto(obra))
	w.atualizar_previa()
	var pp: Sprite2D = w._previa.get_node("sp")
	var sp: Sprite2D = w.objetos_nodes[arte].get_child(-1)
	var base: Sprite2D = sp.get_node("Apoio")
	conferir(sp.texture == pp.texture and sp.global_position==pp.global_position, "prévia deslocada")
	conferir(sp.global_scale==Vector2.ONE and base.global_scale==Vector2.ONE, "escala")
	conferir(base.global_position.x+16==eixo and base.region_rect.size==Vector2(32,7), "soleira")
	conferir(base.global_position.y+7==sp.global_position.y+sp.texture.get_height(), "apoio fora do solo")
	s.previa_obra = {}
	p.free()

func rodar() -> void:
	root.add_child(w)
	w.iniciar(s)
	s.day = 20
	s.minute = 630.0
	w.atualizar(0)
	var vista: Object = w.anexos_prop
	for avatar in ["feminino","masculino"]:
		s.avatar = avatar
		caso = avatar+" ruína"
		s.obras.clear()
		w.atualizar(0)
		for x in [46,47]: acesso(x,8,"obra")
		conferir(not vista.reforma.visible, "pilares antes de iniciar")
		s.obras.reforma_cabana = {"estado":"andamento","pedido":18,"pronta":21,"lote":""}
		w.atualizar(0)
		conferir(vista.reforma.is_visible_in_tree(),"obra sem apoio")
		caso = avatar+" cabana"
		s.obras.reforma_cabana.estado="pronta"
		s.day=21
		w.atualizar(0)
		comparar("cabana","reforma_cabana","",46*16)
		conferir(not vista.reforma.visible and not vista.mercadoria.visible,"etapa incorreta")
		for x in [45,46]:
			acesso(x,9,"beneficio")
			s.pos=F._centro(Vector2i(x,10))
			s.facing="cima"
			s.inv.milho=3
			conferir(F.ObrasProp.ben_iniciar(s,"fuba").ok,"iniciar")
			w.atualizar(0)
			conferir(vista.mercadoria.is_visible_in_tree(),"falta mercadoria")
			s.day+=1
			conferir(F.ObrasProp.ben_recolher(s).ok,"recolher")
			w.atualizar(0)
			conferir(not vista.mercadoria.visible,"estoque fantasma")
		for lote in LOTES:
			caso = avatar+" estufa "+lote
			s.obras.estufa={"estado":"andamento","pedido":18,"pronta":23,"lote":lote}
			w.atualizar(0)
			conferir(vista.canteiros[lote].is_visible_in_tree(),"faltou armação")
			s.obras.estufa.estado="pronta"
			w.atualizar(0)
			var p: Dictionary=s.lay.portal_sala("estufa")
			for c in p.portas: acesso(c.x,c.y,"sala:estufa")
			comparar("estufa_"+lote,"estufa",lote,(p.portas[0].x+1)*16)
			conferir(not vista.canteiros[lote].visible and not vista.viveiros[lote].visible,"obra ou vaso fantasma")
			s.estufa.append({"c":"nabo","pronto":s.day+3})
			w.atualizar(0)
			conferir(vista.viveiros[lote].is_visible_in_tree(),"estufa ocupada")
			s.estufa.clear()
			visitar(avatar,"estufa",lote)
	print("PROPRIEDADE_19 alvos=",alvos," trocas=",trocas," falhas=",falhas)
	w.free()
	quit(int(falhas>0))
