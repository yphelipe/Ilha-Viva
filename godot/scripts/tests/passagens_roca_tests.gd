extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Piso = preload("res://scripts/sim/passagens_roca.gd")
const Vista = preload("res://scripts/world/passagem_view.gd")
const Mats = preload("res://scripts/world/materiais_terreno.gd")
const SLOT := "user://ensaio_canteiros_mm39b.json"
var n := 0
var erros := 0
var gravacoes := 0
var pasta := OS.get_environment("CAMINHOS_OUT")

func _init() -> void:
	call_deferred("rodar")

func checar(ok: bool, detalhe: String) -> void:
	n += 1
	if not ok:
		erros += 1
		push_error(detalhe)

func foto(id: String) -> void:
	await process_frame
	if pasta.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	checar(root.get_texture().get_image().save_png(pasta.path_join(id+".png")) == OK, "Imagem "+id)

func toque(b: Button) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = true
	e.position = b.size*0.5
	b.gui_input.emit(e)

func rodar() -> void:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	var m := Menu.new()
	root.add_child(m)
	m.abrir(s,ThemeDB.fallback_font,{})
	var v := Vista.new()
	root.add_child(v)
	v.montar(Mats.carregar())
	v.visible = false
	m._ir("planejar")
	await foto("planejar")
	var original: Dictionary = s.para_dict()
	var abrir:Button=m.corpo.get_node("abrir_caminhos")
	toque(abrir)
	toque(abrir)
	checar(abrir.is_inside_tree() and abrir.disabled, "O botão dura até o fim do toque")
	await process_frame
	await process_frame
	checar(m.aba == "caminhos" and s.para_dict() == original, "Abrir não altera a partida")
	await foto("editor")
	var botoes: Array = []
	for no in m.corpo.get_children():
		if no is Button:
			for outro in botoes:
				checar(not no.get_rect().intersects(outro.get_rect()), "Interseção "+no.name+" / "+outro.name)
			botoes.append(no)
			checar(Rect2(Vector2.ZERO, m.corpo.size).encloses(no.get_rect()),"Botão dentro do painel")
		if no is Label:
			checar(Rect2(Vector2.ZERO, m.corpo.size).encloses(no.get_rect()),"Rótulo dentro do painel")
	checar(botoes.size() == 64,"60 casas, três modelos e retorno")
	for i in [2, 1, 0]:
		toque(m.corpo.get_node("padrao_"+str(i)))
		checar(Piso.ler(s) == Piso.modelo(i), "Modelo "+str(i))
		v.sincronizar(s)
		checar(v.visible == (i != 2), "Textura ativa")
	var pontos := Vista.pontos(Piso.ler(s),s.lay)
	for c: Vector2i in pontos:
		checar(not s.lay.bloqueada(c) and s.lay.terreno(c) in ["g","f","p"],"Sem colisão nem água")
	checar(pontos.has(Vector2i(10,11)) and pontos.has(Vector2i(16,15)) and pontos.has(Vector2i(5,15)), "Três ligações")
	for y in 6:
		for x in 10:
			var c := Vector2i(x+6,y+12)
			var b: Button = m.corpo.get_node("piso_%s_%s" % [c.x,c.y])
			var antes := Piso.ler(s)
			toque(b)
			var depois := Piso.ler(s)
			antes[y] = int(antes[y]) ^ (1<<x)
			checar(antes==depois, "Toque altera uma casa")
			toque(b)
			checar(Piso.ler(s)==Piso.modelo(0), "Segundo toque devolve a casa")
			checar(s.lay.terreno(c)=="f" and s._pe_livre(F._centro(c), []),"Área agricultável e caminhável")
	toque(m.corpo.get_node("piso_7_13"))
	var padrao := Piso.ler(s)
	checar(not Piso.alternar(s,Vector2i(6,11)) and not Piso.aplicar(s,-1), "Limites")
	var energia: int=s.energy
	var agua: int=s.water
	var ouro: int=s.gold
	s.pos=F._centro(Vector2i(7,12))
	s.facing="baixo"
	for ferramenta in ["enxada","sementes","regador"]:
		s.tool_idx = s.Defs.TOOLS.find(ferramenta)
		checar(s.usar().ok,"Uso sobre a passagem "+ferramenta)
	var alvo := Vector2i(7,13)
	checar(s.soil.size()==1 and s.soil[alvo].cultura=="nabo" and s.soil[alvo].molhado,"Um nabo regado")
	checar(s.energy==energia-7 and s.water==agua-1 and s.gold==ouro,"Custo normal do primeiro plantio")
	checar(Piso.ler(s)==Piso.modelo(0) and padrao[1]==18,"Enxada remove só a pedra alvo")
	checar(not Piso.alternar(s,alvo),"Proteger planta")
	m._ir("caminhos")
	checar(m.corpo.get_node("piso_7_13").disabled,"Planta indisponível no editor")
	v.visible=false
	await foto("cultivo")
	toque(m.corpo.get_node("piso_11_12"))
	var final := Piso.ler(s)
	checar(s.salvar(SLOT),"Gravar desenho")
	var copia=F.new()
	checar(copia.carregar(SLOT)=="" and Piso.ler(copia)==final and copia.para_dict()==s.para_dict(),"Leitura sem perda")
	for sufixo in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT+sufixo))
	for valor in [-1,1024,1.5,"x"]:
		var d: Dictionary = s.para_dict().duplicate(true)
		d.progresso.stats.piso_roca_0=valor
		checar(F.validar(d)!="","Limite de dez colunas")
	var parcial: Dictionary = s.para_dict().duplicate(true)
	parcial.progresso.stats.erase("piso_roca_5")
	checar(F.validar(parcial)!="", "Plano truncado")
	m.gravar_caminhos = func(): return false
	toque(m.corpo.get_node("voltar_caminhos"))
	await process_frame
	await process_frame
	checar(m.aba=="caminhos" and m.caminhos_alterados and m.status.text.contains("Falha"),"Edição preservada se a gravação falhar")
	m.gravar_caminhos = func():
		gravacoes+=1
		return s.salvar(SLOT)
	toque(m.corpo.get_node("voltar_caminhos"))
	await process_frame
	await process_frame
	checar(m.aba=="planejar","Voltar")
	checar(gravacoes==1 and not m.caminhos_alterados and copia.carregar(SLOT)=="" and Piso.ler(copia)==final,"Retorno salva uma vez antes da pausa")
	m._ir("caminhos")
	m._ir("diario")
	checar(gravacoes==1,"Sem gravação para uma visita sem alterações")
	m._ir("caminhos")
	toque(m.corpo.get_node("padrao_1"))
	toque(m.corpo.get_node("piso_6_12"))
	m._ir("diario")
	checar(m.aba=="diario" and gravacoes==2 and copia.carregar(SLOT)=="" and Piso.ler(copia)==[73,72,72,72,72,72],"Trocar de aba guarda o desenho alterado")
	m._ir("caminhos")
	toque(m.corpo.get_node("piso_6_12"))
	m.gravar_caminhos = func(): return false
	m.fechar_menu()
	checar(not m.is_queued_for_deletion() and m.caminhos_alterados and m.aba=="caminhos", "Falha ao fechar mantém o desenho editável")
	m.gravar_caminhos = func():
		gravacoes+=1
		return s.salvar(SLOT)
	toque(m.corpo.get_node("piso_6_12"))
	m.fechar_menu()
	checar(m.is_queued_for_deletion() and gravacoes==3 and copia.carregar(SLOT)=="" and Piso.ler(copia)==[73,72,72,72,72,72] and copia.soil[alvo].molhado,"Fechar preserva o nabo e treze pedras antes de suspender")
	for sufixo in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT+sufixo))
	await process_frame
	v.free()
	print("PASSAGENS_ROCA checks=",n," falhas=",erros)
	quit(1 if erros else 0)
