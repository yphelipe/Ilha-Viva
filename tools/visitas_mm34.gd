extends SceneTree
## Ensaio externo. As candidatas ficam fora dos recursos exportados.
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
var raiz := OS.get_environment("MM34_RAIZ")+"/"
var saida := OS.get_environment("MM34_OUT")+"/"
var s := F.new()
var w := World.new()
var cache := {}
var man: Dictionary

func _init():
	call_deferred("rodar")

func imagem(chave: String) -> Texture2D:
	if not cache.has(chave):
		var a: Dictionary = man[chave]
		if chave.begins_with("rejeitados/mm34/"):
			# Apenas a reconstituição externa do diagnóstico de escala.
			assert(a.status=="rejeitado" and a.file.begins_with("art_rejeitados/mm34/"))
		else:
			assert(a.status!="rejeitado")
		var img := Image.load_from_file(raiz+a.file)
		assert(not img.is_empty())
		cache[chave] = ImageTexture.create_from_image(img)
	return cache[chave]

var filme := OS.get_environment("VISITAS_FILME")
var reserva := []
var placas := []
var elenco:=[]

func colocar(k: String, p: Vector2, sp: Sprite2D = null) -> Sprite2D:
	if sp==null:
		sp=Sprite2D.new()
		sp.centered=false
		sp.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		w.mundo.add_child(sp)
		elenco.append(sp)
	sp.texture=imagem(k)
	sp.offset=World.Apoio.deslocamento(sp.texture)
	sp.position=p
	return sp

func capturar(nome: String):
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(nome+".png")==OK)

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	man=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	s.minute=670
	s.clima="sol"
	root.add_child(w)
	w.iniciar(s)
	w.foco_camera=F._centro(Vector2i(54,20))
	w.atualizar(0.1)
	await create_timer(0.4).timeout
	var painel:=CanvasLayer.new()
	root.add_child(painel)
	for k in ["mm29/retrato_ria_mm29","mm33/retrato_vola_mm33","mm32/retrato_mialy_horta_mm32","mm33/retrato_tovo_mm33","mm31/retrato_soa_mm31"]:
		var r:=Sprite2D.new()
		r.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		r.texture=imagem("candidatos/"+k)
		r.position=Vector2(80+80*painel.get_child_count(),224)
		painel.add_child(r)
	for k in ["vola_pilao","mialy_horta","tovo"]:
		var c:=Vector2i(52+reserva.size()*2,20)
		assert(s.vizinhos._livre_exterior(F._centro(c),reserva),str(c))
		reserva.append(c)
		colocar("rejeitados/mm34/"+k+"_mm34",F._centro(c))
	for i in 2:
		var origem:=Vector2i(44 if i==0 else 64,20)
		var fim:=Vector2i(50 if i==0 else 58,20)
		var rota: Array=s.vizinhos._caminho_exterior(F._centro(origem),fim,reserva)
		print(origem,rota)
		assert(not rota.is_empty())
		reserva.append_array(rota)
		var prefixo: String=["candidatos/ria_mm29/","candidatos/soa_mm31/"][i]
		var sp:=colocar(prefixo+"Idle_rotations_south",F._centro(origem))
		placas.append({"sp":sp,"rota":rota,"pre":prefixo,"fim":fim,"passos":0})
	for n in 80:
		for a in placas:
			if a.rota.is_empty():
				colocar(a.pre+"Idle_rotations_south",a.sp.position,a.sp)
				continue
			var alvo:=F._centro(a.rota[0])
			var p: Vector2=a.sp.position.move_toward(alvo,2)
			var d: Vector2=(p-a.sp.position).normalized()
			var dir: String={Vector2.LEFT:"west",Vector2.RIGHT:"east",Vector2.UP:"north",Vector2.DOWN:"south"}[d]
			assert(s.vizinhos._livre_exterior(p,reserva.slice(0,3)))
			colocar(a.pre+"anim_walk/"+dir+"_%02d"%((a.passos/2)%8),p,a.sp)
			a.passos+=1
			if p==alvo:
				a.rota.pop_front()
		assert(placas[0].sp.position.distance_to(placas[1].sp.position)>12)
		if n==24 or n==79:
			await capturar(saida+("visitas" if n==24 else "praca"))
		if filme!="":
			await capturar(filme+"/%04d"%n)
	for a in placas:
		assert(a.sp.position==F._centro(a.fim))
	painel.hide()
	for pessoa in elenco:
		pessoa.hide()
	var j:=0
	for k in ["sprites/galinha_b","rejeitados/mm34/cao_coton_mm34","rejeitados/mm34/gato_malhado_mm34","animals/zebu_f1/Idle_rotations_south"]:
		colocar(k,F._centro(Vector2i(49+3*j,20)))
		j+=1
	await capturar(saida+"porte")
	print("VISITAS_OK")
	quit()
