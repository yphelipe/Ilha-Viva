extends SceneTree
## Oito bilhetes opcionais. Os marcos usam o contador de eventos da simulação.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Correio = preload("res://scripts/sim/correio.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const DIAS := {
	"lucia_toalha":7, "bento_goteira":15, "teo_fita":29, "bento_bolso":39,
	"ria_tamarindo":57, "lucia_mancha":66, "teo_correnteza":87, "bento_cadeira":100
}
var erros := 0
var checagens := 0

func exigir(ok: bool, contexto: String) -> void:
	checagens += 1
	if not ok:
		erros += 1
		push_error(contexto)

func _init() -> void:
	call_deferred("rodar")

func eventos(s: Object) -> void:
	for i in 6:
		s.prog.contar("colher")
	for i in 3:
		s.prog.contar("regar")
		s.prog.contar("pescou_carpa")
	s.prog.contar("colher_fruta")
	s.prog.contar("cozinhou_omelete")
	s.prog.contar("ovos")
	s.prog.contar("ovos")

func conferir(s: Object, dia: int) -> void:
	for id in DIAS:
		var esperado: int = DIAS[id] if dia >= int(DIAS[id]) else 0
		exigir(int(s.prog.stats.get(Correio.CHEGOU+id,0)) == esperado, "%s dia %d" % [id,dia])

func rodar() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Correio.ARQUIVO))
	exigir(Correio.validar_catalogo(dados) == "", "Catálogo")
	for c in dados.cartas:
		if DIAS.has(c.id):
			exigir(not c.has("origem") and not c.has("anexo"),"Bilhete comum sem prêmio "+c.id)
	var legado := Farm.new()
	eventos(legado)
	for dia in DIAS.values():
		legado.day = dia
		exigir(Correio.amanhecer(legado)==0,"Preservar carreira legada")
	var sem = Farm.nova_carreira_configurada(Perfis.criar("vida_livre","classico"))
	for dia in DIAS.values():
		sem.day = dia
		sem.clima = "chuva" if dia == 15 else "sol"
		Correio.amanhecer(sem)
		conferir(sem,0)
	sem.day = 102
	eventos(sem)
	Correio.amanhecer(sem)
	for id in DIAS:
		exigir(sem.prog.stats.has(Correio.CHEGOU+id)==(int(DIAS[id])>=85),"Sem entrega retroativa "+id)
	sem.day = 130
	sem.clima = "sol"
	Correio.amanhecer(sem)
	exigir(not sem.prog.stats.has(Correio.CHEGOU+"bento_goteira"),"Sem goteira no sol")
	sem.clima = "chuva"
	Correio.amanhecer(sem)
	exigir(sem.prog.stats.get(Correio.CHEGOU+"bento_goteira")==130,"Recupera na primavera seguinte")
	for modo in ["vida_livre","historia"]:
		for avatar in ["feminino","masculino"]:
			var s = Farm.nova_carreira_configurada(Perfis.criar(modo,"classico"))
			s.avatar = avatar
			eventos(s)
			for dia in DIAS.values():
				s.day = dia-1
				s.clima = "chuva" if dia==15 else "sol"
				s.clima_forcado = s.clima
				Correio.amanhecer(s)
				conferir(s, dia-1)
				s.dormir(false)
				conferir(s, dia)
				exigir(Correio.amanhecer(s)==0,"Amanhecer idempotente")
			var t := Farm.new()
			var motivo := t.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
			exigir(motivo=="","Reabrir pendentes "+motivo)
			conferir(t,100)
			var itens := t.inv.duplicate(true)
			var saldo := t.gold
			var historia: Array = t.prog.historia_vista.duplicate()
			var novas := t.cartas_novas()
			if modo=="vida_livre" and avatar=="feminino":
				await painel(t)
			else:
				for id in DIAS:
					exigir(t.ler_carta(id).ok,"Leitura "+id)
			exigir(t.cartas_novas()==novas-8,"Somente os oito bilhetes lidos")
			var u := Farm.new()
			exigir(u.de_dict(JSON.parse_string(JSON.stringify(t.para_dict())))=="","Reabrir lidas")
			for id in DIAS:
				var r := u.ler_carta(id)
				exigir(r.ok and not r.nova and r.anexo.is_empty(),"Releitura "+id)
			exigir(u.inv==itens and u.gold==saldo and u.prog.historia_vista==historia,"Economia e narrativa intactas")
	print("CARTAS_MM42 verificações=%d erros=%d" % [checagens,erros])
	if erros==0:
		print("CARTAS_MM42_OK")
	quit(1 if erros else 0)

func painel(s: Object) -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._abrir_correio()
	for id in DIAS:
		menu._ler_carta(id)
		await process_frame
		var l: Label = menu.find_child("carta_texto",true,false)
		exigir(l!=null and l.get_line_count()>1 and l.get_line_count()*l.get_line_height()<=96 and l.size.x <=410,"Texto visível "+id)
	menu.queue_free()
	await process_frame
