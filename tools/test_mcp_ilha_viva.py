"""Smoke real do protocolo MCP via SDK oficial, sem rede no servidor.
python tools/test_mcp_ilha_viva.py [--captura]
"""
import asyncio
import json
import sys
from pathlib import Path
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

ROOT = Path(__file__).resolve().parents[1]

def dado(r):
    if r.isError:
        raise AssertionError(str(r.content))
    return json.loads(r.content[0].text)

def imagem(r):
    assert not r.isError, r.content
    assert any(c.type == "image" and c.mimeType == "image/png" and len(c.data) > 100 for c in r.content), "PNG não retornado"

async def main():
    p = StdioServerParameters(command=sys.executable, args=[str(ROOT / "tools/mcp_ilha_viva.py")],
                              cwd=str(ROOT), env={"GODOT": __import__("os").environ.get("GODOT", "")})
    async with stdio_client(p) as (read, write):
        async with ClientSession(read, write) as s:
            await s.initialize()
            nomes = {t.name for t in (await s.list_tools()).tools}
            assert nomes == {"resumo_projeto","buscar_referencias","medir_sprite","comparar_sprites",
                             "ver_evidencia","auditar","testar_godot","capturar_cena"}, nomes
            d = dado(await s.call_tool("resumo_projeto", {}))
            assert d["mapa"]["w"] >= 16 and d["reserva"] == 0 and all(x["restante"] is None for x in d["lotes"].values())
            r = dado(await s.call_tool("buscar_referencias", {"tema": "arquitetura", "limite": 3}))
            assert 1 <= len(r["resultados"]) <= 3
            r = dado(await s.call_tool("buscar_referencias", {"tema": "A01"}))
            assert r["resultados"][0]["id"] == "A01"
            m = dado(await s.call_tool("medir_sprite", {"ativo": "sprites/interior_casa_d"}))
            assert m["canvas"] == [256,192] and m["hash_ok"] and m["cores_opacas"] > 0
            imagem(await s.call_tool("comparar_sprites", {"ativos": ["sprites/interior_casa_d", "sprites/casa_d"], "zoom": 2}))
            for nome, args in (
                ("medir_sprite", {"ativo": "../../.env"}),
                ("ver_evidencia", {"caminho": "Obsidian/evidencias/../../.env"}),
                ("auditar", {"gate": "arbitrario"}),
                ("testar_godot", {"teste": "arbitrario"}),
                ("capturar_cena", {"x": -1, "y": 0}),
                ("comparar_sprites", {"ativos": ["sprites/casa_d"], "zoom": 4}),
            ):
                r = await s.call_tool(nome, args)
                assert r.isError, (nome, args, r)
            a = dado(await s.call_tool("auditar", {"gate": "plantas"}))
            assert a["ok"], a
            if "--captura" in sys.argv:
                imagem(await s.call_tool("capturar_cena", {"x": 8, "y": 14, "zoom": 2, "hora": 10}))
                for teste in ("sala_modular", "conservacao", "qualidade"):
                    t = dado(await s.call_tool("testar_godot", {"teste": teste}))
                    assert t["ok"], t
                print("MCP_GODOT_CAPTURA_OK")
    print("MCP_ILHA_VIVA_OK: handshake, 8 ferramentas, catalogo, medidas, imagens, gate e recusas")

if __name__ == "__main__":
    asyncio.run(main())
