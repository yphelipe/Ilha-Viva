extends CanvasLayer
## Gradação de cor global (saturação/contraste/brilho) sobre o mundo, abaixo do HUD. Tratamento de imagem do motor: não altera nenhuma arte.
func _init() -> void:
	layer = 5
	var r: ColorRect = ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: Shader = Shader.new()
	sh.code = """
shader_type canvas_item;
// Esta camada cobre a tela inteira e sempre devolve alfa 1.
render_mode unshaded, blend_disabled;
uniform sampler2D tela : hint_screen_texture, filter_nearest;
uniform float saturacao = 1.28;
uniform float contraste = 1.06;
uniform float brilho = 1.07;
void fragment() {
	vec3 c = texture(tela, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturacao);
	c = (c - 0.5) * contraste + 0.5;
	c *= brilho;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
"""
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	r.material = m
	add_child(r)
