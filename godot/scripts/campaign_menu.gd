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
	for t in [["status","Status"],["shop","Loja"],["sell","Vender"],["works","Obras"],["acts","Ações"],["look","Aparência"],["village","Aldeia"],["diary","Diário"]]:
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
		"village":
			_village()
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
	b.pressed.connect(func():
		if vale.audio!=null:
			vale.audio.click()
		cb.call())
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
	for k in ["muda_alface","muda_feijao","muda_cenoura","muda_tomate","racao","feno","galinha","galo","vaca"]:
		var it: Dictionary=Campaign.ITEMS[k]
		var n: float=10.0 if k in ["racao","feno"] else 1.0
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

## Village tab: residents, their state, the services with the reason when unavailable, carpenter commissions and the vet's last guidance.
func _village() -> void:
	var Mor=vale.Moradores
	var st: Dictionary=Mor.ensure(vale.sim.state)
	var world: Dictionary=vale.resident_world()
	_label("Aldeia do Vale do Amieiro (arte dos moradores ainda temporária). Serviços só no expediente e com o morador no lugar.")
	for id in Mor.ids():
		var d: Dictionary=Mor.defs().moradores[id]
		var r: Dictionary=st.res[id]
		_label("%s — %s: %s | amizade %d | sabe %d fatos" % [str(d.nome),str(d.profissao),vale.resident_status(id),int(r.rel_player.value),r.know.size()])
		var why: String="" if id!="helena" else Mor.service_block(vale.sim.state,"helena",world)
		if id!="helena":
			why=Mor.service_block(vale.sim.state,id,world)
		var idd: String=id
		var b: Button=Button.new()
		b.text=vale.resident_service_label(id)+("" if why=="" else "  — "+why)
		b.custom_minimum_size=Vector2(580,30)
		b.add_theme_font_size_override("font_size",12)
		b.focus_mode=Control.FOCUS_NONE
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.disabled=why!="" and id!="tobias"
		b.pressed.connect(func():
			vale.resident_service(idd)
			_tab("village"))
		if id!="tobias":
			body.add_child(b)
		if id=="clara" and r.has("diagnostico"):
			_label("Última orientação da Clara (dia %d): %s" % [int(r.diagnostico.dia),str(r.diagnostico.texto)])
		if id=="tobias":
			_label("Encomendar obra ao Tobias (você fornece a madeira; ele cobra %d e trabalha junto):" % int(Mor.SERV.tobias.preco))
			for sid in ["galinheiro","deposito","cerca_horta"]:
				var cb: String=Mor.commission_block(vale.sim.state,sid,world)
				var sname: String=str(Campaign.STRUCTS[sid].name)
				var bb: Button=Button.new()
				bb.text="Encomendar: %s%s" % [sname,"" if cb=="" else "  — "+cb]
				bb.custom_minimum_size=Vector2(580,30)
				bb.add_theme_font_size_override("font_size",12)
				bb.focus_mode=Control.FOCUS_NONE
				bb.alignment=HORIZONTAL_ALIGNMENT_LEFT
				bb.disabled=cb!=""
				var sid2: String=sid
				bb.pressed.connect(func():
					vale.resident_commission(sid2)
					_tab("village"))
				body.add_child(bb)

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
	_label("Despensa (conservar alimentos: precisa do depósito reformado)")
	for rid in Campaign.RECIPES:
		var rr: Dictionary=Campaign.RECIPES[rid]
		var avail: float=Campaign.qty(c,str(rr.entrada))
		var kg: float=minf(2.0,floorf(avail*2.0)/2.0)
		var why: String=Campaign.recipe_block(c,rid,maxf(kg,0.5))
		var rid2: String=rid
		var b: Button=Button.new()
		b.text="%s (%.1f kg)%s" % [str(rr.nome),maxf(kg,0.5),"" if why=="" else "  — "+why]
		b.custom_minimum_size=Vector2(580,30)
		b.add_theme_font_size_override("font_size",12)
		b.focus_mode=Control.FOCUS_NONE
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.disabled=why!=""
		var kg2: float=maxf(kg,0.5)
		b.pressed.connect(func():
			if vale.audio!=null:
				vale.audio.click()
			_report(vale.sim.process_food(rid2,kg2))
			_tab("acts"))
		body.add_child(b)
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
	_label("Criador de personagem (só visual: não muda habilidades, atributos nem preços). "+Appearance.describe(draft))
	if ab.fallback:
		_label("Corpo %s ainda sem arte: o jogo usa o corpo-base do mesmo sexo como substituto reversível." % ab.pending)
	var prev=HBoxContainer.new()
	for tex in vale.preview_textures(draft):
		var tr=TextureRect.new()
		tr.texture=tex
		tr.custom_minimum_size=Vector2(96,96)
		tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		prev.add_child(tr)
	body.add_child(prev)
	_label("Corpo e cores iniciais:")
	var row=HFlowContainer.new()
	row.custom_minimum_size=Vector2(580,0)
	for pid in Appearance.preset_ids():
		var b=Button.new()
		b.text=str(pid)
		b.custom_minimum_size=Vector2(56,30)
		b.focus_mode=Control.FOCUS_NONE
		var pp: String=pid
		b.pressed.connect(func():
			var keep: String=str(draft.get("conjunto_id","fazendeiro"))
			draft=Appearance.from_preset(pp,keep)
			_tab("look"))
		row.add_child(b)
	body.add_child(row)
	_label("Conjunto (o fazendeiro tradicional é o destaque inicial):")
	var crow=HFlowContainer.new()
	crow.custom_minimum_size=Vector2(580,0)
	for cj in cat.conjuntos:
		var b2=Button.new()
		b2.text=("★ " if cj.get("destaque",false) else "")+str(cj.rotulo)+("" if cj.status=="gerado" else " (parcial)")
		b2.custom_minimum_size=Vector2(140,30)
		b2.focus_mode=Control.FOCUS_NONE
		var cid: String=cj.id
		b2.pressed.connect(func():
			Appearance.apply_conjunto(draft,cid)
			_tab("look"))
		crow.add_child(b2)
	body.add_child(crow)
	_label("Chapéu (equipável: pode pôr e tirar):")
	var hrow=HFlowContainer.new()
	hrow.custom_minimum_size=Vector2(580,0)
	for h in cat.chapeus:
		var b3=Button.new()
		var ok: bool=h.status=="gerado"
		b3.text=str(h.rotulo)+("" if ok else " [pendente de arte]")
		b3.custom_minimum_size=Vector2(150,30)
		b3.focus_mode=Control.FOCUS_NONE
		b3.disabled=not ok
		var hid: String=h.id
		b3.pressed.connect(func():
			draft.hat_id=hid
			draft.conjunto_id="personalizado"
			_tab("look"))
		hrow.add_child(b3)
	body.add_child(hrow)
	_label("Penteado (a base original continua disponível; estilos pendentes dependem de arte nova):")
	var prow=HFlowContainer.new()
	prow.custom_minimum_size=Vector2(580,0)
	for e in Appearance.hair_options(str(draft.presentation_id)):
		var b4=Button.new()
		var ok4: bool=e.status=="gerado"
		b4.text=str(e.rotulo)+("" if ok4 else " [pendente de arte]")
		b4.custom_minimum_size=Vector2(150,30)
		b4.focus_mode=Control.FOCUS_NONE
		b4.disabled=not ok4
		b4.toggle_mode=false
		var eid: String=e.id
		b4.pressed.connect(func():
			draft.hair_id=eid
			draft.conjunto_id="personalizado"
			_tab("look"))
		prow.add_child(b4)
	body.add_child(prow)
	_label("Barba/bigode: pendentes de arte (ver catálogo).")
	var o: Dictionary=draft.outfit
	for spec in [["Pele","pele","skin_palette_id",""],["Cabelo","cabelo","hair_palette_id",""],["Jaqueta/camisa","jaqueta","upper_color_id","outfit"],["Camisa interna","camisa","shirt_color_id","outfit"],["Calça/saia","calca","lower_color_id","outfit"],["Botas","botas","shoes_color_id","outfit"]]:
		var cur: String=str(o[spec[2]]) if spec[3]=="outfit" else str(draft[spec[2]])
		var nome: String=""
		for e in cat.paletas[spec[1]]:
			if e.id==cur:
				nome=e.nome
		var fabric_note: String=""
		var tbl: Dictionary=Appearance.recolor_table(draft)
		if tbl[spec[1]] is Dictionary:
			fabric_note=" [tecido %s: cor não se aplica]" % tbl[spec[1]].fabric
		var sp=spec
		_button("%s: %s%s  (toque para trocar)" % [spec[0],nome,fabric_note],func():
			var nx: String=Appearance.cycle(sp[1],cur,1)
			if sp[3]=="outfit":
				draft.outfit[sp[2]]=nx
			else:
				draft[sp[2]]=nx
			draft.conjunto_id="personalizado"
			_tab("look"))
	_button("Confirmar aparência e começar",func():
		draft.confirmed=true
		vale.sim.state.appearance=Appearance.validate(draft).profile
		vale.apply_appearance()
		note.text="Aparência salva."
		draft={}
		_tab("look")
		vale.check_auto_cutscene.call_deferred())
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
	_label("Cenas da história (podem ser revistas; rever não dá recompensa):")
	for cid in vale.Cutscenes.ids():
		var cd: Dictionary=vale.Cutscenes.get_def(cid)
		var stt: String=vale.Cutscenes.status(vale.sim.state,cid)
		var rid: String=cid
		_button("▶ %s — %s" % [str(cd.titulo),{"nao_vista":"ainda não vista","vista":"vista","pulada":"pulada"}[stt]],func():
			vale.start_cutscene(rid,stt!="nao_vista"))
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
