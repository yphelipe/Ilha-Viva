"""Consulta única e somente leitura. Nunca gera, reconcilia nem grava no ledger."""
import math
import os
import urllib.error

import pl


def consultar():
    if not os.environ.get(pl.TOKEN_ENV):
        return 2, f"{pl.TOKEN_ENV} ausente. Nenhuma conexão iniciada."
    try:
        saldo = pl.balance()
    except urllib.error.URLError:
        return 3, "Falha de conexão com PixelLab."
    except RuntimeError as erro:
        # Só o código numérico produzido por balance pode sair no terminal.
        codigo = str(erro).removeprefix("PixelLab HTTP ")
        if codigo.isdigit() and len(codigo) == 3:
            return 4, f"PixelLab HTTP {codigo}."
        return 4, "Falha ao consultar o saldo."
    except (ValueError, OverflowError, OSError):
        return 5, "Credencial ou resposta de saldo inválida."
    ledger = pl.load_ledger()
    pendencias = sum(e["status"] in ("reserved", "submitted") for e in ledger["entries"])
    confere = math.isclose(saldo, ledger["balance_verified"], abs_tol=0.0001, rel_tol=0)
    livre = saldo >= max(pl.RESERVA, ledger["reserve"]) and confere and not pendencias and not ledger.get("bloqueio_financeiro")
    situacao = "confere" if confere else "diverge"
    return (0 if livre else 6), (
        f"Saldo PixelLab {saldo:g} | ledger {situacao} | pendências locais {pendencias}"
    )


if __name__ == "__main__":
    status, mensagem = consultar()
    print(mensagem)
    raise SystemExit(status)
