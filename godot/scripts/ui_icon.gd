extends Control
## M15: ícones de interface = pixel art PixelLab (data/ui_icons/<tipo>.png, gerados por tools/mapa_icones.py a partir de art_pixellab/m15/ui e dos equipamentos). Mesma imagem em inventário,
## comércio e diário. O desenho por código abaixo é SÓ contingência técnica (arte ausente em build sem os dados) e nunca é a versão final exibida.
var kind: String="leaf"
static var _cache: Dictionary={}
## PF-37: frame PixelLab existente; candidata ativa, sem aprovação artística humana registrada.
## Manifesto em cow/_post/walk_e: origem cow/v3_walk8, redução já existente para 51 px.
const COW_TEXTURE: String="res://art_pixellab/cow/_post/walk_e/east_00.png"

static func icon_tex(k: String) -> Texture2D:
	if not _cache.has(k):
		var p: String=COW_TEXTURE if k=="cow" else "res://data/ui_icons/%s.png" % k
		# load() + ResourceLoader.exists: funciona no APK (as PNG importadas só existem como recurso remapeado; FileAccess/Image.load_from_file falham fora do editor)
		_cache[k]=load(p) if ResourceLoader.exists(p) else null
	return _cache[k]

func _draw() -> void:
	var s: float=minf(size.x,size.y)
	var c: Vector2=size*0.5
	var tex: Texture2D=icon_tex(kind)
	if tex!=null:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		# inteiro mais próximo (pixel perfeito) quando cabe; senão ajusta ao espaço
		var k: float=maxf(1.0,floorf(s/maxf(float(tex.get_width()),float(tex.get_height()))))
		if s<float(maxi(tex.get_width(),tex.get_height())):
			k=s/float(maxi(tex.get_width(),tex.get_height()))
		if kind=="cow":
			k=minf(k,1.0) # Reutilizar o frame bovino nunca amplia sua arte nativa.
		var sz: Vector2=tex.get_size()*k
		draw_texture_rect(tex,Rect2((size-sz)*0.5,sz),false)
		return
	var ink: Color=Color("#2a1f14")
	match kind:
		"egg":
			draw_circle(c+Vector2(0,1),s*0.34,Color("#f1e3c4"))
			draw_arc(c+Vector2(0,1),s*0.34,0,TAU,18,ink,1.0)
		"leaf":
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.3,s*0.2),c+Vector2(-s*0.05,-s*0.3),c+Vector2(s*0.3,-s*0.2),c+Vector2(s*0.1,s*0.28)]),Color("#6fae4a"))
			draw_line(c+Vector2(-s*0.3,s*0.3),c+Vector2(s*0.15,-s*0.15),ink,1.0)
		"seed":
			draw_line(c+Vector2(0,s*0.35),c+Vector2(0,-s*0.05),Color("#5f9a3e"),2.0)
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,-s*0.05),c+Vector2(-s*0.3,-s*0.25),c+Vector2(-s*0.05,-s*0.33)]),Color("#7bc257"))
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,-s*0.05),c+Vector2(s*0.3,-s*0.25),c+Vector2(s*0.05,-s*0.33)]),Color("#7bc257"))
			draw_rect(Rect2(c+Vector2(-s*0.32,s*0.3),Vector2(s*0.64,s*0.1)),Color("#6b4a2a"),true)
		"grain":
			for i in range(3):
				var x: float=-s*0.2+float(i)*s*0.2
				draw_line(c+Vector2(x,s*0.35),c+Vector2(x,-s*0.1),Color("#c9a24a"),1.5)
				draw_colored_polygon(PackedVector2Array([c+Vector2(x,-s*0.3),c+Vector2(x-s*0.07,-s*0.05),c+Vector2(x+s*0.07,-s*0.05)]),Color("#e3bf5e"))
		"milk":
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,-s*0.38),c+Vector2(-s*0.26,s*0.12),c+Vector2(0,s*0.38),c+Vector2(s*0.26,s*0.12)]),Color("#f3f1e6"))
			draw_arc(c+Vector2(0,s*0.1),s*0.26,0.2,PI-0.2,10,Color("#9fb6c9"),1.0)
		"cheese":
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.36,s*0.25),c+Vector2(s*0.36,s*0.25),c+Vector2(s*0.28,-s*0.15),c+Vector2(-s*0.3,-s*0.2)]),Color("#efc860"))
			draw_circle(c+Vector2(-s*0.1,s*0.05),s*0.06,Color("#c79a35"))
			draw_circle(c+Vector2(s*0.14,s*0.1),s*0.05,Color("#c79a35"))
		"fish":
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.38,0),c+Vector2(-s*0.05,-s*0.22),c+Vector2(s*0.25,0),c+Vector2(-s*0.05,s*0.22)]),Color("#7fa3b8"))
			draw_colored_polygon(PackedVector2Array([c+Vector2(s*0.25,0),c+Vector2(s*0.42,-s*0.18),c+Vector2(s*0.42,s*0.18)]),Color("#5e8398"))
			draw_circle(c+Vector2(-s*0.24,-s*0.04),1.2,ink)
		"wood":
			draw_rect(Rect2(c+Vector2(-s*0.36,-s*0.2),Vector2(s*0.72,s*0.4)),Color("#8a5a2e"),true)
			draw_circle(c+Vector2(s*0.36,0),s*0.2,Color("#c99a5a"))
			draw_arc(c+Vector2(s*0.36,0),s*0.1,0,TAU,10,Color("#8a5a2e"),1.0)
		"coin":
			draw_circle(c,s*0.33,Color("#e2b94a"))
			draw_arc(c,s*0.33,0,TAU,18,Color("#8d6a1c"),1.2)
		"jar":
			draw_rect(Rect2(c+Vector2(-s*0.25,-s*0.2),Vector2(s*0.5,s*0.55)),Color("#b9533b"),true)
			draw_rect(Rect2(c+Vector2(-s*0.3,-s*0.35),Vector2(s*0.6,s*0.15)),Color("#e0c9a0"),true)
		"animal":
			draw_circle(c+Vector2(0,s*0.08),s*0.28,Color("#c98b57"))
			draw_circle(c+Vector2(s*0.2,-s*0.15),s*0.16,Color("#c98b57"))
			draw_colored_polygon(PackedVector2Array([c+Vector2(s*0.28,-s*0.3),c+Vector2(s*0.34,-s*0.1),c+Vector2(s*0.2,-s*0.2)]),Color("#a86d3f"))
		"home":
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.38,0),c+Vector2(0,-s*0.38),c+Vector2(s*0.38,0)]),Color("#a85a3a"))
			draw_rect(Rect2(c+Vector2(-s*0.28,0),Vector2(s*0.56,s*0.34)),Color("#d9c39a"),true)
		"enxada":
			draw_line(c+Vector2(s*0.3,-s*0.38),c+Vector2(-s*0.18,s*0.3),Color("#8a5a2e"),2.0)
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.38,s*0.12),c+Vector2(-s*0.08,s*0.42),c+Vector2(s*0.02,s*0.28),c+Vector2(-s*0.22,s*0.0)]),Color("#9aa3a8"))
		"machado":
			draw_line(c+Vector2(s*0.3,-s*0.38),c+Vector2(-s*0.22,s*0.38),Color("#8a5a2e"),2.0)
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.02,-s*0.34),c+Vector2(s*0.3,-s*0.12),c+Vector2(s*0.18,s*0.06),c+Vector2(-s*0.1,-s*0.04)]),Color("#aab2b6"))
		"foice":
			draw_line(c+Vector2(s*0.3,s*0.38),c+Vector2(s*0.0,-s*0.1),Color("#8a5a2e"),2.0)
			draw_arc(c+Vector2(-s*0.06,-s*0.02),s*0.3,PI*1.05,PI*1.95,12,Color("#aab2b6"),2.0)
		"balde":
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.28,-s*0.2),c+Vector2(s*0.28,-s*0.2),c+Vector2(s*0.2,s*0.36),c+Vector2(-s*0.2,s*0.36)]),Color("#8d99a0"))
			draw_arc(c+Vector2(0,-s*0.2),s*0.28,PI,TAU,10,Color("#5c666b"),1.5)
			draw_rect(Rect2(c+Vector2(-s*0.28,-s*0.22),Vector2(s*0.56,s*0.06)),Color("#b9c3c8"),true)
		"regador":
			draw_colored_polygon(PackedVector2Array([c+Vector2(-s*0.3,-s*0.1),c+Vector2(s*0.12,-s*0.1),c+Vector2(s*0.12,s*0.34),c+Vector2(-s*0.3,s*0.34)]),Color("#5f88a8"))
			draw_line(c+Vector2(s*0.12,s*0.05),c+Vector2(s*0.4,-s*0.22),Color("#476b88"),2.0)
			draw_arc(c+Vector2(-s*0.09,-s*0.1),s*0.2,PI,TAU,8,Color("#476b88"),1.5)
		"vara":
			draw_line(c+Vector2(-s*0.36,s*0.36),c+Vector2(s*0.34,-s*0.34),Color("#7a5a30"),2.0)
			draw_line(c+Vector2(s*0.34,-s*0.34),c+Vector2(s*0.38,s*0.1),Color("#d8d8d0"),1.0)
			draw_circle(c+Vector2(s*0.38,s*0.14),2.0,Color("#d65b4a"))
		_:
			draw_line(c+Vector2(-s*0.3,s*0.3),c+Vector2(s*0.3,-s*0.3),Color("#c9b98f"),2.0)
