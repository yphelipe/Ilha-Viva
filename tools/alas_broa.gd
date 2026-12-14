extends SceneTree
## Ensaios isolados com as mesmas áreas de colisão, passo e revisão do jogo.
## Para a matriz antiga, exporte farm_layout.json de 88f246aa e informe PLANTA_88.
const F=preload("res://scripts/sim/farm_sim.gd")
const Layout=preload("res://scripts/sim/layout.gd")
const Vista=preload("res://scripts/world/fornada_view.gd")
const CAMINHOS={
	"teo":[[9,7],[9,6],[13,6]],
	"remendos":[[7,7],[15,7],[15,10]],
	"trancado":[[13,8],[13,5],[18,5],[18,4]],
	"secagem":[[4,8],[4,3],[4,7],[7,7],[13,7],[13,3]],
	"padaria":[[16,10],[12,10],[12,6],[3,6]],
	"moinho":[[3,7],[8,7],[8,4],[14,4],[14,6],[20,6]]}
var movidos:=0
var falhas:=0

func exigir(certo:bool,caso:Variant):
	if not certo:
		push_error(str(caso))
		falhas+=1

func percorrer(s:Object,id:String):
	var sala:Dictionary=s.lay.salas[id]
	s.loc=id
	s.pos=F._centro(Vector2i(sala.spawn[0],sala.spawn[1]))
	s.minute=720
	var caminho:Array=[s.celula()]
	for par in CAMINHOS[id]:
		var alvo:=Vector2i(par[0],par[1])
		var inicio:Vector2i=caminho.back()
		var d:Vector2i=alvo-inicio
		exigir(d.x*d.y==0,[id,par])
		for i in absi(d.x)+absi(d.y):
			caminho.append(inicio+d.sign()*(i+1))
	var volta:=caminho.duplicate()
	volta.reverse()
	caminho.append_array(volta.slice(1))
	for prox:Vector2i in caminho.slice(1):
		var delta:=Vector2(prox-s.celula())
		for i in 4:
			if s.mover(delta,0.0625,64): movidos+=1
		if not s._pe_livre(s.pos) or s.celula()!=prox:
			exigir(false,[s.avatar,id,s.celula(),prox,s.pos])
			return
	exigir(s.celula()==caminho.front(),id)

func piso(im:Image,sd:Dictionary):
	# A silhueta recorta exclusivamente o chão existente pelo mapa físico.
	var chao:=Image.create(im.get_width(),im.get_height(),false,Image.FORMAT_RGBA8)
	for y in sd.h:
		for x in sd.w:
			if sd.rows[y][x]!="f": continue
			var p:=Vector2i(x,y)*16
			exigir(im.get_pixelv(p+Vector2i(8,8)).a>0.9,[sd.nome,p])
			chao.blit_rect(im,Rect2i(p,Vector2i(16,16)),p)
	return chao

func _init():
	var lay:=Layout.carregar()
	var resultado:=OS.get_environment("ALAS_OUT")
	var vista:=Vista.new()
	var firmas:Array=[]
	for id in CAMINHOS:
		var sd:Dictionary=lay.salas[id]
		exigir(not firmas.has(sd.rows),id)
		firmas.append(sd.rows)
		var vazio:=vista.sala(id,sd,true)
		var chao:Image=piso(vazio,sd)
		if resultado!="":
			exigir(chao.save_png(resultado.path_join(id+"_piso.png"))==OK,id)
			exigir(vazio.save_png(resultado.path_join(id+"_paredes.png"))==OK,id)
		print("ALAS ",id," ",chao.get_size()," ",sd.estrutura.portas_internas.size())
	for a in ["masculino","feminino"]:
		var s:=F.new(lay)
		s.avatar=a
		for id in CAMINHOS: percorrer(s,id)
	var n:=0
	var caminho:=OS.get_environment("PLANTA_88")
	if caminho!="":
		var velha:=Layout.carregar(caminho)
		var antigo:=F.new(velha)
		var novo:=F.new(lay)
		for id in ["teo","remendos","trancado","secagem"]:
			antigo.loc=id
			for y in velha.salas[id].h:
				for x in velha.salas[id].w:
					var c:=Vector2i(x,y)
					if velha.sala_bloqueada(c,id): continue
					antigo.pos=F._centro(c)
					var dados:Dictionary=antigo.para_dict()
					var erro:String=novo.de_dict(dados)
					exigir(erro=="" and novo.loc==id and novo._pe_livre(novo.pos),[id,c,erro])
					exigir(novo.inv==antigo.inv and novo.gold==antigo.gold,[id,c])
					var salvo:Dictionary=novo.para_dict()
					exigir(novo.de_dict(salvo)=="" and salvo==novo.para_dict(),[id,c])
					n+=1
		for pos in [[75,5],[54,26],[63,24],[78,10]]:
			antigo.loc="fazenda"
			antigo.pos=F._centro(Vector2i(pos[0],pos[1]))
			exigir(antigo._pe_livre(antigo.pos) and novo.de_dict(antigo.para_dict())=="" and novo._pe_livre(novo.pos),pos)
			n+=1
	print("ALAS_RESULTADO movimentos=",movidos," migrados=",n," falhas=",falhas)
	quit(int(falhas>0))
