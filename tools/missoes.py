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
    rows = ["# Ilha Viva | Fila de produção", "", f"**Próxima missão: {nxt}**", "",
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
             "OK exige 100% dos critérios, com testes e aceite aplicáveis. Em caso de falha ou bloqueio, marcar PARCIAL, explicar o que falta e seguir. A fila passa pelas inéditas e depois retoma as parciais por ordem do último registro. Corrigir pendências antes se necessário. Se uma regressão invalidar uma entrega, registrar PARCIAL sem apagar o OK anterior. M31 e M32 não fecham com lacunas anteriores.", "",
             "[GDD](GDD_FAZENDA.md) · [Checkpoint](00_CHECKPOINT.md) · [Histórico](missoes.jsonl) · [Escopo](../tools/escopo_ilha_viva.txt)", ""]
    return nxt, "\n".join(rows)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("id", nargs="?", type=int)
    p.add_argument("estado", nargs="?", choices=["OK", "PARCIAL"])
    for key in ("revisao", "a", "b", "falta"):
        p.add_argument("--" + key, default="")
    p.add_argument("--check", action="store_true")
    args = vars(p.parse_args())
    check = args.pop("check")
    scope = dict(enumerate([line.split("|") for line in SCOPE.read_text(encoding="utf8").splitlines()], 1))
    previous = LOG.read_text(encoding="utf8") if LOG.exists() else ""
    events = [json.loads(line) for line in previous.splitlines()]
    if args["id"] is not None:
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
    if check:
        if BOARD.read_text(encoding="utf8") != board:
            p.error("Painel desatualizado")
    else:
        if args["id"] is not None:
            with LOG.open("a", encoding="utf8") as f:
                f.write(json.dumps(args, ensure_ascii=False) + "\n")
        BOARD.write_text(board, encoding="utf8")
    print(nxt)


if __name__ == "__main__":
    main()
