from pathlib import Path, PurePosixPath
import hashlib, zipfile, tempfile, shutil, subprocess, sys
HERE=Path(__file__).resolve().parent
DEST=HERE.parents[1]/"runtime"/"campo-continental"
ZIP=HERE/"Ilha_Viva_CP22_Base_Leve.zip"
EXPECTED="9894cc33a20a939fb223138932c5b5352a57cb16b6bc959f38b4792fb13ea9ed"
HTML="1f28430d301b323ae4c04c71f726f359636abb1af67b8d777dcde8b160e3f37d"
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
if DEST.exists(): raise SystemExit("Destino existente. Nao sobrescrever; verificar estado antes de continuar.")
if not ZIP.is_file(): raise SystemExit("Enviar "+ZIP.name+" nesta pasta.")
if digest(ZIP)!=EXPECTED: raise SystemExit("SHA-256 incorreto.")
DEST.parent.mkdir(parents=True,exist_ok=True)
stage=Path(tempfile.mkdtemp(prefix="cp22-leve-",dir=DEST.parent))
try:
    with zipfile.ZipFile(ZIP) as z:
        if len(z.namelist())!=148 or len(set(z.namelist()))!=148 or z.testzip() is not None: raise ValueError("ZIP invalido")
        for name in z.namelist():
            p=PurePosixPath(name)
            if p.is_absolute() or ".." in p.parts or ":" in name or "\\" in name: raise ValueError("Caminho invalido")
            target=stage.joinpath(*p.parts)
            target.parent.mkdir(parents=True,exist_ok=True)
            with target.open("xb") as f: f.write(z.read(name))
    if digest(stage/"Ilha_Viva_Campo_Continental_14.html")!=HTML: raise ValueError("HTML divergente")
    subprocess.run([sys.executable,str(stage/"build.py")],check=True)
    if digest(stage/"Ilha_Viva_Campo_Continental_14.html")!=HTML: raise ValueError("Build divergente")
    stage.rename(DEST)
    print("CP22 base leve importada:",DEST)
finally:
    if stage.exists(): shutil.rmtree(stage)
