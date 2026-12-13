extends "quintal_mm43.gd"
## Cenário isolado. Só esta instância contém um plantio jovem.
class PomarTeste extends F:
	var muda_nova:=false

	func fruta_disponivel(id: String) -> bool:
		return not (muda_nova and id=="pomar1") and super.fruta_disponivel(id)

	func fruta_motivo(id: String) -> String:
		return "Laranjeira em formação" if muda_nova and id=="pomar1" else super.fruta_motivo(id)

func original44(id:String) -> Texture2D:
	var man: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	var a: Dictionary=man["candidatos/mm44/"+id+"_mm44"]
	var caminho:=OS.get_environment("MM43_RAIZ").path_join(a.file)
	assert(a.status=="reprovado" and FileAccess.get_sha256(caminho)==a.sha256)
	return ImageTexture.create_from_image(Image.load_from_file(caminho))

func preparar():
	s=PomarTeste.new()
	w=W.new()
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(Vector2i(18,10))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.alimentadas=0
	root.add_child(w)
	w.iniciar(s)
	w.foco_camera=Vector2(288,162)
	for i in 35:
		s.tick_mundo(0.05)
	fachada()
	laranjeira()
	w.atualizar(0.25)

func comparar_idades():
	var pm: Dictionary
	for item in w._pomares:
		if item.id=="pomar1":
			pm=item
	var adulta: Texture2D=pm.f2
	var jovem:=original44("citros_jovem")
	assert(jovem.get_size()==Vector2(26,44))
	var sombra: Node2D=w.objetos_nodes.pomar1.get_node("Sombra")
	var sp: Sprite2D=pm.sp
	var pos_adulta:=sp.position
	var sombra_adulta:=sombra.global_position
	await foto("adulta")
	s.muda_nova=true
	pm.f2=jovem
	sp.position=Vector2(427,-44)
	sp.set_meta("eixo_tronco",13.0)
	w.atualizar(0.1)
	assert(sp.texture==jovem and sombra.global_position==sombra_adulta)
	await foto("jovem")
	s.pos=F._centro(Vector2i(27,4))
	s.facing="cima"
	assert(s.contexto().tipo=="fruta_info" and not s.usar().ok)
	s.muda_nova=false
	pm.f2=adulta
	sp.position=pos_adulta
	sp.set_meta("eixo_tronco",20.0)
	w.atualizar(0.1)
	assert(sp.texture==pm.f1 and sombra.global_position==sombra_adulta)
	assert(s.contexto().tipo=="colher_fruta")
	print("IDADE_MM44_OK")

func ajustar():
	var sp: Sprite2D=w.objetos_nodes.galinheiro.get_child(-1)
	var material:=ShaderMaterial.new()
	material.shader=Shader.new()
	# As coordenadas são locais ao piloto 94×75. Preservar o respiro,
	# as linhas escuras, os vidros e o restante da cena.
	material.shader.code="""
	shader_type canvas_item;
	void fragment(){
		vec2 p=floor(UV/TEXTURE_PIXEL_SIZE);
		bool telha=p.x>=3. && p.x<91. && p.y>=5. && p.y<39.;
		bool respiro=p.x>=37. && p.x<=55. && p.y<=17.;
		if(telha && !respiro && COLOR.r>0.30 && COLOR.r>1.35*COLOR.g){
			float l=dot(COLOR.rgb,vec3(0.299,0.587,0.114));
			COLOR.rgb=mix(vec3(l),COLOR.rgb,0.69)*1.16;
		}
		if(p.x>=30. && p.x<63. && p.y>=65. && p.y<72.){
			COLOR.rgb*=p.y==65. ? 1.28 : 0.72;
		}
	}"""
	sp.material=material
	var srv:=w._servico
	for detalhe in srv.cocho.get_children():
		detalhe.position=Vector2(-8,-11)
	# Só a cobertura e a viga. A grade embutida ocultaria a porta.
	for parte in srv.abrigo.get_children():
		if parte is Sprite2D and parte.region_rect.size==Vector2(21,18):
			parte.hide()
	var t:=original44("cobertura_baia")
	assert(t.get_size()==Vector2(38,28))
	var teto:=srv._parte(srv.abrigo,t,Rect2i(0,0,38,16),Vector2(0,-47))
	teto.self_modulate=Color(0.78,0.73,0.68)
	var area:=Rect2(teto.global_position,teto.region_rect.size)
	assert(not area.intersects(srv.porta_ovos) and not area.intersects(srv.rampa))

func foto(nome:String):
	await super.foto(nome)
	if nome!="servido":
		return
	# Deixar a borda visível. O personagem em frente ao cocho encobre o grão.
	s.pos=F._centro(Vector2i(18,10))
	w.atualizar(0.1)
	assert(w._servico.racao_servida.is_visible_in_tree())
	await super.foto("cheio")

func rodar():
	pasta=OS.get_environment("MM44_OUT")
	root.content_scale_size=Vector2i(576,324)
	for modo in ["mm43","mm44"]:
		etapa=modo
		preparar()
		if etapa=="mm44":
			ajustar()
		else:
			for detalhe in w._servico.cocho.get_children():
				detalhe.region_rect=Rect2(147,65,12,3)
			w._servico.racao_servida.self_modulate=Color(1.0,0.94,0.73)
		await foto("sol")
		await conferir()
		w.queue_free()
		await process_frame
	preparar()
	ajustar()
	await comparar_idades()
	w.queue_free()
	await process_frame
	print("MM44_VISTA_OK")
	quit()
