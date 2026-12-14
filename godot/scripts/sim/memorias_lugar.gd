extends RefCounted
const Origens = preload("res://scripts/sim/origens.gd")
## Memórias autorais ligadas a objetos reais do mapa; registro opcional e único.
## A leitura não concede ouro, XP, amizade, itens ou desbloqueios de economia.
const PREFIXO := "memoria_lugar_"
const NOTAS := {
	"vcaixote1": {"titulo":"O caderno de Lúcia","pista":"Caixotes perto da mercearia","texto":"Lúcia anota o que cada família precisa antes de encomendar a próxima carga. Quando a praça está aberta, os vizinhos também dividem receitas e ingredientes. Confira o quadro de pedidos antes de vender toda a colheita.","destino":"praca"},
	"vbarco": {"titulo":"Remendos de maré","pista":"Um barco perto da casa do pescador","texto":"Teo conserva um pedaço da madeira do primeiro barco de seu pai. Aprendeu a deixar uma margem descansar quando a pesca enfraquece. Compare as populações no planejamento antes de escolher onde lançar a vara.","destino":"teo"},
	"vlenha1": {"titulo":"Madeira que ganha forma","pista":"Lenha nos arredores da oficina","texto":"Bento separa madeira de queima e peças de trabalho. As ferramentas encomendadas ficam com ele durante o serviço. Combine o prazo com os dias de lavoura para não precisar delas enquanto estiverem na oficina.","destino":"oficina"},
	"pedra_grande_pomar": {"titulo":"Uma divisa antiga","pista":"Pedra grande na divisa do pomar","texto":"A pedra já estava aqui antes das cercas. Almir dizia que o terreno precisava de ciclos diferentes, não de pressa. Ria pesquisa como alternar culturas para preservar a saúde do solo.","destino":"pomar"},
	"mb_placa_219": {"titulo":"Três caminhos na mata","pista":"Placa de um entroncamento na mata","texto":"Quem segue para a clareira pode observar os sinais da vida da mata pela manhã. O acampamento oferece descanso; a enseada leva à pesca costeira. Voltar por outro caminho ajuda a conhecer os contornos da ilha.","destino":"clareira"},
	"mb_varal_215": {"titulo":"Folhas ao sol","pista":"Varal no acampamento da mata","texto":"Ria separa as folhas de aloé colhidas das que ainda crescem. As plantas de coleta têm tempo próprio de recuperação. Vale voltar depois de alguns dias, sem insistir sempre na mesma trilha.","destino":"acampamento"},
	"vs_barco": {"titulo":"O barco do rancho","pista":"Embarcação no Rancho da Foz","texto":"A associação dos pescadores cuida da água perto das raízes. O projeto das margens do Vale do Sul começa no posto do rancho. Mudas protegidas hoje ajudam os peixes a se recuperar nos dias seguintes.","destino":"rancho"},
	"vs_descanso": {"titulo":"Banco virado para a água","pista":"Banco de descanso no Vale do Sul","texto":"Deste banco se vê a correnteza encontrar o mar. Teo diz que a água não é igual em toda a ilha: no inverno, o gelo impede a pesca em partes dos lagos, mas a água costeira permanece aberta.","destino":"foz"},
	"mb_placa_221": {"titulo":"A enseada de Teo","pista":"Placa na margem da enseada","texto":"Teo deixou um risco na placa para lembrar a margem preferida. Antes de pescar, ele consulta o estado dos pesqueiros. Se a população estiver baixa, passa um dia em outro trecho e deixa a água descansar.","destino":"enseada"},
	"mb_placa_222": {"titulo":"Pedras e pequenas colheitas","pista":"Placa do pedral seco","texto":"Ria guarda no caderno o dia em que visitou o pedral. Entre as pedras, procura recursos que já voltaram a crescer. Uma visita curta, alternada com o acampamento, evita retornar sempre ao mesmo lugar sem encontrar nada.","destino":"pedral"},
	"vs_cais": {"titulo":"Água para a viagem","pista":"Barril ao lado do Rancho da Foz","texto":"Antes de sair, os pescadores dividem a água e decidem quem fica no rancho. A foz é um bom ponto para planejar o próximo trecho da caminhada. A fonte e a curva do rio ficam a oeste do posto.","destino":"rancho"},
	"vs_rede": {"titulo":"As mudas da associação","pista":"Caixote de mudas no rancho","texto":"Teo escreveu no caixote as etapas do projeto das margens. O primeiro passo é conhecer a proposta no varal de peixes do rancho. Depois, visite as placas do rio com madeira e regador para ajudar a recuperar os trechos.","destino":"rancho"},
	"pc_placa_ponta": {"titulo":"Redes e caminhos","pista":"Placa no início da Ponta da Costa","texto":"A Ponta da Costa liga os moradores ao mirante e ao bosque. Uma visita à coleta no dia certo evita voltar sempre ao mesmo lugar, antes que os recursos se recuperem.","destino":"ponta"},
	"pc_placa_mirante": {"titulo":"O ritmo da maré","pista":"Placa no mirante da ponta","texto":"Três placas levam à Vigia. Volte na baixa ao norte do mirante. Teo alterna pesqueiros para dar descanso aos cardumes. Consulte o estoque antes de pescar.","destino":"mirante"},
	"pc_placa_bosque": {"titulo":"O bosque que retorna","pista":"Placa ao sul da trilha","texto":"Entre os coqueiros, o bosque oferece aloé e galhos caídos. Voltar depois de alguns dias permite que parte da coleta renasça, sem apressar o ritmo da natureza.","destino":"bosque_ponta"},
}

static func pendente(stats: Dictionary, id: String) -> bool:
	return NOTAS.has(id) and not stats.has(PREFIXO+id)

static func total(stats: Dictionary) -> int:
	var n := 0
	for id in NOTAS:
		if stats.has(PREFIXO+String(id)):
			n += 1
	return n

static func ler(stats: Dictionary, id: String) -> Dictionary:
	if not NOTAS.has(id) or not stats.has(PREFIXO+id):
		return {}
	var out: Dictionary = NOTAS[id].duplicate(true)
	out["dia"] = int(stats[PREFIXO+id])
	return out

## Apenas uma leitura presencial de um gatilho ativo pode produzir memória.
static func registrar(s: Object, c: Vector2i) -> bool:
	if s.loc != "fazenda" or s.tool_name() != "mao" or s.alvo() != c or not s._pe_livre(s.pos):
		return false
	var g: Dictionary = s.lay.gatilho(c)
	var id: String = String(g.get("obj",""))
	if g.get("tipo","") != "ler" or not NOTAS.has(id):
		return false
	if s.contexto().get("tipo","") != "ler":
		return false
	var nova := pendente(s.prog.stats,id)
	if nova:
		s.prog.stats[PREFIXO+id] = s.day
	if Origens.guiada(s) and id == Origens.PISTAS[s.avatar]:
		if not s.prog.cumprida("chegada"):
			if nova:
				s.prog.enfileirar_historia("rastro_origem")
		elif s.prog.stats.has(s.Correio.LIDA + Origens.CARTAS[s.avatar] + "fim"):
			s.prog.enfileirar_historia("epilogo_origem")
		elif nova:
			s.prog.enfileirar_historia("lembranca_origem")
	return nova

static func validar(stats: Dictionary, dia: int) -> bool:
	var n := 0
	for key in stats:
		var k := String(key)
		if not k.begins_with(PREFIXO):
			continue
		if not NOTAS.has(k.trim_prefix(PREFIXO)):
			return false
		var v: Variant = stats[key]
		if not (v is int or v is float) or not is_finite(float(v)) or float(v) != floorf(float(v)) or v < 1 or v > dia:
			return false
		n += 1
	return n <= int(stats.get("ler",0))
