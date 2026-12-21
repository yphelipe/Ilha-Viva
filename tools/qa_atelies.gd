extends "soleiras_m05.gd"
## Encaixes da arte em pixels de mundo. O teste de soleiras percorre as duas direções.
const Mundo = preload("res://scripts/world/world_view.gd")
const PORTAS := {
	"trancado":["varanda_bako",40,73,47], "secagem":["brisa",56,85,41],
	"tinturaria":["indigo",37,101,41], "cabana":["beneficio",38,45.5,9],
}

func _init():
	call_deferred("rodar")

func rodar():
	var s := F.new()
	s.day=11
	s.obras.reforma_cabana={"estado":"pronta","pedido":8,"pronta":10,"lote":""}
	var w := Mundo.new()
	root.add_child(w)
	w.iniciar(s)
	w.atualizar(0)
	for id in PORTAS:
		caso=id
		var a:Array=PORTAS[id]
		var sp:Sprite2D
		for filho in w.objetos_nodes[id].get_children():
			if filho is Sprite2D and filho.texture.resource_path.ends_with("r92_"+a[0]+".png"):
				sp=filho
		if not conferir(sp!=null and sp.is_visible_in_tree(),"fachada"):continue
		var porta:=sp.global_position+Vector2(a[1],sp.texture.get_height())
		conferir(sp.global_scale==Vector2.ONE and porta==Vector2(a[2]*16+8,a[3]*16),"apoio "+str(porta))
		if id=="cabana":
			conferir(s.lay.portal_sala("beneficiamento").portas.size()==2,"vão duplo")
		else:
			conferir(Vector2i(a[2],a[3]) in s.lay.portal_sala(id).portas,"portal real")
	var m:=w.margens
	var folhas:Dictionary={}
	for est in 4:
		s.day=11+28*est
		s.minute=610
		m.ciclo_local(s,0.0)
		for nome in m.CANTEIROS:
			caso=nome
			var sp:Sprite2D=m.floradas[nome]
			conferir(sp.is_visible_in_tree() and sp.global_scale==Vector2.ONE,"escala e cena")
			conferir(sp.texture.resource_path.ends_with("r92_"+nome+"_"+m.CICLO[est]+".png"),"estação")
			folhas[sp.texture.resource_path]=true
	conferir(folhas.size()==32,"floradas repetidas")
	conferir(m.visitantes.size()==4,"fauna")
	for nome in m.VOOS:
		caso=nome
		var ave:Sprite2D=m.visitantes[nome]
		s.pos=m.VOOS[nome]
		s.minute=1230 if nome=="mariposa" else 700
		for par in [[95,"sol"],[11,"chuva"]]:
			s.day=par[0]
			s.clima=par[1]
			m.ciclo_local(s,0)
			conferir(not ave.visible,"inverno ou chuva")
		s.clima="sol"
		var poses:Dictionary={}
		for i in 60:
			m.ciclo_local(s,float(i)/30)
			conferir(ave.is_visible_in_tree() and ave.global_scale==Vector2.ONE,"voo")
			conferir(absf(ave.position.x-s.pos.x)>21 or ave.position.y<=s.pos.y-42,"asa sobre o avatar")
			poses[ave.frame]=true
		conferir(poses.size()==4,"movimento incompleto")
		s.minute=610 if nome=="mariposa" else 1230
		m.ciclo_local(s,0.1)
		conferir(not ave.visible,"horário")
		s.day=95
	conservas(s,w)
	print("ATELIES_92 portas=",PORTAS.size()," plantas=",folhas.size()," visitantes=",m.visitantes.size()," falhas=",falhas)
	w.free()
	quit(int(falhas>0))

func conservas(s:Object,w:Object):
	caso="beneficiamento"
	s.day=11
	s.loc=caso
	w.mostrar_local(s.loc)
	s.pos=F._centro(Vector2i(7,5))
	s.facing="cima"
	w.atualizar(0)
	var sala=w._no_sala(s.loc)
	for par in [["farinha","fuba"],["achard","queijo_fresco"]]:
		for rid in par:
			var receita:Dictionary=F.ObrasProp.receitas()[rid]
			s.inv.merge(receita.ing,true)
			conferir(F.ObrasProp.ben_iniciar(s,rid).ok,rid)
		for etapa in ["preparo","pronto"]:
			w.atualizar(0)
			for i in 2:
				var sp:Sprite2D=sala.get_node("Bancada"+str(i))
				var nome:String=par[i] if etapa=="pronto" else "preparo"
				conferir(sp.is_visible_in_tree() and sp.texture.resource_path.ends_with("r92_conservas_"+nome+".png"),nome)
			if etapa=="preparo":s.day+=1
		conferir(F.ObrasProp.ben_recolher(s).ok and not F.ObrasProp.ben_recolher(s).ok,"retirada única")
		w.atualizar(0)
		for i in 2:conferir(not sala.get_node("Bancada"+str(i)).visible,"retirada")
	for defeito in ["reforma","parede"]:
		var d:Dictionary=s.para_dict().duplicate(true)
		if defeito=="parede":d.pos=[4,4]
		else:d.obras.erase("reforma_cabana")
		var outro=F.new()
		conferir(outro.de_dict(d)!="" and outro.loc=="fazenda","recusar "+defeito)
