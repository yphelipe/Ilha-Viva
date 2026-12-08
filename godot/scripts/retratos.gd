extends RefCounted
## M18: retratos de dialogo (busto 64 px) PixelLab /portrait-character-pro a partir do sprite aprovado de cada morador. Sem retrato (heroi, narrador) o dialogo
## segue so com texto. A escolha vem do primeiro nome do falante ("Helena Duarte • Comerciante" -> helena).
const BASE="res://art_pixellab/retratos/%s/%s"
const ARQUIVO={"helena":"retrato_64_a.png","tobias":"retrato_64_a.png","clara":"retrato_64_a.png"}

static func id_do_falante(quem: String) -> String:
	var primeiro: String=quem.strip_edges().split(" ")[0].to_lower() if quem.strip_edges()!="" else ""
	return primeiro if ARQUIVO.has(primeiro) else ""

static func caminho(id: String) -> String:
	if not ARQUIVO.has(id):
		return ""
	var p: String=BASE % [id,ARQUIVO[id]]
	return p if ResourceLoader.exists(p) else ""

static func textura(quem: String) -> Texture2D:
	var p: String=caminho(id_do_falante(quem))
	if p=="":
		return null
	return load(p) as Texture2D
