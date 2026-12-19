extends SceneTree
## Prova no controlador do jogo com um slot exclusivo de laboratório.
const Farm=preload("res://scripts/sim/farm_sim.gd")
const Main=preload("res://scripts/main.gd")
const Pesca=preload("res://scripts/ui/pesca_view.gd")
const SLOT:="user://mm45_margem_descartavel.json"
var m:=Main.new()
var s:=Farm.new()

func _init():
	call_deferred("rodar")

func tocar(p:Vector2, cancelar:=false):
	for pressionado in [true,false]:
		var dedo:=InputEventScreenTouch.new()
		dedo.position=p
		dedo.index=0
		dedo.pressed=pressionado
		dedo.canceled=not pressionado and cancelar
		m.touch._input(dedo)

func rodar():
	s.day=68
	s.minute=675
	s.pos=Farm._centro(Vector2i(26,15))
	s.facing="dir"
	assert(s.salvar(SLOT))
	m.save_path=SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	var margem=m.world.margem_lagoa
	# A lista controla visibilidade de toda a margem. Conferir os dois
	# juncos originais e cada peça adicional por textura, sem contar luzes.
	var juncos:=[Vector2(446,209),Vector2(514,285)]
	var pedras:={Vector2(476,187):false,Vector2(565,253):true}
	var cais:=["trapiche","seixos","seixos","canico","papiro","nenufar","truta"]
	assert(margem.tufos.size()==9 and margem.claros.size()==2)
	for grupo in margem.tufos:
		var sp:Sprite2D=grupo.get_child(-1)
		var recurso:String=sp.texture.resource_path.get_file().get_basename()
		if recurso=="junco_b":
			assert(grupo.position in juncos)
			juncos.erase(grupo.position)
		else:
			assert(recurso.begins_with("oficio_pesqueiro_"))
			var id:=recurso.trim_prefix("oficio_pesqueiro_")
			assert(id in cais)
			if id=="seixos":
				assert(pedras.has(grupo.position) and sp.flip_h==pedras[grupo.position])
				pedras.erase(grupo.position)
			cais.erase(id)
	assert(juncos.is_empty() and cais.is_empty() and pedras.is_empty())
	for nivel in [0,1,2,0]:
		s.lay.aplicar_expansoes(nivel)
		var pe:=Vector2i(26,15 if nivel==0 else 16)
		s.pos=Farm._centro(pe)
		s.facing="dir"
		s.tool_idx=Farm.Defs.TOOLS.find("regador")
		assert(s._pe_livre(s.pos) and s.lay.bloqueada(s.alvo()))
		for clima in ["sol","chuva","noite","gelo"]:
			s.clima="chuva" if clima=="chuva" else "sol"
			s.minute=1280 if clima=="noite" else 675
			s.day=91 if clima=="gelo" else 68
			s.water=1
			m.world.atualizar(0.2)
			m.world.camera.force_update_scroll()
			await process_frame
			assert(margem.claros[0].position==s.pos)
			assert(margem.claros[0].enabled==(clima in ["chuva","noite"]))
			assert(margem.nenufar.visible==(clima!="gelo"))
			assert(margem.taboa.visible==(nivel==0))
			assert(margem.taboa.position==Vector2(6,17*16))
			assert(nivel>0 or margem.taboa.modulate.a<0.3)
			var ponto:Vector2=m.world.get_global_transform_with_canvas()*Farm._centro(s.alvo())
			var energia:=s.energy
			tocar(ponto,true)
			assert(s.water==1 and s.energy==energia)
			tocar(ponto)
			var final:=s.energy
			tocar(ponto)
			assert(final==s.energy and s.pescas==0)
			if clima=="gelo":
				assert(s.water==1 and s.contexto().tipo=="gelo" and s.contexto().rotulo.contains("fonte"))
			else:
				assert(s.water==s.capacidade_agua())
		print("MARGEM_MM45_OK ",nivel)
	s.day=68
	s.minute=675
	s.tool_idx=Farm.Defs.TOOLS.find("mao")
	assert(s.contexto().tipo=="pescar" and s.contexto().ok)
	m.touch._layout()
	var a:Vector2=m.touch.rect_a.get_center()
	var energia:=s.energy
	tocar(a)
	assert(m.pesca!=null and s.pescas==1 and s.energy==energia-s.custo_pesca())
	var p=m.pesca
	p.set_process(false)
	p._process(0.08)
	tocar(a)
	assert(m.pesca==p and p.fase==Pesca.Fase.ESPERA and s.pescas==1)
	p._process(s.pesca_espera())
	tocar(a)
	tocar(a)
	assert(p.fase==Pesca.Fase.DUELO and s.pescas==1)
	for frame in 3000:
		if p.fase!=Pesca.Fase.DUELO:
			break
		p.segurar(p.duelo.centro_zona()+p.duelo.zona_vel*0.2<p.duelo.peixe)
		p._process(1.0/60)
	assert(p.fase==Pesca.Fase.FIM and p.resultado.ok)
	tocar(a)
	assert(s.inv.get(p.resultado.peixe,0)==1 and s.pescas_hoje==1)
	p._process(1.2)
	assert(m.pesca==null)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	print("LAGOA_MM45_OK")
	quit()
