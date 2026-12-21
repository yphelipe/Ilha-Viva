"""Fila do Ilha Viva. Executar com Python 3.9+ a partir de qualquer pasta."""
import argparse
import json
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
SCOPE = ROOT / "tools/escopo_ilha_viva.txt"
LOG = ROOT / "Obsidian/missoes.jsonl"
BOARD = ROOT / "Obsidian/00_MISSOES.md"


# Remover a pausa somente após a revisão do acervo descrita no checkpoint.
REDESENHO_ATIVO = True
MODEL = "Referência e fonte | Acerto a preservar | Problema ou oportunidade local | Solução original | Teste antes/depois e critério de sucesso"
GUIDE = "[A mente do jogo](MENTE_DO_JOGO.md) · Antes de cada tarefa, registre no diário com `--nota` e `--revisao` o plano abaixo. Ao encerrar, registre o resultado observado."


def render(scope, events):
    state = {}
    for e in events:
        i = e["id"]
        if i not in scope or e["estado"] not in ("OK", "PARCIAL"):
            raise ValueError("Missão ou estado inválido")
        if not all(e[k].strip() for k in ("data", "revisao", "a", "b")):
            raise ValueError("Informe revisão e resultado dos dois critérios")
        if (e["estado"] == "PARCIAL") != bool(e["falta"].strip()):
            raise ValueError("Só PARCIAL exige pendência. OK requer ambos os critérios comprovados")
        if state.get(i, {}).get("estado") == "OK" and e["estado"] == "OK":
            raise ValueError("Missão já concluída")
        if i >= 31 and e["estado"] == "OK" and any(state.get(j, {}).get("estado") != "OK" for j in range(1, i)):
            raise ValueError("Há missões anteriores em aberto")
        state[i] = e
    pending = [i for i in scope if i not in state]
    partial = sorted((i for i in state if state[i]["estado"] == "PARCIAL"),
                     key=lambda i: max(j for j, e in enumerate(events) if e["id"] == i))
    queue = pending + partial
    label = lambda i: f"M{i:02} · {scope[i][1]}"
    nxt = label(queue[0]) if queue else "Escopo concluído"
    if REDESENHO_ATIVO:
        nxt = "Redesenho integral do acervo existente · novas missões em espera"
    rows = ["# Ilha Viva | Fila de produção", "", f"**Próxima missão: {nxt}**", "", GUIDE, "", MODEL, "",
            f"{len(scope)-len(queue)} OK · {len(partial)} parcial · {len(pending)} a fazer · {len(scope)} no total", "",
            "A numeração M01–M32 organiza a produção daqui em diante. Os códigos MM antigos permanecem como histórico. A fazer significa que falta conferir o conjunto, mesmo quando parte do código já existe.", "",
            "## Pendências preservadas", ""]
    rows += [f"- **{label(i)}** · {state[i]['falta']}" for i in partial] or ["Nenhuma."]
    for i, (phase, name, a, b) in scope.items():
        if i == 1 or phase != scope[i-1][0]:
            rows.extend(["", "## " + phase, ""])
        e = state.get(i, {})
        rows += [f"### M{i:02} · {name} · {e.get('estado','A FAZER')}", "", "- A. " + a, "- B. " + b, ""]
        if e:
            rows.extend([f"Registro de {e['data']} · {e['revisao']}", "", "- A. " + e["a"], "- B. " + e["b"], ""])
    rows += ["## Como atualizar", "",
             "Na raiz, rode `python3 tools/missoes.py` para consultar. Registre a entrega no mesmo commit do painel e do histórico. Use `--revisao` para identificar a versão avaliada e indique testes, imagens ou documentos em cada resultado. A avaliação é humana. O script verifica os campos e organiza a fila.", "",
             "Modelo de registro, substituindo os valores entre sinais de menor e maior.", "",
             "```sh", 'python3 tools/missoes.py <numero> PARCIAL --revisao "<versão>" --a "<resultado A>" --b "<resultado B>" --falta "<ação pendente>"',
             'python3 tools/missoes.py <numero> OK --revisao "<versão>" --a "<prova A>" --b "<prova B>"', "```", "",
             "OK exige 100% dos critérios, com testes e aceite aplicáveis. Em caso de falha ou bloqueio, marcar PARCIAL, explicar o que falta e seguir. Enquanto o redesenho estiver ativo, seguir para o próximo lote do acervo existente. Após a revisão, a fila passa pelas inéditas e depois retoma as parciais por ordem do último registro. Corrigir pendências antes se necessário. Se uma regressão invalidar uma entrega, registrar PARCIAL sem apagar o OK anterior. M31 e M32 não fecham com lacunas anteriores.", "",
             "[Diário](00_DIARIO_DE_BORDO.md) · [GDD](GDD_FAZENDA.md) · [Checkpoint](00_CHECKPOINT.md) · [Histórico](missoes.jsonl) · [Escopo](../tools/escopo_ilha_viva.txt)", ""]
    return nxt, "\n".join(rows)


DIARY = ROOT / "Obsidian/00_DIARIO_DE_BORDO.md"
NOTES = ROOT / "Obsidian/diario_notas.jsonl"


def diary(scope, events, notes):
    nxt, _ = render(scope, events)
    current = {e["id"]: e for e in events}
    partial = [f"M{i:02} · {e['falta']}" for i, e in sorted(current.items()) if e["estado"] == "PARCIAL"]
    rows = ["# Ilha Viva | Diário de bordo", "", f"**Próxima na fila: {nxt}**", "", GUIDE, "", MODEL, "",
            "[Missões e critérios](00_MISSOES.md) · [GDD](GDD_FAZENDA.md) · [Checkpoint](00_CHECKPOINT.md) · [Produção](../STATUS_PRODUCAO.md) · [Revisão visual](REVISAO_VISUAL_EM_CENA.md)", "",
            "## Retomada em outro chat ou por outra pessoa", "",
            "Repositório [yphelipe/Ilha-Viva](https://github.com/yphelipe/Ilha-Viva/tree/codex/producao-ilha-viva), branch `codex/producao-ilha-viva`. Base preservada no [PR 40](https://github.com/yphelipe/Ilha-Viva/pull/40) até `c97ece33`. Conferir alterações locais e remotas e o CI do mesmo commit antes de começar. Preservar trabalho paralelo. A fila indica prioridade, não quem está executando agora.", "",
            "> Retome Ilha Viva pelo diário e pelo painel da branch de produção. Confira o que foi publicado depois da última nota e quem atua na missão. Trabalhe na próxima pendência disponível sem refazer entregas validadas. Ao terminar, registre versão, provas, resultado e próximos passos.", "",
            "Ilha fictícia, história e arte originais, sem combate. Godot para Android offline em paisagem. Arte PixelLab, paleta por material e estação, revisão de áreas antigas e novas. [História e escolhas](HISTORIA_E_ESCOLHAS.md) contém propostas, sem destinos definitivos.", "",
            "## Parciais em aberto", ""]
    rows += ["- " + item for item in partial] or ["Nenhuma."]
    rows.extend(["", "## Notas de trabalho, mais recentes primeiro", ""])
    for n in reversed(notes):
        rows.extend([f"### {n['data']} · {n['revisao']}", "", n["nota"], ""])
    rows.extend(["## Histórico de entregas, mais recentes primeiro", ""])
    for e in reversed(events):
        rows.extend([f"### {e['data']} · M{e['id']:02} · {scope[e['id']][1]} · {e['estado']}", "",
                     "Revisão " + e["revisao"], "", "- A. " + e["a"], "- B. " + e["b"]])
        if e["falta"]:
            rows.append("- Faltou na entrega: " + e["falta"])
        rows.append("")
    rows.extend(["## Como manter o diário", "",
                 "Arquivo gerado. Para uma nota intermediária, sem avançar a fila, execute na raiz do repositório.", "",
                 '```sh', 'python3 tools/missoes.py --nota "<autor, missão, mudança, prova, bloqueio e próximo passo>" --revisao "<commit ou versão>"',
                 "python3 tools/missoes.py --check", "```", "",
                 "Para encerrar uma rodada, use OK ou PARCIAL conforme o painel. O comando atualiza o diário e o painel juntos. Salve as mudanças com os históricos [de notas](diario_notas.jsonl) e [de missões](missoes.jsonl) no Git. O diário reflete registros publicados, sem consultar o CI em tempo real.", ""])
    return "\n".join(rows)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("id", nargs="?", type=int)
    p.add_argument("estado", nargs="?", choices=["OK", "PARCIAL"])
    for key in ("revisao", "a", "b", "falta"):
        p.add_argument("--" + key, default="")
    p.add_argument("--nota", help="Anotação intermediária sem alterar o estado da missão")
    p.add_argument("--check", action="store_true")
    args = vars(p.parse_args())
    check = args.pop("check")
    scope = dict(enumerate([line.split("|") for line in SCOPE.read_text(encoding="utf8").splitlines()], 1))
    previous = LOG.read_text(encoding="utf8") if LOG.exists() else ""
    events = [json.loads(line) for line in previous.splitlines()]
    note = args.pop("nota")
    notes = [json.loads(line) for line in NOTES.read_text(encoding="utf8").splitlines()] if NOTES.exists() else []
    if note is not None:
        if check or not note.strip() or not args["revisao"].strip() or any(v for k,v in args.items() if k != "revisao"):
            p.error("Use --nota com --revisao, sem alterar a fila")
        now = datetime.now(ZoneInfo("America/Sao_Paulo"))
        notes.append(dict(data=now.isoformat(timespec="minutes"), revisao=args["revisao"], nota=note.strip()))
    elif args["id"] is not None:
        if REDESENHO_ATIVO and args["id"] not in {e["id"] for e in events}:
            p.error("Missão nova em espera até concluir o redesenho do acervo. Use --nota para registrar o lote.")
        if check:
            p.error("--check é somente leitura")
        args["data"] = datetime.now(ZoneInfo("America/Sao_Paulo")).date().isoformat()
        events.append(args)
    elif any(args.values()):
        p.error("Falta o número da missão")
    try:
        nxt, board = render(scope, events)
    except ValueError as exc:
        p.error(str(exc))
    journal = diary(scope, events, notes)
    if check:
        if not DIARY.exists() or DIARY.read_text(encoding="utf8") != journal:
            p.error("Diário desatualizado")
        if BOARD.read_text(encoding="utf8") != board:
            p.error("Painel desatualizado")
    else:
        if args["id"] is not None:
            with LOG.open("a", encoding="utf8") as f:
                f.write(json.dumps(args, ensure_ascii=False) + "\n")
        if note is not None:
            with NOTES.open("a", encoding="utf8") as f:
                f.write(json.dumps(notes[-1], ensure_ascii=False) + "\n")
        BOARD.write_text(board, encoding="utf8")
        DIARY.write_text(journal, encoding="utf8")
    print(nxt)
    if not check and nxt != "Escopo concluído":
        print(MODEL)


if __name__ == "__main__":
    main()
