extends RefCounted
## M16 layout horizontal: o jogo roda SEMPRE em paisagem (project.godot orientation=4, ambos os sentidos) com stretch "canvas_items" + aspect "expand":
## a altura lógica é fixa (360 px) e a largura cresce com a proporção da tela (640 em 16:9; 780 no Galaxy S23, 2340x1080 em 19,5:9). Assim o pixel art continua em escala inteira
## (S23: 1080/360 = 3,0x), sem esticar nem barras pretas; o HUD ancora à esquerda e à direita e respeita recortes (câmera frontal) pela área segura do aparelho.
const DESIGN_W=640.0
const DESIGN_H=360.0

static func viewport_w(node: Node) -> float:
	return node.get_viewport().get_visible_rect().size.x

## Largura extra além do desenho de 640 px (0 em 16:9).
static func extra(node: Node) -> float:
	return maxf(0.0,viewport_w(node)-DESIGN_W)

## Recuos da área segura (recorte/câmera) em unidades lógicas: x = esquerda, y = direita.
static func safe_insets(node: Node) -> Vector2:
	var win: Vector2=Vector2(DisplayServer.window_get_size())
	if win.y<=0.0:
		return Vector2.ZERO
	var scale: float=win.y/DESIGN_H
	var safe: Rect2i=DisplayServer.get_display_safe_area()
	var scr: Vector2i=DisplayServer.screen_get_size()
	if safe.size.x<=0 or scr.x<=0:
		return Vector2.ZERO
	var l: float=maxf(0.0,float(safe.position.x)/scale)
	var r: float=maxf(0.0,float(scr.x-safe.end.x)/scale)
	return Vector2(minf(l,48.0),minf(r,48.0))

## Centraliza um painel de 640x360 de desenho dentro do viewport largo (menus de abas).
static func center_design(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	c.size=Vector2(DESIGN_W,DESIGN_H)
	c.position=Vector2(roundf(extra(c)*0.5),0.0)
