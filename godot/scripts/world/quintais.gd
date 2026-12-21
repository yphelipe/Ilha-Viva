extends RefCounted
## Acessos livres com divisas fixas nos canteiros sólidos.
const Art=preload("res://scripts/art.gd")
var quadra=preload("res://scripts/world/quadra_vila.gd").new()
const VAOS={"lucia":Rect2i(46,17,3,1),"teo":Rect2i(59,12,3,1),"bento":Rect2i(68,18,5,1),"oficina":Rect2i(64,18,4,1),"varanda":Rect2i(62,12,2,1)}

static func piso(c:Vector2i)->String:
	# M04 adendo 2: a casa do Teo assenta no chao; o terreiro de servico vira so o capacho de terra gasta diante da soleira
	# (antes era um retangulo de 6 tiles sob o estrado elevado). O resto da frente segue o caminho natural.
	if c.y==11 and c.x>=60 and c.x<=61 or c.y in [12,13] and c.x in [59,60]:
		return "servico"
	if c.y==18 and c.x>=64 and c.x<=67:
		return "servico"
	if c.y==18 and c.x>=68 and c.x<=72 or c.y==19 and c.x in [68,69,70]:
		return "praca"
	return ""

func montar(w:Object):
	quadra.montar(w)

	var tx:=Art.tex("sprites/cerca_h")
	# O canteiro de café divide os lotes, com intervalo transitável em 61/15.
	for reta in [Vector3i(60,15,1),Vector3i(62,15,1)]:
		var no:=Node2D.new()
		no.position=Vector2(reta.x,reta.y+1)*16
		w._linha_cerca(no,tx,-tx.get_height(),reta.z*16)
		w.mundo.add_child(no)
		w.objetos_nodes["divisa"+str(reta)]=no

# As cinco entradas são piso livre. Não cobrir a rota com portões falsos.
func atualizar(s:Object,exterior:bool):
	if exterior:
		quadra.atualizar(s)
