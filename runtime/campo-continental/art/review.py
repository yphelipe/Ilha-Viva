"""Offline contact sheet and three authored prototype shoreline props."""
import base64,hashlib,html,json
from pathlib import Path
from PIL import Image,ImageDraw
P=Path(__file__).resolve().parent; A=P.parent/"assets/runtime"; D=P/"candidates"; D.mkdir(exist_ok=True)
palette={"dark":"#394b36","leaf":"#65794a","light":"#9aa56b","stem":"#8a8551","seed":"#795637"}
def make(name,draw,pivot):
    im=Image.new("RGBA",(24,28));d=ImageDraw.Draw(im);draw(d)
    assert im.getpixel((0,0))[3]==0 and im.getbbox()
    assert set(im.getchannel("A").getdata())<={0,255}
    path=D/(name+".png");im.save(path)
    return {"file":path.name,"name":name,"pivot":pivot,"sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"status":"candidate","size":[24,28]}
def cattail(d):
    for x,y,h in [(8,25,19),(13,25,23),(17,25,16)]:
        d.line((x,y,x-1,y-h),fill=palette["dark"],width=2)
        d.line((x,y-1,x,y-h+1),fill=palette["stem"])
        d.rectangle((x-2,y-h-1,x+1,y-h+4),fill=palette["seed"])
        d.line((x-2,y-h,x-2,y-h+2),fill="#ab8454")
    for x,tip in [(9,(3,11)),(11,(6,7)),(14,(21,9)),(16,(23,14))]:
        d.polygon([(x,26),(x-2,18),tip,(x+2,20),(x+2,26)],fill=palette["dark"])
        d.line((x,24,tip[0],tip[1]),fill=palette["leaf"])
def sedge(d):
    for x,y in [(1,14),(4,8),(8,3),(12,5),(16,2),(20,10),(23,15)]:
        d.polygon([(11,25),(9,21),(x,y),(min(x+1,23),y+5),(14,22),(15,25)],fill=palette["dark"])
        d.line((12,23,x,y),fill=palette["leaf"])
        d.line((12,21,x,y+4),fill=palette["light"])
    d.rectangle((8,25,15,26),fill=palette["stem"])
def bobber(d):
    d.line((12,3,12,10),fill="#484e40");d.rectangle((11,6,13,9),fill="#d7c8a0")
    d.ellipse((8,9,16,17),fill="#4d4537");d.ellipse((9,10,15,16),fill="#e9dec2")
    d.rectangle((9,10,15,12),fill="#b04e38");d.point((11,10),fill="#e69066")
    d.arc((3,13,21,23),10,170,fill="#71949b");d.arc((5,15,19,25),12,168,fill="#496f77")
cand=[make("taboa",cattail,[12,26]),make("junco",sedge,[12,26]),make("boia_pesca",bobber,[12,17])]
(D/"manifest.json").write_text(json.dumps(cand,indent=2),encoding="utf-8")
def uri(path):return "data:image/png;base64,"+base64.b64encode(path.read_bytes()).decode()
manifest=json.loads((A/"manifest.json").read_text());cards=[]
for e in manifest:
    f=A/e["file"]
    assert hashlib.sha256(f.read_bytes()).hexdigest()==e["sha256"],e["file"]
    with Image.open(f) as im:assert list(im.size)==[e["width"],e["height"]]
    cards.append(f'<figure><img src="{uri(f)}"><figcaption>{html.escape(f.name)} · {e["width"]}×{e["height"]}</figcaption></figure>')
cs=[f'<figure><img src="{uri(D/e["file"])}"><figcaption>{e["name"]} · candidato</figcaption></figure>' for e in cand]
style="body{font:15px system-ui;background:#e5e6d8;color:#293e32;padding:15px}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(120px,1fr));gap:10px}figure{margin:0;padding:9px;background:#b0b7a5;text-align:center;border-radius:6px}img{width:100%;height:112px;object-fit:contain;image-rendering:pixelated}figcaption{font-size:12px}"
(P/"Art_Review.html").write_text('<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Oficina Ilha Viva</title><style>'+style+'</style><h1>Oficina de arte</h1><p>Candidatos, não integrados. Comparar escala, silhueta e perspectiva antes de aprovação.</p><section>'+''.join(cs)+'</section><h2>Inventário do runtime (135 PNGs)</h2><section>'+''.join(cards)+'</section>',encoding="utf-8")
print("PNG auditados:",len(manifest),"candidatos:",len(cand))
