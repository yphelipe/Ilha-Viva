extends RefCounted
const Art=preload("res://scripts/art.gd")
const T=preload("res://scripts/sim/tinturaria.gd")
var estados:Dictionary={}

func detalhe(pai:Node2D,arte:String,x:int,y:int,fases:Array=[]):
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+arte)
	sp.position=Vector2(x,y)
	pai.add_child(sp)
	if not fases.is_empty(): estados[sp]=fases

func fachada(sp:Sprite2D):
	estados.clear()
	detalhe(sp,"varal_f1",80,72)
	detalhe(sp,"estandarte_colheita_mm49",50,54)
	detalhe(sp,"malha_pendente_mm48",79,65,[4,5,6])

func montar(no:Node2D):
	detalhe(no,"varal_f1",176,41)
	detalhe(no,"estandarte_colheita_mm49",115,35)
	for x in [32,58]:
		detalhe(no,"flor_b",x,111,[1])
		detalhe(no,"hibisco_f1",x,101,[2])
	detalhe(no,"cofo_redes_mm48",95,73,[3,4])
	detalhe(no,"flor_c",95,66,[3])
	detalhe(no,"malha_pendente_mm48",171,93,[4])
	detalhe(no,"banco_f1",171,111)
	for x in [154,187]:
		detalhe(no,"moirao_amarra_mm48",x,96)
	detalhe(no,"cofo_redes_mm48",202,111)
	detalhe(no,"estandarte_colheita_mm49",202,86,[5,6])

func atualizar(s:Object):
	var fase:=T.fase(s)
	for sp in estados: sp.visible=fase in estados[sp]
