extends SceneTree
const HUD = preload("res://scripts/ui/hud.gd")
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Ponta = preload("res://scripts/sim/ponta_costa.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")

func _init():
	call_deferred("rodar")

func rodar():
	var s:=Farm.nova_carreira_configurada(Perfis.criar("historia","classico",true))
	var h:=HUD.new()
	var tela:=SubViewport.new()
	root.add_child(tela)
	tela.add_child(h)
	h.iniciar(s,ThemeDB.fallback_font)
	var n:=0
	for largura in [480,540,585]:
		tela.size=Vector2i(largura,270)
		await process_frame
		for pe in [Vector2(largura/2,135),Vector2(largura-58,32),Vector2(115,32)]:
			h.atualizar({},pe)
			h.recado("Boletim da manhã")
			for objeto in s.lay.objects:
				if not objeto.id in Ponta.NOTAS:
					continue
				for prefixo in ["Memória anotada · ",""]:
					var txt:String=prefixo+objeto.gatilhos[0].texto
					h.aviso(txt,pe)
					h.ler_manha(0.25,pe)
					await process_frame
					var l:Label=h.leitura
					assert(l.text==txt and l.visible and not h.boletim.visible)
					assert(l.get_line_count()==l.get_visible_line_count())
					assert(not l.get_rect().intersects(h._topo))
					assert(not l.get_rect().intersects(Rect2(pe-Vector2(18,36),Vector2(36,48))))
					assert(h.raiz.get_rect().encloses(l.get_rect()),str([n,l.get_rect(),h.raiz.get_rect(),h._topo]))
					n+=1
			h.ler_manha(15,pe)
			h.ler_manha(0,pe)
			assert(not h.leitura.visible and h.boletim.visible)
			h.limpar_manha()
	assert(n==54)
	tela.free()
	print("HUD_PLACAS_OK ",n)
	quit()
