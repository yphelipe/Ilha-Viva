extends RefCounted
## Duelo da linha: depois de fisgar, uma zona (a vara) sobe quando o botao e segurado e cai quando solto; o peixe nada pela barra com comportamento
## proprio da especie. Peixe dentro da zona enche o progresso, fora esvazia. Logica pura e determinista por semente (sem UI, sem tempo real).
const ALTURA: float = 100.0
const TEMPO_MAX: float = 24.0
const PUXANDO_JANELA: float = 0.6        # so enche o progresso quem puxou a linha ha menos disso (parado nao pesca)
const PEIXE_MIN: float = 8.0
const PEIXE_MAX: float = 92.0
const SOBE: float = 230.0               # aceleracao da zona com o botao segurado (u/s^2)
const CAI: float = 170.0                # gravidade quando solto
const VEL_MAX_SOBE: float = 75.0
const VEL_MAX_CAI: float = 80.0
## Por especie: vel (u/s do peixe), intervalo (s entre mudancas de rumo), sobe/cai (progresso/s dentro/fora da zona), salto (amplitude do alvo).
const ESPECIES := {
	"carpa": {"vel": 26.0, "intervalo": 1.5, "sobe": 0.12, "cai": 0.09, "salto": 40.0},
	"bagre": {"vel": 20.0, "intervalo": 1.9, "sobe": 0.09, "cai": 0.06, "salto": 55.0},
	"truta": {"vel": 52.0, "intervalo": 0.95, "sobe": 0.12, "cai": 0.10, "salto": 70.0},
}
const PISTAS := {"carpa":"Curvas lentas", "bagre":"Busca o fundo", "truta":"Pausa e dispara"}
var repouso := 0.0
var especie: String = "carpa"
var zona: float = 0.0                   # base da zona (0..ALTURA - zona_tam)
var zona_tam: float = 22.0
var zona_vel: float = 0.0
var peixe: float = 50.0                 # centro do peixe
var alvo: float = 50.0
var t_alvo: float = 1.0
var progresso: float = 0.35
var tempo: float = 0.0
var estado: String = "andando"          # andando | ganhou | perdeu
var _ultimo_toque: float = -99.0         # instante do ultimo quadro com o botao segurado
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

static func tamanho_da_zona(nivel_pesca: int, bonus_vara: int) -> float:
	return 22.0 + 1.5 * float(nivel_pesca) + 3.0 * float(bonus_vara)

func iniciar(esp: String, nivel_pesca: int, bonus_vara: int, semente: int) -> void:
	especie = esp if ESPECIES.has(esp) else "carpa"
	zona_tam = tamanho_da_zona(nivel_pesca, bonus_vara)
	_rng.seed = semente
	repouso = 0.0
	zona = 0.0
	zona_vel = 0.0
	peixe = 30.0 + _rng.randf() * 40.0
	alvo = peixe
	t_alvo = 0.5
	progresso = 0.35
	tempo = 0.0
	estado = "andando"
	_ultimo_toque = -99.0

func centro_zona() -> float:
	return zona + zona_tam * 0.5

func peixe_na_zona() -> bool:
	return absf(peixe - centro_zona()) <= zona_tam * 0.5

## Avanca dt segundos. `segurando`: o botao esta pressionado. Devolve o estado.
func passo(dt: float, segurando: bool) -> String:
	if estado != "andando":
		return estado
	tempo += dt
	if segurando:
		_ultimo_toque = tempo
	zona_vel = clampf(zona_vel + (SOBE if segurando else -CAI) * dt, -VEL_MAX_CAI, VEL_MAX_SOBE)
	zona += zona_vel * dt
	if zona < 0.0:
		zona = 0.0
		zona_vel = maxf(0.0, -zona_vel * 0.25)
	elif zona > ALTURA - zona_tam:
		zona = ALTURA - zona_tam
		zona_vel = minf(0.0, -zona_vel * 0.25)
	var e: Dictionary = ESPECIES[especie]
	t_alvo -= dt
	if t_alvo <= 0.0:
		alvo = peixe + (_rng.randf() * 2.0 - 1.0) * float(e.salto)
		if alvo > PEIXE_MAX:
			alvo = PEIXE_MAX - (alvo - PEIXE_MAX)      # reflete na borda (clamp amontoaria o peixe no topo e premiaria segurar o botao)
		elif alvo < PEIXE_MIN:
			alvo = PEIXE_MIN + (PEIXE_MIN - alvo)
		alvo = clampf(alvo, PEIXE_MIN, PEIXE_MAX)
		if especie == "bagre":
			alvo = lerpf(alvo, 23.0, 0.35)
		elif especie == "truta":
			repouso = 0.18
		t_alvo = float(e.intervalo) * (0.6 + _rng.randf() * 0.8)
	var movimento := maxf(0.0, dt - repouso)
	repouso = maxf(0.0, repouso - dt)
	var vel := float(e.vel)
	if especie == "carpa":
		vel = minf(vel, absf(alvo - peixe) * 3.0)
	peixe = move_toward(peixe, alvo, vel * movimento)
	var puxando: bool = tempo - _ultimo_toque <= PUXANDO_JANELA
	progresso += (float(e.sobe) if (peixe_na_zona() and puxando) else -float(e.cai)) * dt
	if progresso >= 1.0:
		progresso = 1.0
		estado = "ganhou"
	elif progresso <= 0.0 or tempo >= TEMPO_MAX:
		progresso = maxf(progresso, 0.0)
		estado = "perdeu"
	return estado
