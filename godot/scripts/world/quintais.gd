extends RefCounted
## Portões de correr sobre os acessos existentes. Avançam para dentro
## da divisa em vez de criar um novo sólido numa posição de save antiga.
const Art=preload("res://scripts/art.gd")
const VAOS={"teo":Rect2i(59,12,3,1),"bento":Rect2i(68,18,5,1)}
var portas:={}
var abertas:={}

static func piso(c:Vector2i)->String:
	if c.y==11 and c.x>=60 and c.x<=64 or c.y in [12,13] and c.x in [59,60]:
		return "servico"
	if c.y==18 and c.x>=64 and c.x<=72 or c.y==19 and c.x in [68,69,70]:
		return "praca"
	return ""

func montar(w:Object):
	var tx:=Art.tex("sprites/cerca_h")
	# Amarrar as divisas aos pés dos arbustos e às pilhas já sólidas.
	for reta in [Vector3i(60,15,1),Vector3i(62,15,1),Vector3i(73,12,2),Vector3i(73,18,2)]:
		var no:=Node2D.new()
		no.position=Vector2(reta.x,reta.y+1)*16
		w._linha_cerca(no,tx,-tx.get_height(),reta.z*16)
		w.mundo.add_child(no)
		w.objetos_nodes["divisa"+str(reta)]=no
	for id in VAOS:
		var vao:Rect2i=VAOS[id]
		var no:=Node2D.new()
		no.position=Vector2(vao.position+Vector2i.DOWN)*16
		w._linha_cerca(no,tx,-tx.get_height(),vao.size.x*16)
		w.mundo.add_child(no)
		w.objetos_nodes["portao_"+id]=no
		portas[id]=no
		for sp in no.get_children():
			sp.set_meta("inicio",sp.position.x)
			sp.set_meta("largura",sp.region_rect.size.x)

func atualizar(s:Object,exterior:bool):
	if not exterior:
		return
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
			var x:=int(sp.get_meta("inicio"))+recuo
			sp.visible=x<largura
			if sp.visible:
				sp.position.x=x
				sp.region_rect.size.x=mini(int(sp.get_meta("largura")),largura-x)

static func _distancia(r:Rect2,p:Vector2)->float:
	return p.distance_to(p.clamp(r.position,r.end))
