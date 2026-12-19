extends SceneTree
## MM13-S: servicos fisicos do povoado, transacao atomica, horario, save v9 e UI.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Catalogo = preload("res://scripts/ui/catalogo.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)
	else:
		print("OK: " + msg)

func frente(s: Object, c: Vector2i, loc: String) -> void:
	s.loc = loc
	s.pos = FarmSim._centro(c)
	s.facing = "cima"

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	await process_frame
	var s = FarmSim.new()
	s.tool_idx = Defs.TOOLS.find("regador")
	s.water = 2
	s.energy = 50
	# Testa os dois acessos do poco, sem criar uma segunda reserva de agua.
	for x in [56,57]:
		frente(s,Vector2i(x,20),"fazenda")
		s.water = 2
		check(s._pe_livre(s.pos) and s.contexto().tipo == "encher", "poco acessivel pelo sul, lado %d" % x)
		check(s.usar().ok and s.water == s.capacidade_agua() and s.energy == 50, "poco enche regador, custo igual ao da lagoa")
		var b: Dictionary = s.para_dict()
		check(not s.usar().ok and s.para_dict() == b, "regador cheio: sem mutacao")
	s.tool_idx = Defs.TOOLS.find("mao")
	check(s.contexto().tipo == "ler" and s.usar().ok, "poco continua observavel, nao pesca")
	s.tool_idx = Defs.TOOLS.find("regador")
	frente(s,Vector2i(7,9),"fazenda")
	s.water = 1
	check(not s.usar().ok and s.water == 1, "nao enche de longe")
	# Balcao de oficina e conversa sao acoes distintas.
	frente(s,Vector2i(8,7),"oficina")
	s.minute = 600.0
	check(s.contexto().tipo == "conversar", "Bento continua conversavel na bancada")
	frente(s,Vector2i(12,5),"oficina")
	check(s._pe_livre(s.pos) and s.contexto().tipo == "oficina" and s.contexto().ok, "mesa de encomendas tem acesso fisico")
	check(s.usar().ok, "mesa abre encomendas")
	var ids: Array = []
	for e in s.catalogo_oficina():
		ids.append(String(e.id))
	check(ids.size() == 12 and not ids.has("semente_nabo") and not ids.has("mel_vara") and ids.has("mel_casa") and ids.has("madeira") and ids.has("pedra") and ids.has("mel_enxada") and ids.has("mel_regador") and ids.has("mel_machado") and ids.has("mel_picareta") and ids.has("mel_foice"), "lista de obras distinta do comercio (Bento vende obras, madeira, pedra e as ferramentas de lavoura e de recurso; a vara e do Teo)")
	s.gold = 0
	var b: Dictionary = s.para_dict()
	check(not s.comprar_servico("mel_casa","oficina").ok and s.para_dict()==b, "sem moedas: recusa atomica")
	s.gold = 1000
	b = s.para_dict()
	check(not s.comprar_servico("semente_nabo","oficina").ok and s.para_dict()==b, "produto alheio ao oficio recusado")
	s.minute = 1080.0
	b = s.para_dict()
	check(not s.contexto().ok and not s.comprar_servico("mel_casa","oficina").ok and s.para_dict()==b, "oficina fecha as 18h, inclusive compra direta")
	s.minute = 419.0
	check(not s.comprar_servico("mel_casa","oficina").ok, "oficina nao vende antes das 7h")
	s.minute = 420.0
	frente(s,Vector2i(11,8),"oficina")
	b = s.para_dict()
	check(not s.comprar_servico("mel_casa","oficina").ok and s.para_dict()==b, "na sala, mas longe da mesa, nao compra")
	frente(s,Vector2i(7,9),"fazenda")
	check(not s.comprar_servico("mel_casa","oficina").ok, "fora da oficina nao compra")
	frente(s,Vector2i(12,5),"oficina")
	s.minute = 600.0
	var cat = Catalogo.new()
	root.add_child(cat)
	cat.abrir(s,ThemeDB.fallback_font,"oficina")
	await process_frame
	var bot: Node = cat.find_child("item_mel_casa",true,false)
	check(bot != null and cat.find_child("item_semente_nabo",true,false)==null, "UI mostra obras, nao sementes")
	var gravacoes: Array = []
	cat.salvar_animal = func():
		gravacoes.append(s.para_dict().duplicate(true))
		return true
	b = s.para_dict().duplicate(true)
	if bot != null:
		bot.emit_signal("pressed")
		await process_frame
	check(b==s.para_dict() and gravacoes.is_empty(), "abrir orçamento não paga a obra")
	var confirmar: Button = cat.find_child("confirmar_reforma",true,false)
	check(confirmar!=null and not confirmar.disabled, "orçamento aguarda pagamento explícito")
	if confirmar!=null:
		confirmar.emit_signal("pressed")
		await process_frame
	check(gravacoes.size()==1 and gravacoes[0]==s.para_dict(), "pagamento gravado uma única vez")
	var voltar: Button = cat.find_child("voltar_reforma",true,false)
	check(voltar!=null, "recibo depois do pagamento")
	if voltar!=null:
		voltar.emit_signal("pressed")
		await process_frame
	check(cat.find_child("item_mel_roca",true,false)!=null, "volta à lista da oficina")
	check(s.gold == 300 and int(s.entregas.get("mel_casa",0)) == 1 and s.prog.nivel_mel("casa")==0, "botao encomenda cobra uma vez, entrega amanha")
	check(cat.find_child("item_mel_casa",true,false)==null, "encomenda pendente some da lista")
	b=s.para_dict()
	check(not s.comprar_servico("mel_casa","oficina").ok and s.para_dict()==b, "recusa encomenda duplicada")
	cat.fechar_menu()
	await process_frame
	var salvo: Dictionary = s.para_dict()
	var rec = FarmSim.new()
	check(Defs.SAVE_VERSION == 9 and rec.de_dict(salvo)=="" and rec.entregas==s.entregas and rec.loc=="oficina", "save v9 preserva pedido e local")
	rec.dormir(true)
	check(rec.prog.nivel_mel("casa")==1 and rec.entregas.is_empty() and rec.gold==300, "obra aplicada na manha seguinte, sem cobranca dupla")
	# H1-C3: enxada e regador sao servico do Bento (balcao, horario); longe do balcao a mesma compra e recusada sem efeito
	var f: FarmSim = FarmSim.new()
	f.gold = 2000
	f.minute = 600.0
	frente(f, Vector2i(7, 9), "fazenda")
	var bf: Dictionary = f.para_dict()
	check(not f.comprar_servico("mel_enxada", "oficina").ok and f.para_dict() == bf, "enxada nao se compra longe do balcao do Bento")
	frente(f, Vector2i(12, 5), "oficina")
	var r1: Dictionary = f.comprar_servico("mel_enxada", "oficina")
	check(r1.ok and f.gold == 1660 and f.prog.servicos.has("enxada") and f.prog.nivel_mel("enxada") == 0, "enxada reforcada: servico do Bento cobra 340 (15% menos), com prazo")
	var r2: Dictionary = f.comprar_servico("mel_regador", "oficina")
	check(r2.ok and f.gold == 1362 and f.prog.servicos.has("regador"), "regador de cobre: servico cobra 298")
	f.dormir(true)
	frente(f, Vector2i(12, 5), "oficina")
	f.minute = 600.0
	check(f.servico_pronto("enxada") and f.servico_pronto("regador") and f.prog.nivel_mel("enxada") == 0, "no dia seguinte estao prontas, mas so valem apos a retirada")
	check(f.comprar_servico("retirar_enxada", "oficina").ok and f.comprar_servico("retirar_regador", "oficina").ok, "retirada no balcao")
	check(f.prog.nivel_mel("enxada") == 1 and f.prog.nivel_mel("regador") == 1 and f.prog.servicos.is_empty() and f.entregas.is_empty(), "ferramentas melhoradas depois da retirada (detalhes em servico_ferramenta_tests)")
	var fv: FarmSim = FarmSim.new()
	fv.gold = 5000
	frente(fv, Vector2i(12, 5), "oficina")
	var bv: Dictionary = fv.para_dict()
	check(not fv.comprar_servico("mel_vara", "oficina").ok and fv.para_dict() == bv, "vara continua fora do balcao do Bento (e do Teo)")
	# Regressao: mercearia fechada nao deve continuar abrindo catalogo apos horario.
	var m = FarmSim.new()
	m.gold = 1000
	frente(m,Vector2i(6,8),"mercearia")
	m.minute = 1200.0
	b = m.para_dict()
	check(m._pe_livre(m.pos) and m.contexto().tipo=="catalogo" and not m.contexto().ok, "mercearia fechada as 20h")
	check(not m.usar().ok and not m.comprar_servico("semente_nabo","mercearia").ok and m.para_dict()==b, "sem compras fora do horario")
	m.minute = 480.0
	check(m.contexto().ok and m.comprar_servico("semente_nabo","mercearia").ok and m.gold==910, "mercearia aberta as 8h, compra normal")
	print("SERVICOS_POVOADO checks=%d falhas=%d" % [checks,falhas])
	print("SERVICOS_POVOADO_OK" if falhas==0 else "SERVICOS_POVOADO_FALHA")
	quit(1 if falhas>0 else 0)
