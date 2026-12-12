"""MM24: preflight de autenticacao PixelLab. Rede e cobranca sempre simuladas."""
import io
import os
import urllib.error
import urllib.request
from unittest.mock import patch
import pl

class Response:
    status = 200
    def __init__(self, payload): self.payload = payload
    def __enter__(self): return self
    def __exit__(self, *args): return False
    def read(self): return self.payload

checks = 0
def check(cond, msg):
    global checks
    assert cond, msg
    checks += 1

# Todos os casos usam valores sinteticos; nunca examinar/imprimir segredo real.
with patch.dict(os.environ, {"PIXELLAB_HTTP_TOKEN": "fixture-codex-only", "PIXELLAB_API_TOKEN": "fixture-obsoleta"}, clear=True):
    req = pl._request("/balance", method="GET", json_body=True)
    check(req.get_header("Authorization") == "Bearer fixture-codex-only", "segredo Codex")
    check(req.full_url == "https://api.pixellab.ai/v2/balance", "host fixo")
    check("Authorization" not in req.headers, "header nao redirecionavel")
    redir = urllib.request.HTTPRedirectHandler().redirect_request(req, None, 302, "Found", {}, "https://example.invalid/asset")
    check(not redir.has_header("Authorization"), "redirect nao recebe credencial")
    with patch.object(pl.urllib.request, "urlopen", return_value=Response(b'{"subscription":{"generations":918.6}}')) as mock:
        check(pl.balance() == 918.6, "saldo GET simulado")
        check(mock.call_args.args[0].get_header("Authorization") == "Bearer fixture-codex-only", "GET usa segredo")
        check(mock.call_args.args[0].get_method() == "GET", "preflight somente leitura")
    with patch.object(pl.urllib.request, "urlopen", return_value=Response(b"fixture")) as mock:
        check(pl.get_bytes("/characters/test/zip") == b"fixture", "download simulado")
        check(mock.call_args.args[0].get_header("Authorization") == "Bearer fixture-codex-only", "download usa segredo")
    for code in (401, 403):
        err = urllib.error.HTTPError(req.full_url, code, "denied", {}, io.BytesIO(b"fixture-codex-only"))
        with patch.object(pl.urllib.request, "urlopen", side_effect=err) as mock:
            status, body = pl.call("GET", "/balance")
            check(status == code and "fixture-codex-only" not in str(body), "erro de auth sem corpo sensivel")
            check(mock.call_count == 1, "sem retry")
    for payload in (b'{}', b'{"subscription":null}', b'{"subscription":{"generations":true}}',
                    b'{"subscription":{"generations":-1}}', b'{"subscription":{"generations":NaN}}'):
        with patch.object(pl.urllib.request, "urlopen", return_value=Response(payload)):
            try:
                pl.balance()
            except ValueError:
                check(True, "saldo inesperado rejeitado")
            else:
                raise AssertionError("saldo invalido aceito")
for env in ({}, {"PIXELLAB_API_TOKEN": "fixture-obsoleta"}):
    with patch.dict(os.environ, env, clear=True), patch.object(pl.urllib.request, "urlopen") as mock:
        try:
            pl.balance()
        except ValueError:
            check(not mock.called, "sem fallback ou credencial antiga")
        else:
            raise AssertionError("ausencia da chave aceita")
for bad in ("", "invalid token", "x\ny"):
    with patch.dict(os.environ, {"PIXELLAB_HTTP_TOKEN": bad}, clear=True):
        with patch.object(pl.urllib.request, "urlopen") as mock:
            try:
                pl.call("GET", "/balance")
            except ValueError:
                check(not mock.called, "credencial malformada sem rede")
            else:
                raise AssertionError("credencial invalida aceita")
for bad in ("https://example.invalid", "//example.invalid"):
    try:
        pl._request(bad)
    except ValueError:
        check(True, "endpoint invalido recusado")
    else:
        raise AssertionError("endpoint invalido aceito")
print("PIXELLAB_AUTH_OK", checks)
