extends SceneTree
## Casos de fronteira sintéticos, fora das partidas usadas para medir a economia.
const F=preload("res://scripts/sim/farm_sim.gd")
const MAXIMO=F.EstoqueTx.MAX_PILHA

func _init():
	for modo in ["historia","vida_livre"]:
		var antigo=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		var s=F.new()
		assert(s.de_dict(antigo.para_dict())=="")
		assert(not s.prog.stats.has(F.Primeiros.PISTA) and s.lay.mundo.destinos.size()==50)
		assert(F.Primeiros.orcamento(s).falta==74)
		# A soleira segue alcançável na malha original e nunca encurta o caminho.
		var porta=Vector2i(18,7)
		var guia=preload("res://scripts/sim/guia_mundo.gd").new()
		guia.marcar(s,Vector2i(7,9))
		assert(guia.distancias[porta]==guia.distancias[porta+Vector2i.DOWN]+1)
		for d in [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT]: assert(s.lay.bloqueada(porta+d))
		s.loc="aviario"
		s.pos=F._centro(Vector2i(3,4))
		s.facing="cima"
		s.tool_idx=F.Defs.TOOLS.find("mao")
		for c in [Vector2i(3,3),Vector2i(7,6),Vector2i(12,3)]:
			assert(s.lay.sala_bloqueada(c,s.loc) and not s.lay.sala_bloqueada(c+Vector2i.DOWN,s.loc))
		s.ovos_prontos=1
		s.inv.ovo=MAXIMO
		assert(s.usar().motivo=="limite_quantidade")
		assert(s.ovos_prontos==1 and not s.prog.stats.has(F.Primeiros.OVO))
		s.inv.ovo=0
		assert(s.usar().ok and s.inv.ovo==1 and s.ovos_prontos==0)
		assert(s.usar().tipo=="ler" and s.inv.ovo==1)
		bento(s)
		s.loc="fazenda"
		s.pos=F._centro(Vector2i(31,10))
		s.facing="baixo"
		s.prog.stats.vara_entregue=1
		assert(s.usar().ok)
		var id=s.peixe_da_linha()
		s.inv[id]=MAXIMO
		var antes=s._lagoa().duplicate()
		assert(s.pescar_resolver(true).motivo=="limite_quantidade")
		assert(s._lagoa()==antes and not s.prog.stats.has(F.Primeiros.LANCE))
		s.inv[id]=0
		s.inv.nabo=4
		s.prog.stats[F.Primeiros.LANCE]=1
		s.prog.stats.pescou_carpa=1
		s.prog.stats.venda_cais_carpa=1
		s.prog.stats.receita_peixe=28
		s._atualiza_pedido()
		assert(s.pedido.get("morador","")=="lucia",str(s.pedido))
		var pedido=s.pedido.duplicate()
		s._atualiza_pedido()
		assert(s.pedido==pedido and not s.prog.stats.has(F.Primeiros.PEDIDO))
		print("LIMITES ",modo)
	print("LIMITES_PESQUEIRO_OK")
	quit()

func bento(s:Object):
	s.loc="oficina"
	s.minute=630
	s.facing="cima"
	s.pos=F._centro(Vector2i(8,7))
	assert(s._perto_do_morador("bento"))
	var falas:=[]
	for i in 3:
		var fala:String=s.conversar_com("bento").texto
		if "serragem" in fala: falas.append(fala)
	assert(falas.size()==1 and s.prog.stats.has("bento_postura"))
