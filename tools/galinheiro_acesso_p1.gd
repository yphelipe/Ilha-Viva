extends SceneTree
## Casa das Poedeiras (15/12/2026): pegada fisica coerente com a arte e circulacao real do corpo.
## Mede com o pe (mover/_pe_livre), nao so com a grade: laterais livres, soleira, entrada, saida e a pegada da Casa das Poedeiras por pixels (empena 92x67: 21 celulas, dy=-3 so em dx 1..4).
const F=preload("res://scripts/sim/farm_sim.gd")
const G=preload("res://scripts/sim/guia_mundo.gd")

func _andar(s:RefCounted,dir:Vector2,passos:int)->int:
	var n:=0
	var de:String=s.loc
	for i in passos:
		if s.mover(dir,1.0/30.0): n+=1
		if s.loc!=de: break
	return n

func _init():
	var falhas:=0
	for modo in ["historia","vida_livre"]:
		var s:=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.loc="fazenda"
		var o:Dictionary={}
		for x in s.lay.objects:
			if x.id=="galinheiro": o=x
		var bx:int=o.x; var by:int=o.y
		# 1) telhado (dy=-4) e corpo: cada celula bloqueada barra o pe; laterais e frente livres
		var seis:=0   # celulas da fileira de cima (empena); a arte atual tem 4 (dx 1..4 em dy=-3)
		var topo:Dictionary={}   # dx -> menor dy bloqueado
		for b in o.bloqueia:
			var c:=Vector2i(bx+b[0],by+b[1])
			if not s.lay.bloqueada(c): falhas+=1; print("NAO_BLOQUEADA ",c)
			if not s._pe_livre(F._centro(c)) == false: falhas+=1; print("PE_LIVRE_EM_BLOQUEADA ",c)
			if b[1]==-3: seis+=1
			topo[int(b[0])]=min(int(topo.get(int(b[0]),9)),int(b[1]))
		if o.bloqueia.size()!=21 or seis!=4: falhas+=1; print("PEGADA_INESPERADA ",o.bloqueia.size()," empena=",seis)
		for y in range(by-5,by+2):
			for x in [bx-1,bx+6]:
				var c:=Vector2i(x,y)
				if s.lay.objeto_em(c)=="galinheiro": falhas+=1; print("LATERAL_E_DO_GALINHEIRO ",c)
				elif s.lay.bloqueada(c): print("lateral ocupada por outro objeto (nao e do galinheiro): ",c," ",s.lay.objeto_em(c))
		# 2) visto do norte: o pe nao atravessa o telhado nas seis colunas; visto do sul, nao atravessa o corpo fora da porta
		for dx in range(0,6):
			s.loc="fazenda"; s.pos=F._centro(Vector2i(bx+dx,by-5))
			_andar(s,Vector2(0,1),60)
			if s.pos.y>float((by+int(topo[dx]))*16)+1.0 or not s._pe_livre(s.pos): falhas+=1; print("ATRAVESSOU_TELHADO dx=",dx," y=",s.pos.y)
		for dx in [0,2,3,4,5]:
			s.loc="fazenda"; s.pos=F._centro(Vector2i(bx+dx,by+1))
			_andar(s,Vector2(0,-1),60)
			if s.pos.y<float(by*16)-1.0 or not s._pe_livre(s.pos): falhas+=1; print("ATRAVESSOU_CORPO dx=",dx," y=",s.pos.y)
		# 3) lateral: corredor de norte a sul pelas duas laterais, sem travar
		for x in [bx-1,bx+6]:
			var livre:=true
			for y in range(by-4,by+2):
				if s.lay.bloqueada(Vector2i(x,y)): livre=false
			if not livre:
				print("corredor x=",x," tem outro objeto; testado so o trecho do galinheiro")
				continue
			s.loc="fazenda"; s.pos=F._centro(Vector2i(x,by-4))
			_andar(s,Vector2(0,1),120)
			if s.pos.y<float((by+1)*16): falhas+=1; print("LATERAL_TRAVOU x=",x," y=",s.pos.y)
		# 4) entrada pela soleira (dx=1) e saida
		s.loc="fazenda"; s.pos=F._centro(Vector2i(bx+1,by+1))
		_andar(s,Vector2(0,-1),40)
		if s.loc!="aviario": falhas+=1; print("NAO_ENTROU loc=",s.loc)
		var ent:Dictionary=s.lay.portal_sala("aviario")
		_andar(s,Vector2(0,1),80)
		if s.loc!="fazenda" or not s._pe_livre(s.pos): falhas+=1; print("NAO_SAIU loc=",s.loc," pos=",s.pos)
		# 5) alcance por busca: soleira, frente do terreiro e laterais alcancaveis a partir do inicio
		var guia:=G.new()
		guia.marcar(s,Vector2i(7,9))
		for c in [Vector2i(bx+1,by),Vector2i(bx+1,by+1),Vector2i(bx+4,by+1),Vector2i(bx-1,by-4),Vector2i(bx+6,by-4)]:
			if not guia.distancias.has(c): falhas+=1; print("INALCANCAVEL ",c)
		for b in o.bloqueia:
			if guia.distancias.has(Vector2i(bx+b[0],by+b[1])): falhas+=1; print("PEGADA_NA_MALHA ",b)
		print("GALINHEIRO_ACESSO ",modo," seis=",seis," falhas=",falhas)
	print("GALINHEIRO_ACESSO_OK" if falhas==0 else "GALINHEIRO_ACESSO_FALHA %d"%falhas)
	quit(1 if falhas else 0)
