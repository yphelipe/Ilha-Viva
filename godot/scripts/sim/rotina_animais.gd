extends RefCounted
## Política de atividade por horário e clima, sem dependência do renderer.
## Horários são escolhas de gameplay do Ilha Viva, não uma cópia do Stardew.
static func hora(minuto: float) -> float:
	return fposmod(minuto, 1440.0) if is_finite(minuto) else 720.0

static func aves(minuto: float, clima: String, estacao: int = -1) -> String:
	var h: float = hora(minuto)
	var inicio: float = 420.0 if estacao == 3 else 360.0
	var fim: float = 1080.0 if estacao == 3 else 1140.0
	if h < inicio or h >= fim:
		return "noite"
	if clima == "chuva":
		return "chuva"
	if clima == "neve":
		return "frio"
	return "pasto"

static func zebus(minuto: float, clima: String, estacao: int = -1) -> String:
	var h: float = hora(minuto)
	if h < 330.0 or h >= 1230.0:
		return "noite"
	if clima == "chuva":
		return "chuva"
	if clima == "neve":
		return "frio"
	if estacao == 1 and clima == "sol" and h >= 720.0 and h < 900.0:
		return "calor"
	return "pasto"

static func rotulo(fase: String, repousando: bool) -> String:
	if fase == "pasto":
		return "Pasto"
	if repousando:
		return "Descanso"
	return "A caminho"
