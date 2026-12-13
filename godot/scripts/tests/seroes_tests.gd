extends SceneTree
## MM48 | Ações da simulação nos pontos de interação, com deslocamento
## dirigido e crédito inicial para comprar as aves. Nenhum contador injetado.
const F = preload("res://scripts/sim/farm_sim.gd")
const S = preload("res://scripts/sim/seroes.gd")
const V = F.Viveiro
const M = F.Mares
var s: RefCounted
var falhas := 0
var checks := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, nome: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(nome)

func agir(c: Vector2i, tipo: String, ferramenta: String = "mao", dir: String = "cima") -> void:
	s.loc = "fazenda"
	s.pos = F._centro(c - F.Defs.DIRS[dir])
	s.facing = dir
	s.tool_idx = F.Defs.TOOLS.find(ferramenta)
	var ctx: Dictionary = s.contexto()
	conferir(s._pe_livre(s.pos) and s.alvo()==c and ctx.tipo==tipo and ctx.ok and s.usar().ok, tipo+" "+str(ctx))

func conferir_album(ids: Array) -> void:
	var antes: Dictionary = s.para_dict().duplicate(true)
	var novo := F.new()
	var erro := novo.de_dict(JSON.parse_string(JSON.stringify(antes,"",true,true)))
	conferir(erro=="","reabertura "+erro)
	for id in S.CAPITULOS:
		conferir(S.liberado(s,id)==(id in ids) and S.liberado(novo,id)==(id in ids),"página "+id+" em "+str(ids))
	conferir(S.total(s)==ids.size() and S.total(novo)==ids.size(),"total "+str(ids))
	conferir(s.para_dict()==antes,"ler não altera a carreira")
	if erro=="":
		s = novo

func rodar() -> void:
	conferir(S.CAPITULOS.keys()==["roca","aves","pesca","cozinha","pomar","vila","viveiro","mares"],"ordem dos oito capítulos")
	for id in S.CAPITULOS:
		var f: Dictionary = S.CAPITULOS[id]
		conferir(f.pista.length()<=55 and f.bilhete.length()<=125 and f.autor!="","texto "+id)
	conferir(S.total(F.new())==0 and not S.liberado(null,"roca"),"legado e ausência de partida")
	for modo in ["historia","vida_livre"]:
		s = F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		conferir(not S.liberado(s,"outro") and not S.liberado(s,"serao_roca"),"id inválido")
		conferir_album([])
		var c := Vector2i(7,12)
		agir(c,"lavrar","enxada","baixo")
		agir(c,"plantar","sementes","baixo")
		conferir(not S.liberado(s,"roca"),"plantar ainda não é regar")
		agir(c,"regar","regador","baixo")
		s.gold = 1000
		for item in ["galinha","galinha","galinha","racao"]:
			conferir(s.comprar(item).ok,"compra "+item)
		agir(V.TRAVESSIA,"viveiro_abrir")
		agir(V.CANTEIRO,"viveiro_plantar")
		conferir_album(["roca"])
		s.dormir(false)
		agir(Vector2i(18,7),"alimentar")
		s.conversar_com("teo")
		s.conversar_com("teo")
		conferir(not S.liberado(s,"vila"),"é preciso conversar com os dois")
		s.conversar_com("lucia")
		conferir_album(["roca","vila"])
		s.dormir(false)
		agir(Vector2i(18,7),"ovos")
		conferir_album(["roca","vila","aves"])
		s.loc = "casa"
		s.pos = F._centro(Vector2i(12,6))
		s.facing = "cima"
		conferir(s.lay.sala_fogao(s.alvo()) and s.cozinhar("omelete").ok and s.inv.ovo==1,"omelete no fogão")
		conferir_album(["roca","vila","aves","cozinha"])
		agir(M.BAIXIO,"mares_abrir")
		s.minute = 720
		agir(M.BAIXIO,"pescar")
		conferir(not s.pescar_resolver(false).ok and not S.liberado(s,"pesca"),"tentativa sem peixe")
		agir(M.BAIXIO,"pescar")
		conferir(s.pescar_resolver(true).ok and S.liberado(s,"pesca"),"peixe fisgado")
		agir(M.MESA,"mares_cozinhar")
		agir(M.BANCA,"mares_abastecer")
		conferir(s.inv.ovo==0,"consumiu todos os ovos")
		conferir_album(["roca","vila","aves","cozinha","pesca","viveiro"])
		s.dormir(false)
		agir(M.BANCA,"mares_premio")
		conferir_album(["roca","vila","aves","cozinha","pesca","viveiro","mares"])
		# A laranjeira só frutifica no verão e no outono.
		while s.estacao()==0 and s.day<30:
			s.dormir(false)
		agir(Vector2i(27,3),"colher_fruta")
		conferir_album(S.CAPITULOS.keys())
	print("SEROES_MM48 verificacoes=",checks," falhas=",falhas)
	quit(1 if falhas else 0)
