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
	assert(v.pao.is_visible_in_tree() and not v.bilhete.visible)
	assert(v.pao.texture==v.bilhete.texture and v.pao.texture.get_size()==Vector2(46,15))
	assert(not v.pao.region_rect.intersects(v.bilhete.region_rect))
	for item in [v.pao,v.bilhete]:
		var regiao:=Rect2i(item.region_rect)
		var opaco:Rect2i=item.texture.get_image().get_region(regiao).get_used_rect()
		assert(opaco.size.x>=16 and opaco.size.x<=24 and opaco.size.y>=10 and opaco.size.y<=16)
	assert(v.pao.texture.get_image().get_region(Rect2i(20,0,3,15)).get_used_rect().size==Vector2i.ZERO)
	s.minute=359
	v.atualizar(s,true)
	assert(not v.geleia.is_visible_in_tree())
	assert(not v.pao.visible and not v.bilhete.visible)
	s.minute=360
	v.atualizar(s,true)
	assert(v.geleia.is_visible_in_tree())
	s.minute=720
	v.atualizar(s,true)
	assert(not v.geleia.is_visible_in_tree())
	assert(not v.pao.visible and not v.bilhete.visible)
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
	assert(v.bilhete.is_visible_in_tree() and not v.pao.visible)
	agir(R.PEDIDO,"frutos_bilhete")
	reabrir()
	v.atualizar(s,true)
	assert(v.bilhete.is_visible_in_tree() and not v.pao.visible)
	s.inv.ovo=2
	agir(R.PEDIDO,"frutos_ovos")
	v.atualizar(s,true)
	assert(not v.bilhete.visible and not v.pao.visible)
	reabrir()
	v.atualizar(s,true)
	assert(not v.bilhete.visible and not v.pao.visible)
	cena.free()
	print("CAFE_VITRINE_MM49_OK antes meio_dia consumo recarga varejo")
	quit()
