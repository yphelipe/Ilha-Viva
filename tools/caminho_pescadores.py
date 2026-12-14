"""Anexo interno da casa do Teo, sem alterar o lote ou o ponto de retorno exterior."""
def montar(mapa):
    mapa["salas"]["remendos"] = {
        "nome":"Galpão de redes", "w":15, "h":10,
        "rows":["#"*15]*4 + ["#fffffffffffff#"]*5 + ["#######f#######"],
        "arte":"sprites/abrigo_pescadores",
        "objetos":[
            dict(id="reparo",tipo="mesa",x=4,y=4,bloqueia=[[i,j] for i in range(6) for j in range(3)]),
            dict(id="cordas",tipo="cesto",x=1,y=4,bloqueia=[[0,0],[1,0]])],
        "saida":[[7,9]], "spawn":[7,8], "fora":[1,4], "anexo":"teo",
        "estrutura":{"comodos":[{"id":"remendos","uso":"Remendar redes","seed":[7,8]}],
            "portas_internas":[],"justificativa_integrada":"Dois corredores livres entre bancada, cesto de cordas e porta da sala."}
    }
