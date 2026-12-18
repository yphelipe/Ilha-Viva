extends SceneTree
## Regressão dirigida. Dois toques completos no mesmo quadro em botões
## que reconstroem a página, sem emitir pressed diretamente.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Ber = preload("res://scripts/sim/bercario.gd")
var menu: Menu
var gravacoes := 0

func _init():
	call_deferred("rodar")

func duplo(nome:String):
	var b := menu.find_child(nome,true,false) as Button
	assert(b and b.is_visible_in_tree() and not b.disabled,nome)
	var p := b.get_global_rect().get_center()
	assert(root.get_visible_rect().has_point(p))
	for i in 2:
		for baixo in [true,false]:
			var ev := InputEventScreenTouch.new()
			ev.position=p
			ev.pressed=baixo
			root.push_input(ev,true)
			assert(b.is_inside_tree(),nome+" saiu durante o toque")
	await process_frame
	await process_frame

func rodar():
	var s := Farm.nova_carreira_configurada(Farm.Perfis.criar("historia","classico",true))
	s.obras.celeiro={"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	s.gado.append(s.Gado.novo(0,s.day,true))
	s._sincroniza_gado()
	s.gado[0].afeto=8
	s.gado[0].carinho=s.day
	menu=Menu.new()
	root.add_child(menu)
	menu.salvar_pedido.connect(func(): gravacoes+=1)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("aves")
	await process_frame
	await duplo("abrir_gado")
	assert(menu.aba=="gado")
	await duplo("voltar_aves")
	assert(menu.aba=="aves")
	await duplo("abrir_gado")
	await duplo("bercario")
	assert(Ber.reservado(s) and s.previa_animal("zebu").vagas==0 and gravacoes==1)
	for i in 7:
		s.Gado.alimentar(s.gado[0],s.day)
		s.dormir(false)
	assert(s.prog.stats[Ber.NOITES]==7)
	s.inv.leite=2
	menu._ir("gado")
	await process_frame
	await duplo("bercario")
	assert(s.prog.stats[Ber.LEITE]==1 and s.inv.leite==1 and gravacoes==2)
	assert(menu.find_child("bercario",true,false)==null)
	await duplo("gado_pastagem")
	assert(menu.aba=="pastagem")
	menu.fechar_menu()
	await process_frame
	await process_frame
	print("M11_BERCARIO_OK pares=6 reservas=1 mamadas=1 gravacoes=",gravacoes)
	quit()
