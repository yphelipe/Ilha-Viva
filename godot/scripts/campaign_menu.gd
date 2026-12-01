extends Control
## M06 Android-friendly menu: tabs of large buttons (status, shop, sell, works, actions).
## Every button calls WorldSim/Campaign through CampaignScene; the menu stores no state.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Appearance=preload("res://scripts/sim/appearance.gd")
const Progress=preload("res://scripts/sim/progress.gd")
var vale
var camps
var tab: String="status"
var body: VBoxContainer
var tabs: HBoxContainer
var note: Label
var draft: Dictionary={}

func setup(v,cs) -> void:
	vale=v
	camps=cs
	visible=false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var bg=ColorRect.new()
	bg.color=Color(0.10,0.14,0.10,0.94)
	bg.position=Vector2(14,10)
	bg.size=Vector2(612,340)
	add_child(bg)
	tabs=HBoxContainer.new()
	tabs.position=Vector2(20,14)
	add_child(tabs)
	for t in [["status","Status"],["shop","Loja"],["sell","Vender"],["works","Obras"],["acts","Ações"],["look","Aparência"],["diary","Diário"]]:
		var b=Button.new()
		b.text=t[1]
		b.custom_minimum_size=Vector2(70,30)
		b.add_theme_font_size_override("font_size",11)
		b.focus_mode=Control.FOCUS_NONE
		b.pressed.connect(func(): _tab(t[0]))
		tabs.add_child(b)
	var close=Button.new()
	close.text="Fechar"
	close.custom_minimum_size=Vector2(80,30)
	close.add_theme_font_size_override("font_size",12)
	close.pressed.connect(func(): toggle(false))
	tabs.add_child(close)
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(20,50)
	scroll.size=Vector2(600,270)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	body=VBoxContainer.new()
	body.custom_minimum_size=Vector2(590,0)
	scroll.add_child(body)
	note=Label.new()
	note.position=Vector2(22,324)
	note.add_theme_font_size_override("font_size",11)
	note.add_theme_color_override("font_color",Color("#fff1ce"))
	add_child(note)

func toggle(on: bool) -> void:
	visible=on
	if on:
		_tab(tab)
	vale.hero.set("frozen",on or camps.working)

func _tab(t: String) -> void:
	tab=t
	for ch in body.get_children():
		ch.queue_free()
	match t:
		"status":
			_status()
		"shop":
			_shop()
		"sell":
			_sell()
		"works":
			_works()
		"acts":
			_acts()
		"look":
			_look()
		"diary":
			_diary()

func _label(text: String) -> void:
	var l=Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",11)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size=Vector2(580,0)
	body.add_child(l)

func _button(text: String,cb: Callable) -> void:
	var b=Button.new()
	b.text=text
	b.custom_minimum_size=Vector2(580,30)
	b.add_theme_font_size_override("font_size",12)
	b.focus_mode=Control.FOCUS_NONE
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(cb)
	body.add_child(b)

func _report(r: Dictionary) -> void:
	note.text=r.message
	vale._say(r.message)
	vale._refresh_world_visuals(false)
	camps.refresh()
	_tab(tab)

func _status() -> void:
	var c: Dictionary=camps.camp()
	var cond=Campaign.condition(c)
	_label("Moedas: %d   |   Condição: %s   |   Peso guardado: %.0f/%.0f kg" % [c.money,cond.label,Campaign.weight_kg(c),Campaign.capacity_kg(c)])
	_label("Fome %d%%   Sede %d%%   Energia %d%%" % [roundi(c.needs.hunger*100),roundi(c.needs.thirst*100),roundi(c.needs.energy*100)])
	var lines: Array=[]
	for k in c.inv:
		lines.append("%s: %.1f %s" % [Campaign.ITEMS[k].name,c.inv[k].qty,Campaign.ITEMS[k].unit])
	_label("Inventário: " + (", ".join(lines) if not lines.is_empty() else "vazio") + ". Ferramentas: " + ", ".join(c.tools))
	_label("Cocho: %.1f kg de ração  |  Ninho: %d ovos  |  Galinhas: %d" % [c.trough.C/Campaign.FEED_C_PER_KG,int(c.nest.eggs),vale.sim.owned_hens()])
	var wf: Dictionary=Campaign.welfare(vale.sim.state)
	if wf.n>0:
		_label("Bem-estar das galinhas: %s (alimentadas %d%%). %s" % [wf.label,roundi(wf.fed*100.0)," ".join(wf.tips)])
	var st: Array=[]
	for k in c.structures:
		st.append("%s: %s" % [Campaign.STRUCTS[k].name,c.structures[k].state])
	_label("Propriedade — " + "; ".join(st))
	if not c.orders.is_empty():
		var os: Array=[]
		for o in c.orders:
			if o.status=="in_transit":
				os.append("%s (%s x%s)" % [o.id,Campaign.ITEMS[o.item].name,str(o.qty)])
		if not os.is_empty():
			_label("Pedidos a caminho: " + ", ".join(os))
	_label("Receitas %d / despesas %d moedas." % [c.fin.income,c.fin.expenses])

func _shop() -> void:
	var c: Dictionary=camps.camp()
	_label("Loja do vale — entrega amanhã na caixa do portão. Moedas: %d" % c.money)
	Campaign.ensure_market(c)
	for k in ["muda_alface","muda_feijao","muda_cenoura","muda_tomate","racao","galinha"]:
		var it: Dictionary=Campaign.ITEMS[k]
		var n: float=10.0 if k=="racao" else 1.0
		var price: int=Campaign.price_buy(c,k)*int(n)
		var stock: int=int(c.market[k].stock)
		var kk=k
		var nn=n
		var gate: String=Campaign.skill_gate(c,k)
		_button(("Comprar %s %s%s — %d moedas (estoque %d)" % [it.name,str(int(n)) if n>1 else "1 ",it.unit if n>1 else it.unit,price,stock])+("  [BLOQUEADO: %s]" % gate if gate!="" else ""),func(): _report(vale.sim.buy(kk,nn)))
	for o in c.orders:
		if o.status=="in_transit":
			var oid: String=o.id
			_button("Cancelar pedido %s (%s) e receber %d moedas" % [o.id,Campaign.ITEMS[o.item].name,o.price],func(): _report(Campaign.cancel_order(vale.sim.state,oid)))

func _sell() -> void:
	var c: Dictionary=camps.camp()
	var month: int=int(vale.sim.calendar().month)
	_label("Ponto de venda do mercado regional. Preço cai com a saturação e se recupera com os dias.")
	var any=false
	for k in ["ovo","alface","feijao","cenoura","tomate"]:
		var q: float=Campaign.qty(c,k)
		if q<=0.0001:
			continue
		any=true
		var unit: int=Campaign.price_sell(c,k,month)
		var kk=k
		var half: float=maxf(1.0,floorf(q/2.0))
		var qq: float=floorf(q)
		_button("Vender metade (%d) de %s por ~%d moedas" % [int(half),Campaign.ITEMS[k].name,roundi(unit*half)],func(): _report(vale.sim.sell(kk,half)))
		if qq>=1.0:
			_button("Vender tudo (%d) de %s por ~%d moedas" % [int(qq),Campaign.ITEMS[k].name,roundi(unit*qq)],func(): _report(vale.sim.sell(kk,qq)))
	if not any:
		_label("Você não tem nada que o mercado compre: ovos, alface, feijão-vagem, cenoura ou tomate.")

func _works() -> void:
	var c: Dictionary=camps.camp()
	_label("Obras exigem madeira recolhida (kg C) e tempo. Vá até o local e use a ação 'Reformar'. Madeira: %.1f kg C." % Campaign.qty(c,"madeira"))
	for id in ["galinheiro","deposito","cerca_horta","celeiro"]:
		var info: Dictionary=Campaign.repair_info(c,id)
		if info.is_empty():
			_label("%s: %s (não reformável nesta fase)." % [Campaign.STRUCTS[id].name,c.structures[id].state])
		elif info.done:
			_label("%s: reformado." % info.name)
		else:
			_label("%s (%s): precisa de %.1f kg C de madeira e %d min." % [info.name,info.state,info.wood,info.minutes])
	if c.work!=null:
		_button("Cancelar obra atual",func(): camps.perform({"kind":"cancel_work"}); _tab("works"))

func _acts() -> void:
	var c: Dictionary=camps.camp()
	_label("Ações pessoais")
	for k in ["ovo","alface","feijao","cenoura","tomate"]:
		if Campaign.qty(c,k)>=1.0:
			var kk=k
			_button("Comer %s" % Campaign.ITEMS[k].name,func(): _report(vale.sim.eat(kk,1.0)))
	_button("Beber água da cisterna",func(): _report(vale.sim.drink()))
	_button("Arte: alternar candidatas PixelLab ↔ arte antiga (reversível, tecla F8)",func(): note.text="Arte ativa: "+vale.toggle_art(); _tab("acts"))
	for a in camps.actions_here():
		var aa=a
		_button("Aqui: " + a.label,func(): camps.perform(aa); _tab("acts"))

# ------------------------------------------------------------------ appearance (editor with live preview)
func _look() -> void:
	if draft.is_empty():
		draft=Appearance.ensure(vale.sim.state).duplicate(true)
	var cat: Dictionary=Appearance.catalog()
	var ab: Dictionary=Appearance.art_body(draft)
	_label("Aparência (só visual: não muda habilidades, atributos nem preços). "+Appearance.describe(draft))
	if ab.fallback:
		_label("Arte deste corpo ainda não foi gerada (%s): o jogo usa o corpo-base como substituto reversível." % ab.pending)
	_label("Prévia com as bases estáticas novas (aguardam aprovação visual). O personagem do jogo só muda quando a base for aprovada e animada.")
	var prev=HBoxContainer.new()
	var hb=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_bases.json"))
	var key: String="fem" if str(draft.presentation_id)=="fem" else "masc"
	if hb is Dictionary and hb.bases.has(key):
		var bs: Dictionary=hb.bases[key]
		var table: Dictionary=Appearance.recolor_table(draft)
		for d in ["south","east","north","west"]:
			var t=load("res://data/"+bs.frames[d].file)
			var m=load("res://data/"+bs.mascaras[d])
			var tr=TextureRect.new()
			if t is Texture2D and m is Texture2D:
				tr.texture=ImageTexture.create_from_image(Appearance.recolor_image(t.get_image(),m.get_image(),bs.materiais,table))
			tr.custom_minimum_size=Vector2(96,96)
			tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			prev.add_child(tr)
	body.add_child(prev)
	var row=HFlowContainer.new()
	row.custom_minimum_size=Vector2(580,0)
	for pid in Appearance.preset_ids():
		var b=Button.new()
		b.text=str(pid)
		b.custom_minimum_size=Vector2(60,30)
		b.focus_mode=Control.FOCUS_NONE
		var pp: String=pid
		b.pressed.connect(func(): draft=Appearance.from_preset(pp); _tab("look"))
		row.add_child(b)
	body.add_child(row)
	var o: Dictionary=draft.outfit
	for spec in [["Pele","pele","skin_palette_id",""],["Cabelo","cabelo","hair_palette_id",""],["Jaqueta","jaqueta","upper_color_id","outfit"],["Camisa","camisa","shirt_color_id","outfit"],["Calça","calca","lower_color_id","outfit"],["Botas","botas","shoes_color_id","outfit"]]:
		var cur: String=str(o[spec[2]]) if spec[3]=="outfit" else str(draft[spec[2]])
		var nome: String=""
		for e in cat.paletas[spec[1]]:
			if e.id==cur:
				nome=e.nome
		var sp=spec
		_button("%s: %s  (toque para trocar)" % [spec[0],nome],func():
			var nx: String=Appearance.cycle(sp[1],cur,1)
			if sp[3]=="outfit":
				draft.outfit[sp[2]]=nx
			else:
				draft[sp[2]]=nx
			_tab("look"))
	_button("Confirmar aparência",func():
		draft.confirmed=true
		vale.sim.state.appearance=Appearance.validate(draft).profile
		vale.apply_appearance()
		note.text="Aparência salva."
		draft={}
		_tab("look"))
	_button("Voltar (descartar mudanças)",func(): draft={}; _tab("status"))

# ------------------------------------------------------------------ diary: skills, goals, pending animations
func _diary() -> void:
	var c: Dictionary=camps.camp()
	_label("Diário da propriedade — metas cumpridas: %d/%d" % [Progress.goals_done(c),Progress.GOALS.size()])
	for line in Progress.summary_lines(c):
		_label("• "+line)
	var p: Dictionary=Progress.ensure(c)
	for g in Progress.GOALS:
		var done: bool=p.goals.has(g.id)
		_label("%s %s — %s (prêmio %d moedas)" % ["✔" if done else "○",g.titulo,g.desc,int(g.premio)])
	var miss: Array=[]
	for id in camps.missing_clips:
		miss.append("%s (%d vezes)" % [camps.acoes.acoes[id].nome,int(camps.missing_clips[id])])
	var pend: Array=[]
	for id in camps.acoes.acoes:
		var r: Dictionary=camps.acoes.acoes[id]
		if str(r.status_arte)!="disponivel":
			pend.append("%s: %s" % [r.nome,r.pendente])
	_label("Animações ainda em preparação: "+"; ".join(pend))
	if not miss.is_empty():
		_label("Feitas sem animação nesta sessão: "+", ".join(miss))
