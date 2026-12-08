extends RefCounted
## Issue #3 (M18): GATE em CENA REAL das construções. O que é medido é o que o motor desenha: fatias efetivamente criadas por campaign_scene._apply_state_sprite (propriedade, todos os
## estados da régua), sprites do povoado, abrigo e poço em vale.decor, com transformação GLOBAL (escala/rotação), cobertura de colunas, pé da fachada e colisão física (MuroArte_*).
## Não corrige nada: só mede e reprova. Roda em `-- --campaign --predios --capture-dir=<dir>` e imprime M18_PREDIOS_CENA_TOTAL defeitos=N (CI exige 0).
const Reg=preload("res://scripts/sim/predios_regua.gd")
const Pred=preload("res://scripts/sim/predio_geom.gd")

static func _gescala(n: Node2D) -> Vector2:
	return n.get_global_transform().get_scale()

static func _retangulo(strips: Array) -> Dictionary:
	var lo: Vector2=Vector2(1e9,1e9)
	var hi: Vector2=Vector2(-1e9,-1e9)
	var esc_ok: bool=true
	var cols: Dictionary={}
	for sp in strips:
		if not sp is Sprite2D or sp.texture==null:
			continue
		var gt: Transform2D=sp.get_global_transform()
		var s: Vector2=gt.get_scale()
		if absf(s.x-1.0)>1e-4 or absf(s.y-1.0)>1e-4 or absf(gt.get_rotation())>1e-4:
			esc_ok=false
		var sz: Vector2=sp.texture.get_size()
		var tl: Vector2=gt*sp.offset
		lo=Vector2(minf(lo.x,tl.x),minf(lo.y,tl.y))
		hi=Vector2(maxf(hi.x,tl.x+sz.x),maxf(hi.y,tl.y+sz.y))
		for x in range(int(roundf(tl.x)),int(roundf(tl.x+sz.x))):
			cols[x]=true
	return {"lo":lo,"hi":hi,"escala_ok":esc_ok,"cols":cols,"n":strips.size()}

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var regua: Dictionary=Reg.carregar()
	var defeitos: Array=[]
	var linhas: Array=[]
	var H: float=float(regua.altura_heroi_px)
	var camps=world.camps
	var m06: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://design/interiores_m06.json"))["cômodos"]
	for e in regua.predios:
		var chave: String=str(e.chave)
		var im: Image=Reg.carregar_imagem(str(e.arte))
		var m: Dictionary=Reg.medir(im) if im!=null else {}
		var render: Rect2=Rect2()
		var esc: float=1.0
		var cols_ok: bool=true
		var tag: String=""
		if str(e.chave).begins_with("casa/") or str(e.chave).begins_with("celeiro/") or str(e.chave).begins_with("galinheiro/") or str(e.chave).begins_with("deposito/"):
			var id: String=str(e.sala)
			if not world.rooms.has(id) or im==null:
				defeitos.append("%s: construção ou arte ausente na cena" % chave)
				continue
			camps.applied.erase(id)
			camps._apply_state_sprite(id,str(e.arte))
			var strips: Array=world.rooms[id].closed
			var r: Dictionary=_retangulo(strips)
			if strips.is_empty() or r.lo.x>1e8:
				defeitos.append("%s: nenhuma fatia renderizada" % chave)
				continue
			render=Rect2(r.lo,r.hi-r.lo)
			if not bool(r.escala_ok):
				defeitos.append("%s: fatia renderizada com transformação global diferente de 1:1 (escala/rotação)" % chave)
			var org: Vector2=camps.origins[id]
			# cobertura: toda coluna opaca da arte tem fatia (nada de buraco na fachada)
			var falta: int=0
			for x in range(int(m.x0),int(m.x1)):
				var opaca: bool=false
				for y in range(im.get_height()):
					if im.get_pixel(x,y).a>=Reg.ALFA:
						opaca=true
						break
				if opaca and not r.cols.has(int(roundf(org.x+float(x)))):
					falta+=1
			if falta>0:
				cols_ok=false
				defeitos.append("%s: %d colunas opacas da arte sem fatia (cobertura incompleta)" % [chave,falta])
			var dw: float=absf(render.size.x-float(m.bw))
			if dw>float(Pred.STRIP_W)*2.0:
				defeitos.append("%s: largura renderizada %.0f px != caixa da arte %d px" % [chave,render.size.x,m.bw])
			esc=1.0 if bool(r.escala_ok) else 0.0
			# colisão física do pé: o muro cobre a frente (menos o vão da porta) e fica no pé da arte
			var muro: Node=world.get_node_or_null("MuroArte_%s" % id)
			if muro==null:
				defeitos.append("%s: sem colisão física MuroArte" % chave)
			else:
				var cobre: float=0.0
				var pe_y: float=-1e9
				for cs in muro.get_children():
					if cs is CollisionShape2D and cs.shape is SegmentShape2D:
						cobre+=absf(cs.shape.b.x-cs.shape.a.x)
						pe_y=maxf(pe_y,cs.shape.a.y)
				var vao: float=0.0
				if world.interior.has(id):
					vao=Vector2(world.interior[id].door.a[0],world.interior[id].door.a[1]).distance_to(Vector2(world.interior[id].door.b[0],world.interior[id].door.b[1]))
				var esperado: float=float(m.bw)-vao-2.0*camps.MURO_FOLGA_PORTA
				if cobre<esperado*float(regua.geometria_propriedade.muro_cobertura_min):
					defeitos.append("%s: colisão do pé cobre %.0f px; esperado >= %.0f px (fachada %d, vão %.0f)" % [chave,cobre,esperado*float(regua.geometria_propriedade.muro_cobertura_min),m.bw,vao])
				if pe_y>render.end.y+0.5:
					defeitos.append("%s: colisão do pé (%.0f) abaixo da arte (%.0f)" % [chave,pe_y,render.end.y])
			tag="propriedade"
		else:
			var lote: String=str(e.chave).get_slice("/",1)
			var achou: bool=false
			if world.decor!=null:
				for it in world.decor.items:
					if str(it.get("kind",""))=="x" and str(it.get("id",""))==lote:
						var sp: Sprite2D=it.node.get_child(0) as Sprite2D
						if sp==null or sp.texture==null:
							continue
						var gt: Transform2D=sp.get_global_transform()
						var sz: Vector2=sp.texture.get_size()
						render=Rect2(gt*Vector2.ZERO,sz*gt.get_scale())
						esc=gt.get_scale().x
						if absf(gt.get_scale().x-1.0)>1e-4 or absf(gt.get_scale().y-1.0)>1e-4:
							defeitos.append("%s: sprite com escala global %.2f (arte de baixa resolução ampliada?)" % [chave,gt.get_scale().x])
						achou=true
						break
			if not achou:
				defeitos.append("%s: não encontrado na cena real (decor.items)" % chave)
				continue
			tag="povoado/prop"
		for s in Reg.avaliar_arte(chave,str(e.classe),m,regua,esc):
			defeitos.append("[cena] "+s)
		linhas.append("%s %s render=%.0fx%.0f (%.2fx%.2f H) pos=(%.0f,%.0f) cols=%s" % [tag,chave,render.size.x,render.size.y,render.size.x/H,render.size.y/H,render.position.x,render.position.y,str(cols_ok)])
	for l in linhas:
		print("M18_PREDIOS_CENA ",l)
	for d in defeitos:
		print("M18_PREDIOS_DEFEITO ",d)
	print("M18_PREDIOS_CENA_TOTAL defeitos=",defeitos.size()," predios=",linhas.size())
	return true
