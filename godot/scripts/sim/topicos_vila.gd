extends RefCounted
## Memória de acontecimentos: janelas curtas por morador, sem alterar amizade.
## Dados autorais. Datas opcionais em progresso.stats; saves antigos continuam válidos.
const JANELA := 4
const INICIO := "topico_inicio_"
const LIDO := "topico_lido_"
# Empates de data seguem a ordem declarada. O acontecimento mais recente vem primeiro.
const TOPICOS := {
	"chegada_mialy":{
		"lucia":"Mialy dormiu? Baixei o sino da venda um pouquinho. Comigo também era assim, um olho no caixa e outro no berço.",
		"bento":"Lixei duas vezes as bordas do barquinho. Quero ver a cara da pequena quando ele flutuar."},
	"votos_praca":{
		"lucia":"Vendi todas as flores antes do almoço. Fazia tempo que eu não via Teo sorrir daquele jeito.",
		"bento":"O pai dele me ensinou a entalhar. Reconheci a mão do velho no banco onde vocês trocaram votos."},
	"corredor_vivo":{
		"teo":"Do barco dá pra ver um risco de flores no barranco. Até a água ali parece mais fresca.",
		"bento":"Deixei um intervalo entre as ripas. Os bichinhos precisam passar de uma moita pra outra."},
	"primeira_estaca":{
		"lucia":"Eu guardava até as pontas dos ramos. Soa diz que basta uma estaca bem cuidada por semana.",
		"teo":"Um galhinho vira outro tomateiro? Vou ter de arrumar mais potes para o molho."},
	"mistura_vola":{
		"lucia":"O pilão da Vola tem uma rachadura que parece um rio. Desde criança eu sei a hora do almoço pelo som dele.",
		"bento":"Baixei a travessa do cocho em dois dedos. Repare como as pequenas alcançam a borda agora."},
	"abrigos_tovo":{
		"teo":"Uma flecha azul passou rente ao barco. A dona do poleiro pescou antes de mim.",
		"lucia":"Tovo veio buscar um banquinho. Diz que dá para ouvir as rãs lá da nascente sem molhar os pés."},
	"colher": {
		"lucia": "A primeira colheita tem um gosto diferente, não tem? Guarde algumas sementes e faça planos para o próximo canteiro.",
		"bento": "A terra já começou a devolver seu trabalho. Quando precisar de uma cerca nova, venha conversar comigo."},
	"pescou": {
		"teo": "Então o primeiro peixe veio! Repare na correnteza da próxima vez. Cada margem conta uma história diferente.",
		"lucia": "Peixe fresco muda o cardápio de uma casa. Se sobrar, experimente uma receita antes de vender tudo."},
	"pinto_nasceu": {
		"lucia": "Um pintinho nasceu na fazenda! Os primeiros dias pedem comida e abrigo. Acompanhe os pequenos no menu Animais.",
		"bento": "O galinheiro ganhou mais uma vida. É para isso que gosto de fazer casas e abrigos."},
	"ordenhou_zebu": {
		"lucia": "O primeiro leite da fazenda já saiu. Pense no que pode preparar com ele, além da remessa.",
		"bento": "Cuidar de um zebu dá trabalho. Que bom que você conseguiu tirar o primeiro leite."},
	"pedido_entregue": {
		"bento": "Quando um vizinho cumpre a palavra, a vila fica mais forte. Continue olhando o quadro da praça.",
		"teo": "Um pedido cumprido vale mais do que parece. A gente aprende em quem pode confiar."},
	"servico_retirado": {
		"bento": "Agora é hora de experimentar a ferramenta melhorada. Se notar diferença no trabalho, conte-me na próxima visita."},
	"obra_pronta": {
		"bento": "Uma obra pronta é só o começo. O melhor é ver o espaço ganhar uso com o passar dos dias.",
		"lucia": "Uma mudança na fazenda também muda os planos da vila. Quero saber como você vai aproveitar o espaço."},
	"cozinhou": {
		"lucia": "Seu primeiro prato está pronto. Uma boa refeição vale também pelo descanso que proporciona.",
		"teo": "Aprender a cozinhar muda o jeito de pescar. Às vezes o peixe rende mais numa panela do que na caixa."},
	"colher_fruta": {
		"lucia": "Chegou a primeira laranja do pomar! Minha vó guardava a casca no pote de açúcar.",
		"teo": "Laranja no barco é uma beleza. O difícil é descascar com uma mão na vara."},
	"iniciou_composto": {
		"bento": "Meu primeiro caixote de composto ficou tão pesado que virou parte da horta.",
		"lucia": "Meu pai varria as folhas pra longe. Eu juntava tudo de volta pro adubo."},
	"pinto_cresceu": {
		"bento": "Já cresceu? Fiz a rampa pensando nos pezinhos. Daqui a pouco nem precisa dela.",
		"teo": "Mudou o som do galinheiro. Lá na margem já dá pra ouvir uma voz nova."},
	"feira_podio": {
		"teo": "Eu ia assobiar na hora do prêmio. Aí ouvi seu nome e bati palma com o chapéu.",
		"lucia": "A banca ficou vazia na hora do seu prêmio. Até o Bento largou o troco e foi ver!"}
}

static func _evento(e: String) -> String:
	if e.begins_with("pescou_"):
		return "pescou"
	if e.begins_with("cozinhou_"):
		return "cozinhou"
	return e

## Chamado APÓS o contador real do acontecimento. Não inventar datas para saves antigos.
static func registrar(stats: Dictionary, e: String, dia: int) -> void:
	var evento := _evento(e)
	if dia < 1 or not TOPICOS.has(evento):
		return
	var chave := INICIO + evento
	if int(stats.get(evento,0)) == 1 and not stats.has(chave):
		stats[chave] = dia

static func _chave_lida(evento: String, morador: String) -> String:
	return LIDO + evento + "_" + morador

## Consulta pura; um morador pode comentar cada acontecimento uma única vez.
static func disponivel(stats: Dictionary, morador: String, dia: int) -> Dictionary:
	var melhor := {}
	var data := 0
	for evento in TOPICOS:
		if not TOPICOS[evento].has(morador):
			continue
		var inicio := int(stats.get(INICIO + evento,0))
		if inicio < 1 or dia < inicio or dia - inicio >= JANELA:
			continue
		if stats.has(_chave_lida(evento,morador)) or inicio <= data:
			continue
		data = inicio
		melhor = {"id":evento,"texto":TOPICOS[evento][morador]}
	return melhor

## Só consumir ao escolher a fala que de fato será apresentada.
static func aplicar(stats: Dictionary, morador: String, dia: int, fala: Dictionary) -> bool:
	var assunto := disponivel(stats,morador,dia)
	if assunto.is_empty():
		return false
	fala["texto"] = assunto.texto
	if assunto.id in ["chegada_mialy","votos_praca","corredor_vivo","primeira_estaca","mistura_vola","abrigos_tovo"]:
		fala["expressao"] = "rindo" if assunto.id=="votos_praca" and morador=="lucia" else "feliz"
	stats[_chave_lida(String(assunto.id),morador)] = dia
	return true

## Marcadores reconhecidos, datas sem futuro e leitura dentro da janela.
static func validar(stats: Dictionary, dia: int) -> bool:
	var chaves := {}
	for evento in TOPICOS:
		var inicio_key: String = INICIO + String(evento)
		chaves[inicio_key] = true
		var inicio := int(stats.get(inicio_key,0))
		if stats.has(inicio_key) and (inicio < 1 or inicio > dia or int(stats.get(evento,0)) < 1):
			return false
		for morador in TOPICOS[evento]:
			var k := _chave_lida(evento,morador)
			chaves[k] = true
			if stats.has(k):
				var leitura := int(stats[k])
				if inicio < 1 or leitura < inicio or leitura > dia or leitura - inicio >= JANELA:
					return false
	for k in stats:
		if (String(k).begins_with(INICIO) or String(k).begins_with(LIDO)) and not chaves.has(k):
			return false
	return true
