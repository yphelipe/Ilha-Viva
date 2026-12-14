extends SceneTree
# Rota técnica. Caminhada e ações da simulação, sem interface.
# Compra e sono são chamadas diretas. Não comprova orientação independente.
const Sim = preload("res://scripts/sim/farm_sim.gd")
var s = Sim.nova_carreira_configurada(Sim.Perfis.criar("historia","classico"))

func andar(alvo: Vector2i) -> bool:
	var local = s.loc
	var inicio = s.celula()
	var fila := [inicio]
	var veio := {}
	veio[inicio] = inicio
	for c in fila:
		if c == alvo:
			break
		for d in [Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP]:
			var p: Vector2i = c+d
			if p.x < 0 or p.y < 0 or p.x > 28 or p.y > 22 or veio.has(p) or s.bloqueada(p):
				continue
			if local == "casa" and p.y == 11 and p != alvo:
				continue
			veio[p] = c
			fila.append(p)
	if not veio.has(alvo):
		return false
	var rota := []
	var cursor := alvo
	while cursor != inicio:
		rota.push_front(cursor)
		cursor = veio[cursor]
	for c in rota:
		for i in range(36):
			var delta: Vector2 = Sim._centro(c)-s.pos
			if delta.length()<0.65:
				break
			s.mover(delta.normalized(),1.0/60)
			if s.loc != local:
				return c == alvo
		if s.celula() != c:
			print("bloqueio ",s.celula(),c)
			return false
	return true

func acao(x:int,y:int,t:int,dir:Vector2) -> String:
	if not andar(Vector2i(x,y)):
		return "rota"
	while s.tool_idx != t:
		s.next_tool()
	s.mover(dir,0.001)
	var r = s.usar()
	return r.tipo if r.ok else "falha "+str(r)

func _init():
	var resultado := jogar()
	print(resultado," dia ",s.day," ouro ",s.gold," local ",s.loc,s.celula())
	quit(0 if resultado=="OK" else 1)

func jogar() -> String:
	for y in range(11,14):
		for t in [0,2,1]:
			var a = acao(7,y,t,Vector2.DOWN)
			if a not in ["lavrar","plantar","regar"]:
				return a
	for i in range(10):
		s.mover(Vector2.UP,0.22)
		if s.loc=="casa":
			break
	if s.loc!="casa" or not s.comprar("galinha").ok:
		return "compra"
	if s.gold != 0 or s.comprar("racao").get("motivo") != "sem_moedas": return "saldo inicial"
	for noite in range(4):
		s.dormir(false)
		if s.loc != "casa": return "retorno à casa"
		if not andar(Vector2i(8,11)) or s.loc!="fazenda":
			return "porta"
		for y in range(11,14):
			if noite < 3 and s.clima == "chuva": continue
			var a = acao(7,y,3 if noite==3 else 1,Vector2.DOWN)
			if a != ("colher" if noite==3 else "regar"): return a
		if noite < 3 and not dica("3 nabos"): return "pista de colheita"
		if noite<3:
			for i in range(10):
				s.mover(Vector2.UP,0.22)
				if s.loc=="casa":
					break
	if s.gold != 30 or s.inv.nabo != 3 or not dica("Compre ração"): return "recompensa"
	if not s.comprar("racao").ok: return "sem ração"
	if not dica("Ração a caminho"): return "entrega"
	for i in range(10):
		s.mover(Vector2.UP,0.22)
		if s.loc=="casa": break
	if s.loc != "casa": return "retorno dia 5"
	s.dormir(false)
	if not dica("cocho"): return "pista de alimentação"
	if not andar(Vector2i(8,11)): return "saída"
	var alimento = acao(19,8,3,Vector2.UP)
	if not dica("Amanhã"): return "pista de espera"
	if alimento!="alimentar": return alimento
	if not andar(Vector2i(7,9)): return "volta"
	for i in range(4):
		s.mover(Vector2.UP,0.22)
		if s.loc=="casa": break
	if s.loc!="casa": return "dormir"
	s.dormir(false)
	if not andar(Vector2i(8,11)): return "saída 2"
	if not dica("porta do galinheiro"): return "pista de coleta"
	var coleta = acao(18,8,3,Vector2.UP)
	print(coleta,s.inv,s.prog.missoes_ok)
	return "OK" if s.inv.ovo == 1 and s.gold == 6 and coleta=="ovos" and s.prog.cumprida("galinheiro") else "ovo"

func dica(trecho: String) -> bool:
	for m in s.prog.ativas(s):
		if m.id == "galinheiro":
			return m.titulo == "Primeiro ovo" and m.texto.contains(trecho)
	return false
