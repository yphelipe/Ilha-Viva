"""Reproduce native M01 assets from the verified offline Campo 20 build.
No live HTML is embedded in Godot. HTML is only a build-time reference exporter.
"""
import base64, hashlib, io, json, os, shutil
from pathlib import Path
from PIL import Image
from playwright.sync_api import sync_playwright

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/"runtime/campo-continental"
HTML=BASE/"Ilha_Viva_Campo_Continental_20.html"
OUT=ROOT/"godot/data"
EXPECTED="a32b1068b5677d76ef4966cf044ed346a569a0fca7aae6d3ba8f6356ae1aa86a"
assert hashlib.sha256(HTML.read_bytes()).hexdigest()==EXPECTED, "Campo 20 baseline divergiu"
OUT.mkdir(exist_ok=True)
assets=BASE/"assets/runtime"
manifest=json.loads((assets/"manifest.json").read_text())
(OUT/"assets").mkdir(exist_ok=True)
hash_to_file={}
for e in manifest:
    src=assets/e["file"]
    raw=src.read_bytes()
    sha=hashlib.sha256(raw).hexdigest()
    assert sha==e["sha256"],src
    with Image.open(src) as im:
        assert im.size==(e["width"],e["height"]),src
    shutil.copy2(src,OUT/"assets"/src.name)
    hash_to_file[sha]="assets/"+src.name
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"))
    context=b.new_context(offline=True,viewport={"width":1000,"height":700})
    context.route("http://ilha-viva.test/**",lambda r:r.fulfill(path=HTML,content_type="text/html; charset=utf-8") if r.request.is_navigation_request() else r.abort())
    page=context.new_page();errors=[];page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto("http://ilha-viva.test/20")
    page.wait_for_function("window.Continental && scenery.naturalWidth && phenoImage.naturalWidth && Object.values(shoreArt).every(i=>i.naturalWidth)")
    result=page.evaluate("""()=>{
        // M04 layout (in memory only): kitchen garden south of the main road in
        // scientific cells 36/37/44, fenced, with its own path. Beds no longer sit on the road.
        const GARDEN={36:[850,505],37:[1010,505],44:[850,598]};
        bedPoint=i=>({x:GARDEN[i][0],y:GARDEN[i][1]});
        farm.garden.plots=Object.keys(GARDEN).map(k=>({index:+k,plantedDay:null,cutDay:null}));
        FIELD_PATHS.splice(4,1,[[905,440],[908,482],[912,520],[915,566]]);
        // Clear trees and rocks from the fenced garden and its gate path.
        for(let i=SCENES.length-1;i>=0;i--){const o=SCENES[i];if(!o.building&&o.name!=='cerca'&&o.x>770&&o.x<1110&&o.y>470&&o.y<700)SCENES.splice(i,1)}
        for(const x of [815,865,965,1015,1065])SCENES.push({name:'cerca',x,y:482,hw:25,depth:4});
        for(const x of [815,865,915,965,1015,1065])SCENES.push({name:'cerca',x,y:652,hw:25,depth:4});
        // Footpaths share the road palette and irregular per-pixel edges so they
        // merge into the road instead of looking like rounded tubes.
        fieldPaintPaths=function(g){
            const layers=[['#928356',0],['#b49d70',2],['#c0ac78',3]];
            for(const [color,inset] of layers){g.fillStyle=color;
                for(const path of FIELD_PATHS)for(let i=0;i<path.length-1;i++){
                    const a=path[i],b=path[i+1],L=Math.hypot(b[0]-a[0],b[1]-a[1]);
                    for(let t=0;t<=L;t+=1){const x=a[0]+(b[0]-a[0])*t/L,y=a[1]+(b[1]-a[1])*t/L;
                        const hw=7+noiseField(Math.round(x),Math.round(y),31)*2.5-inset;if(hw<1||(inset===0&&Math.abs(y-pathY(x))<15))continue;
                        g.fillRect(Math.round(x-hw),Math.round(y-1),Math.round(2*hw),2);}}}
            for(const path of FIELD_PATHS)for(let i=0;i<path.length-1;i++){
                const a=path[i],b=path[i+1],L=Math.hypot(b[0]-a[0],b[1]-a[1]);
                for(let t=0;t<=L;t+=3){const x=a[0]+(b[0]-a[0])*t/L,y=a[1]+(b[1]-a[1])*t/L,v=noiseField(Math.round(x),Math.round(y),33);
                    g.fillStyle=v>.6?'#cfbc8e':'#a9966c';g.fillRect(Math.round(x-5+v*9),Math.round(y),1+Math.floor(v*3),1);}}
        };
        groundObjects.splice(0,groundObjects.length,...[...SCENES].sort((a,b)=>a.y-b.y));
        camera.x=0;camera.y=0;fieldCanvas.width=MAP_W;fieldCanvas.height=MAP_H;
        const sprites=[],rendered=[];
        function canvas(){const c=document.createElement('canvas');c.width=MAP_W;c.height=MAP_H;return c}
        function snap(id,draw,meta){const c=canvas(),g=c.getContext('2d');g.imageSmoothingEnabled=false;draw(g);rendered.push({id,png:c.toDataURL(),...meta})}
        const grounds=[];
        for(let s=0;s<4;s++){
            season=s;paintGround(farm.world,s,farm.aquatic);
            const c=canvas(),q=c.getContext('2d');q.imageSmoothingEnabled=false;q.drawImage(groundLayer,0,0);
            drawNaturalDetail(q);if(s<2)drawPhenology(q);
            for(const d of fieldGroundDetails())d.draw(q);
            grounds.push(c.toDataURL());
        }
        season=0;
        const ground={toDataURL:()=>grounds[0]};
        for(const o of SCENES){
            if(o.building){
                const b=o.building;
                snap(b.id+'_interior',g=>fieldPaintRoom(g,b),{x:b.x,y:b.y,room:b.id,open:true,floor:true});
                for(const [i,m] of b.objects.entries())snap(b.id+'_furniture_'+i,g=>fieldFurniture(g,m),{x:m.x,y:m.y,room:b.id,open:true});
                if(!['casa','celeiro'].includes(b.id)){
                    snap(b.id+'_exterior',g=>fieldPaintOutbuilding(g,b),{x:b.x,y:b.y,room:b.id,open:false});continue
                }
                const r=NEW_REGIONS[b.id],left=o.x-r[2]/2,top=o.y-r[3]+3;
                for(let i=0;i<r[2];i+=3){const w=Math.min(3,r[2]-i),x=left+i+w/2;sprites.push({file:'assets/img_128.png',region:[r[0]+i,r[1],w,r[3]],x,y:fieldFacadeDepth(b,x),left:left+i,top,room:b.id,open:false})}
            }else{
                const r=NEW_REGIONS[o.name==='tree'?'copa'+season+'_'+o.variant:o.name];
                const e={file:'assets/img_128.png',region:r,x:o.x,y:o.y,left:o.x-r[2]/2,top:o.y-r[3]+3};
                if(o.name==='tree')e.tree=o.variant;
                if(o.name==='cerca')e.fence=[o.x,o.y];
                sprites.push(e)
            }
        }
        const animals=[];
        for(const a of motionActors(farm)){
            let r,file;
            if(a.kind==='fox'){r=PX_ATLAS.rest[0];file='assets/img_134.png'}
            else if(['squirrel','cardinal'].includes(a.kind)){r=FW_ATLAS[a.kind+'_rest'][0];file='assets/img_133.png'}
            else{r=LV_ATLAS[a.kind+'_rest_0']||LV_ATLAS[a.kind+'_walk_0'];file='assets/img_130.png'}
            if(r)animals.push({kind:a.kind,id:a.id,file,region:r,x:a.x,y:a.y,left:a.x-r[2]/2,top:a.y-r[3],flip:a.face<0})
        }
        function bank(lo,hi){const l=[],r=[];for(let y=lo;y<=hi;y+=2){l.push([riverX(y)-riverWidth(y)+2,y]);r.push([riverX(y)+riverWidth(y)-2,y])}return l.concat(r.reverse())}
        const canopies={};for(const k in NEW_REGIONS)if(k.startsWith('copa'))canopies[k]=NEW_REGIONS[k];
        const props=[{kind:'comedouro',x:942,y:336},{kind:'bebedouro',x:1104,y:378},{kind:'feno',x:1150,y:352,frame:2}];
        return {ground:ground.toDataURL(),grounds,canopies,props,garden:GARDEN,paths:FIELD_PATHS,livestock_atlas:LV_ATLAS,rendered,hero_atlas:HERO.atlas,hero_images:HERO.images,
            size:[MAP_W,MAP_H],player,buildings:FIELD_BUILDINGS,sprites,animals,
            animal_atlases:{livestock:LV_ATLAS,forest:FW_ATLAS,fox:PX_ATLAS},
            solid:SCENES.filter(o=>!o.building).map(({x,y,hw,depth,name})=>({x,y,hw,depth,name})),
            river_polys:[bank(0,Math.floor(bridgeY-15)),bank(Math.ceil(bridgeY+15),MAP_H)],
            source_farm:farm,
            aquatic_fixture:(()=>{const initial=structuredClone(farm.aquatic);let a=initial;const inputs=[],checkpoints=[];for(let i=1;i<=730;i++){const cl={tempC:12+15*Math.sin(i*2*Math.PI/365),rainMm:i%7===0?28:0,light:.65+.2*Math.cos(i*2*Math.PI/365)};inputs.push(cl);a=aqStep(a,cl,initial.day+i);aqValidate(a);if([1,30,90,365,730].includes(i))checkpoints.push({index:i,state:a});}return {initial,inputs,checkpoints}})()}
    }""")
    assert not errors,errors
    b.close()
def decode(s):
    return base64.b64decode(s.split(",",1)[1])
(OUT/"ground.png").write_bytes(decode(result.pop("ground")))
for i,uri in enumerate(result.pop("grounds")):
    (OUT/f"ground_s{i}.png").write_bytes(decode(uri))
lv_atlas=result.pop("livestock_atlas")
(OUT/"props").mkdir(exist_ok=True)
with Image.open(assets/"img_130.png") as im:
    im=im.convert("RGBA")
    for prop in result["props"]:
        frames=[]
        for i in range(3):
            x,y,w,h=lv_atlas[f"{prop['kind']}_{i}"]
            cell=im.crop((x,y,x+w,y+h));name=f"props/{prop['kind']}_{i}.png";cell.save(OUT/name);frames.append([name,w,h])
        prop["frames"]=frames
for e in result.pop("rendered"):
    with Image.open(io.BytesIO(decode(e.pop("png")))) as im:
        bbox=im.getbbox()
        assert bbox,e["id"]
        name=e.pop("id")+".png"
        im.crop(bbox).save(OUT/name)
        result["sprites"].append(dict(e,file=name,left=bbox[0],top=bbox[1]))
for id,uri in result["hero_images"].items():
    result["hero_images"][id]=hash_to_file[hashlib.sha256(decode(uri)).hexdigest()]
# Extract approved atlas frames to transparent, consistently anchored cells.
# Never overwrite the original PNGs; crop rectangles retain their original pixel scale.
atlas=result.pop("animal_atlases")
clips={}
for kind in sorted({a["kind"] for a in result["animals"]}):
    if kind=="fox":
        source="img_134.png"
        # rest[1] is a distinct tall pose, not a breathing loop. Keep rest stable.
        # Standing idle = first walk frame (four legs on the ground). The lying
        # rest[0] is reserved for deliberate sleep; the curled rest[1] is drawn at a
        # larger scale than the body and stays excluded (scale continuity).
        groups={"idle":[atlas["fox"]["walk"][0]],"walk":atlas["fox"]["walk"],"alert":atlas["fox"]["alert"],"stalk":atlas["fox"]["stalk"],
                "sleep":[atlas["fox"]["rest"][0]],"eat":atlas["fox"]["meat"],"pounce":atlas["fox"]["jump"]}
    elif kind in ("squirrel","cardinal"):
        source="img_133.png"
        groups={"idle":atlas["forest"][kind+"_rest"][:1],"walk":atlas["forest"][kind+"_walk"],"eat":atlas["forest"][kind+"_eat"],"rest":atlas["forest"][kind+"_rest"]}
    else:
        source="img_130.png"
        def group(action):
            prefix=kind+"_"+action+"_"
            return [atlas["livestock"][k] for k in sorted(atlas["livestock"]) if k.startswith(prefix)]
        groups={"idle":(group("rest") or group("walk"))[:1],"walk":group("walk")}
        if group("eat"):groups["eat"]=group("eat")
        if group("rest"):groups["rest"]=group("rest")
    clips[kind]={}
    width=max(r[2] for rs in groups.values() for r in rs)+4
    height=max(r[3] for rs in groups.values() for r in rs)+4
    dest=OUT/"animal_frames"/kind;dest.mkdir(parents=True,exist_ok=True)
    with Image.open(assets/source) as im:
        im=im.convert("RGBA")
        for action,rects in groups.items():
            frames=[]
            for i,(x,y,w,h) in enumerate(rects):
                assert x>=0 and y>=0 and x+w<=im.width and y+h<=im.height,(kind,action)
                crop=im.crop((x,y,x+w,y+h))
                bounds=crop.getchannel("A").getbbox()
                assert bounds,(kind,action,i)
                # Preserve the atlas cell's original floor contact, no per-frame rescale.
                cell=Image.new("RGBA",(width,height))
                cell.paste(crop,((width-w)//2,height-h-2))
                path=dest/f"{action}_{i:02}.png";cell.save(path)
                frames.append(str(path.relative_to(OUT).as_posix()))
            clips[kind][action]={"frames":frames,"anchor":[width/2,height-2]}
result["animal_clips"]=clips
(OUT/"aquatic_fixture.json").write_text(json.dumps(result.pop("aquatic_fixture"),ensure_ascii=False))
print("Animal clips:",len(clips),"species,",sum(len(c["frames"]) for g in clips.values() for c in g.values()),"frames")
# Preserve initial scientific state as reference, not native active simulation.
(OUT/"campo20_initial_state.json").write_text(json.dumps(result.pop("source_farm"),ensure_ascii=False))
assert len(result["buildings"])==4 and result["animals"] and result["hero_images"]
(OUT/"field.json").write_text(json.dumps(result,ensure_ascii=False,indent=2))
print("Native import:",len(manifest),"PNGs,",len(result["hero_images"]),"hero textures,",len(result["sprites"]),"map layers,",len(result["animals"]),"animal anchors")
