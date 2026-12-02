shader_type canvas_item;
// Vento (M08): a base da planta fica presa e o topo balança em passos de pixel inteiro (sem tremor sub-pixel). A fase vem da posição do nó.
uniform float amp = 1.0;
uniform float strength = 0.5;
uniform float speed = 1.6;
uniform float lean = 0.0; // M17: inclinação sustentada pelo vento vetorial (px no topo), além do balanço da rajada
void vertex() {
	float h = clamp(1.0 - UV.y, 0.0, 1.0);
	float ph = MODEL_MATRIX[3].x * 0.021 + MODEL_MATRIX[3].y * 0.013;
	float gust = sin(TIME * speed + ph) + 0.5 * sin(TIME * speed * 2.3 + ph * 1.7);
	VERTEX.x += floor((gust * amp * strength + lean * amp * 0.6) * h * h + 0.5);
}
