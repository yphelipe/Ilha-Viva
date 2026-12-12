"""Contratos de aparência exclusivamente para inspeção fora do APK."""
import json
from pathlib import Path

FAMILIAS = json.loads(Path(__file__).with_name("familias_mm30.json").read_text())
CANAIS = {"pisos":"piso", "paredes":"parede", "laterais":"lateral", "portas":"porta"}


def validar_familias(familias):
    vistos = {}
    principais = {}
    for nome, ficha in familias.items():
        zonas = list(ficha["zonas"].values())
        assinatura = tuple(frozenset(z[k] for z in zonas if k in z)
                           for k in ("piso", "parede", "janela"))
        principal = ficha["zonas"][ficha["zona_principal"]]
        dominante = tuple(principal.get(k) for k in ("piso", "parede", "janela", "porta"))
        igual = vistos.get(assinatura) or principais.get(dominante)
        if igual and not ficha.get("justificativa_reuso", "").strip():
            raise ValueError(f"Materiais dominantes iguais em {igual} e {nome}")
        principais[dominante] = nome
        vistos[assinatura] = nome


def resolver(nome, grade, familias=FAMILIAS):
    validar_familias(familias)
    ficha = familias[nome]
    zonas = ficha["zonas"]
    letras = {c for linha in grade for c in linha if c.islower()}
    if letras != zonas.keys():
        raise ValueError(f"{nome}: zonas não correspondem à planta {letras}")
    mod = dict(grade=grade, altura_parede=4, soleira="sprites/"+ficha["soleira"],
               moldura_unica=True, faixas={k:z["faixa"] for k,z in zonas.items()})
    for destino, canal in CANAIS.items():
        mod[destino] = {k:"sprites/"+z[canal] for k,z in zonas.items()}
    return mod


def iluminar(p):
    fontes = {}
    for letra, zona in FAMILIAS[p["id"]]["zonas"].items():
        if "luz" not in zona:
            continue
        luz = zona["luz"]
        nome = luz["ancora"]
        alvo = next(m for m in p["moveis"] if m["id"] == nome)
        if p["modular"]["grade"][alvo["y"]][alvo["x"]] != letra or nome in fontes:
            raise ValueError(f"Luz fora da zona ou duplicada: {nome}")
        fontes[nome] = luz
    return fontes
