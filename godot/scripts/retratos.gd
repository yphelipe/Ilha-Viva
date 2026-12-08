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

static func textura(quem: String,emocao: String="",boca: String="rest") -> Texture2D:
	var id: String=id_do_falante(quem)
	if id=="":
		return null
	# expressão dinâmica (PixelLab /vocal-animation por humor): emoção + posição da boca; sem arte da emoção, cai no retrato neutro
	var pe: String=caminho_expressao(id,emocao,boca)
	if pe!="":
		return load(pe) as Texture2D
	var p: String=caminho(id)
	if p=="":
		return null
	return load(p) as Texture2D

## Humores com arte PixelLab por morador (expr_<humor>_a/{rest,open,round}.png). Ausente = neutro (retrato_64_a).
const HUMORES=["happy","sad","angry","surprised"]
const BOCAS=["rest","open","round"]
const EXPR_BASE="res://art_pixellab/retratos/%s/expr_%s_a/%s.png"

static func humor_valido(emocao: String) -> bool:
	return emocao=="" or HUMORES.has(emocao)

static func caminho_expressao(id: String,emocao: String,boca: String="rest") -> String:
	if id=="" or not HUMORES.has(emocao):
		return ""
	var b: String=boca if BOCAS.has(boca) else "rest"
	var p: String=EXPR_BASE % [id,emocao,b]
	return p if ResourceLoader.exists(p) else ""

## Posição da boca durante a fala: ciclo determinístico open/round/open/rest (~5 quadros/s), repouso depois de `falando_ate` segundos.
static func boca_no_tempo(t: float,falando_ate: float) -> String:
	if t<0.0 or t>=falando_ate:
		return "rest"
	return ["open","round","open","rest"][int(floorf(t*5.0))%4]
