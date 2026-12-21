extends Node2D
## Visão da fazenda: terreno por grade dupla (tileset Wang PixelLab), solo/cultivos, objetos ordenados por Y, jogador, câmera e luz do dia.
## Só LÊ a simulação (FarmSim); a entrada e o relógio ficam em main.gd.
const Defs = preload("res://scripts/sim/defs.gd")
const REVESTIMENTOS := {
	"casa_teo":"sprites/r21_telha_mare",
	"entreposto":"sprites/r21_casa_despacho",
	"oficina":"sprites/r21_ferros_bento",
}
var margens := preload("res://scripts/world/margens_2112.gd").new()
var anexos_prop := preload("res://scripts/world/fachadas_propriedade.gd").new()
var fornada=preload("res://scripts/world/fornada_view.gd").new()
const Art = preload("res://scripts/art.gd")
const Animacoes = preload("res://scripts/world/catalogo_animacoes.gd")
const Mobiliario = preload("res://scripts/world/mobiliario_vila.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const Avatares = preload("res://scripts/sim/avatares.gd")
const SalaModular = preload("res://scripts/world/sala_modular.gd")
const PisoRural = preload("res://scripts/world/piso_rural.gd")
const Servico = preload("res://scripts/world/servico_quintal.gd")
var _servico: Servico
const Quintal = preload("res://scripts/world/quintal_mm36.gd")
const Restinga=preload("res://scripts/world/restinga.gd")
const VilaAcostamento=preload("res://scripts/world/vila_acostamento.gd")
const CostaVivaView=preload("res://scripts/world/costa_viva_view.gd")
const MateriaisTerreno = preload("res://scripts/world/materiais_terreno.gd")
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Bando = preload("res://scripts/sim/chicken_flock.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const Gradacao = preload("res://scripts/world/gradacao.gd")
const AmbienteLuz = preload("res://scripts/world/ambiente_luz.gd")
const LuzVaranda = preload("res://scripts/world/luz_varanda.gd")
var varanda := LuzVaranda.new()
var aviario:=preload("res://scripts/world/aviario_view.gd").new()
var margem_lagoa := preload("res://scripts/world/margem_lagoa.gd").new()
var mares_view:=preload("res://scripts/world/feira_mares_view.gd").new()
const LotePraca = preload("res://scripts/world/lote_praca.gd")
const CopasIlha = preload("res://scripts/world/copas_ilha.gd")
const Habitats=preload("res://scripts/world/habitats.gd")
const Quintais=preload("res://scripts/world/quintais.gd")
var quintais:=Quintais.new()
var tintura:=preload("res://scripts/world/tinturaria_view.gd").new()
var rede_teo:Sprite2D
var fibras:=preload("res://scripts/world/fibras_view.gd").new()
const Caminho=preload("res://scripts/world/pescadores_view.gd")
var oficio_view:=preload("res://scripts/world/oficio_view.gd").new()
var florada_view:=preload("res://scripts/world/florada_view.gd").new()
var tramas_view:=preload("res://scripts/world/tramas_view.gd").new()
var vigia_view:=CostaVivaView.new()
var redes_view:=preload("res://scripts/world/casa_redes_view.gd").new()
var oficios:=preload("res://scripts/world/oficios_view.gd").new()
var feira_vila:=preload("res://scripts/world/feira_vila_view.gd").new()
var triagem:=preload("res://scripts/world/triagem_pomar_view.gd").new()
var encosta_view:=preload("res://scripts/world/encosta_view.gd").new()
var rota:=preload("res://scripts/world/rota_view.gd").new()
var serra_view:=preload("res://scripts/world/serra_view.gd").new()
const TorrePonta = preload("res://scripts/world/torre_ponta.gd")
var centro_ilha:=preload("res://scripts/world/centro_ilha.gd").new()
var sul_ilha:=preload("res://scripts/world/sul_ilha.gd").new()
var vale_ilha:=preload("res://scripts/world/vale_ilha.gd").new()
var serra_ilha:=preload("res://scripts/world/serra_ilha.gd").new()
const Cabeceira = preload("res://scripts/world/cabeceira_ilha.gd")
var mangue_view:=preload("res://scripts/world/mangue_view.gd").new()
var viveiro_view:=preload("res://scripts/world/viveiro_view.gd").new()
const LuzesLocais = preload("res://scripts/world/luzes_locais.gd")
const NpcTint = preload("res://scripts/world/npc_tint.gd")
const Aparencia = preload("res://scripts/world/aparencia.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const InteriorContinuo = preload("res://scripts/world/interior_continuo.gd")
const T: int = 16
var sim: Object
var terreno: Node2D
const SoloCanteiro = preload("res://scripts/world/solo_canteiro.gd")
const PassagemView = preload("res://scripts/world/passagem_view.gd")
var passagens: PassagemView
var solo_canteiro: SoloCanteiro
var mira_solo: Node2D
var previa := Vector2i(-1,-1)
var _golpe := Vector2i(-1,-1)
var _pulso := 0.0
var mundo: Node2D                 # filhos ordenados por Y (objetos, jogador, animais)
var jogador: Sprite2D
var ninfeias: Node2D
var camera: Camera2D
var foco_camera: Variant = null     # H1-C5: cena dirigida assume a camera (Vector2 em pixels do mapa) ou null = segue o jogador
var luz: CanvasModulate
var _ambiente_luz: Dictionary = {}
var _luzes_locais: Dictionary = {}
var objetos_nodes: Dictionary = {}
var _coletas_nodes: Array = []       # Só recursos da lavoura e da natureza.
var _coletas_vistas: Array = []
var _safra_vista: Array = []
var _cond_nodes: Array = []          # MM17-H1: [id, no] dos objetos condicionais (obras, recursos); visibilidade = lay.ativo(id)
var _cond_dinamicas: Array = []
var _obras_vistas: Array = []
var _previa: Node2D = null           # MM17-H1: prévia (fantasma) da obra no lote escolhido
## Distância de um ciclo em pixels lógicos. Velocidade e colisões continuam na simulação.
const CICLO := {"teo":22.0,"bento":24.0,"lucia":18.0,"fazendeira_b":36.0,"fazendeiro_b":38.0}
var _passo := 0.0
var _ultimo_pe := Vector2.INF
var _local_pe := ""

## A mesma fonte para a cena e a cartografia. Recebe o tipo já resolvido
## pelo habitat. Não carregar o desenho legado antes de selecionar a variante.
static func textura_objeto(o:Dictionary, spec:Dictionary) -> Texture2D:
	match o.id:
		"bambu_v2", "bambu_a1": return Art.tex("sprites/oficio_mangue_bambuzal")
		"placa": return Art.tex("sprites/oficio_mercearia_catalogo")
		"placa_povoado": return Art.tex("sprites/oficio_mercearia_feirinha")
		"mb_mangueira_037": return Art.tex("sprites/oficio_rota_ramagem")
		"tutor_leste": return Art.tex("sprites/oficio_encosta_sombreiro")
		"capim_p1": return Art.tex("sprites/capim_limao_mm49")
	if spec.get("montagem",false):
		return Mobiliario.textura("mesa_feira" if o.tipo=="banca_mares" else o.tipo)
	return Art.tex(CopasIlha.chave(o,LotePraca.chave(o,String(spec.arte))))


static func fase_passo(id: String, anterior: float, distancia: float) -> float:
	if not is_finite(distancia) or distancia>20.0:
		return 0.0
	return fposmod(anterior+distancia/float(CICLO.get(id,36.0)),1.0)

var _andando: bool = false
var _anim_acao: String = ""
const Paisagem = preload("res://scripts/world/paisagem.gd")
var paisagem := Paisagem.new()
const Estacao = preload("res://scripts/world/estacao.gd")
const LuzRegional = preload("res://scripts/world/luz_regional.gd")
var materiais_regionais: Array[ShaderMaterial] = []
var intensidade_regional: float = 1.0
const ClimaView = preload("res://scripts/world/clima_view.gd")
var clima_view: CanvasLayer
var _dia_folhas := -1
var _est_vista: int = -1
var _clima_vista: String = ""
var _loc_clima: String = ""
var _flores: Array = []
var _flores_ids: Array = []
var _aloes: Array = []   # MM21-F: {no, sp, id, f1, f2} - aloe colhido mostra sprite f2 (sem espiga) em vez de sumir
var _pomares: Array = []   # MM13: {sp, id, f1, f2} - troca com/sem fruta conforme a safra
var _moradores: Dictionary = {}   # id -> {no, sp, t}
var _anim_t: float = 0.0
# Índices a partir de zero. Atravessar o limiar basta mesmo que o frame seja pulado.
const CONTATO := {"hoe":5,"water":5,"harvest":4,"mine":5,"chop":5,"scythe":4}
signal contato(acao: String)
var _contato_em := -1.0
var animais: Array = []

# tipo de objeto -> {arte, ancora: "pe" (centro-base da célula) | "canto" (canto inferior esquerdo da célula base)}
const SPRITES := {
	"banca_mares": {"arte":"sprites/mesa_feira_f1","ancora":"pe","montagem":true},
	"mesa_mares": {"arte":"sprites/teo_int_mesa","ancora":"pe"},
	"viveiro_canteiro": {"arte":"sprites/mov_rural_cocho","ancora":"pe"},
	"viveiro_entregas": {"arte":"sprites/teo_int_cesto","ancora":"pe"},
	"casa": {"arte": "sprites/casa_d", "ancora": "canto"},
	"caixote": {"arte": "sprites/caixa_a", "ancora": "canto"},   # MM11-6: mobiliario da praca com arte original ja existente
	"barril": {"arte": "sprites/reservatorio_cheio", "ancora": "canto"},
	# Lote 21 (16/12/2026): tres fachadas PixelLab com silhueta, volumes e cor proprios (empena escalonada + toldo; empena alta + galpao das redes; volume lateral baixo + area coberta). Substituem as do lote 20 (mercearia_f5 / *_p20), sem pos-processo por codigo.
	"mercearia": {"arte": "sprites/venda_verde_1712", "ancora": "canto", "ox": 9},
	"casa_teo": {"arte":"sprites/fachada_casa_teo_p21_chao", "ancora":"canto", "ox":2},   # M04 adendo 2: derivada assentada no chao (tools/assentar_casa_teo.py), sem palafitas nem escada elevada
	"oficina": {"arte":"sprites/fachada_oficina_p21", "ancora":"canto", "ox":6},
	"junco_fibras":{"arte":"sprites/junco_enseada_fibras","ancora":"pe"},
	"padaria": {"arte":"sprites/padaria_1812", "ancora":"canto", "ox":11, "oy":7},
	"barranco":{"arte":"sprites/oficio_serra_barranco","ancora":"pe"},
	"quartzito":{"arte":"sprites/oficio_serra_quartzito","ancora":"pe"},
	"roselha":{"arte":"sprites/oficio_serra_roselha","ancora":"pe"},
	"urze":{"arte":"sprites/oficio_serra_urze","ancora":"pe"},
	"estufim":{"arte":"sprites/oficio_rota_orquidario","ancora":"canto","ox":3},
	"entreposto":{"arte":"sprites/oficio_rota_alfandega","ancora":"canto","ox":2},
	"cura":{"arte":"sprites/oficio_encosta_varanda","ancora":"canto","ox":10},
	"tutor":{"arte":"sprites/oficio_encosta_latada","ancora":"canto","ox":-2},
	"terreiro_cura":{"arte":"sprites/oficio_encosta_esteira","ancora":"canto","ox":0},
	"apiario":{"arte":"sprites/apiario_1812","ancora":"canto","ox":9,"oy":3},
	"caixa_mel":{"arte":"sprites/oficio_serra_caixa","ancora":"canto","ox":1},
	"cume":{"arte":"sprites/oficio_serra_mirante","ancora":"canto","ox":-4},
	"moinho": {"arte":"sprites/moinho_1812", "ancora":"canto", "ox":10, "oy":3},
	"trancado":{"arte":"sprites/r92_varanda_bako","ancora":"canto","ox":0},
	"secagem":{"arte":"sprites/r92_brisa","ancora":"canto","ox":0},
	"tinturaria": {"arte":"sprites/r92_indigo","ancora":"canto","ox":3},
	"cabana": {"arte": "sprites/r92_beneficio", "ancora": "canto", "ox": 10},   # MM17-H1: a ruina reformada (118x89 na caixa 8x6): Casa de Beneficiamento
	"celeiro": {"arte": "sprites/celeiro_m10", "ancora": "canto", "ox": 15},
	"estufa": {"arte": "sprites/estufa_f3", "ancora": "canto", "ox": 3},         # MM17-H1: estufa de mudas 90x68 na caixa 6x4 (elevacao frontal)
	"galhada": {"arte": "sprites/galhada_f2", "ancora": "pe"},                  # MM17-H1: galhos caidos (madeira coletavel que rebrota)
	"ruina": {"arte": "sprites/ruina_f2", "ancora": "canto", "ox": 2},           # MM12-ID: cabana abandonada (palha desabada, trepadeira)
	"poco": {"arte": "sprites/poco_praca_1712", "ancora": "canto"},
	"baoba_duplo_1712": {"arte": "sprites/baoba_duplo_1712", "ancora":"pe"},
	"farol_1712": {"arte": "sprites/farol_1712", "ancora":"pe"},
	"cerca_vale_1712": {"arte": "sprites/cerca_vale_1712", "ancora":"pe"},
	"banco": {"arte": "sprites/banco_f1", "ancora": "canto"},
	"rack_peixe": {"arte": "sprites/rack_peixe_f1", "ancora": "canto"},
	"barco": {"arte": "sprites/barco_f1", "ancora": "canto"},
	"lenha": {"arte": "sprites/lenha_f1", "ancora": "canto"},
	"reserva_lenha": {"arte": "sprites/lenha_f1", "ancora": "canto", "ox": -6},   # M04 adendo 2: reserva do Bento na lateral oeste do lote (centrada na coluna 62)
	"varal": {"arte": "sprites/varal_f1", "ancora": "canto"},
	"mesa_feira": {"arte": "sprites/mesa_feira_f1", "ancora": "canto", "ox": 3, "montagem": true},
	"cerca_quebrada": {"arte": "sprites/cerca_quebrada_f1", "ancora": "canto"},
	"galinheiro": {"arte": "sprites/galinheiro_casa_poedeiras", "ancora": "canto", "ox": 2},   # ox = deslocamento horizontal em px (MM08-B): porta desenhada (px 13..34 da arte) coincide com a celula-gatilho dx=1
	"caixa": {"arte": "sprites/remessa_f1", "ancora": "canto"},       # MM12-ID: caixa de remessa reconhecivel (bandeira vermelha, hortalicas)
	"arvore": {"arte": "sprites/arvore_a", "ancora": "pe"},
	"pomar": {"arte": "sprites/arvore_fruta_f1", "ancora": "pe"},       # MM13: laranjeira colhivel (estado f1 com fruta / f2 sem fruta)
	"girassol": {"arte": "sprites/girassol_f1", "ancora": "pe"},
	"capim_alto": {"arte": "sprites/capim_alto_f1", "ancora": "pe"},
	"toco": {"arte": "sprites/toco_f1", "ancora": "pe"},
	"pedra_grande": {"arte": "sprites/pedra_grande_f1", "ancora": "pe"},
	"pinheiro": {"arte": "sprites/pinheiro_a", "ancora": "pe"},          # conifera perene: sem tinta sazonal
	"ravenala": {"arte": "sprites/ravenala_f1", "ancora": "pe"},          # MM14: flora tropical perene (ilha inspirada em Madagascar): sem tinta sazonal
	"bananeira": {"arte": "sprites/bananeira_f1", "ancora": "pe"},
	"baoba": {"arte": "sprites/baoba_f1", "ancora": "pe"},
	"bambu": {"arte": "sprites/bambu_f1", "ancora": "pe"},
	"hibisco": {"arte": "sprites/hibisco_f1", "ancora": "pe"},
	"flamboyant": {"arte": "sprites/flamboyant_f1", "ancora": "pe"},
	"mangueira": {"arte": "sprites/mangueira_f1", "ancora": "pe"},
	"coqueiro": {"arte": "sprites/coqueiro_f1", "ancora": "pe"},
	"acacia": {"arte": "sprites/acacia_f1", "ancora": "pe"},
	"frangipani": {"arte": "sprites/frangipani_f1", "ancora": "pe"},
	"pandano": {"arte": "sprites/pandano_f1", "ancora": "pe"},
	"buganvilia": {"arte": "sprites/buganvilia_f1", "ancora": "pe"},
	"aloe": {"arte": "sprites/aloe_f1", "ancora": "pe"},
	"duna": {"arte": "sprites/graminea_duna_mm60", "ancora":"pe"},
	"salina": {"arte":"sprites/moita_salina_mm48","ancora":"pe"},
	"pervinca": {"arte": "sprites/pervinca_f1", "ancora": "pe"},
	"samambaia": {"arte": "sprites/samambaia_f1", "ancora": "pe"},
	"cafeeiro": {"arte": "sprites/cafeeiro_f2", "ancora": "pe"},          # MM17: arbusto de cafe de quintal (PixelLab H1)
	"tamarindo": {"arte": "sprites/tamarindo_f1", "ancora": "pe"},        # MM17: arvore de sombra de personalidade (PixelLab H1)
	"jacaranda": {"arte": "sprites/jacaranda_f1", "ancora": "pe"},
	"palmeira_rafia": {"arte": "sprites/palmeira_rafia_f1", "ancora": "pe"},
	"arbusto": {"arte": "sprites/arbusto_c", "ancora": "pe"},
	"pedra": {"arte": "sprites/pedra_c", "ancora": "pe"},
	"flor": {"arte": "sprites/flor_b", "ancora": "pe"},
	"flor2": {"arte": "sprites/flor_c", "ancora": "pe"},
	"taboa": {"arte": "sprites/taboa_a", "ancora": "pe"},
	"junco": {"arte": "sprites/junco_b", "ancora": "pe"},   # MM11-C: variante baixa (capim de brejo) para quebrar a repeticao das taboas   # MM11-C: junco de margem da lagoa (decoracao sem colisao)
	"placa": {"arte": "sprites/placa_a", "ancora": "pe"},
	"composteira": {"arte": "sprites/composteira_vazia", "ancora": "canto"},
	"reservatorio": {"arte": "sprites/reservatorio_vazio", "ancora": "canto"},   # MM11: so visivel com a rede de gotejo; cheio/vazio derivado de irrigacao.agua   # MM11: 3 estados (vazia/ativa/pronta) trocados por _atualiza_composteira, derivados do save v9
}

# sombras suaves sob os objetos (iluminacao): raio x/y, opacidade, deslocamento para cima do pe
const SOMBRAS := {
	"banca_mares": {"rx":15.0,"ry":3.0,"a":0.24,"dy":1.0},
	"mesa_mares": {"rx":14.0,"ry":3.0,"a":0.28,"dy":1.0},
	"viveiro_canteiro": {"rx":21.0,"ry":3.0,"a":0.28,"dy":1.0},
	"viveiro_entregas": {"rx":10.0,"ry":3.0,"a":0.30,"dy":1.0},
	"arvore": {"rx": 16.0, "ry": 5.0, "a": 0.28, "dy": 1.0},
	"pinheiro": {"rx": 12.0, "ry": 4.0, "a": 0.2, "dy": 1.0},
	"ravenala": {"rx": 13.0, "ry": 4.0, "a": 0.28, "dy": 1.0},
	"bananeira": {"rx": 11.0, "ry": 3.5, "a": 0.2, "dy": 1.0},
	"baoba": {"rx": 17.0, "ry": 5.0, "a": 0.30, "dy": 1.0},
	"bambu": {"rx": 10.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"hibisco": {"rx": 9.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"flamboyant": {"rx": 16.0, "ry": 5.0, "a": 0.2, "dy": 1.0},
	"mangueira": {"rx": 15.0, "ry": 5.0, "a": 0.22, "dy": 1.0},
	"coqueiro": {"rx": 8.0, "ry": 3.0, "a": 0.26, "dy": 1.0},
	"acacia": {"rx": 14.0, "ry": 4.5, "a": 0.28, "dy": 1.0},
	"frangipani": {"rx": 11.0, "ry": 4, "a": 0.2, "dy": 1.0},
	"pandano": {"rx": 9.0, "ry": 3, "a": 0.26, "dy": 1.0},
	"buganvilia": {"rx": 8.0, "ry": 2.5, "a": 0.16, "dy": 1.0},
	"aloe": {"rx": 6.0, "ry": 2, "a": 0.22, "dy": 1.0},
	"duna": {"rx":8.0,"ry":2.0,"a":0.17,"dy":1.0},
	"salina": {"rx":10.0,"ry":3.0,"a":0.15,"dy":1.0},
	"pervinca": {"rx": 7.0, "ry": 2.5, "a": 0.16, "dy": 1.0},
	"samambaia": {"rx": 9.0, "ry": 2.5, "a": 0.14, "dy": 1.0},
	"cafeeiro": {"rx": 8.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"tamarindo": {"rx": 14.0, "ry": 5.0, "a": 0.30, "dy": 1.0},
	"jacaranda": {"rx": 14.0, "ry": 5.0, "a": 0.2, "dy": 1.0},
	"palmeira_rafia": {"rx": 12.0, "ry": 4.0, "a": 0.26, "dy": 1.0},
	"pomar": {"rx": 10.0, "ry": 3.0, "a": 0.42, "dy": 0.0},
	"girassol": {"rx": 6.0, "ry": 2.0, "a": 0.16, "dy": 1.0},
	"capim_alto": {"rx": 10.0, "ry": 3.0, "a": 0.12, "dy": 1.0},
	"toco": {"rx": 12.0, "ry": 3.5, "a": 0.18, "dy": 1.0},
	"pedra_grande": {"rx": 19.0, "ry": 4.5, "a": 0.2, "dy": 1.0},
	"arbusto": {"rx": 13.0, "ry": 4.0, "a": 0.18, "dy": 1.0},
	"pedra": {"rx": 14.0, "ry": 4.0, "a": 0.18, "dy": 1.0},
	"taboa": {"rx": 8.0, "ry": 2.5, "a": 0.14, "dy": 1.0},
	"junco": {"rx": 8.0, "ry": 2.5, "a": 0.14, "dy": 1.0},
	"casa": {"rx": 50.0, "ry": 3.0, "a": 0.14, "dy": 0.0},
	"caixote": {"rx": 13.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"barril": {"rx": 13.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"mercearia": {"rx": 58.0, "ry": 4.0, "a": 0.24, "dy": 0.0},
	"casa_teo": {"rx": 50.0, "ry": 3.5, "a": 0.28, "dy": 0.0},
	"oficina": {"rx": 58.0, "ry": 4.0, "a": 0.24, "dy": 0.0},
	"ruina": {"rx": 38.0, "ry": 3.0, "a": 0.12, "dy": 0.0},
	"padaria":{"rx":56.0,"ry":4.0,"a":0.16,"dy":0.0},
	"barranco":{"rx":21,"ry":3,"a":0.30,"dy":0.0},
	"quartzito":{"rx":11,"ry":3,"a":0.30,"dy":0.0},
	"roselha":{"rx":8,"ry":2,"a":0.25,"dy":0.0},
	"urze":{"rx":13,"ry":3,"a":0.25,"dy":0.0},
	"estufim":{"rx":50.0,"ry":5.0,"a":0.28,"dy":0.0},
	"entreposto":{"rx":51.0,"ry":5.0,"a":0.29,"dy":0.0},
	"cura":{"rx":42.0,"ry":5.0,"a":0.30,"dy":0.0},
	"tutor":{"rx":16.0,"ry":4.0,"a":0.28,"dy":0.0},
	"terreiro_cura":{"rx":24.0,"ry":4.0,"a":0.31,"dy":0.0},
	"apiario":{"rx":43.0,"ry":4.0,"a":0.24,"dy":0.0},
	"caixa_mel":{"rx":15.0,"ry":3.0,"a":0.29,"dy":0.0},
	"cume":{"rx":26.0,"ry":3.0,"a":0.26,"dy":0.0},
	"moinho":{"rx":41.0,"ry":4.0,"a":0.16,"dy":0.0},
	"trancado":{"rx":60.0,"ry":4.5,"a":0.17,"dy":0.0},
	"secagem":{"rx":59.0,"ry":4.0,"a":0.18,"dy":0.0},
	"tinturaria": {"rx":52.0,"ry":3.5,"a":0.14,"dy":0.0},
	"cabana": {"rx": 52.0, "ry": 3.5, "a": 0.14, "dy": 0.0},
	"celeiro": {"rx": 62.0, "ry": 4.0, "a": 0.14, "dy": 0.0},
	"estufa": {"rx": 40.0, "ry": 3.5, "a": 0.14, "dy": 0.0},
	"galhada": {"rx": 9.0, "ry": 2.5, "a": 0.16, "dy": 1.0},
	"baoba_duplo_1712": {"rx": 21.0, "ry": 5.0, "a": 0.26, "dy": -2.0},
	"farol_1712": {"rx": 21.0, "ry": 4.0, "a": 0.24, "dy": -1.0},
	"cerca_vale_1712": {"rx": 23.0, "ry": 2.0, "a": 0.17, "dy": -1.0},
	"poco": {"rx": 14.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"banco": {"rx": 14.0, "ry": 3.0, "a": 0.16, "dy": 1.0},
	"rack_peixe": {"rx": 20.0, "ry": 3.0, "a": 0.16, "dy": 1.0},
	"barco": {"rx": 18.0, "ry": 3.0, "a": 0.16, "dy": 1.0},
	"lenha": {"rx": 11.0, "ry": 2.5, "a": 0.16, "dy": 1.0},
	"reserva_lenha": {"rx": 11.0, "ry": 2.5, "a": 0.16, "dy": 1.0},
	"varal": {"rx": 20.0, "ry": 3.0, "a": 0.12, "dy": 1.0},
	"mesa_feira": {"rx": 18.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"cerca_quebrada": {"rx": 17.0, "ry": 2.5, "a": 0.12, "dy": 1.0},
	"galinheiro": {"rx": 42.0, "ry": 4.0, "a": 0.24, "dy": 0.0},
	"caixa": {"rx": 13.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"placa": {"rx": 8.0, "ry": 2.5, "a": 0.18, "dy": 0.0},
	"composteira": {"rx": 13.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
	"reservatorio": {"rx": 13.0, "ry": 3.0, "a": 0.18, "dy": 1.0},
}

## A margem transparente e a variação de posição pertencem ao desenho.
## Só a sombra acompanha o contato visível. A base física e o Y-sort não mudam.
static func _alinhar_sombra_cenario(sp: Sprite2D, sombra: Node2D = null) -> void:
	if sombra == null:
		sombra = sp.get_parent().get_node_or_null("Sombra")
	if sombra == null or sp.texture == null:
		return
	var dy: float = SOMBRAS[sp.get_meta("tipo")].dy
	var linha := Apoio.linha(sp.texture)
	sombra.visible = linha > 0
	var eixo: float=sp.get_meta("eixo_tronco",sp.texture.get_width()*0.5)
	sombra.position = sp.position + sp.get_rect().position + Vector2(eixo, linha - dy)

## As duas artes PixelLab têm o mesmo tronco e contorno. Alternamos grupos
## inteiros de laranjas, sem mover a copa nem inverter o lado iluminado.
## A ordem dos grupos vai do topo à base do sprite original de 42 x 54.
const FRUTOS_COPA := [
	Rect2i(17,0,5,5), Rect2i(27,2,5,5), Rect2i(4,8,5,4), Rect2i(29,9,5,5),
	Rect2i(18,13,5,5), Rect2i(5,14,5,5), Rect2i(37,18,5,5), Rect2i(30,19,6,5),
	Rect2i(0,23,3,4), Rect2i(8,23,6,5), Rect2i(21,23,5,5), Rect2i(28,30,5,4)
]
const GRUPOS_SAFRA := [
	[1,2,3,5,6,10,11], [0,2,4,7,8,9,11], [1,3,5,7,8,9,10],
	[0,2,3,5,6,9,11], [1,2,4,6,8,9,10]
]

static func _safras_pomar(cheia: Texture2D, vazia: Texture2D) -> Array[Texture2D]:
	var safras: Array[Texture2D] = [cheia]
	if vazia == null or cheia.get_size() != Vector2(42,54) or vazia.get_size() != cheia.get_size():
		return safras
	var com := cheia.get_image()
	var sem := vazia.get_image()
	for im: Image in [com,sem]:
		if im == null or im.is_empty() or (im.is_compressed() and im.decompress() != OK):
			return safras
		im.convert(Image.FORMAT_RGBA8)
	for grupo in GRUPOS_SAFRA:
		var copa := sem.duplicate() as Image
		for indice in grupo:
			var area: Rect2i = FRUTOS_COPA[indice]
			copa.blit_rect(com,area,area.position)
		safras.append(ImageTexture.create_from_image(copa))
	return safras

func iniciar(s: Object) -> void:
	sim = s
	y_sort_enabled = false
	terreno = Node2D.new()
	terreno.z_index = -10
	# Instâncias por mundo: uma cena de revisão não modifica a iluminação de outra.
	materiais_regionais.clear()
	var campo_regional: Texture2D = ImageTexture.create_from_image(LuzRegional.campo(sim.lay))
	var tamanho_regional := Vector2(sim.lay.w*T,sim.lay.h*T)
	for tipo in range(3):
		var mat := Estacao.material(tipo).duplicate() as ShaderMaterial
		mat.set_shader_parameter("luz_regional",campo_regional)
		mat.set_shader_parameter("dimensoes_regionais",tamanho_regional)
		mat.set_shader_parameter("intensidade_regional",intensidade_regional)
		mat.set_shader_parameter("estacao",sim.estacao())
		materiais_regionais.append(mat)
	terreno.material = materiais_regionais[0]
	terreno.material.set_shader_parameter("luz_local",ImageTexture.create_from_image(Paisagem.luz(sim.lay)))
	terreno.material.set_shader_parameter("dimensoes",Vector2(sim.lay.w*T,sim.lay.h*T))
	terreno.draw.connect(_desenha_terreno)
	add_child(terreno)
	Quintal.montar(terreno, sim.lay, _acabamentos())
	# As folhas da lagoa flutuam sobre a água. A tinta do capim seco e da
	# estrada não deve atingir a flor nem transformar as folhas em barro.
	ninfeias = Node2D.new()
	ninfeias.name = "Ninfeias"
	ninfeias.draw.connect(_desenha_ninfeias)
	terreno.add_child(ninfeias)
	passagens = PassagemView.new()
	passagens.montar(_acabamentos())
	terreno.add_child(passagens)
	solo_canteiro = SoloCanteiro.new()
	mira_solo = Node2D.new()
	terreno.add_child(solo_canteiro)
	mira_solo.z_index = 1
	mira_solo.draw.connect(_desenha_mira_solo)
	add_child(mira_solo)
	mundo = Node2D.new()
	# Somente o plano mundo ordena por Y. Grupos de corpo+sombra ficam atomicos:
	# se habilitar Y-sort nos grupos, o Godot ordena o topo dos sprites deslocados
	# (e nao a base/pe) no mesmo espaco, causando oclusao incorreta.
	mundo.y_sort_enabled = true
	add_child(mundo)
	_cercas()
	var safras: Array[Texture2D] = []
	for original in sim.lay.objects:
		var o:=Habitats.visual(original)
		var spec: Dictionary = SPRITES.get(String(o.tipo), {})
		if spec.is_empty():
			continue
		var capim_pomar:bool = o.id == "capim_p1"
		var tx := textura_objeto(o, spec)
		if tx == null:
			continue
		if o.id in ["padaria","apiario"]:
			tx=preload("res://scripts/world/encaixe_fachada.gd").montar(o.id,tx)
		var sp: Sprite2D = Sprite2D.new()
		sp.texture = tx
		sp.centered = false
		var w: int = tx.get_width()
		var h: int = tx.get_height()
		var base_y: float = float((int(o.y) + 1) * T)
		if spec.ancora == "pe":
			sp.position = Vector2(float(int(o.x) * T) + T * 0.5 - w * 0.5, base_y - h)
		else:
			sp.position = Vector2(float(int(o.x) * T) + float(spec.get("ox", 0)), base_y - h + float(spec.get("oy", 0)))
		if o.tipo == "mercearia": sp.position.y += 5 # fim do alfa em y=90
		sp.y_sort_enabled = false
		if not capim_pomar:
			_variar(sp, o, w)
		if o.id in ["flor2_1","flor5_1"]:
			# As flores baixas ficam atrás da prancha, na margem seca.
			sp.position+=Vector2(9,-14)
		if o.id=="vtaboa4":
			# Junco sem bloqueio, no remanso ao sul do eixo.
			sp.position+=Vector2(-17,14)
		if o.has("flip"):
			sp.flip_h = bool(o.flip)
		if o.has("tom"):
			sp.modulate = Color(float(o.tom[0]), float(o.tom[1]), float(o.tom[2]))
		if o.tipo == "pomar" or capim_pomar:
			# Folha perene. Os frutos ficam visíveis contra a copa no outono.
			sp.material = materiais_regionais[2]
		elif String(o.tipo) in Paisagem.SAZONAIS or o.tipo in ["taboa","junco","capim_alto","samambaia","duna"]:
			sp.material = materiais_regionais[1]
		elif o.tipo in Paisagem.COPAS or o.tipo in ["hibisco","aloe","cafeeiro","pervinca","salina"]:
			sp.material = materiais_regionais[2]
		sp.position = sp.position.round()
		# a ordenação usa a base do sprite: origem de ordenação = (0, altura) relativo ao nó
		# O tipo físico governa o gatilho, a persistência e a linha da sombra.
		sp.set_meta("tipo", String(original.tipo))
		sp.set_meta("especie_visual", String(o.tipo))
		var no: Node2D = Node2D.new()
		no.position = Vector2(0, base_y - (T * 0.3 if o.tipo in ["flor", "flor2"] else 0.0))
		no.y_sort_enabled = false
		sp.position -= no.position
		if o.tipo in REVESTIMENTOS:
			var plano := Sprite2D.new()
			plano.texture = Art.tex(REVESTIMENTOS[o.tipo])
			plano.centered = false
			sp.add_child(plano)
		if o.tipo == "celeiro":
			# A palha ocupa a primeira coluna sólida do lote junto ao anexo.
			var feno := Sprite2D.new()
			feno.name = "Feno"
			feno.texture = Art.tex("sprites/feno_baia_m10")
			feno.centered = false
			feno.position = Vector2(-14,67)
			sp.add_child(feno)
			var sombra_feno := Sombra.new(11,2.5,0.22)
			sombra_feno.position = Vector2(12,20)
			feno.add_child(sombra_feno)
		if o.id in ["secagem","trancado"]: fibras.fachada(sp,o.id)
		if o.id=="moinho": fornada.instalar_roda(sp)
		if o.tipo in ["tutor","terreiro_cura"]:
			sp.position.x=o.x*T+16-w/2
			encosta_view.detalhe(sp,o.id)
			if o.id=="terreiro_cura": encosta_view.orla(terreno,materiais_regionais[1])
		if o.id in ["estufim","entreposto"]: rota.fachada(sp,o.id)
		if o.id=="cura": encosta_view.fachada(sp)
		if o.id=="junco_fibras": fibras.junco=sp
		if o.id=="tinturaria": tintura.fachada(sp)
		if o.tipo == "baoba_duplo_1712" or o.tipo in Paisagem.COPAS or Paisagem.folhagem_manejo(o):
			paisagem.registrar(sp,base_y)
		var som: Dictionary = SOMBRAS.get(String(o.tipo), {})
		if not som.is_empty():
			var sb: Node2D = Sombra.new(float(som.rx), float(som.ry), float(som.a))
			sb.unida = true
			sb.name = "Sombra"
			_alinhar_sombra_cenario(sp, sb)
			no.add_child(sb)
		no.add_child(sp)
		if o.id in ["padaria","moinho","mercearia","casa_teo","oficina","trancado","secagem"]:
			preload("res://scripts/world/oficios_art.gd").new().entrada_externa(no,o)
		# A janela de despacho e a projeção do toque procuram a fachada
		# no último filho. A soleira não deve virar suporte das mercadorias.
		if o.id in ["mercearia","padaria","moinho","casa_teo","oficina"]: no.move_child(sp,-1)
		Habitats.sub_bosque(self,original,no)
		mundo.add_child(no)
		objetos_nodes[String(o.id)] = no
		varanda.incluir(String(o.id),sp)
		if o.id=="casa": reformas.varanda(sp)
		var f2_aloe: Texture2D = Art.tex("sprites/aloe_f2") if String(o.tipo) == "aloe" and o.has("cond") else null
		if f2_aloe != null:
			_aloes.append({"no": no, "sp": sp, "id": String(o.id), "f1": tx, "f2": f2_aloe, "pe": sp.position + Vector2(w * 0.5, h)})
		elif String(o.get("cond", "")).begins_with("recurso:"):
			_coletas_nodes.append([String(o.id), no])
		elif o.has("cond") and not String(o.tipo) in ["composteira", "reservatorio"]:
			_registrar_condicional(o, no)
		if String(o.tipo) == "composteira":
			_comp_sp = sp
			_comp_x = float(int(o.x) * T)
			_comp_estado = ""
		if String(o.tipo) == "reservatorio":
			_res_no = no
			_res_sp = sp
			_res_x = float(int(o.x) * T)
			_res_estado = ""
		if String(o.tipo) == "pomar":
			var sem_fruta := Art.tex("sprites/arvore_fruta_f2")
			if safras.is_empty():
				safras = _safras_pomar(tx, sem_fruta)
			# pomar0..5 e vs_pomar0..5 mantêm a mesma aparência após recarga.
			var variante := String(o.id).get_slice("pomar",1).to_int() % safras.size()
			var com_fruta:Texture2D=safras[variante]
			if o.id=="pomar1":
				# Revisão MM44 autorizada para teste somente nesta árvore.
				# A raiz está a 20 pixels da esquerda, fora do centro da copa.
				com_fruta=Art.tex("sprites/pomar1_mm45_f1")
				sem_fruta=Art.tex("sprites/pomar1_mm45_f2")
				sp.texture=com_fruta if sim.fruta_disponivel(o.id) else sem_fruta
				sp.position=Vector2(int(o.x)*T+T*0.5-20,-sp.texture.get_height())
				sp.set_meta("eixo_tronco",20.0)
				_alinhar_sombra_cenario(sp)
			_pomares.append({"sp": sp, "id": String(o.id), "f1": com_fruta, "f2": sem_fruta})
		if String(original.tipo) in ["flor", "flor2", "girassol"]:
			_flores.append(no)
			_flores_ids.append(String(o.id))
	_servico = Servico.new()
	_servico.montar(mundo, terreno, _acabamentos(), sim.lay)
	margens.montar(terreno,mundo,materiais_regionais[1])
	if is_instance_valid(_servico.fardo):
		varanda.incluir("abrigo",_servico.fardo)
		varanda.incluir("alpendre",_servico.terreiro.alpendre.get_child(0))
	margem_lagoa.montar(mundo, sim.lay, objetos_nodes, materiais_regionais[1])
	viveiro_view.montar(mundo,terreno,objetos_nodes)
	if sim.lay.mundo.destinos.has("apiario"): serra_view.montar(self)
	if sim.lay.mundo.destinos.has("estufim"): rota.margens(terreno,materiais_regionais[1])
	if sim.lay.mundo.destinos.has("mangue"): mangue_view.montar(self)
	mares_view.montar(mundo,terreno,objetos_nodes)
	if objetos_nodes.has("casa_teo") and objetos_nodes.has("oficina"):
		quintais.montar(self)
		tramas_view.montar(self)
	if objetos_nodes.has("pc_placa_mirante"):
		Restinga.montar(self)
	fibras.ponte(mundo)
	rede_teo=Sprite2D.new()
	rede_teo.texture=Art.tex("sprites/malha_pendente_mm48")
	rede_teo.position=Vector2(sim.RedesTeo.MARGEM*16)+Vector2(8,17)
	rede_teo.visible=false
	mundo.add_child(rede_teo)
	vigia_view.montar(mundo,objetos_nodes,sim)
	redes_view.montar(mundo,objetos_nodes,sim)
	feira_vila.montar(mundo,objetos_nodes,sim)
	if feira_vila.caixa!=null:
		_alinhar_sombra_cenario(feira_vila.caixa)
	if objetos_nodes.has("hibisco_q0"): oficio_view.montar(self)
	if objetos_nodes.has("cabo_hibisco_120_47"): florada_view.montar(self)
	if sim.lay.salas.has("farol"):
		centro_ilha.montar(self)
		sul_ilha.montar(self)
		vale_ilha.montar(self)
		serra_ilha.montar(self)
		Cabeceira.clareira(self)
	anexos_prop.montar(self)
	_sub_bosque(sim.lay)
	jogador = Sprite2D.new()
	jogador.centered = false
	jogador.y_sort_enabled = false
	var sj: Node2D = Sombra.new(7.0, 2.5, 0.22)
	jogador.add_child(sj)
	mundo.add_child(jogador)
	triagem.montar(self,sim)
	oficios.montar(self,sim)
	for id in Moradores.DADOS.keys():
		if id == "ria" and not Moradores.RIA_EM_CENA:
			continue
		var nm: Node2D = Node2D.new()
		nm.y_sort_enabled = false
		nm.visible = false
		nm.add_child(Sombra.new(7.0, 2.5, 0.22))
		var sm: Sprite2D = Sprite2D.new()
		sm.centered = false
		if not (String(id) in ARTE_PROPRIA):
			sm.material = NpcTint.material(0.5, 0.9, 0.82)   # provisorio (ver npc_tint.gd)
		nm.add_child(sm)
		mundo.add_child(nm)
		_moradores[id] = {"no": nm, "sp": sm, "t": 0.0}
	add_child(Gradacao.new())
	clima_view = ClimaView.new()
	add_child(clima_view)
	_inicia_galinhas()
	_inicia_rebanho()
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = sim.lay.w * T
	camera.limit_bottom = sim.lay.h * T
	camera.position_smoothing_enabled = false
	add_child(camera)
	camera.make_current()
	_ambiente_luz = AmbienteLuz.carregar()
	luz = CanvasModulate.new()
	add_child(luz)
	_luzes_locais = LuzesLocais.montar(self, sim.lay)
	atualizar(0.0)

## Variação natural SEM nova arte e sem escalar pixels: espelhamento, tom levemente diferente e deslocamento de px inteiros (quebra a grade).
func _variar(sp: Sprite2D, o: Dictionary, w: int) -> void:
	var tipo: String = String(o.tipo)
	if not tipo in ["arvore", "pomar", "pinheiro", "arbusto", "pedra", "flor", "flor2", "taboa", "junco", "girassol", "capim_alto", "toco", "ravenala", "bananeira", "baoba", "bambu", "hibisco", "flamboyant", "mangueira", "coqueiro", "tamarindo", "jacaranda", "palmeira_rafia", "cafeeiro", "acacia", "frangipani", "pandano", "buganvilia", "aloe", "pervinca", "samambaia"]:
		return
	var h: int = absi(String(o.id).hash())
	var h1: float = float(h & 255) / 255.0
	var h2: float = float((h >> 8) & 255) / 255.0
	var h3: float = float((h >> 16) & 255) / 255.0
	sp.flip_h = (h >> 3) & 1 == 1
	if tipo == "pinheiro":
		sp.modulate = Color(0.93 + 0.10 * h1, 0.95 + 0.08 * h2, 0.93 + 0.10 * h3)
		sp.position.x += float(int(h2 * 5.0) - 2)
	elif tipo == "pomar":
		sp.flip_h = false
		sp.self_modulate = [Color.WHITE, Color(0.94,1,0.91), Color(1,0.96,0.90)][String(o.id).hash()%3]
	elif tipo == "arvore":
		sp.modulate = Color(0.90 + 0.14 * h1, 0.93 + 0.10 * h2, 0.88 + 0.14 * h3)
		sp.position.x += float(int(h2 * 7.0) - 3)
	elif tipo in ["ravenala", "bananeira", "baoba", "bambu", "hibisco", "flamboyant", "mangueira", "coqueiro", "tamarindo", "jacaranda", "palmeira_rafia", "cafeeiro", "acacia", "frangipani", "pandano", "buganvilia", "aloe", "pervinca", "samambaia"]:
		sp.modulate = Color(0.94 + 0.08 * h1, 0.95 + 0.07 * h2, 0.93 + 0.08 * h3)
		sp.position.x += float(int(h2 * 3.0) - 1)
	elif tipo == "arbusto":
		sp.modulate = Color(0.93 + 0.10 * h1, 0.95 + 0.08 * h2, 0.92 + 0.10 * h3)
		sp.position.x += float(int(h1 * 5.0) - 2)
	elif tipo == "pedra":
		sp.position.x += float(int(h3 * 5.0) - 2)
	elif tipo in ["toco", "capim_alto"]:
		sp.position.x += float(int(h3 * 3.0) - 1)
	else:
		sp.position.x += float(int(h1 * 9.0) - 4)
		sp.position.y += float(int(h2 * 5.0) - 2)

## Tiles da lagoa trazem grama propria (mais clara que a base) que formava um halo retangular. Derivacao em tempo de carga, sem tocar o arquivo:
## pixels da paleta da grama-base viram transparentes e a grama-base com variacao aparece por baixo; agua e aro de margem ficam.
var _cache_lagoa: Dictionary = {}
var _paleta_grama: Dictionary = {}
func _tile_lagoa(chave: String) -> Texture2D:
	if _cache_lagoa.has(chave):
		return _cache_lagoa[chave]
	var tx: Texture2D = Art.tex("terrain/lagoa/" + chave)
	if tx == null:
		return null
	if _paleta_grama.is_empty():
		var base: Texture2D = Art.tex("terrain/grass_dirt/llll")
		var bi: Image = base.get_image()
		for y in range(bi.get_height()):
			for x in range(bi.get_width()):
				_paleta_grama[bi.get_pixel(x, y).to_rgba32()] = true
	var img: Image = tx.get_image().duplicate()
	img.convert(Image.FORMAT_RGBA8)
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c: Color = img.get_pixel(x, y)
			if _paleta_grama.has(c.to_rgba32()):
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	var out: Texture2D = ImageTexture.create_from_image(img)
	_cache_lagoa[chave] = out
	return out

func _chave_tile(t: Dictionary, i: int, j: int, upper: Callable) -> String:
	var k: String = ""
	for c in [Vector2i(i - 1, j - 1), Vector2i(i, j - 1), Vector2i(i - 1, j), Vector2i(i, j)]:
		k += "u" if upper.call(c) else "l"
	return k

var _cabeceira: Texture2D
var _grama_tex: ImageTexture = null
var _grama_chave: int = 0
var _agua_img: Dictionary = {}   # chave de tile -> Image da lagoa ja tingida com COR_AGUA
const COR_AGUA := Color(0.56, 0.74, 0.88)   # esfria o azul do tileset para a paleta quente da fazenda

## 3 variantes de grama em manchas contínuas + espelhamento por celula (quebra a repeticao de tufos).
func _compoe_grama(L: Object) -> ImageTexture:
	# O layout muda quando a roca cresce. Nunca reutilizar mascara antiga.
	_mato_cache.clear()
	var imgs: Array = []
	for v in ["terrain/grass_dirt/llll", "terrain/grama_b/llll", "terrain/grama_b/uuuu"]:
		var tx: Texture2D = Art.tex(v)
		if tx != null:
			var im: Image = tx.get_image()
			im.convert(Image.FORMAT_RGBA8)
			# Cada uma das três texturas só tem quatro orientações.
			# Prepará-las uma vez evita duplicar imagens em milhares de células.
			var giros: Array[Image] = []
			for giro in 4:
				var orientada: Image = im if giro == 0 else im.duplicate()
				if giro & 1: orientada.flip_x()
				if giro & 2: orientada.flip_y()
				giros.append(orientada)
			imgs.append(giros)
	if imgs.is_empty():
		return null
	var base: Image = Image.create(L.w * T, L.h * T, false, Image.FORMAT_RGBA8)
	for y in range(L.h):
		for x in range(L.w):
			var mancha := _ruido_mato(x*0.68+14.0,y*0.68+7.0)+0.19*(_hash01(x,y,165)-0.5)
			var pick := 0 if mancha<0.51 else (1 if mancha<0.63 else 2)
			var hsh: int = ((x * 83492791) ^ (y * 2654435761)) & 0xffff
			var im: Image = imgs[mini(pick, imgs.size() - 1)][hsh & 3]
			base.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x * T, y * T))
	_assa_mato(L, base)
	var fundo: Image
	if _cabeceira == null and L.salas.has("farol"):
		fundo = base.get_region(Rect2i(0,0,(Cabeceira.LESTE-Cabeceira.OESTE)*T,(Cabeceira.ALTURA+Cabeceira.SUL)*T))
	_assa_terra_agua(L, base)
	if fundo != null:
		_cabeceira = Cabeceira.compor(self, fundo)
	_assa_materiais(L, base)
	# Piloto B: suaviza apenas as bordas de rua ja transitaveis.
	VilaAcostamento.compor(L,base)
	return ImageTexture.create_from_image(base)

## Acabamentos distintos da terra comum. A base inferior transparente preserva
## o PixelLab original entre as regioes. Com familia pendente, nada e desenhado.
var _materiais_piso := {}

func _acabamentos() -> Dictionary:
	if _materiais_piso.is_empty():
		_materiais_piso = MateriaisTerreno.carregar()
	return _materiais_piso

## A célula entra nos quatro vértices da malha Wang. A ordem de bits
## coincide com CHAVES. Cada vértice desenha uma área disjunta de 16×16.
static func _marcar_juntas(mascaras: Dictionary, c: Vector2i) -> void:
	mascaras[c] = mascaras.get(c, 0) | 1
	var leste := c + Vector2i.RIGHT
	mascaras[leste] = mascaras.get(leste, 0) | 2
	var sul := c + Vector2i.DOWN
	mascaras[sul] = mascaras.get(sul, 0) | 4
	var sudeste := c + Vector2i.ONE
	mascaras[sudeste] = mascaras.get(sudeste, 0) | 8

func _assa_materiais(L: Object, base: Image) -> void:
	var familias: Dictionary = _acabamentos()
	var desgaste:=FastNoiseLite.new()
	desgaste.frequency=0.067
	desgaste.seed=3618
	# Só consultar o acabamento de cada célula uma vez. A ordem das
	# famílias se mantém, inclusive onde praça e serviço se tocam.
	var juntas := {}
	for classe in familias:
		juntas[classe] = {}
	for y in L.h:
		for x in L.w:
			var c := Vector2i(x,y)
			var tipo := Quintais.piso(c) if x >= 59 and x <= 72 and y >= 11 and y <= 19 else ""
			if tipo.is_empty():
				tipo = L.material_terreno(c)
			if juntas.has(tipo):
				_marcar_juntas(juntas[tipo], c)
	for classe in familias:
		var mats: Dictionary = familias[classe]
		var mascaras: Dictionary = juntas[classe]
		if mascaras.is_empty():
			continue
		# A praca assenta numa camada propria para a borda poder se desfiar
		# sem tocar na terra e na grama ja assadas embaixo.
		var camada: Image = Image.create(base.get_width(),base.get_height(),false,Image.FORMAT_RGBA8) if classe=="praca" else null
		var blocos := {}
		for v: Vector2i in mascaras:
			var k: String = MateriaisTerreno.CHAVES[mascaras[v]]
			var im: Image = mats[k]
			if classe=="servico" and v.x>=72 and v.x<=77 and v.y>=13 and v.y<=21:
				im=VilaAcostamento.carga(im,v,desgaste)
			var destino := v * T - Vector2i(T/2,T/2)
			if camada != null:
				camada.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),destino)
				for qy in 2:
					for qx in 2:
						blocos[Vector2i(destino.x/8+qx,destino.y/8+qy)] = true
			else:
				base.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),destino)
		if camada != null:
			MateriaisTerreno.desfiar_borda(camada,blocos)
			base.blend_rect(camada,Rect2i(Vector2i.ZERO,camada.get_size()),Vector2i.ZERO)

## O rio da crista e a lagoa usam os mesmos pixels e a mesma luz.
## Não depender de uma dada curva já ter ocorrido no mapa principal.
func _imagem_agua(kw: String) -> Image:
	if not _agua_img.has(kw):
		var tw: Texture2D = _tile_lagoa(kw)
		if tw == null:
			_agua_img[kw] = null
		else:
			var iw: Image = tw.get_image().duplicate()
			iw.convert(Image.FORMAT_RGBA8)
			for y in range(iw.get_height()):
				for x in range(iw.get_width()):
					var c: Color = iw.get_pixel(x, y)
					iw.set_pixel(x, y, Color(c.r * COR_AGUA.r, c.g * COR_AGUA.g, c.b * COR_AGUA.b, c.a))
			_agua_img[kw] = iw
	return _agua_img[kw]

## Terra (caminho e canteiro) e agua da lagoa assadas na textura estatica, na MESMA ordem em que eram desenhadas (por tile: terra e depois agua).
func _assa_terra_agua(L: Object, base: Image) -> void:
	var pisos := PisoRural.new()
	var ponta:bool=L.w==128 and L.h==72 and L.terreno(Vector2i(109,60))!="w"
	var margem_areia:={}
	var praia:=Restinga.new(pisos.tile("uuuu",false,0)) if ponta else null
	# Cada célula participa de quatro vértices. Avaliar vizinhança só uma vez.
	var terra := {}
	var pousio := {}
	for y in L.h:
		for x in L.w:
			var c := Vector2i(x,y)
			var t: String = L.terreno(c)
			if x>=59 and x<=72 and y>=11 and y<=19 and not Quintais.piso(c).is_empty():
				terra[c]=true
				continue
			if ponta and x>=98 and y>=52 and y<=67:
				continue
			if t == "f":
				# Um centro lavrável precisa parecer terra antes da enxadada.
				# O recorte irregular entre terra e grama pertence à margem.
				_marcar_juntas(pousio, c)
			elif t == "p" or (t == "g" and _acostamento(L,c)):
				terra[c] = true
	# Em terra firme os passos continuam onde terminam as pranchas.
	var vertices_foz:={}
	if L.mundo.destinos.has("mangue"):
		mangue_view.trilha(terra,L,vertices_foz)
	if L.terreno(Vector2i(27,15))=="w" and L.terreno(Vector2i(31,10))=="g":
		margem_lagoa.trilha(terra,L)
	# Ombros descontínuos da trilha, sem mudar o caminho lógico.
	if L.salas.has("estufim"):
		for c in [Vector2i(27,59),Vector2i(30,61),Vector2i(34,59),Vector2i(80,17),Vector2i(83,16),Vector2i(85,18)]: terra[c]=true
		for c in [Vector2i(31,59),Vector2i(33,61),Vector2i(81,16),Vector2i(80,20),Vector2i(84,20),Vector2i(85,20),Vector2i(88,17),Vector2i(64,19),Vector2i(63,20)]: terra.erase(c)
	# Línguas de grama no pátio da cura. O piso lógico continua caminhável.
	if L.salas.has("cura"):
		for c in [Vector2i(99,19),Vector2i(103,20),Vector2i(104,20),
				Vector2i(105,22),Vector2i(105,23),Vector2i(106,23),
				Vector2i(108,20),Vector2i(109,20),Vector2i(110,20),
				Vector2i(111,20),Vector2i(112,20),Vector2i(113,20),
				Vector2i(113,21),Vector2i(114,21),Vector2i(115,21),
				Vector2i(110,23),Vector2i(110,24),Vector2i(111,24)]:
			terra.erase(c)
	if L.salas.has("farol"):
		vale_ilha.margens(L,terra)
		serra_ilha.contornar_raizes(L,terra)
		Cabeceira.contorno(terra)
	# A terra e as juntas da trilha usam a mesma base do caminho rural.
	# A textura acompanha a expansão do lote, inclusive sem reabrir o jogo.
	var trilha := Servico.trilha_lago(L).duplicate()
	# A pedra segue a curva entre as estacas e reaparece na estrada sul.
	for c in [Vector2i(19,16),Vector2i(19,17),Vector2i(20,17),Vector2i(20,18),Vector2i(20,19),Vector2i(21,19),Vector2i(22,20)]:
		if L.terreno(c)=="p" and not L.bloqueada(c):
			trilha[c]=true
	var vertices := {}
	for c in trilha:
		terra[c] = true
		if trilha[c]:
			for d in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
				vertices[c+d] = true
	var pedras: Dictionary = _acabamentos().get("praca",{})
	var pedra := func(c: Vector2i) -> bool: return trilha.get(c,false)
	var dirt: Callable = func(c: Vector2i) -> bool: return terra.has(c)
	# A passarela e as pontes são sólidas na simulação. A água continua sob as tábuas.
	var extensao: bool = L.salas.has("farol")
	var agua: Callable = func(c: Vector2i) -> bool:
		return L.terreno(c) == "w" or (extensao and (Rect2i(122,64,3,3).has_point(c)
			or Rect2i(42,20,2,2).has_point(c) or Rect2i(39,13,2,1).has_point(c)
			or Rect2i(7,59,2,2).has_point(c) or Rect2i(67,2,3,1).has_point(c)
			or (c.x == L.w and c.y in [3,4])))
	for j in range(L.h + 1):
		for i in range(L.w + 1):
			var pos := Vector2i(i * T - T / 2, j * T - T / 2)
			var kd: String = _chave_tile({}, i, j, dirt)
			if kd != "llll":
				var giro := 0
				if kd == "uuuu":
					giro = int(_hash01(i,j,72) < 0.5) + 2 * int(_hash01(i,j,107) < 0.5)
				var imd: Image = pisos.tile(kd, false, giro)
				if imd != null:
					base.blend_rect(imd, Rect2i(Vector2i.ZERO, imd.get_size()), pos)
				if vertices.has(Vector2i(i,j)) and not pedras.is_empty():
					var kp := _chave_tile({},i,j,pedra)
					# Uma junta pode tocar quatro células. Mesmo a borda da
					# pedra deve ficar fora do terreno que virou plantio.
					for canto in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
						if L.terreno(Vector2i(i,j) - Vector2i.ONE + canto) == "f":
							continue
						var recorte := Rect2i(Vector2i(canto) * (T/2),Vector2i(T/2,T/2))
						base.blend_rect(pedras[kp],recorte,pos + recorte.position)
			if ponta and ((i>=99 and i<=127 and j>=52 and j<=68) or (i==98 and j in [60,61])):
				praia.compor(base,pos)
			var kw: String = _chave_tile({}, i, j, agua)
			if kw != "llll":
				var iwt := _imagem_agua(kw)
				if iwt != null:
					var desembarque:bool=i>=4 and i<=19 and j>=54 and j<=64 and vertices_foz.has(Vector2i(i,j))
					if kw!="uuuu" and (desembarque or (ponta and i>=99 and i<=127 and j>=52 and j<=68 and Restinga.praia(i,j))):
						praia.margens.append(pos)
						iwt=CostaVivaView.margem(iwt,kw,margem_areia)
					base.blend_rect(iwt, Rect2i(Vector2i.ZERO, iwt.get_size()), pos)
			# Outra malha para o solo disponível. Uma trilha de pedra nunca
			# completa a quina de um canteiro, mesmo com o lote ampliado.
			var v := Vector2i(i, j)
			if pousio.has(v):
				var chave: String = MateriaisTerreno.CHAVES[pousio[v]]
				var volta := 0
				if chave == "uuuu":
					volta = int(_hash01(i,j,72) < 0.5) + 2 * int(_hash01(i,j,107) < 0.5)
				elif chave in ["lluu","uull","lulu","ulul"]:
					var eixo := 1 if chave in ["lluu","uull"] else 2
					volta = eixo if _hash01(i,j,126) < 0.5 else 0
					var franja := _hash01(i,j,223)
					if franja < 0.70:
						volta |= 12 if franja < 0.32 else 4
				var leito := pisos.pousio(chave, volta)
				if leito == null:
					continue
				if kw == "llll":
					base.blend_rect(leito, Rect2i(0,0,T,T), pos)
				else:
					# A margem da lagoa traz salpicos de relva até o
					# centro do canteiro leste. Dar prioridade à terra
					# só no quadrante cultivável, sem cobrir a água.
					for q in SoloCanteiro.CANTOS:
						if L.terreno(v - Vector2i.ONE + q) == "f":
							var area := Rect2i(q * (T / 2), Vector2i(T/2,T/2))
							base.blend_rect(leito, area, pos + area.position)

	if ponta:
		praia.molhar(base)
		Caminho.trilha(base,pisos.tile("uuuu",false,0))

## Mato alto assado na MESMA textura estatica da grama (dual-grid): zero chamadas de desenho extras (o orcamento de 450 foi estourado quando eram tiles soltos).
func _assa_mato(L: Object, base: Image) -> void:
	if _mato_cache.is_empty():
		_mato_cache = _mato_celulas(L)
	if _mato_cache.is_empty():
		return
	var mascaras := {}
	for c: Vector2i in _mato_cache:
		_marcar_juntas(mascaras, c)
	# Uma única leitura de textura por variante, mesmo numa mancha extensa.
	var imagens := {}
	for v: Vector2i in mascaras:
		var km: String = MateriaisTerreno.CHAVES[mascaras[v]]
		if not imagens.has(km):
			var tm: Texture2D = Art.tex("terrain/grama_c/" + km)
			if tm == null:
				continue
			var original := tm.get_image()
			original.convert(Image.FORMAT_RGBA8)
			imagens[km] = original
		var im: Image = imagens[km]
		base.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),v * T - Vector2i(T/2,T/2))

## MM10-2 | Mato alto: manchas organicas (ruido de valor suavizado) sobre gramado livre, longe de caminho/agua/lavoura/objetos. Decoracao de chao (sem colisao).
## Tileset PixelLab `grama_c` (superior = mato alto mais escuro e denso, inferior = a propria grama). Dual-grid, desenhado entre a grama e a terra.
func _ruido_mato(x: float, y: float) -> float:
	var s: float = 0.0
	var amp: float = 1.0
	var tot: float = 0.0
	var f: float = 1.0 / 2.6
	for o in range(2):
		var gx: float = floor(x * f)
		var gy: float = floor(y * f)
		var fx: float = x * f - gx
		var fy: float = y * f - gy
		fx = fx * fx * (3.0 - 2.0 * fx)
		fy = fy * fy * (3.0 - 2.0 * fy)
		var v00: float = _hash01(int(gx), int(gy), o)
		var v10: float = _hash01(int(gx) + 1, int(gy), o)
		var v01: float = _hash01(int(gx), int(gy) + 1, o)
		var v11: float = _hash01(int(gx) + 1, int(gy) + 1, o)
		s += amp * lerpf(lerpf(v00, v10, fx), lerpf(v01, v11, fx), fy)
		tot += amp
		amp *= 0.5
		f *= 2.1
	return s / tot

func _hash01(i: int, j: int, o: int) -> float:
	var h: int = (i * 374761393 + j * 668265263 + o * 2147483647 + 1013904223) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0

func _pode_ter_mato(l: Object, c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var q := c + Vector2i(dx,dy)
			if l.terreno(q) != "g" or l.bloqueada(q):
				return false
	return true

func _margem_mato(l: Object, c: Vector2i) -> bool:
	for dy in range(-3,4):
		for dx in range(-3,4):
			if l.terreno(c + Vector2i(dx,dy)) == "w":
				return true
	return false

func _mato_celulas(L: Object) -> Dictionary:
	var m: Dictionary = {}
	for y in range(L.h):
		for x in range(L.w):
			var c: Vector2i = Vector2i(x, y)
			# A restinga tem forração própria e o quintal é mantido.
			if (x>=98 and y>=52 and y<=67) or (x>=54 and x<=74 and y>=8 and y<=19):
				continue
			# Só a faixa entre os dois limiares depende da busca de água 7×7.
			var ajuste := float(BORDAS[L.regiao(c).id][1])
			var ruido := _ruido_mato(float(x), float(y))
			if ruido < MATO_LIMIAR_MARGEM + ajuste or not _pode_ter_mato(L,c):
				continue
			if ruido < MATO_LIMIAR + ajuste and not _margem_mato(L,c):
				continue
			if c.distance_to(Vector2(L.spawn)) > 4.0:
				m[c] = true
	return m

var _mato_cache: Dictionary = {}
const MATO_LIMIAR := 0.63
const MATO_LIMIAR_MARGEM := 0.55

func _desenha_terreno() -> void:
	if sim == null:
		return
	var L = sim.lay
	# grama + mato + terra (caminho/canteiro) + agua sao estaticos: compostos UMA vez numa textura (orcamento de draw calls; o povoado dobrou o numero de tiles soltos).
	# Recompoe so quando o terreno muda (melhoria 'roca' converte gramado em canteiro) -> chave = hash das linhas do layout.
	var chave_terreno: int = [L.rows, L.superficies].hash()
	if _grama_tex == null or chave_terreno != _grama_chave:
		_grama_tex = _compoe_grama(L)
		_grama_chave = chave_terreno
	if _cabeceira != null:
		var origem := Vector2(Cabeceira.OESTE,-Cabeceira.ALTURA)*T
		var alto := Rect2(0,0,_cabeceira.get_width(),Cabeceira.ALTURA*T)
		var lado := Rect2((L.w-Cabeceira.OESTE)*T,Cabeceira.ALTURA*T,(Cabeceira.LESTE-L.w)*T,Cabeceira.SUL*T)
		terreno.draw_texture_rect_region(_cabeceira,Rect2(origem,alto.size),alto)
		terreno.draw_texture_rect_region(_cabeceira,Rect2(origem+lado.position,lado.size),lado)
	if _grama_tex != null:
		terreno.draw_texture(_grama_tex, Vector2.ZERO)
	ninfeias.queue_redraw()
	if sim.estacao() == 2:
		_desenha_folhas(L)
	_canteiros()
	_sincroniza_cultivos()

## MM11-C | Ninfeias (PixelLab): só em água doce com 8 vizinhas de água (nunca na margem), esparsas e por trechos (ruido), com folga entre elas. Decoracao de chao: sem colisao nem efeito na pesca.
## Reuso da serapilheira na base da samambaia PixelLab, sem gerar sprite.
func _desenha_folhas(L: Object) -> void:
	var tx: Texture2D = Art.tex("sprites/samambaia_f1")
	if tx == null:
		return
	var base := Rect2(3,19,24,10)
	for o in L.objects:
		if not o.tipo in Paisagem.SAZONAIS or o.has("cond"):
			continue
		# Acúmulo sob a copa, com a mesma região de folha já usada na MM26.
		for i in (5 if o.tipo == "arbusto" else 9):
			var dx := _hash01(o.x,o.y,120+i)*64.0-24.0
			var dy := _hash01(o.x,o.y,130+i)*26.0-8.0
			var p := (Vector2(o.x+0.5,o.y+1)*T+Vector2(dx,dy)).round()
			var c := Vector2i(p/T)
			if L.terreno(c) not in ["g","p"] or sim.FOLHAS.has(c) or not L.gatilho(c).is_empty() or L.material_terreno(c) in ["praca","servico"]:
				continue
			terreno.draw_texture_rect_region(tx,Rect2(p-Vector2(5,2),Vector2(10,4)),base,Color(1,0.84,0.68,0.62))
	for c in sim.FOLHAS:
		if sim.folhas_em(c):
			var p := Vector2(c)*T
			terreno.draw_texture_rect_region(tx,Rect2(p+Vector2(-2,1),Vector2(18,8)),base)
			terreno.draw_texture_rect_region(tx,Rect2(p+Vector2(1,5),Vector2(18,8)),base,Color(1,0.81,0.62))

func _desenha_ninfeias() -> void:
	var L: Object = sim.lay
	var txs: Array = [Art.tex("sprites/ninfeia_a"), Art.tex("sprites/ninfeia_b")]
	if txs[0] == null or txs[1] == null:
		return
	var postas: Array = []
	for y in range(1, L.h - 1):
		for x in range(1, L.w - 1):
			var c := Vector2i(x, y)
			if L.terreno(c) != "w" or L.habitat(c) == "enseada" or (sim.estacao() == 3 and L.congela(c)):
				continue
			var interior: bool = true
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
				if L.terreno(c + d) != "w":
					interior = false
			if not interior or _hash01(int(x / 2), int(y / 2), 83) > 0.5 or _hash01(x, y, 29) > 0.55:
				continue
			var perto: bool = false
			for p in postas:
				if absi(p.x - x) + absi(p.y - y) < 3:
					perto = true
			if perto:
				continue
			postas.append(c)
			if c==Vector2i(31,12): continue # Água aberta para a cortiça do trapiche.
			var tx: Texture2D = txs[0] if _hash01(x, y, 17) < 0.6 else txs[1]   # flor e so folhas, alternadas
			var h1: float = _hash01(x, y, 5)
			var ox: int = int(h1 * 5.0) - 2
			var oy: int = int(_hash01(x, y, 6) * 3.0) - 1
			ninfeias.draw_texture(tx, Vector2(x * T + (T - tx.get_width()) / 2 + ox, y * T + (T - tx.get_height()) / 2 + oy))

const Hortas = preload("res://scripts/sim/hortas_vila.gd")
var hortas_nodes := {}

func _canteiros() -> void:
	var solo := {}
	for c in sim.soil:
		if sim.soil[c].lavrado:
			solo[c] = sim.soil[c].molhado
	for id in Hortas.LOCAIS:
		var f:=Hortas.ficha(sim,id)
		var sp: Sprite2D=hortas_nodes.get(id)
		if f.is_empty():
			if sp!=null:
				sp.visible=false
			continue
		var p:=Vector2(f.c)*T
		solo[f.c] = f.inicio > 0 and f.agua
		if sp==null:
			sp=Sprite2D.new()
			sp.centered=false
			sp.position=p+Vector2(8,12)
			mundo.add_child(sp)
			hortas_nodes[id]=sp
		sp.visible=f.inicio>0 and _exterior_visivel()
		if sp.visible:
			var tx: Texture2D=Art.tex(Defs.arte_estagio(f.cu,Defs.estagio_visual(f.idade,f.dias)))
			sp.texture=tx
			sp.offset=Apoio.deslocamento(tx)
	passagens.sincronizar(sim)
	solo_canteiro.sincronizar(solo)

var cultivos_nodes: Dictionary = {}

## A variação pertence à célula. Regar, crescer e recarregar não trocam o lado
## das folhas nem consomem a sequência aleatória da simulação.
func _muda_canteiro(c: Vector2i) -> Node2D:
	var no := Node2D.new()
	no.y_sort_enabled = false
	no.position = Vector2(c * T) + Vector2(8, 12)
	var sp := Sprite2D.new()
	sp.centered = false
	sp.flip_h = _hash01(c.x, c.y, 303) < 0.5
	var tom := _hash01(c.x, c.y, 304) - 0.5
	sp.self_modulate = Color(1.0 + tom * 0.12, 1.0 + tom * 0.08, 1.0 + tom * 0.06)
	no.add_child(sp)
	# Sombra já desenha atrás do pai. Corpo e contato são um único item no Y-sort.
	var sombra := Sombra.new()
	sombra.unida = true
	sombra.name = "Sombra"
	sp.add_child(sombra)
	mundo.add_child(no)
	return no

const LUZ_DO_GRAO := Color(1.62, 1.90, 1.62)

## As copas podem se encontrar, mas a sombra de cada raiz cabe no seu quadrado.
func _fase_canteiro(sp: Sprite2D, tx: Texture2D, semente: bool) -> void:
	if sp.texture == tx:
		return
	sp.texture = tx
	sp.position = Apoio.deslocamento(tx)
	var sombra: Sombra = sp.get_node("Sombra")
	# A luz temporária pertence ao grão. O tom de cada pé (self_modulate)
	# acompanha a planta por todo o ciclo e a sombra mantém a luz do chão.
	sp.modulate = LUZ_DO_GRAO if semente else Color.WHITE
	sombra.self_modulate = Color.WHITE / sp.modulate
	sombra.position = -sp.position + Vector2.UP
	sombra.rx = clampf(roundf(tx.get_width() * 0.44), 4.0, T * 0.5)
	sombra.ry = 2.5
	sombra.alfa = 0.12 if sombra.rx < 6.0 else 0.19
	sombra.queue_redraw()

## A copa cobre os pés de quem está atrás e fica sob quem está na frente.
func _sincroniza_cultivos() -> void:
	var vivos: Dictionary = {}
	for c in sim.soil.keys():
		var st: Dictionary = sim.soil[c]
		var cu: String = String(st.cultura)
		if cu == "":
			continue
		var dias: int = int(Defs.CROPS[cu].dias)
		var tx: Texture2D = Art.tex(Defs.arte_estagio(cu, Defs.estagio_visual(int(st.idade), dias)))
		if tx == null:
			continue
		vivos[c] = true
		var no: Node2D = cultivos_nodes.get(c)
		if no == null:
			no = _muda_canteiro(c)
			cultivos_nodes[c] = no
		var sp: Sprite2D = no.get_child(0)
		_fase_canteiro(sp, tx, int(st.idade) == 0)
		# Todas as culturas usam a linha de apoio do PNG completo.
	for c in cultivos_nodes.keys():
		if not vivos.has(c):
			cultivos_nodes[c].queue_free()
			cultivos_nodes.erase(c)

## Interior da estufa: cada vaso plantado (sim.estufa) aparece como a cultura no ponto de plantio da planta, no estagio real de crescimento.
var _estufa_nos: Array = []
func _atualiza_estufa_sala() -> void:
	var visivel: bool = sim.loc == "estufa"
	var pontos: Array = sim.lay.sala_dados("estufa").get("vasos", [])
	if _estufa_nos.is_empty() and visivel:
		for i in range(pontos.size()):
			var no: Node2D = Node2D.new()
			no.y_sort_enabled = false
			var sp: Sprite2D = Sprite2D.new()
			sp.centered = false
			no.add_child(sp)
			mundo.add_child(no)
			_estufa_nos.append(no)
	for i in range(_estufa_nos.size()):
		var no: Node2D = _estufa_nos[i]
		var plantado: bool = visivel and i < sim.estufa.size() and i < pontos.size()
		no.visible = plantado
		if not plantado:
			continue
		var e: Dictionary = sim.estufa[i]
		var cu: String = String(e.c)
		var dias: int = int(Defs.CROPS[cu].dias)
		var idade: int = clampi(dias - (int(e.pronto) - sim.day), 0, dias)
		var tx: Texture2D = Art.tex(Defs.arte_estagio(cu, Defs.estagio_visual(idade, dias)))
		if tx == null:
			no.visible = false
			continue
		no.get_child(0).texture = tx
		var c: Array = pontos[i]
		no.position = Vector2(int(c[0]) * T, (int(c[1]) + 1) * T)
		no.get_child(0).position = Vector2(T * 0.5 - tx.get_width() * 0.5, 2 - tx.get_height()).round()

## Contagem sem varrer arquivos; a fonte é o catálogo versionado.
func _quadros(estado: String, d: String) -> int:
	return Animacoes.quadros(_rig_jogador(), estado, d).size()

## Quadro parado de frente da protagonista (previa na criacao de personagem).
func textura_previa() -> Texture2D:
	return _tex_jogador("", "baixo", 0.0)

## Aplica a cor de roupa escolhida na criacao (recolor seletivo provisorio).
var _roupa_atual: int = 0
var _mat_jogador_luz: ShaderMaterial
func aplicar_aparencia(roupa: int) -> void:
	_roupa_atual = roupa
	_mat_jogador_luz = null
	jogador.material = Aparencia.material(roupa)

## Moradores com arte PixelLab propria (personagem + caminhada); os demais usam o rig recolorido provisorio.
const ARTE_PROPRIA: Array = ["teo", "bento", "lucia"]
func _tex_morador(id: String, estado: String, dir: String, t: float) -> Texture2D:
	return Animacoes.por_tempo(id, estado, dir, t)

func _espelha_proprio(id: String, facing: String) -> bool:
	return Animacoes.espelha(id, facing)

## Repouso e caminhada terminam no mesmo ponto de apoio físico.
func _ancora_propria(tx: Texture2D, _andando_agora: bool) -> Vector2:
	return Apoio.deslocamento(tx)

func _rig_jogador() -> String:
	return Avatares.rig(String(sim.avatar)) if sim != null else Avatares.rig(Avatares.PADRAO)

func _tex_jogador(estado: String, dir: String, t: float) -> Texture2D:
	return Animacoes.por_tempo(_rig_jogador(), estado, dir, t)

## Uma única duração para a animação e o bloqueio de input.
var _anim_duracao: float = 0.0
func tocar_acao(nome: String) -> float:
	_anim_duracao = Animacoes.duracao(_rig_jogador(), nome, String(sim.facing))
	var clip: Dictionary = Animacoes.clip(_rig_jogador(),nome,String(sim.facing))
	_contato_em = -1.0
	if not clip.is_empty() and CONTATO.has(nome):
		_contato_em = mini(CONTATO[nome],clip.frames.size()-1) / float(clip.fps)
	_anim_t = 0.0
	_anim_acao = nome if _anim_duracao > 0.0 else ""
	return _anim_duracao if _anim_duracao > 0.0 else 0.57

var _comp_sp: Sprite2D = null
var _comp_x: float = 0.0
var _comp_estado: String = ""

## Composteira fisica: textura conforme o estado persistente; base alinhada ao pe e centrada nas 2 celulas.
func _atualiza_composteira() -> void:
	if _comp_sp == null:
		return
	var est: String = sim.estado_composteira()
	if est == _comp_estado:
		return
	_comp_estado = est
	var tx: Texture2D = Art.tex("sprites/composteira_" + est)
	if tx == null:
		return
	_comp_sp.texture = tx
	_comp_sp.position = Vector2(_comp_x + float(int((2 * T - tx.get_width()) / 2)), -float(tx.get_height()))
	_alinhar_sombra_cenario(_comp_sp)

var _res_no: Node2D = null
var _res_sp: Sprite2D = null
var _res_x: float = 0.0
var _res_estado: String = ""

## Reservatorio fisico: aparece so com a rede de gotejo comprada; textura cheia/vazia conforme a agua restante.
func _atualiza_reservatorio() -> void:
	if _res_no == null:
		return
	var vis: bool = sim.prog.nivel_mel("irrigacao") > 0 and _exterior_visivel()
	_res_no.visible = vis
	if not vis:
		return
	var est: String = sim.estado_reservatorio()
	if est == _res_estado:
		return
	_res_estado = est
	var tx: Texture2D = Art.tex("sprites/reservatorio_" + est)
	if tx == null:
		return
	_res_sp.texture = tx
	_res_sp.position = Vector2(_res_x + float(int((2 * T - tx.get_width()) / 2)), -float(tx.get_height()))
	_alinhar_sombra_cenario(_res_sp)

## Objetos condicionais (obra pronta/em andamento, recurso coletado) seguem o estado da simulacao; so ao ar livre.
const Encontros = preload("res://scripts/sim/encontros.gd")
var mudas_posto: Array[Sprite2D] = []
var cultivo_posto := ""

var refugios: Dictionary = {}

func _refugios() -> void:
	for id in sim.Campo.REFUGIOS:
		var ativo: bool = sim.prog.stats.has(sim.Campo.REFUGIO+id)
		if ativo and not refugios.has(id):
			refugios[id] = []
			var i := 0
			for c in sim.Campo.REFUGIOS[id]:
				var sp := Sprite2D.new()
				var folha: bool = i==0 or (id=="clareira" and i==2)
				sp.texture = Art.tex("sprites/samambaia_f1" if folha else "sprites/pervinca_f1")
				sp.material = materiais_regionais[1 if folha else 2]
				sp.centered = false
				sp.offset = Vector2(-sp.texture.get_width()/2,-sp.texture.get_height())
				sp.position = sim._centro(c)
				mundo.add_child(sp)
				refugios[id].append(sp)
				i += 1
		for sp in refugios.get(id,[]):
			sp.visible = ativo and _exterior_visivel()

func _atualiza_mudas() -> void:
	var cu := Encontros.semente(sim) if sim.prog.stats.has(Encontros.ABRIGO) else ""
	if cu==cultivo_posto or not objetos_nodes.has(Encontros.POSTO):
		return
	cultivo_posto = cu
	for muda in mudas_posto:
		muda.queue_free()
	mudas_posto.clear()
	if cu=="":
		return
	for i in 2:
		var sp := Sprite2D.new()
		sp.texture = Art.tex(Defs.arte_estagio(cu,i))
		sp.centered = false
		sp.position = Vector2(8+i*15-sp.texture.get_width()/2,-12-sp.texture.get_height())
		objetos_nodes[Encontros.POSTO].add_child(sp)
		mudas_posto.append(sp)

## As duas folhas do PNG apontam para as duas células de soleira já existentes.
## Só responde no vão da obra ativa. A parede e as duas baias não são atalhos.
const PORTAO_CELEIRO := Rect2(57,52,47,35)
func porta_celeiro_sob_toque(ponto: Vector2, celula: Vector2i) -> Vector2i:
	var obra: Dictionary = sim.obras.get("celeiro", {})
	if obra.get("estado") != "pronta":
		return celula
	var grupo: Node2D = objetos_nodes.get("celeiro_" + String(obra.lote))
	if grupo == null or not grupo.is_visible_in_tree():
		return celula
	var sp: Sprite2D = grupo.get_child(-1)
	var pos := sp.to_local(to_global(ponto))
	if not PORTAO_CELEIRO.has_point(pos):
		return celula
	var eixo := sp.position.x + PORTAO_CELEIRO.get_center().x
	var coluna := roundi(eixo/T) - (1 if pos.x < PORTAO_CELEIRO.get_center().x else 0)
	var alvo := Vector2i(coluna, roundi(grupo.position.y/T))
	return alvo if sim.lay.gatilho(alvo).get("tipo") == "sala:celeiro" else celula

## Só no início do toque, nunca a cada quadro. Uma folha transparente
## deixa o caminho atrás dela acessível. O retorno vazio é o próprio pé.
func manejo_sob_toque(ponto: Vector2, pe: Vector2i) -> Vector2i:
	var manejo:=_servico.alvo_manejo(ponto,pe)
	if manejo!=pe:
		return manejo
	for direcao: Vector2i in Defs.DIRS.values():
		var c := pe + direcao
		var id: String = sim.lay.fruta_em(c)
		if c==sim.Mares.BANCA:
			id="banca_mares"
		elif c==sim.Mares.MESA:
			id="mesa_mares"
		if id.is_empty() or not objetos_nodes.has(id):
			continue
		var sp: Sprite2D = objetos_nodes[id].get_child(-1)
		if not sp.is_visible_in_tree() or sp.self_modulate.a < 0.5:
			continue
		var cursor := sp.to_local(to_global(ponto))
		if sp.get_rect().has_point(cursor) and sp.is_pixel_opaque(cursor):
			return c
	return pe

func _registrar_condicional(o: Dictionary, no: Node2D) -> void:
	var par := [String(o.id), no]
	_cond_nodes.append(par)
	# Só os testes de ObrasProp.cond dependem exclusivamente das obras.
	# A ampliação das aves e os plantios na margem mudam independentemente.
	var condicao := String(o.get("cond", "")).trim_prefix("!")
	if condicao.get_slice(":", 0) not in ["livre", "obra", "andamento"]:
		_cond_dinamicas.append(par)

func _atualiza_condicionais() -> void:
	if not _exterior_visivel():
		return
	_atualiza_mudas()
	# O último canteiro da primeira ampliação ocupa o lugar desta taboa.
	# O nó inclui a sombra. Restaurá-lo ao abrir uma fazenda sem expansão.
	var taboa: Node2D = objetos_nodes.get("taboa3")
	if taboa != null:
		taboa.visible = sim.lay.terreno(Vector2i(26,16)) != "f"
	# O pedido, o lote e o estado podem mudar dentro do mesmo dicionário.
	# Guardar os valores, sem observar só o número de obras ou o dia.
	var atuais := [sim.lay, sim.obras]
	var mudou := _obras_vistas != atuais
	if mudou:
		_obras_vistas = atuais.duplicate(true)
		_servico.entrada_celeiro(terreno, _acabamentos(), sim.lay)
	for e in (_cond_nodes if mudou else _cond_dinamicas):
		var v: bool = sim.lay.ativo(String(e[0]))
		if e[1].visible != v:
			e[1].visible = v
		if mudou and v and String(e[0]).begins_with("celeiro_"):
			var sp: Sprite2D = e[1].get_child(-1)
			varanda.incluir("celeiro", sp)
			if OS.is_debug_build() and OS.has_feature("android") and sp.is_visible_in_tree():
				print("ILHA_VIVA_FAZENDA_CELEIRO ",sp.texture.resource_path)
	# FarmSim.recurso_disponivel depende só destes dados. Não guardar
	# o dicionário por referência, pois colher altera o mesmo objeto.
	var estado := [sim.lay, sim.day, sim.Pastagem.liberada(sim), sim.recursos_colhidos]
	if estado == _coletas_vistas:
		return
	_coletas_vistas = estado.duplicate(true)
	for e in _coletas_nodes:
		e[1].visible = sim.lay.ativo(e[0])
	for al in _aloes:
		var alvo: Texture2D = al.f1 if sim.lay.ativo(String(al.id)) else al.f2
		if al.sp.texture != alvo:
			al.sp.texture = alvo
			al.sp.position = al.pe - Vector2(alvo.get_width() * 0.5, alvo.get_height())   # mesma base/centro do pe nos dois estados
			_alinhar_sombra_cenario(al.sp)

## Previa da obra: o sprite do projeto, translucido, na posicao do lote/ruina quando o dialogo de obra esta aberto (sim.previa_obra).
func atualizar_previa() -> void:
	if sim != null:
		_atualiza_previa()

func _atualiza_previa() -> void:
	var pv: Dictionary = sim.previa_obra
	if pv.is_empty() or not _exterior_visivel():
		if _previa != null:
			_previa.visible = false
		return
	if _previa == null:
		_previa = Node2D.new()
		_previa.z_index = 50
		var spv: Sprite2D = Sprite2D.new()
		spv.name = "sp"
		spv.centered = false
		_previa.add_child(spv)
		mundo.add_child(_previa)
	var spr: Sprite2D = _previa.get_node("sp")
	var tx: Texture2D = Art.tex(String(pv.arte))
	if tx == null:
		_previa.visible = false
		return
	spr.texture = tx
	spr.position = Vector2(float(int(pv.x) * T) + float(pv.get("ox", 0)), float((int(pv.y) + 1) * T) - tx.get_height())
	spr.modulate = Color(0.75, 0.95, 1.0, 0.62)
	_previa.visible = true

func interromper_acao() -> void:
	_contato_em = -1.0
	_anim_acao = ""
	_anim_t = 0.0

func acao_ativa() -> bool:
	return _anim_acao != ""

## Quinas do painel PixelLab em tamanho nativo. O centro da célula
## permanece livre para o golpe, os brotos e a leitura da umidade.
func _desenha_mira_solo() -> void:
	var tx := Art.tex("ui/painel")
	if tx == null:
		return
	var canto := Vector2(5, 5)
	for d in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var origem := Rect2(d * (tx.get_size() - canto), canto)
		var destino := Rect2(d * (Vector2.ONE * T - canto), canto)
		mira_solo.draw_texture_rect_region(tx, destino, origem)

func confirmar_golpe(c: Vector2i) -> void:
	_golpe = c
	_pulso = 0.11

func _atualizar_mira_solo() -> void:
	var c: Vector2i = sim.alvo()
	if previa.x >= 0:
		mira_solo.visible = foco_camera == null and sim.alvo_agricola(previa)
		if not mira_solo.visible:
			return
		mira_solo.position = Vector2(previa*T)
		mira_solo.modulate = Color(2.0,2.12,1.90)
		return
	if _pulso > 0 and _golpe == c and foco_camera == null and sim.loc == "fazenda":
		mira_solo.visible = true
		mira_solo.position = Vector2(c*T)
		mira_solo.modulate = Color(1.7,1.55,1.12,1.0)
		return
	mira_solo.visible = foco_camera == null and sim.alvo_agricola(c)
	if not mira_solo.visible:
		return
	mira_solo.position = Vector2(c * T)
	var ctx: Dictionary = sim.contexto()
	var disponivel: bool = ctx.tipo in ["lavrar", "plantar", "regar", "colher", "encher"] and ctx.ok and sim.energy >= sim.custo_energia(ctx.tipo)
	mira_solo.modulate = Color(1.65, 1.68, 1.6) if disponivel else Color(1.26, 1.3, 1.22, 0.77)

var gesto_horta := preload("res://scripts/world/gesto_horta.gd").new()
var janela := preload("res://scripts/world/janela_view.gd").new()
var reformas := preload("res://scripts/world/reformas_lar.gd").new()

## Só as flores dependem exclusivamente do dia e das coletas.
## A copa e o estágio da árvore podem mudar no próprio dia de colheita.
func _atualizar_safra() -> void:
	var estado := [sim.lay, sim.day, sim.flores_colhidas]
	if estado != _safra_vista:
		_safra_vista = estado.duplicate(true)
		for i in range(_flores.size()):
			_flores[i].visible = sim.flor_disponivel(_flores_ids[i])
	for pm in _pomares:
		var com: bool = sim.fruta_disponivel(String(pm.id))
		var alvo_tx: Texture2D = pm.f1 if com else (pm.f2 if pm.f2 != null else pm.f1)
		if pm.sp.texture != alvo_tx:
			pm.sp.texture = alvo_tx
			_alinhar_sombra_cenario(pm.sp)

func atualizar(dt: float) -> void:
	if sim == null:
		return
	_passo = fase_passo(_rig_jogador(),_passo,_ultimo_pe.distance_to(sim.pos)) if _andando and sim.loc==_local_pe else 0.0
	_ultimo_pe = sim.pos
	_local_pe = sim.loc
	fornada.atualizar(sim,dt)
	reformas.atualizar(sim)
	rota.atualizar(sim)
	serra_view.atualizar(sim,dt)
	encosta_view.atualizar(sim)
	gesto_horta.atualizar(sim,dt)
	if sim.loc=="casa":
		janela.atualizar(sim,dt)
		# A entrega ocorre durante a noite, sem uma nova troca de sala.
		var centro := 40 if sim.lay.ala_despensa() else 0
		if camera != null and camera.offset.x != centro:
			camera.offset.x = centro
	_pulso = maxf(0.0,_pulso-dt)
	if _anim_acao != "":
		_anim_t += dt
		if _contato_em >= 0.0 and _anim_t >= _contato_em:
			_contato_em = -1.0
			contato.emit(_anim_acao)
		if _anim_t >= _anim_duracao:
			_anim_acao = ""
	solo_canteiro.atualizar(dt)
	_atualizar_mira_solo()
	var estado: String = _anim_acao if _anim_acao != "" else ("walk" if _andando else "")
	var tx: Texture2D = _tex_jogador(estado, sim.facing, _anim_t if _anim_acao != "" else _passo*Animacoes.duracao(_rig_jogador(),estado,sim.facing))
	jogador.texture = tx
	if tx != null:
		jogador.offset = Apoio.deslocamento_acao(tx, _rig_jogador(), String(sim.facing)) if _anim_acao != "" else Apoio.deslocamento(tx)
	jogador.position = pos_visual(sim.pos).round()
	# A quina da mira marca o chão, não o alto das folhas. Apenas as copas
	# entre a câmera e a raiz indicada cedem, sem mudar o pé nem a textura.
	var foco := mira_solo.position + Vector2(8, 12)
	for planta in cultivos_nodes.values():
		var d: Vector2 = planta.position - jogador.position
		var corpo: Sprite2D = planta.get_child(0)
		var cobre: bool = sim.loc == "fazenda" and d.y > 0 and d.y < -corpo.position.y - corpo.offset.y and absf(d.x) < 13
		var opacidade := 0.44 if cobre else 1.0
		var brilho := 1.0
		if mira_solo.visible:
			var delta: Vector2 = planta.position - foco
			if delta == Vector2.ZERO:
				brilho = 1.12
			elif delta.y >= 0 and absf(delta.x) < corpo.texture.get_width() * 0.5 + 6.0 and delta.y < -corpo.position.y - corpo.offset.y + 3.0:
				opacidade = minf(opacidade, 0.54)
		var destino := Color(brilho, brilho, brilho, opacidade)
		planta.modulate = planta.modulate.lerp(destino, clampf(dt * 12.0, 0.0, 1.0))
	paisagem.atualizar(jogador.position, sim.loc == "fazenda", dt,
		sim.rebanho.donos if sim.rebanho != null else [], sim.bando.birds if sim.bando != null else [])
	_servico.atualizar(sim)
	margens.atualizar(sim,_hen_t)
	_atualiza_galinhas(dt)
	aviario.atualizar(sim,dt)
	if sim.loc=="beneficiamento" and _salas_nodes.has(sim.loc):
		for i in 2:
			var carga:Sprite2D=_salas_nodes[sim.loc].get_node("Bancada"+str(i))
			carga.visible=i<sim.beneficio.size()
			if not carga.visible:continue
			var lote:Dictionary=sim.beneficio[i]
			var nome:String="preparo" if sim.day<int(lote.pronto) else lote.r
			if carga.get_meta("produto","")!=nome:
				carga.set_meta("produto",nome)
				carga.texture=Art.tex("sprites/r92_conservas_"+nome)
	if sim.loc=="fazenda": margem_lagoa.nadar(sim,_hen_t)
	_atualiza_rebanho(dt)
	_atualiza_moradores(dt)
	_refugios()
	_atualiza_composteira()
	_atualiza_reservatorio()
	_atualiza_condicionais()
	_atualiza_previa()
	_atualiza_estufa_sala()
	anexos_prop.atualizar(sim)
	if camera != null:
		var vp: Vector2 = get_viewport_rect().size
		camera.position = (Vector2(foco_camera) if foco_camera != null else pos_visual(sim.pos)).round()
		if sim.loc=="fazenda" and (camera.offset!=Vector2.ZERO or (camera.position.y<10*T and camera.position.x>94*T)) and sim.lay.salas.has("farol"):
			var subida := Vector2.ZERO if foco_camera != null else Cabeceira.desvio(camera.position,vp)
			if camera.offset != subida: camera.offset = subida
	# estacao e clima (paleta sazonal provisoria, flores so fora do inverno, chuva/neve so ao ar livre)
	if sim.estacao() == 2 and sim.day != _dia_folhas:
		_dia_folhas = sim.day
		terreno.queue_redraw()
	if sim.estacao() != _est_vista:
		_est_vista = sim.estacao()
		Estacao.definir(_est_vista)
		for mat in materiais_regionais:
			mat.set_shader_parameter("estacao",_est_vista)
		terreno.queue_redraw()
	if sim.clima != _clima_vista or sim.loc != _loc_clima:
		_clima_vista = sim.clima
		terreno.material.set_shader_parameter("reflexo",0.095 if sim.clima == "sol" else 0.025)
		_loc_clima = sim.loc
		clima_view.definir(sim.clima if _exterior_visivel() else "")   # MM15-A: com interior continuo o exterior segue visivel (chuva fora, teto dentro)
	if _exterior_visivel():
		_atualizar_safra()
	# Iluminação por localização, desacoplada de arte e colisão.
	var c: Color = AmbienteLuz.exterior(_ambiente_luz, sim.minute, sim.clima) if _exterior_visivel() else AmbienteLuz.interior(_ambiente_luz, sim.loc, sim.minute)
	luz.color = c
	_luz_interior_continua(c)
	# Preservar a silhueta sob a luz fria, sem clarear o cenário ou a sombra.
	var leitura:=1.0+0.60*(1.0-smoothstep(0.38,0.78,c.g)) if sim.loc=="fazenda" else 1.0
	jogador.self_modulate=Color(leitura,leitura,leitura)
	# mostrar_local já desliga todas as luzes de dentro na saída.
	if not _exterior_visivel():
		LuzesLocais.atualizar(_luzes_locais, sim.loc, false, sim.minute)
	varanda.atualizar(sim,_exterior_visivel())
	margem_lagoa.atualizar(sim,_exterior_visivel())
	viveiro_view.atualizar(sim,_exterior_visivel())
	if _exterior_visivel():
		mangue_view.atualizar(sim,dt)
		if sim.lay.salas.has("farol"):
			centro_ilha.atualizar(self,dt)
			sul_ilha.atualizar(self,dt)
			serra_ilha.atualizar(self,dt)
	mares_view.atualizar(sim,_exterior_visivel())
	quintais.atualizar(sim,_exterior_visivel())
	oficio_view.atualizar(sim)
	tintura.atualizar(sim)
	fibras.atualizar(sim,_exterior_visivel())
	rede_teo.visible=_exterior_visivel() and sim.RedesTeo.fase(sim)==sim.RedesTeo.RECOLHER
	if _exterior_visivel():
		tramas_view.atualizar(sim)
		florada_view.atualizar(sim)
	vigia_view.atualizar(sim,_exterior_visivel())
	redes_view.atualizar(sim,_exterior_visivel(),dt)
	feira_vila.atualizar(sim,_exterior_visivel(),dt)
	triagem.atualizar(sim,_exterior_visivel(),acao_ativa())
	oficios.atualizar(sim,_exterior_visivel())

## MM15-A: crossfade fachada <-> interior ao cruzar a soleira (as flags de visibilidade ja valem de imediato; o fade e so apresentacao
## sobre copias temporarias, entao colisao/estado nao dependem dele). fade_s = 0 desliga (testes de estado).
var fade_s: float = 0.22
func _fade_transicao(antes: Dictionary, agora: Dictionary) -> void:
	if fade_s <= 0.0 or antes.is_empty() == agora.is_empty() or not is_inside_tree():
		return
	if not agora.is_empty():
		var f: Node2D = objetos_nodes.get(String(agora.portal.obj))
		if f != null:
			_fantasma(f)
		for no in [agora.piso] + agora.pecas:
			_aparece(no)
	else:
		var f2: Node2D = objetos_nodes.get(String(antes.portal.obj))
		if f2 != null:
			_aparece(f2)
		for no in [antes.piso] + antes.pecas:
			_fantasma(no)

## MM16-A: troca de area (fazenda <-> sala separada): entra a partir do preto em fade_s (0.22 s). A troca de estado e imediata; o fade e so apresentacao.
var _separada_ativa: bool = false
var _veu: ColorRect
func _fade_preto() -> void:
	if fade_s <= 0.0 or not is_inside_tree():
		return
	if _veu == null:
		var cl: CanvasLayer = CanvasLayer.new()
		cl.layer = 90
		_veu = ColorRect.new()
		_veu.color = Color(0.03, 0.02, 0.02, 1.0)
		_veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_veu.set_anchors_preset(Control.PRESET_FULL_RECT)
		cl.add_child(_veu)
		add_child(cl)
	_veu.modulate.a = 1.0
	var tw: Tween = _veu.create_tween()
	tw.tween_property(_veu, "modulate:a", 0.0, fade_s)

func _fantasma(orig: Node2D) -> void:
	var g: Node2D = orig.duplicate()
	g.visible = true
	g.position = orig.position
	orig.get_parent().add_child(g)
	var tw: Tween = g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, fade_s)
	tw.tween_callback(g.queue_free)

func _aparece(no: Node2D) -> void:
	no.modulate.a = 0.0
	var tw: Tween = no.create_tween()
	tw.tween_property(no, "modulate:a", 1.0, fade_s)

## MM15-A: dentro da planta continua a luz é a do perfil da sala; o tom do exterior (noite/chuva) só vale para fora.
## O reforco cancela o CanvasModulate nos nos do interior, no jogador e no morador interno; a chuva e mascarada na area coberta.
func _luz_interior_continua(luz_ext: Color) -> void:
	var lote: Dictionary = _continuo_visivel
	if lote.is_empty():
		if _mat_jogador_luz != null:
			_mat_jogador_luz = null
			jogador.material = Aparencia.material(_roupa_atual)
		clima_view.mascara = Rect2()
		return
	var base: Color = AmbienteLuz.interior(_ambiente_luz, sim.loc, sim.minute)
	var reforco := Color(minf(base.r / maxf(luz_ext.r, 0.05), 4.0), minf(base.g / maxf(luz_ext.g, 0.05), 4.0), minf(base.b / maxf(luz_ext.b, 0.05), 4.0))
	InteriorContinuo.iluminar(lote, reforco)
	if _mat_jogador_luz == null:
		_mat_jogador_luz = Aparencia.material_luz(_roupa_atual)
		jogador.material = _mat_jogador_luz
	_mat_jogador_luz.set_shader_parameter("reforco", Vector3(reforco.r, reforco.g, reforco.b))
	for id in _moradores.keys():
		var res: Dictionary = sim.vizinhos.residente(sim.loc)
		var interno: bool = not res.is_empty() and String(res.id) == String(id)
		var sp: Sprite2D = _moradores[id].sp
		if interno and String(id) in ARTE_PROPRIA:
			sp.material = lote.material
		elif sp.material == lote.material:
			sp.material = null
	clima_view.mascara = get_viewport().get_canvas_transform() * InteriorContinuo.cobertura(lote)

## Cerca PixelLab de 30 × 16. Cada poste mede 4 px. Recortar somente
## as travessas para que o último poste termine no limite sólido do lote.
const POSTE := 4

func _peca_cerca(grupo: Node2D, tx: Texture2D, p: Vector2i, largura: int) -> void:
	var sp := Sprite2D.new()
	sp.texture = tx
	sp.centered = false
	sp.region_enabled = true
	sp.region_rect = Rect2(0, 0, largura, tx.get_height())
	sp.position = p
	grupo.add_child(sp)

func _linha_cerca(grupo: Node2D, tx: Texture2D, y: int, largura: int) -> void:
	var vao := largura - POSTE
	var n := ceili(float(vao) / (tx.get_width() - POSTE))
	var x := 0
	for i in n:
		var proximo := roundi(float(vao) * (i + 1) / n)
		_peca_cerca(grupo, tx, Vector2i(x, y), proximo - x)
		x = proximo
	_peca_cerca(grupo, tx, Vector2i(vao, y), POSTE)

## As pilhas de lenha e a placa já existem, mas ocupam só a frente da obra.
## O perímetro acompanha a mesma condição de obra e a mesma pegada retangular.
func _cercar_obra(o: Dictionary, tx: Texture2D) -> void:
	var area := Rect2i(int(o.x), int(o.y), 1, 1)
	for b in o.bloqueia:
		area = area.merge(Rect2i(int(o.x + b[0]), int(o.y + b[1]), 1, 1))
	var grupo := Node2D.new()
	grupo.position = Vector2i(area.position.x, area.end.y) * T
	var largura := area.size.x * T
	_linha_cerca(grupo, tx, -area.size.y * T, largura)
	for linha in range(2, area.size.y):
		for x in [0, largura - POSTE]:
			_peca_cerca(grupo, tx, Vector2i(x, -linha * T), POSTE)
	_linha_cerca(grupo, tx, -T, largura)
	mundo.add_child(grupo)
	objetos_nodes[String(o.id)] = grupo
	_registrar_condicional(o, grupo)

func _cercas() -> void:
	var tx: Texture2D = Art.tex("sprites/cerca_h")
	if tx == null:
		return
	var linhas: Dictionary = {}
	for o in sim.lay.objects:
		if o.tipo == "obra_bloqueio":
			_cercar_obra(o, tx)
		if String(o.tipo) == "cerca":
			if not linhas.has(int(o.y)):
				linhas[int(o.y)] = []
			linhas[int(o.y)].append(int(o.x))
	for y in linhas.keys():
		var xs: Array = linhas[y]
		xs.sort()
		var i: int = 0
		while i < xs.size():
			var j: int = i
			while j + 1 < xs.size() and xs[j + 1] == xs[j] + 1:
				j += 1
			var x0: int = int(xs[i]) * T
			var x1: int = (int(xs[j]) + 1) * T
			var no := Node2D.new()
			no.position = Vector2(x0, (y + 1) * T)
			_linha_cerca(no, tx, -tx.get_height(), x1 - x0)
			mundo.add_child(no)
			objetos_nodes["cerca_%d_%d" % [y, x0]] = no
			i = j + 1

## Troca entre a fazenda e uma sala interior (casa ou salas extras: cada uma = um quadro com a sala; a colisão vem do layout).
var interior_node: Node2D
var _continuos_nodes: Dictionary = {}
var _continuo_visivel: Dictionary = {}
# Callable injetavel exclusivamente para testes de renderer com texturas em memoria.
var _carregar_arte_continua: Callable
func _tex_continua(id: String) -> Texture2D:
	return Art.tex(id)

func _exterior_visivel() -> bool:
	return sim.loc == "fazenda" or not _continuo_visivel.is_empty()

func pos_visual(local: Vector2) -> Vector2:
	return local if _continuo_visivel.is_empty() else local + Vector2(_continuo_visivel.portal.origem)

var _salas_nodes: Dictionary = {}     # loc -> Node2D (criado sob demanda, com a arte da sala)
func _no_sala(loc: String) -> Node2D:
	if _salas_nodes.has(loc):
		return _salas_nodes[loc]
	var no: Node2D = Node2D.new()
	no.z_index = -9
	add_child(no)
	var fundo: ColorRect = ColorRect.new()                    # fora da sala: escuro (a arte tem borda escura propria)
	fundo.color = Color(0.06, 0.045, 0.04)
	fundo.position = Vector2(-1200, -1200)
	fundo.size = Vector2(2600, 2600)
	no.add_child(fundo)
	var sdm: Dictionary = sim.lay.sala_dados(loc)
	var arte: String = "sprites/interior_casa_d" if (loc == "casa" and not sdm.has("modular")) else String(sdm.get("arte", ""))
	var exclusiva:=sdm.has("alas")
	var tx: Texture2D
	if loc=="aviario": tx=ImageTexture.create_from_image(aviario.sala())
	elif loc in rota.SALAS: tx=ImageTexture.create_from_image(rota.sala(sdm,loc))
	elif loc=="cura": tx=ImageTexture.create_from_image(encosta_view.sala())
	elif loc=="apiario": tx=ImageTexture.create_from_image(serra_view.sala())
	elif loc=="tinturaria": tx=Art.tex("sprites/r92_tinturaria_sala")
	elif loc=="farol": tx=ImageTexture.create_from_image(TorrePonta.sala(sdm))
	elif exclusiva: tx=ImageTexture.create_from_image(fornada.sala(loc,sdm))
	elif arte!="": tx=Art.tex(arte)
	if exclusiva and loc in ["teo","oficina","mercearia"]: _cria_moveis(loc,sdm)
	if sdm.has("modular"):
		# MM17-INT: casca montada de componentes independentes (kits PixelLab); moveis sao sprites proprios ordenados por Y com o jogador
		var casca: Image = SalaModular.compor(sdm, Art.tex)
		if casca != null:
			tx = ImageTexture.create_from_image(casca)
		_cria_moveis(loc, sdm)
	if tx != null:
		var sp: Sprite2D = Sprite2D.new()
		sp.texture = tx
		sp.centered = false
		sp.position = Vector2.ZERO
		no.add_child(sp)
		if exclusiva or loc in ["casa","aviario","farol","celeiro","estufa","tinturaria","beneficiamento"]: fornada.iluminar(loc,sp,_moveis_nodes.get(loc,[]))
		if loc=="beneficiamento":
			for i in 2:
				var carga:=Sprite2D.new()
				carga.centered=false
				carga.name="Bancada"+str(i)
				carga.position=Vector2(35+i*64,45)
				no.add_child(carga)
		if loc=="aviario": _moveis_nodes[loc]=aviario.montar(mundo)
		if loc in rota.SALAS: _moveis_nodes[loc]=rota.instalar(mundo,loc)
		if loc=="cura": _moveis_nodes[loc]=encosta_view.instalar(mundo)
		if loc=="apiario": _moveis_nodes[loc]=serra_view.instalar(mundo)
		if loc=="farol": _moveis_nodes[loc]=TorrePonta.instalar(mundo)
		if loc in ["padaria","moinho"]: _moveis_nodes[loc]=fornada.montar(no,loc,mundo)
		if loc=="tinturaria": tintura.montar(no,mundo,sp.material)
		if loc in ["secagem","trancado"]: fibras.montar(no,mundo,loc)
		if loc=="mercearia": oficio_view.balcao(no)
		if loc=="casa" and not sdm.has("modular"):
			janela.montar(no,sim)
			reformas.sala(no,sp.material)
	no.visible = false
	_salas_nodes[loc] = no
	return no

var _moveis_nodes: Dictionary = {}     # loc -> Array[Node2D] (moveis independentes da sala, no plano ordenado por Y)
func _cria_moveis(loc: String, sd: Dictionary) -> void:
	if _moveis_nodes.has(loc):
		return
	var lista: Array = []
	for m in sd.get("moveis", []):
		var tx: Texture2D = Art.tex(String(m.sprite))
		if m.has("recorte"):
			var r:Array=m.recorte
			tx=fornada.recorte(String(m.sprite).trim_prefix("sprites/"),Rect2i(r[0],r[1],r[2],r[3]))
		if tx == null:
			continue
		var sp: Sprite2D = Sprite2D.new()
		sp.texture = tx
		sp.centered = false
		var base_y: float = float((int(m.y) + int(m.h)) * T) + float(m.get("dy", 0))
		var cx: float = float(int(m.x) * T) + float(int(m.w) * T) * 0.5
		var no: Node2D = Node2D.new()
		no.position = Vector2(0, base_y)
		no.y_sort_enabled = false
		sp.position = Vector2(cx - tx.get_width() * 0.5 + float(m.get("dx", 0)), -tx.get_height()).round()
		no.add_child(sp)
		no.visible = false
		mundo.add_child(no)
		lista.append(no)
	_moveis_nodes[loc] = lista

func mostrar_local(loc: String) -> void:
	var sala: bool = loc != "fazenda"
	var lote_antes: Dictionary = _continuo_visivel
	for k in _continuos_nodes:
		InteriorContinuo.exibir(_continuos_nodes[k], false)
	_continuo_visivel = {}
	var portal: Dictionary = sim.lay.portal_continuo(loc)
	if sala and not portal.is_empty():
		if not _continuos_nodes.has(loc):
			var carregar: Callable = _carregar_arte_continua if _carregar_arte_continua.is_valid() else Callable(self, "_tex_continua")
			var lote: Dictionary = InteriorContinuo.montar(portal, sim.lay.sala_dados(loc), self, mundo, carregar)
			if not lote.is_empty():
				_continuos_nodes[loc] = lote
		_continuo_visivel = _continuos_nodes.get(loc, {})
		if _continuo_visivel.is_empty():
			push_error("Interior continuo sem componentes validos: " + loc)
	var continuo: bool = not _continuo_visivel.is_empty()
	var exterior: bool = not sala or continuo
	terreno.visible = exterior
	for grupo in margens.grupos:grupo.visible=exterior
	_servico.mostrar_exterior(exterior,sim)
	mundo.visible = true
	for id in hortas_nodes:
		hortas_nodes[id].visible=exterior and sim.prog.stats.has(Hortas.chave(id,"inicio"))
	_vegetacao_sazonal(exterior)
	_obras_vistas.clear()
	_safra_vista.clear()
	_coletas_vistas.clear() # A troca de sala redefine a visibilidade de cada objeto.
	for k in objetos_nodes.keys():
		objetos_nodes[k].visible = exterior and (not continuo or k != portal.obj)
	for c in cultivos_nodes.keys():
		cultivos_nodes[c].visible = exterior
	for k in _salas_nodes.keys():
		_salas_nodes[k].visible = false
	if sala and not continuo:
		_no_sala(loc)     # garante a casca e os moveis modulares antes de decidir a visibilidade
	for k in _moveis_nodes.keys():
		for no_m in _moveis_nodes[k]:
			no_m.visible = (k == loc)
	if continuo:
		InteriorContinuo.exibir(_continuo_visivel, true)
	elif sala:
		_no_sala(loc).visible = true
	LuzesLocais.atualizar(_luzes_locais, loc, exterior, sim.minute)
	varanda.atualizar(sim,exterior)
	margem_lagoa.atualizar(sim,exterior)
	viveiro_view.atualizar(sim,_exterior_visivel())
	if _exterior_visivel(): mangue_view.atualizar(sim,0.0)
	mares_view.atualizar(sim,_exterior_visivel())
	quintais.atualizar(sim,_exterior_visivel())
	oficio_view.atualizar(sim)
	tintura.atualizar(sim)
	fibras.atualizar(sim,_exterior_visivel())
	rede_teo.visible=_exterior_visivel() and sim.RedesTeo.fase(sim)==sim.RedesTeo.RECOLHER
	if _exterior_visivel():
		tramas_view.atualizar(sim)
		florada_view.atualizar(sim)
	vigia_view.atualizar(sim,_exterior_visivel())
	redes_view.atualizar(sim,_exterior_visivel())
	feira_vila.atualizar(sim,_exterior_visivel())
	triagem.atualizar(sim,_exterior_visivel(),acao_ativa())
	oficios.atualizar(sim,_exterior_visivel())
	interior_node = _salas_nodes.get("casa", null)
	_fade_transicao(lote_antes, _continuo_visivel)
	var separada: bool = sala and not continuo
	if separada != _separada_ativa:
		_separada_ativa = separada
		_fade_preto()
	if camera != null:
		# A sala ocupa y=16..239. Reservar a faixa dos atalhos a partir
		# de y=231, inclusive com a ferramenta selecionada. Sem mudar o zoom.
		camera.offset=Vector2(0,27) if loc=="padaria" and not continuo else Vector2.ZERO
		if sala and not continuo:      # camera fixa com a sala centrada na tela (a sala e menor que o viewport 480x270)
			var vp: Vector2 = Vector2(480, 270)
			var sd: Dictionary = sim.lay.sala_dados(loc)
			var sw: float = float(int(sd.w if loc!="casa" else sim.lay.interior.w) * T)
			var sh: float = float(int(sd.h) * T)
			camera.limit_left = int(minf(0.0, -(vp.x - sw) * 0.5))
			camera.limit_top = int(minf(0.0, -(vp.y - sh) * 0.5))
			camera.limit_right = int(maxf(sw, sw + (vp.x - sw) * 0.5))
			camera.limit_bottom = int(maxf(sh, sh + (vp.y - sh) * 0.5))
			if loc in ["teo","oficina","mercearia"]:
				if loc != "teo":
					camera.limit_left += 32
					camera.limit_right += 32
				camera.limit_top += 16
				camera.limit_bottom += 16
		else:
			camera.limit_left = 0
			camera.limit_top = 0
			camera.limit_right = sim.lay.w * T
			camera.limit_bottom = sim.lay.h * T

## A visão usa o bando de circulação e o número real de galinhas da FarmSim.
## A passada recorta as patas do sprite de origem somente em movimento.
var _galinhas: Array = []
var _bando: RefCounted
var _falha_bando_reportada: bool = false
func _inicia_galinhas() -> void:
	_bando = sim.bando
	var tx: Texture2D = Art.tex("sprites/galinha_b")
	if tx == null:
		return
	for i in range(Defs.VAGAS_GALINHEIRO_MAX):
		var no: Node2D = Node2D.new()
		no.y_sort_enabled = false
		no.visible = false
		var sp: Sprite2D = Sprite2D.new()
		sp.texture = tx
		sp.centered = false
		sp.position = Apoio.deslocamento(tx)
		no.add_child(Sombra.new(5.0, 2.0, 0.2))
		no.add_child(sp)
		mundo.add_child(no)
		var patas:=Sprite2D.new()
		patas.centered=false
		patas.texture=tx
		patas.region_enabled=true
		patas.hide()
		no.add_child(patas)
		_galinhas.append({"no": no, "sp": sp,"patas":patas,"andou":0.0,"anterior":Vector2.ZERO})

var _hen_t: float = 0.0
func _atualiza_galinhas(dt: float) -> void:
	_hen_t += dt
	_bando = sim.bando
	if _bando == null:
		return
	var completo: bool = _bando.birds.size() == sim.galinhas
	if not completo and not _falha_bando_reportada:
		push_error("Terreiro sem capacidade para o bando real")
		_falha_bando_reportada = true
	if completo:
		_falha_bando_reportada = false
	# O relogio e a circulacao avancam uma unica vez, na FarmSim.
	for i in range(_galinhas.size()):
		var g: Dictionary = _galinhas[i]
		g.no.visible = _exterior_visivel() and i < _bando.birds.size() and not _bando.birds[i].abrigada
		if not g.no.visible and (sim.loc!="aviario" or i>=_bando.birds.size()):
			g.anterior=Vector2.ZERO
			g.pata=-1
			continue
		var ave: Dictionary = _bando.birds[i]
		g.no.position = ave.pos.round()
		g.sp.flip_h = ave.flip
		var pousada:bool=ave.abrigada and sim.loc=="aviario"
		g.no.z_index=1 if pousada else 0
		g.no.get_child(0).visible=not pousada
		if pousada:
			g.no.visible=true
			g.no.position=aviario.apoio_poleiro(i)
		var tx_g: Texture2D = g.sp.texture
		g.sp.position = Apoio.deslocamento(tx_g)
		if g.no.visible:
			aviario.animar(g,ave,pousada,_hen_t)

## O rebanho usa a mesma animação da mercearia. A raiz continua no pé físico.
const MarchaZebu := preload("res://scripts/world/marcha_zebu.gd")
var _zebus: Array = []
var _provas_zebu := {}

func _inicia_rebanho() -> void:
	if sim.rebanho == null:
		return
	for a in sim.rebanho.animais + sim.rebanho.donos:
		var no := Node2D.new()
		no.y_sort_enabled = false
		var sp := Sprite2D.new()
		sp.centered = false
		var sombra := Sombra.new(12.0, 3.5, 0.22)
		no.add_child(sombra)
		no.add_child(sp)
		mundo.add_child(no)
		_zebus.append({"no": no, "sp": sp, "sombra": sombra, "marcha": MarchaZebu.new()})

func _atualiza_rebanho(dt: float) -> void:
	if sim.rebanho == null:
		return
	var todos: Array = sim.rebanho.animais + sim.rebanho.donos
	for i in range(_zebus.size()):
		var a: Dictionary = todos[i]
		var z: Dictionary = _zebus[i]
		z.no.visible = _exterior_visivel() and bool(a.get("ativo", true))
		if not z.no.visible:
			z.marcha.reiniciar()
			continue
		z.no.position = Vector2(a.pos).round()
		z.marcha.animar(z.sp, z.sombra, a.pos, a.facing, dt)
		if OS.is_debug_build() and OS.has_feature("android") and a.get("dono",false) and _provas_zebu.size() < 2:
			var uso := "repouso" if z.marcha.indice < 0 else "andar"
			if not _provas_zebu.has(uso) and z.sp.is_visible_in_tree() and get_viewport_rect().has_point(z.no.get_global_transform_with_canvas().origin):
				_provas_zebu[uso] = true
				print("ILHA_VIVA_ZEBU ", uso, " ", z.sp.texture.resource_path)

## Moradores: caminham a pe pelo caminho da rotina (a FarmSim e dona da posicao); aqui so ha apresentacao.
func _atualiza_moradores(_dt: float) -> void:
	_atualiza_atendente()
	var residente: Dictionary = sim.vizinhos.residente(sim.loc)
	for id in _moradores.keys():
		var m: Dictionary = _moradores[id]
		var interno: bool = not residente.is_empty() and String(residente.id) == String(id)
		var st: Dictionary = residente if interno else sim.vizinhos.estado[id]
		m.no.visible = interno or (_exterior_visivel() and bool(st.get("presente",false)))
		if not m.no.visible:
			m.erase("ultima_pos")
			m.erase("ultimo_local")
			continue
		var posicao: Vector2 = Vector2(st.pos)
		var local_ator: String = sim.loc if interno else "fazenda"
		var caminho_ativo: bool = bool(st.andando) if interno else sim.vizinhos.andando(id)
		var anda: bool = caminho_ativo and String(m.get("ultimo_local", "")) == local_ator and posicao.distance_to(Vector2(m.get("ultima_pos", posicao))) > 0.001
		var deslocamento := posicao.distance_to(Vector2(m.get("ultima_pos",posicao)))
		m.ultima_pos = posicao
		m.ultimo_local = local_ator
		m.fase = fase_passo(id,m.get("fase",0.0),deslocamento) if anda else 0.0
		m.t = m.fase*Animacoes.duracao(id,"walk",st.facing) if anda else 0.0
		var proprio: bool = String(id) in ARTE_PROPRIA
		var tx: Texture2D = _tex_morador(String(id), "walk" if anda else "", String(st.facing), float(m.t)) if proprio \
			else Animacoes.por_tempo(Avatares.rig(Avatares.PADRAO), "walk" if anda else "", String(st.facing), float(m.t))
		m.sp.texture = tx
		m.sp.flip_h = proprio and _espelha_proprio(String(id), String(st.facing))
		if tx != null:
			m.sp.offset = Apoio.deslocamento(tx)
		m.no.position = (pos_visual(Vector2(st.pos)) if interno else Vector2(st.pos)).round()

## Atendente fixa da sala (MM12-1): arte propria (quadro SUL do candidato), parada atras do balcao dentro do horario; sem caminhada.
var _atendentes: Dictionary = {}     # id -> Node2D
func _atualiza_atendente() -> void:
	var sd: Dictionary = sim.lay.sala_dados(sim.loc) if sim.loc != "fazenda" else {}
	var at: Dictionary = sd.get("atendente", {})
	for id in _atendentes.keys():
		_atendentes[id].visible = false
	if at.is_empty() or not sim.lay.sala_aberta(sim.loc, sim.minute):
		return
	var aid: String = String(at.id)
	var res: Dictionary = sim.vizinhos.residente(sim.loc)
	if not res.is_empty() and String(res.id) == aid:
		return   # MM14-D: o atendente tambem e residente e anda com arte propria (_atualiza_moradores); sem figura estatica duplicada
	if not _atendentes.has(aid):
		var no: Node2D = Node2D.new()
		no.y_sort_enabled = false
		no.add_child(Sombra.new(7.0, 2.5, 0.22))
		var sp: Sprite2D = Sprite2D.new()
		sp.centered = false
		var tx: Texture2D = Art.tex(String(at.get("arte", "sprites/%s_balcao" % ("lojista" if aid == "lucia" else aid))))
		sp.texture = tx
		if tx != null:
			sp.offset = Apoio.deslocamento(tx)
		no.add_child(sp)
		mundo.add_child(no)
		_atendentes[aid] = no
	var cel: Array = at.cell
	_atendentes[aid].position = pos_visual(Vector2(int(cel[0]) * T + T * 0.5, int(cel[1]) * T + T - 2)).round()
	_atendentes[aid].visible = true

func marcar_andando(a: bool) -> void:
	if a and not _andando:
		_passo = 0.0
	_andando = a

## Controle de comparação para QA. Não grava no save nem modifica os sprites.
func definir_luz_regional(valor: float) -> void:
	intensidade_regional = clampf(valor,0.0,1.0)
	for mat in materiais_regionais:
		mat.set_shader_parameter("intensidade_regional",intensidade_regional)

func redesenhar() -> void:
	if sim != null and jogador != null:
		aplicar_aparencia(sim.roupa)
		_vegetacao_sazonal(_exterior_visivel())
	terreno.queue_redraw()

## Paleta vegetal já ativa, agrupada por solo. Não oferecer como coleta.
# densidade de sub-bosque, variação do limiar de mato, vegetação baixa
const BORDAS := {
	"fazenda":[0.22,0.06,"arbusto","pervinca"],
	"pasto":[0.44,-0.10,"samambaia","pervinca"],
	"vila":[0.20,0.11,"pervinca","buganvilia"],
	"nascente":[0.65,-0.08,"samambaia","junco"],
	"riacho":[0.72,-0.14,"junco","samambaia"],
	"mata_baobas":[0.79,-0.13,"samambaia","arbusto"],
	"costa":[0.27,0.12,"salina","aloe"],
	"acampamento":[0.27,0.07,"samambaia","pervinca"],
	"vale_sul":[0.56,-0.05,"pervinca","hibisco"],
	"rancho":[0.44,0.04,"junco","pervinca"]
}
var bordas := {}
# Fração de folhagem visível no sub-bosque decorativo. O mesmo grupo
# encolhe no frio e volta no mesmo ponto, sem mudar coleta nem colisão.
const COBERTURA := {
	"fazenda":[1.0,0.94,0.68,0.21], "pasto":[0.91,1.0,0.62,0.33],
	"vila":[1.0,0.96,0.78,0.29], "nascente":[0.91,1.0,0.83,0.52],
	"riacho":[0.87,1.0,0.74,0.4], "mata_baobas":[0.96,1.0,0.81,0.62],
	"costa":[0.8,1.0,0.85,0.53], "acampamento":[1.0,0.85,0.69,0.39],
	"vale_sul":[0.98,1.0,0.7,0.23], "rancho":[0.92,1.0,0.72,0.28]
}

func _vegetacao_sazonal(exterior: bool) -> void:
	var estacao: int=sim.estacao()
	for c in bordas:
		var limite: float=COBERTURA[sim.lay.regiao(c).id][estacao]
		bordas[c].visible=exterior and _hash01(c.x,c.y,267)<limite and sim.lay.terreno(c)=="g" and not sim.lay.bloqueada(c)


## Reservar a projeção das fachadas e objetos de uso, não só a célula do pé.
## Coordenadas locais de mundo. O teste acontece uma vez, ao montar o mapa.
func _projecoes_uso(l: Object) -> Array[Rect2]:
	var zonas: Array[Rect2] = []
	for o in l.objects:
		if o.gatilhos.is_empty() and o.tipo not in ["casa","celeiro","cabana","galinheiro","estufa","ruina","oficina","mercearia","casa_teo"]:
			continue
		var grupo: Node2D = objetos_nodes.get(String(o.id))
		if grupo == null:
			continue
		var corpo: Sprite2D = grupo.get_child(-1)
		var area := corpo.get_rect()
		area.position += grupo.position + corpo.position
		zonas.append(area.grow(2.0))
	return zonas

func _invade_zona(area: Rect2, zonas: Array[Rect2]) -> bool:
	for zona in zonas:
		if area.intersects(zona):
			return true
	return false

func _sub_bosque(l: Object) -> void:
	var zonas := _projecoes_uso(l)
	for c in sim.Florada.PES:
		zonas.append(Rect2(sim._centro(c+Vector2i.DOWN)-Vector2(7,27),Vector2(14,28)))
	# Reservar o corpo na parada do guia. A moita salina da margem
	# projetava as folhas sobre os pés de quem plantava junto à ráfia.
	for c in sim.Restinga.PLANTAS:
		var lado:=Vector2i.UP if c==sim.Restinga.CASCA else Vector2i.DOWN
		zonas.append(Rect2(sim._centro(c+lado)-Vector2(7,27),Vector2(14,28)))
	var ocupado := {}
	for o in l.objects:
		ocupado[Vector2i(o.x,o.y)] = true
	for sitio in Hortas.LOCAIS.values():
		ocupado[sitio[0]]=true
	for lista in sim.Campo.REFUGIOS.values():
		for c in lista:
			ocupado[c] = true
	for o in l.objects:
		if o.has("cond") or o.tipo not in Paisagem.COPAS:
			continue
		var a := Vector2i(o.x,o.y)
		var reg: String = l.regiao(a).id
		var p: Array = BORDAS[reg]
		if _hash01(a.x,a.y,261)>p[0]:
			continue
		var lado := 1 if _hash01(a.x,a.y,264)>0.5 else -1
		for d in [Vector2i(lado,0),Vector2i(-lado,1),Vector2i(lado,1)]:
			var c: Vector2i = a+d
			if l.terreno(c)!="g" or l.bloqueada(c) or ocupado.has(c) or not l.gatilho(c).is_empty() or l.material_terreno(c) in ["praca","servico"]:
				continue
			var tipo: String = p[2 if _hash01(a.x,a.y,266)<0.72 else 3]
			if not Quintais.piso(c).is_empty():
				continue
			if reg=="mata_baobas" and _junto_agua(l,c):
				tipo="junco"
			if tipo=="junco" and not _junto_agua(l,c):
				tipo="samambaia"
			var sp := Sprite2D.new()
			sp.texture=Art.tex(SPRITES[tipo].arte)
			sp.centered=false
			sp.offset=Apoio.deslocamento(sp.texture)
			sp.position=sim._centro(c)+Vector2(-d.x*3,3)
			var area := sp.get_rect()
			area.position += sp.position
			if _invade_zona(area,zonas):
				sp.free()
				continue
			zonas.append(area)
			sp.material=materiais_regionais[1 if tipo in ["junco","samambaia"] else 2]
			mundo.add_child(sp)
			bordas[c]=sp
			ocupado[c]=true
			break

func _junto_agua(l: Object,c: Vector2i) -> bool:
	for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		if l.terreno(c+d)=="w" or l.terreno(c+d*2)=="w":
			return true
	return false

## Alargar trechos curtos na borda do caminho sem apagar a via, mudar
## a malha navegável ou invadir soleiras, canteiros e pisos de serviço.
func _acostamento(l: Object,c: Vector2i) -> bool:
	if not l.dentro(c) or l.bloqueada(c) or not l.gatilho(c).is_empty() or l.material_terreno(c) in ["praca","servico"]:
		return false
	var n := 0
	for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var viz: String = l.terreno(c+d)
		if viz=="w" or viz=="f":
			return false
		n += int(viz=="p")
	if n==0 or l.regiao(c).id in ["vila","fazenda"]:
		return false
	return _ruido_mato(c.x+33,c.y-52) > (0.48 if n>1 else 0.70)
