extends RefCounted
## Portões de correr sobre os acessos existentes. Avançam para dentro
## da divisa em vez de criar um novo sólido numa posição de save antiga.
const Art=preload("res://scripts/art.gd")
var quadra=preload("res://scripts/world/quadra_vila.gd").new()
const VAOS={"lucia":Rect2i(46,17,3,1),"teo":Rect2i(59,12,3,1),"bento":Rect2i(68,18,5,1),"oficina":Rect2i(64,18,4,1),"varanda":Rect2i(62,12,2,1)}
var portas:={}
var abertas:={}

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
	# O canteiro divide os lotes, com intervalo transitável em 61/15.
	for reta in [Vector3i(60,15,1),Vector3i(62,15,1)]:
		var no:=Node2D.new()
		no.position=Vector2(reta.x,reta.y+1)*16
		w._linha_cerca(no,tx,-tx.get_height(),reta.z*16)
		w.mundo.add_child(no)
		w.objetos_nodes["divisa"+str(reta)]=no
	for id in VAOS:
		var vao:Rect2i=VAOS[id]
		var no:=Node2D.new()
		no.position=Vector2(vao.position+Vector2i.DOWN)*16
		# O portão largo tem folhas laterais e mantém livre a faixa da porta.
		var largura:=vao.size.x*16
		if id=="bento":
			# A passagem ocupa exatamente os dois tiles de porta (69,70).
			w._linha_cerca(no,tx,-tx.get_height(),16)
			var indice:=no.get_child_count()
			w._linha_cerca(no,tx,-tx.get_height(),32)
			for i in range(indice,no.get_child_count()):
				no.get_child(i).position.x+=48
		else:
			w._linha_cerca(no,tx,-tx.get_height(),largura)
		w.mundo.add_child(no)
		w.objetos_nodes["portao_"+id]=no
		portas[id]=no
		for sp in no.get_children():
			sp.set_meta("inicio",sp.position.x)
			sp.set_meta("largura",sp.region_rect.size.x)

func atualizar(s:Object,exterior:bool):
	if not exterior:
		return
	quadra.atualizar(s)
	for id in portas:
		var vao:Rect2i=VAOS[id]
		var linha:=Rect2(Vector2(vao.position)*16+Vector2(0,12),Vector2(vao.size.x*16,4))
		# A aproximação física comanda o trilho. Até um quadro lento ou
		# uma recarga sobre a soleira encontra a passagem totalmente aberta.
		var distancia:=_distancia(linha,s.pos)
		for npc in s.vizinhos.estado:
			if s.vizinhos.presente(npc):
				distancia=minf(distancia,_distancia(linha,s.vizinhos.estado[npc].pos))
		var largura:=vao.size.x*16
		var recuo:=roundi(largura*clampf((40.0-distancia)/24.0,0,1))
		if abertas.get(id,-1)==recuo:
			continue
		abertas[id]=recuo
		for sp in portas[id].get_children():
			var inicio:=int(sp.get_meta("inicio"))
			var esquerda:bool=id in ["oficina","lucia","teo"] or (id=="bento" and inicio<16)
			var passo:=roundi(recuo*(16.0 if esquerda else 32.0)/largura) if id=="bento" else recuo
			var x:=inicio+(-passo if esquerda else passo)
			var fim:=mini(x+int(sp.get_meta("largura")),largura)
			sp.visible=fim>maxi(0,x)
			if sp.visible:
				sp.position.x=maxi(0,x)
				sp.region_rect.position.x=maxi(0,-x)
				sp.region_rect.size.x=fim-maxi(0,x)

static func _distancia(r:Rect2,p:Vector2)->float:
	return p.distance_to(p.clamp(r.position,r.end))
