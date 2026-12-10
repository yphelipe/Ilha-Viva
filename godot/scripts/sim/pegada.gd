extends RefCounted
## Pegada física, não caixa inteira do sprite. Bordas em contato não se sobrepõem.
const T: int = 16
const EPS: float = 0.001

static func humano(p: Vector2) -> Rect2:
	return Rect2(p + Vector2(-5.0, -5.0), Vector2(10.0, 5.0))

static func zebu(p: Vector2) -> Rect2:
	return Rect2(p + Vector2(-12.0, -3.0), Vector2(24.0, 6.0))

static func ave(p: Vector2) -> Rect2:
	return Rect2(p + Vector2(-4.0, -3.0), Vector2(8.0, 6.0))

static func celulas(r: Rect2) -> Array:
	var out: Array = []
	var ini := Vector2i(floori(r.position.x / T), floori(r.position.y / T))
	var fim := Vector2i(floori((r.end.x - EPS) / T), floori((r.end.y - EPS) / T))
	for y in range(ini.y, fim.y + 1):
		for x in range(ini.x, fim.x + 1):
			out.append(Vector2i(x,y))
	return out

static func toca_celula(r: Rect2, c: Vector2i) -> bool:
	return r.intersects(Rect2(Vector2(c * T), Vector2(T,T)))

static func conflita(r: Rect2, ocupadas: Array) -> bool:
	for c in celulas(r):
		if c in ocupadas:
			return true
	return false
