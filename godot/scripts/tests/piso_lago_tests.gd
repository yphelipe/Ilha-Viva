extends SceneTree
## A trilha contorna o plantio assim que a ampliação ocupa o antigo acesso.
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const T := 16
const MARGEM := Vector2i(26,15)
var falhas := 0

func exigir(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		falhas += 1

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var s := F.new()
	var w := World.new()
	root.add_child(w)
	s.minute = 660
	s.pos = F._centro(Vector2i(20,15))
	w.iniciar(s)
	var antes := PackedByteArray()
	for nivel in [0,1,2,0]:
		s.lay.aplicar_expansoes(nivel)
		var linhas: Array = s.lay.rows.duplicate()
		w.redesenhar()
		await process_frame
		await process_frame
		var base := w._grama_tex.get_image()
		exigir(linhas==s.lay.rows, "A camada visual preserva o terreno")
		var area := Rect2i(22*T,15*T,5*T,2*T) if nivel==1 else Rect2i(22*T,13*T,5*T,4*T)
		for sp in w.terreno.get_children():
			if not sp is Sprite2D or not sp.visible or sp.texture == null or not Rect2(sp.position,sp.texture.get_size()).intersects(Rect2(area)):
				continue
			if nivel>0:
				var inter := area.intersection(Rect2i(Vector2i(sp.position),Vector2i(sp.texture.get_size())))
				inter.position -= Vector2i(sp.position)
				exigir(not sp.texture.get_image().get_region(inter).get_used_rect().has_area(), "Pedras antigas sobre o plantio no nível "+str(nivel))
			base.blend_rect(sp.texture.get_image(),Rect2i(Vector2i.ZERO,Vector2i(sp.texture.get_size())),Vector2i(sp.position))
		var recorte := base.get_region(Rect2i(17*T,11*T,14*T,8*T))
		if nivel==0:
			exigir(World.Servico.trilha_lago(s.lay).size()==10,"Acesso inicial até a beira da lagoa")
			for c in World.Servico.trilha_lago(s.lay):
				var centro: Vector2i = c*T+Vector2i(8,8)
				var cor := base.get_pixelv(centro)
				exigir(cor.r > cor.g and not s.lay.bloqueada(c), "Centro da trilha livre e sem grama "+str(c))
			# As juntas de duas texturas diferentes também devem mostrar terra.
			for x in range(20*T+8,26*T+9):
				var cor := base.get_pixel(x,15*T+8)
				exigir(cor.r > cor.g, "Corte em verde na passagem, x="+str(x))
			exigir(antes.is_empty() or antes==recorte.get_data(),"A trilha reaparece ao voltar à roça inicial")
			antes = recorte.get_data()
		else:
			var desvio := World.Servico.trilha_lago(s.lay)
			exigir(desvio.size()==9, "Acesso pelo sul com a roça ampliada")
			for c: Vector2i in desvio:
				var centro := c*T + Vector2i(8,8)
				var cor := base.get_pixelv(centro)
				exigir(not area.has_point(centro) and s.lay.terreno(c) in ["g","p"], "Trilha fora do cultivo "+str(c))
				exigir(cor.r > cor.g and not s.lay.bloqueada(c), "Passagem livre e visível "+str(c))
			for x in range(21*T+8,26*T+9):
				var cor := base.get_pixel(x,17*T+8)
				exigir(cor.r > cor.g, "Corte na passagem sul, x="+str(x))
			for y in range(15*T+8,17*T+9):
				var cor := base.get_pixel(21*T+8,y)
				exigir(cor.r > cor.g, "Corte na curva sul, y="+str(y))
			exigir(base.get_region(area).get_data()==w._compoe_grama(s.lay).get_image().get_region(area).get_data(), "Mesma roça ao atualizar em jogo e ao reconstruir")
		var pasta := OS.get_environment("PISO_LAGO_OUT")
		if pasta!="":
			exigir(DirAccess.make_dir_recursive_absolute(pasta)==OK,"Diretório de inspeção")
			recorte.resize(recorte.get_width()*4,recorte.get_height()*4,Image.INTERPOLATE_NEAREST)
			exigir(recorte.save_png(pasta.path_join("piso_%d.png"%nivel))==OK,"Registro do piso")
	s.pos = F._centro(MARGEM)
	s.facing = "dir"
	s.water = 0
	s.tool_idx = F.Defs.TOOLS.find("regador")
	exigir(s.contexto().tipo=="encher" and s.usar().ok and s.water==s.capacidade_agua(),"Abastecer na ponta da trilha")
	w.queue_free()
	await process_frame
	print("PISO_LAGO falhas=",falhas)
	quit(1 if falhas else 0)
