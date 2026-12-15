"""Audita inclusive arquivos fora do manifesto. --estrito exige solução do legado."""
from pathlib import Path
import json, hashlib, sys, re, collections
root=Path(__file__).resolve().parents[1]
assets=json.loads((root/'godot/art/MANIFEST.json').read_text())['assets']
ledger={e['id']:e for e in json.loads((root/'ledger/pixellab_ledger.json').read_text())['entries']}
def motivo(k):
    a=assets.get(k,{})
    if not a: return 'sem manifesto'
    p=root/a['file']
    if not p.exists() or hashlib.sha256(p.read_bytes()).hexdigest()!=a['sha256']: return 'arquivo/hash'
    if not a.get('pixellab_job') or a.get('ledger_id') not in ledger: return 'registro'
    if a['status']=='rejeitado' or 'NAO autorizada' in a['note']: return 'restrição visual'
    return 'rastreado'
if __name__=='__main__':
    paths={a['file']:k for k,a in assets.items()}
    audit={}
    for p in (root/'godot').rglob('*'):
        if p.suffix.lower() in ('.png','.svg','.jpg','.webp','.ttf','.otf') and '.godot' not in p.parts:
            path=str(p.relative_to(root))
            k=paths.get(path,'')
            a=assets.get(k,{})
            audit[path]=[motivo(k),a.get('ledger_id'),a.get('pixellab_job')]
        if p.suffix=='.gd' and 'tests' not in p.parts:
            lines=[i for i,l in enumerate(p.read_text().splitlines(),1) if re.search(r'draw_\w+\(|ColorRect.new|StyleBoxFlat.new|\.set_pixel\(|\.fill_rect\(',l)]
            if lines: audit[str(p.relative_to(root))]=['revisar desenho',lines]
    print(collections.Counter(v[0] for v in audit.values()))
    if '--json' in sys.argv: Path(sys.argv[sys.argv.index('--json')+1]).write_text(json.dumps(audit,ensure_ascii=False,indent=1))
    if '--estrito' in sys.argv: assert all(v[0]=='rastreado' for v in audit.values())
    salas=json.loads((root/'godot/data/farm_layout.json').read_text())['salas']
    fontes={m['sprite'] for id in ('teo','oficina','mercearia') for m in salas[id]['moveis']}
    gd=(root/'godot/scripts/world/alas_vila.gd').read_text()
    setores={z for id in ('teo','oficina','mercearia') for z in salas[id]['alas']}
    for nome in re.findall(r'"([^"\n]+)"',gd):
        if nome not in setores|{'teo','oficina','mercearia'}:
            fontes.add('sprites/'+nome)
    for nome in re.findall(r'"(?:sprites/)?([a-zA-Z0-9_]+)"',(root/"godot/scripts/world/fornada_view.gd").read_text()):
        if "sprites/"+nome in assets: fontes.add("sprites/"+nome)
    overlay=(root/"godot/scripts/world/pescadores_view.gd").read_text()
    fontes.update("sprites/"+k for k in re.findall(r'peca\(no,"(\w+)"',overlay))
    for k in sorted(fontes):
        assert motivo(k)=='rastreado',(k,motivo(k))
        assert assets[k]['file']=='godot/art/'+k+'.png'
        print(k,assets[k]['ledger_id'],assets[k]['pixellab_job'])
    print("FONTES_VILA_OK",len(fontes))
