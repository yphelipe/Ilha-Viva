extends RefCounted
## Vocabulary for authored expressions. This contract does not create art.
const NOMES := ["neutro", "feliz", "triste", "surpreso", "preocupado", "irritado", "timido", "rindo"]

static func valida(v: Variant) -> bool:
	return v is String and v in NOMES
