from pathlib import Path
import base64,re,hashlib,json
P=Path(__file__).resolve().parent
S=P/'src'; A=P/'assets/runtime'
s=(S/'index.template.html').read_text(encoding='utf-8')
s=re.sub(r'@@SOURCE:([a-z.]+)@@',lambda m:(S/m[1]).read_text(encoding='utf-8'),s)
s=re.sub(r'@@ASSET:(img_[0-9]+\.png)@@',lambda m:base64.b64encode((A/m[1]).read_bytes()).decode('ascii'),s)
assert '@@SOURCE:' not in s and '@@ASSET:' not in s
out=P/'Ilha_Viva_Campo_Continental_17.html';out.write_text(s,encoding='utf-8')
print(out.name, out.stat().st_size, hashlib.sha256(out.read_bytes()).hexdigest())
