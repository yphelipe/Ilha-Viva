extends RefCounted
## Portões de correr sobre os acessos existentes. Avançam para dentro
## da divisa em vez de criar um novo sólido numa posição de save antiga.
const Art=preload("res://scripts/art.gd")
const VAOS={"teo":Rect2i(59,12,3,1),"bento":Rect2i(68,18,5,1),"oficina":Rect2i(64,18,4,1),"varanda":Rect2i(62,12,2,1)}
var portas:={}
var abertas:={}

static func piso(c:Vector2i)->String:
	if c.y==11 and c.x>=59 and c.x<=64 or c.y in [12,13] and c.x in [59,60]:
		return "servico"
	if c.y==18 and c.x>=64 and c.x<=67:
		return "servico"
	if c.y==18 and c.x>=68 and c.x<=72 or c.y==19 and c.x in [68,69,70]:
		return "praca"
	return ""

# Acessórios presos ao volume sólido, sem invadir os gatilhos das portas.
func _fixar(w:Object,casa:String,peca:String,x:int,y:int,recorte:=Rect2()):
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+peca)
	sp.centered=false
	sp.position=Vector2(x,y)
	if recorte.has_area():
		sp.region_enabled=true
		sp.region_rect=recorte
	var corpo:Sprite2D=w.objetos_nodes[casa].get_child(-1)
	sp.position-=corpo.position
	corpo.add_child(sp)

func montar(w:Object):
	_fixar(w,"casa_teo","malha_pendente_mm48",58*16+62,-32)
	_fixar(w,"casa_teo","teo_int_cesto",58*16+54,-17)
	_fixar(w,"oficina","mov_oficina_painel_serra",64*16+12,-49,Rect2(0,0,47,27))
	_fixar(w,"oficina","mov_naval_barril",64*16+55,-29)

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
			# Recolher a folha de serviço para o batente esquerdo.
			var x:=int(sp.get_meta("inicio"))+(-recuo if id=="oficina" else recuo)
			var fim:=mini(x+int(sp.get_meta("largura")),largura)
			sp.visible=fim>maxi(0,x)
			if sp.visible:
				sp.position.x=maxi(0,x)
				sp.region_rect.position.x=maxi(0,-x)
				sp.region_rect.size.x=fim-maxi(0,x)

static func _distancia(r:Rect2,p:Vector2)->float:
	return p.distance_to(p.clamp(r.position,r.end))
