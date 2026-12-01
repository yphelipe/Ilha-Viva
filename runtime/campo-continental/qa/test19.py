"""Browser regression for asset continuity, traversable buildings and wildlife."""
import hashlib
import json
import os
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
VERSION = os.environ.get("CAMPO_TEST_BUILD", "19")
HTML = ROOT / f"Ilha_Viva_Campo_Continental_{VERSION}.html"
OUT = Path(os.environ.get("CAMPO_TEST_EVIDENCE", ROOT / "qa" / "evidence19"))
ORIGIN = "http://ilha-viva.test/"
OUT.mkdir(parents=True, exist_ok=True)

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"))
    context = browser.new_context(viewport={"width":844,"height":390},
                                  has_touch=True,is_mobile=True,offline=True)
    context.route(ORIGIN, lambda route: route.fulfill(path=HTML, content_type="text/html; charset=utf-8"))
    page = context.new_page()
    errors, requests = [], []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.on("request", lambda r: requests.append(r.url) if r.url != ORIGIN else None)
    page.goto(ORIGIN)
    page.wait_for_function("window.Continental && scenery.naturalWidth && Continental.heroDiagnostics().ready===127")
    assert page.evaluate("""() => {
        const before=scenery.naturalWidth;
        document.getElementById('visual').click();
        draw();
        return before>0 && scenery.naturalWidth>0;
    }"""), "a troca de atlas deixou cenário sem imagem no primeiro quadro"
    assert page.evaluate("""() => {
        step();
        const start=lvMotion.start;
        const day=farm.world.day;
        document.getElementById('next').click();
        return lvMotion.start===start&&farm.world.day===day;
    }"""), "um segundo dia interrompeu uma rota ainda em exibição"

    page.wait_for_function("!document.getElementById('next').disabled")
    page.evaluate("if(!newArt)document.getElementById('visual').click()")
    start_x = page.evaluate("player.x")
    page.keyboard.down("ArrowLeft")
    page.wait_for_timeout(160)
    page.keyboard.up("ArrowLeft")
    assert page.evaluate("player.x") < start_x
    page.locator("#zoom").tap()
    assert page.locator("#zoom").get_attribute("aria-pressed") == "true"
    page.locator("#zoom").tap()
    controller = context.new_cdp_session(page)
    stick = page.locator("#stick").bounding_box()
    x = round(stick["x"] + stick["width"] * .78)
    y = round(stick["y"] + stick["height"] * .50)
    before_touch = page.evaluate("player.x")
    controller.send("Input.dispatchTouchEvent", {"type":"touchStart", "touchPoints":[{"x":x,"y":y}]})
    page.wait_for_timeout(250)
    controller.send("Input.dispatchTouchEvent", {"type":"touchEnd", "touchPoints":[]})
    assert page.evaluate("player.x") > before_touch
    controller.send("Performance.enable")

    stats = page.evaluate("""() => {
        const assert=(ok,msg)=>{if(!ok)throw Error(msg)};
        const checks=[];
        const count=(label,run)=>{run();checks.push(label)};
        let frames=0;
        count('Limites, alfa e pivôs dos atlas',()=>{
            const canvas=document.createElement('canvas'),g=canvas.getContext('2d',{willReadFrequently:true});
            const ok=(im,r)=>{
                const [x,y,w,h]=r;
                assert(x>=0&&y>=0&&w>0&&h>0&&x+w<=im.naturalWidth&&y+h<=im.naturalHeight,
                    'Limites do quadro '+JSON.stringify(r));
                canvas.width=w;canvas.height=h;g.drawImage(im,...r,0,0,w,h);
                const alpha=g.getImageData(0,0,w,h).data;
                assert(alpha.some((v,i)=>i%4===3&&v>0),'Quadro vazio '+JSON.stringify(r));
                frames++;
            };
            for(const [image,atlas] of [[sceneImages[0],NEW_REGIONS],[sceneImages[1],REGIONS],
                [lvImage,LV_ATLAS],[fwImage,FW_ATLAS],[pxImage,PX_ATLAS],[rpImage,RP_ATLAS],
                [phenoImage,PHENO_ATLAS],[dcImage,DC_ATLAS]]){
                for(const value of Object.values(atlas)){
                    for(const r of Array.isArray(value[0])?value:[value])ok(image,r);
                }
            }
            for(const set of Object.values(HERO.atlas))for(const seq of Object.values(set)){
                for(const f of seq){
                    assert(f.ax>=0&&f.ax<=f.w&&f.ay>=0&&f.ay<=f.h,'Pivô inválido '+f.id);
                    ok(heroImage(f.id),[0,0,f.w,f.h]);
                }
            }
        });

        const original=encodeFarmSave(farm,player);
        const walk=(x,y)=>{
            for(let i=0;i<75&&Math.hypot(x-player.x,y-player.y)>1;i++){
                const dx=x-player.x,dy=y-player.y,len=Math.hypot(dx,dy);
                move(dx/len,dy/len,Math.min(.035,len/82));
            }
        };
        const put=(x,y)=>{
            assert(!blocked(x,y),'Ponto de teste obstruído '+[x,y]);
            player={x,y,dir:'up'};activeRoom=fieldRoomAt(x,y);follow();updateLocation();draw();
        };
        count('Quatro interiores atravessáveis, limiar, paredes e save',()=>{
            for(const b of FIELD_BUILDINGS){
                const u=(b.door[0]+b.door[1])/2, outside=fieldLocal(b,u,-.12),inside=fieldLocal(b,u,.27);
                put(...outside);
                assert(activeRoom===null,'Exterior '+b.id);
                walk(...inside);
                assert(activeRoom===b&&Math.hypot(player.x-inside[0],player.y-inside[1])<1.1,'Entrada '+b.id+' '+JSON.stringify({player,inside,objects:SCENES.filter(o=>Math.hypot(o.x-inside[0],o.y-inside[1])<40).map(o=>o.name+o.x+','+o.y)}));
                let roofCount=0;
                const render=fieldPaintOutbuilding;
                fieldPaintOutbuilding=(...args)=>{if(args[1]===b)roofCount++;return render(...args)};
                draw();
                fieldPaintOutbuilding=render;
                assert(roofCount===0,'Cobertura não ocultada '+b.id);
                const insideSave=encodeFarmSave(farm,player);
                restore(insideSave);
                assert(Continental.interior()===b.id,'Recarga '+b.id);
                const [x,y]=fieldLocal(b,u,0);
                assert(fieldRoomAt(x,y,b)===b&&fieldRoomAt(x,y,null)===null,'Histerese '+b.id);
                walk(...outside);
                assert(!activeRoom,'Saída '+b.id);
                const rear=fieldLocal(b,.52,1.19),behind=fieldLocal(b,.52,.85);
                put(...rear);walk(...behind);
                assert(!activeRoom,'Entrada pela parede '+b.id);
                assert(b.objects.every(o=>blocked(o.x,o.y-1)),'Móveis sem colisão '+b.id);
            }
            restore(original);
        });
        count('Acessos do caminho principal e ponte',()=>{
            const corridor=[[747,387],[1041,458],[914,452],[914,452]];
            for(const [i,b] of FIELD_BUILDINGS.entries()){
                const [x,y]=corridor[i], [ex,ey]=fieldLocal(b,(b.door[0]+b.door[1])/2,.18);
                assert(lvPath({x,y},{x:ex,y:ey}), 'Entrada desconectada '+b.id);
            }
            assert(lvClear({x:bridgeLeft,y:bridgeY},{x:bridgeRight,y:bridgeY}),'Ponte desconectada');
        });
        count('Geometria invariável ao alternar arte',()=>{
            const footprint=FIELD_BUILDINGS.flatMap(b=>b.corners.map(([x,y])=>blocked(x,y)));
            const old=scenery;
            document.getElementById('visual').click();
            assert(scenery!==old&&scenery.naturalWidth&&FIELD_BUILDINGS.flatMap(b=>
                b.corners.map(([x,y])=>blocked(x,y))).join()===footprint.join(),'Troca alterou colisão ou atlas');
            document.getElementById('visual').click();
        });
        count('Migração de um save posicionado no novo depósito',()=>{
            const legacy=JSON.parse(original);
            delete legacy.layout;
            const [x,y]=fieldLocal(FIELD_BUILDINGS[3],.5,.42);
            legacy.player={x,y,dir:'down'};
            restore(JSON.stringify(legacy));
            assert(!activeRoom&&!blocked(player.x,player.y),'Posição antiga não corrigida');
            assert(farm.world.day===legacy.farm.world.day,'Mudança de dia na migração');
            restore(original);
        });
        count('Percepção local, barreira, perseguição e fuga',()=>{
            const fox={x:662,y:510,alive:true},rabbit={x:682,y:510,kind:'rabbit'};
            assert(faunaPerceives(rabbit,fox,65)&&!faunaPerceives(rabbit,fox,15),'Alcance de visão');
            const b=FIELD_BUILDINGS[3],outer=fieldLocal(b,.52,1.15),inner=fieldLocal(b,.52,.80);
            assert(!faunaPerceives({x:outer[0],y:outer[1]},{x:inner[0],y:inner[1]},70),'Visão pela parede');
            assert(faunaAlert(rabbit,fox,1)&&faunaAlert(rabbit,{x:607,y:510},2),'Histerese do alerta');
            assert(!faunaAlert(rabbit,{x:607,y:510},4),'Alerta não expirou');
            const chase=faunaChase(fox,rabbit);
            assert(chase.preyPath.length>1&&chase.foxPath.length>1,'Perseguição sem movimento');
            const fleeing=faunaFlee(rabbit,fox,[],70).path.at(-1);
            assert(Math.hypot(fleeing.x-fox.x,fleeing.y-fox.y)>30,'Fuga sem distância');
        });
        count('Raposa saciada descansa e galinhas reagem a risco alcançável',()=>{
            const base=structuredClone(farm),fox=base.predation.fox;
            const food=fox.reserve.C;
            fox.reserve.C=Math.max(food,FAUNA.fox.need*6);
            base.predation.opening.C+=fox.reserve.C-food;
            const result=liveStep(base);
            assert(result.predation.fox.action==='rest'&&result.predation.ledger.attempts===base.predation.ledger.attempts,
                'Raposa saciada iniciou caça');
            const domestic=structuredClone(farm);
            const hen=domestic.livestock.animals[0];
            Object.assign(domestic.predation.fox,{x:hen.x-12,y:hen.y});
            const next=lvStep(stepFarm(domestic));
            const route=next.livestock.animals[0].route[0];
            assert(route.action==='walk'&&route.path.length>1,'Galinha não reagiu');
            pxValidate(result);
        });
        count('Trânsito contínuo entre fases e nascimento/morte visuais',()=>{
            const a={id:7,kind:'rabbit',x:720,y:510,face:1,action:'walk',
                route:[{path:[{x:682,y:510},{x:720,y:510}],action:'walk',face:1}]};
            assert(motionRoute(a,0).x===682&&motionRoute(a,2).x>682&&motionRoute(a,4).x===720,'Trajetória descontínua');
            const vanished={...a,id:8},born={...a,id:9};
            lvMotion={prior:[a,vanished],start:performance.now(),finished:false};
            assert(motionFauna([a,born],k=>k==='rabbit',0).map(o=>o.id).join()==='7,8','Evento não sincronizado');
            assert(motionFauna([a,born],k=>k==='rabbit',4).map(o=>o.id).join()==='7,9','Evento não finalizou');
            lvMotion=null;
        });
        count('Sem quadro perdido ao caminhar, animar, trocar direção e zoom',()=>{
            const before=Continental.heroDiagnostics();
            for(const state of ['walk','run','idle','hoe','water','harvest','plant'])for(const dir of ['up','down','left','right']){
                if(!HERO.atlas[state])continue;
                player.dir=dir;isMoving=state!=='idle';isRunning=state==='run';
                const seq=HERO.atlas[state][dir];
                for(let i=0;i<seq.length;i++){
                    gait=i;work=['walk','run','idle'].includes(state)?null:{kind:state,elapsed:i,duration:seq.length};
                    draw();
                }
            }
            work=null;isMoving=false;isRunning=false;
            element('zoom').click();draw();element('zoom').click();draw();
            const after=Continental.heroDiagnostics();
            assert(after.requested-before.requested===after.drawn-before.drawn&&after.missing===0,'Quadro HERO perdido');
            assert(Continental.spriteDiagnostics().missing===0,'Quadro de atlas perdido');
        });
        let natural=structuredClone(farm), repeat=structuredClone(farm), annual=[],maxC=0,maxN=0;
        const start=performance.now();
        for(let i=0;i<730;i++){
            natural=liveStep(natural);pxValidate(natural);fwValidate(natural);aqValidate(natural.aquatic,natural.world.day);
            const report=us_farm.farmReport(natural);
            maxC=Math.max(maxC,Math.abs(report.residualC));
            maxN=Math.max(maxN,Math.abs(report.residualN));
            if(i<90){
                repeat=liveStep(repeat);
                assert(JSON.stringify(natural)===JSON.stringify(repeat),'Replay divergente no dia '+i);
            }
            if((i+1)%365===0){
                const {alive,fox,births,ledger}=pxReport(natural);
                annual.push({days:i+1,alive,foxAlive:fox.alive,foxCause:fox.cause,births,kills:ledger.kills,escapes:ledger.escapes});
            }
        }
        assert(maxC<1e-7&&maxN<1e-7,'Balanço de massa');
        checks.push('730 dias com 90 repetidos e balanço C/N');
        const averageMs=(performance.now()-start)/730;
        const b=FIELD_BUILDINGS[0],[x,y]=fieldLocal(b,.55,.35);
        put(x,y);
        return {checks,frames,annual,maxC,maxN,averageMs,
            sprites:Continental.spriteDiagnostics(),hero:Continental.heroDiagnostics()};
    }""")
    page.evaluate("window.scrollTo(0,0)")
    page.screenshot(path=OUT / "interior-landscape.png")
    page.set_viewport_size({"width":390,"height":844})
    page.wait_for_timeout(180)
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    page.screenshot(path=OUT / "interior-portrait.png")
    page.evaluate("""() => {
        const [x,y]=fieldLocal(FIELD_BUILDINGS[0],.52,-.30);
        player={x,y,dir:'up'};activeRoom=null;follow();updateLocation();draw();
    }""")
    page.screenshot(path=OUT / "exterior-portrait.png")
    assert not errors and not requests, (errors, requests)
    metrics = {m["name"]:m["value"] for m in controller.send("Performance.getMetrics")["metrics"]}
    stats["jsHeapBytes"] = metrics["JSHeapUsedSize"]
    stats["browserChecks"] = ["troca de atlas", "proteção contra sobreposição de ticks", "teclado",
                              "analógico por toque real emulado", "zoom", "retrato e paisagem",
                              "sem erros JS ou requisições externas"]
    stats.update(browser=browser.version,bytes=HTML.stat().st_size,
                 sha256=hashlib.sha256(HTML.read_bytes()).hexdigest(),errors=errors,requests=requests)
    (OUT / "qa19.json").write_text(json.dumps(stats, indent=2, ensure_ascii=False))
    print(json.dumps(stats, ensure_ascii=False))
