extends "cafe_feira_mm49.gd"
const V=preload("res://scripts/world/feira_vila_view.gd")
const S=preload("res://scripts/world/sombra.gd")

func rodar():
	iniciar("feminino","classico",true)
	var cena:=Node2D.new()
	root.add_child(cena)
	var objetos:={}
	for id in ["vmesa","vcaixote1"]:
		var no:=Node2D.new()
		var sombra:=S.new()
		sombra.name="Sombra"
		no.add_child(sombra)
		var sp:=Sprite2D.new()
		sp.texture=V.Pecas.textura("mesa_feira") if id=="vmesa" else V.Art.tex("sprites/teo_int_cesto")
		no.add_child(sp)
		cena.add_child(no)
		objetos[id]=no
	var v:=V.new()
	v.montar(cena,objetos,s)
	assert(v.geleia.is_visible_in_tree() and V.Art.faltando.is_empty())
	s.minute=359
	v.atualizar(s,true)
	assert(not v.geleia.is_visible_in_tree())
	s.minute=360
	v.atualizar(s,true)
	assert(v.geleia.is_visible_in_tree())
	s.minute=720
	v.atualizar(s,true)
	assert(not v.geleia.is_visible_in_tree())
	s.minute=719
	s.energy-=19
	v.atualizar(s,true)
	assert(v.geleia.is_visible_in_tree())
	agir(R.PEDIDO,"frutos_geleia")
	v.atualizar(s,true)
	assert(not v.geleia.is_visible_in_tree())
	reabrir()
	v.atualizar(s,true)
	assert(not v.geleia.is_visible_in_tree())
	iniciar("masculino","desafio",false)
	v.atualizar(s,true)
	assert(not v.geleia.is_visible_in_tree())
	cena.free()
	print("CAFE_VITRINE_MM49_OK antes meio_dia consumo recarga varejo")
	quit()
