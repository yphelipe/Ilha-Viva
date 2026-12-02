extends SceneTree
## M07 cutscene data layer: godot --headless --path godot -s res://scripts/tests/cutscene_tests.gd
const Cutscenes=preload("res://scripts/sim/cutscenes.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
var failures: Array=[]

func check(cond: bool,msg: String) -> void:
	if not cond:
		failures.append(msg)
		push_error("FALHA: "+msg)

func _fake_state(day: int=0) -> Dictionary:
	return {"minute":8*60,"farm":{"world":{"day":100+day},"campaign":{"money":100,"fin":{"income":0,"rewards":0},"structures":{"galinheiro":{"state":"abandonado"},"deposito":{"state":"reparado"}},"progress":{"xp":{"agricultura":40},"stats":{"nights":day}}}}}

func _init() -> void:
	# 1. shipped data is valid; every cutscene is skippable and bounded
	var dd: Dictionary=Cutscenes.defs()
	var pts=["inicio","casa","casa_porta","galinheiro","galinheiro_porta","deposito","celeiro","horta","perto_heroi","helena","tobias","clara","r3"]
	var errs: Array=Cutscenes.validate_defs(dd,pts)
	check(errs.is_empty(),"dados inválidos: "+str(errs))
	check(Cutscenes.ids().has("chegada_propriedade"),"cutscene piloto ausente")
	var dur: float=Cutscenes.duration_of("chegada_propriedade")
	check(dur>20.0 and dur<75.0,"duração da cutscene piloto fora da faixa: %.1f s" % dur)
	for cid in Cutscenes.ids():
		check(Cutscenes.duration_of(cid)<90.0,"%s longa demais (%.0f s)" % [cid,Cutscenes.duration_of(cid)])
	# 1b. M08 narrative cutscenes: conditions use real state (stat / resident knowledge) and sequences stay ordered
	var sn: Dictionary=_fake_state(1)
	Cutscenes.complete(sn,"chegada_propriedade",false)
	var cn: Dictionary=Cutscenes.ctx_from_state(sn)
	check(not Cutscenes.eligible(sn,"primeira_colheita_cena",cn),"colheita só depois da primeira colheita")
	sn.farm.campaign.progress["stats"]={"harvested":1,"nights":1}
	check(Cutscenes.eligible(sn,"primeira_colheita_cena",cn) or cn.hour<7.0,"colheita liberada com a estatística (se dentro do horário)")
	check(not Cutscenes.eligible(sn,"visita_de_helena",cn),"visita de Helena exige que ela saiba da horta")
	sn["moradores"]={"v":1,"res":{"helena":{"know":{"horta_plantada":{"dia":1,"fonte":"obs"}},"rel_player":{"value":0}}}}
	cn.hour=10.0
	check(Cutscenes.eligible(sn,"visita_de_helena",cn),"visita de Helena depois de ela ter visto a horta")
	check(Cutscenes.cond_ok(sn,{"tipo":"relacao_min","id":"helena","min":0},cn) and not Cutscenes.cond_ok(sn,{"tipo":"relacao_min","id":"helena","min":3},cn),"condição de relação")
	check(Cutscenes.next_auto(sn,cn)=="visita_de_helena","prioridade: a visita vem antes da cena de colheita (70 > 60)")
	# 2. validation rejects bad data
	var bad={"cutscenes":{"x":{"titulo":"x","pulavel":true,"passos":[{"tipo":"voar"},{"tipo":"camera","dur":1},{"tipo":"expressao","ator":"heroi","nome":"nada"}]}}}
	var be: Array=Cutscenes.validate_defs(bad,pts)
	check(be.size()>=3,"validação deveria acusar passo desconhecido, campo ausente e expressão inválida (%d)" % be.size())
	var unskip={"cutscenes":{"y":{"titulo":"y","pulavel":false,"passos":[{"tipo":"espera","dur":1}]}}}
	check(not Cutscenes.validate_defs(unskip,pts).is_empty(),"cutscene não pulável deve ser recusada")
	# 3. lazy state + old save migration (state without the key)
	var st: Dictionary=_fake_state(0)
	check(not st.has("cutscenes"),"estado antigo não tem a chave")
	var c: Dictionary=Cutscenes.ensure(st)
	check(c.v==1 and c.played.is_empty() and st.has("cutscenes"),"estado criado sob demanda")
	check(Cutscenes.status(st,"chegada_propriedade")=="nao_vista","status inicial")
	# 4. activation conditions
	var ctx: Dictionary=Cutscenes.ctx_from_state(st)
	check(Cutscenes.eligible(st,"chegada_propriedade",ctx),"elegível no dia 0")
	check(Cutscenes.next_auto(st,ctx)=="chegada_propriedade","gatilho automático escolhe a cena de chegada")
	var late: Dictionary=_fake_state(5)
	check(not Cutscenes.eligible(late,"chegada_propriedade",Cutscenes.ctx_from_state(late)),"save antigo (5 noites) não dispara a chegada, mesmo com o calendário em 105")
	check(Cutscenes.cond_ok(st,{"tipo":"estrutura","id":"deposito","estado":"reparado"},ctx),"condição de estrutura")
	check(not Cutscenes.cond_ok(st,{"tipo":"estrutura","id":"galinheiro","estado":"reparado"},ctx),"condição de estrutura falsa")
	check(Cutscenes.cond_ok(st,{"tipo":"hora","min":6.0,"max":10.0},ctx) and not Cutscenes.cond_ok(st,{"tipo":"hora","min":20.0,"max":24.0},ctx),"condição de hora")
	check(Cutscenes.cond_ok(st,{"tipo":"habilidade","skill":"agricultura","xp_min":32},ctx),"condição de habilidade")
	check(Cutscenes.cond_ok(st,{"tipo":"dinheiro","min":100},ctx) and not Cutscenes.cond_ok(st,{"tipo":"dinheiro","min":101},ctx),"condição de dinheiro")
	check(Cutscenes.cond_ok(st,{"tipo":"flag","nome":"x","valor":false},ctx),"condição de flag ausente")
	check(not Cutscenes.cond_ok(st,{"tipo":"inexistente"},ctx),"condição desconhecida é falsa")
	# 5. completion: persisted, once, flags applied even when skipped
	Cutscenes.complete(st,"chegada_propriedade",true)
	check(Cutscenes.status(st,"chegada_propriedade")=="pulada","status pulada")
	check(Cutscenes.has_flag(st,"chegada_assistida") and Cutscenes.has_flag(st,"propriedade_conhecida"),"pular aplica o desfecho (flags)")
	check(not Cutscenes.eligible(st,"chegada_propriedade",Cutscenes.ctx_from_state(st)),"não repete depois de vista/pulada")
	check(Cutscenes.next_auto(st,Cutscenes.ctx_from_state(st))=="","sem nova cena automática")
	# 6. save round trip keeps the state (encode/decode of the whole state dictionary)
	var raw: String=Marshalls.raw_to_base64(var_to_bytes(st))
	var back=bytes_to_var(Marshalls.base64_to_raw(raw))
	check(back is Dictionary and Cutscenes.status(back,"chegada_propriedade")=="pulada" and Cutscenes.has_flag(back,"chegada_assistida"),"persistência no save")
	# 7. idempotent reward (test cutscene with money) and replay never pays
	Cutscenes._defs={"schema":1,"cutscenes":{"t_premio":{"titulo":"Prêmio","pulavel":true,"auto":true,"prioridade":1,"recompensa":{"dinheiro":7,"flags":["premiado"]},"passos":[{"tipo":"espera","dur":0.1},{"tipo":"flag","nome":"viu_premio"}]}}}
	var s2: Dictionary=_fake_state(0)
	var m1: Array=Cutscenes.complete(s2,"t_premio",false)
	check(int(s2.farm.campaign.money)==107 and int(s2.farm.campaign.fin.rewards)==7 and m1.size()==1,"recompensa paga uma vez (+7)")
	Cutscenes.complete(s2,"t_premio",false)
	Cutscenes.complete(s2,"t_premio",true)
	check(int(s2.farm.campaign.money)==107,"recompensa idempotente (assistir/pular/repetir não paga de novo)")
	var s3: Dictionary=_fake_state(0)
	Cutscenes.complete(s3,"t_premio",true,true)
	check(int(s3.farm.campaign.money)==100 and not Cutscenes.ensure(s3).played.has("t_premio"),"rever (replay) não altera estado nem paga")
	var s4: Dictionary=_fake_state(0)
	Cutscenes.complete(s4,"t_premio",true)
	check(int(s4.farm.campaign.money)==107 and Cutscenes.has_flag(s4,"premiado"),"pular também paga uma vez e aplica flags")
	# 8. priority ordering and cutscene sequences ("cena B só depois da A")
	Cutscenes._defs={"schema":1,"cutscenes":{"a":{"titulo":"A","pulavel":true,"auto":true,"prioridade":5,"passos":[{"tipo":"espera","dur":0.1}]},"b":{"titulo":"B","pulavel":true,"auto":true,"prioridade":9,"condicoes":[{"tipo":"cutscene_vista","id":"a"}],"passos":[{"tipo":"espera","dur":0.1}]}}}
	var s5: Dictionary=_fake_state(0)
	check(Cutscenes.next_auto(s5,Cutscenes.ctx_from_state(s5))=="a","B espera A")
	Cutscenes.complete(s5,"a",false)
	check(Cutscenes.next_auto(s5,Cutscenes.ctx_from_state(s5))=="b","B dispara depois de A")
	Cutscenes.reset_cache()
	print("M07_CUTSCENES ",JSON.stringify({"failures":failures.size(),"duracao_piloto_s":snappedf(dur,0.1)}))
	if failures.is_empty():
		print("M07_CUTSCENES_OK")
	quit(0 if failures.is_empty() else 1)
