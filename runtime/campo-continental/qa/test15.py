"""Validate the offline Campo 15 build in desktop Chromium mobile emulation."""
import hashlib
import json
import os
from pathlib import Path
from time import perf_counter

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
HTML = ROOT / "Ilha_Viva_Campo_Continental_15.html"
EVIDENCE = Path(os.environ.get("CAMPO_EVIDENCE", ROOT / "qa" / "evidence15"))
EVIDENCE.mkdir(parents=True, exist_ok=True)

with sync_playwright() as playwright:
    executable = os.environ.get("CHROMIUM_PATH")
    browser = playwright.chromium.launch(executable_path=executable)
    context = browser.new_context(
        viewport={"width":844, "height":390}, has_touch=True, is_mobile=True, offline=True
    )
    origin = "http://ilha-viva.test"
    context.route(origin + "/**", lambda route: route.fulfill(
        path=ROOT / ("Ilha_Viva_Campo_Continental_" + route.request.url[-2:] + ".html"),
        content_type="text/html; charset=utf-8"
    ) if route.request.is_navigation_request() and route.request.url in {origin+"/14",origin+"/15"}
      else route.abort())
    page = context.new_page()
    errors, requests = [], []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on("request", lambda req: requests.append(req.url) if req.url.startswith(("http:", "https:")) and req.url != origin+"/15" else None)
    page.goto(origin+"/15")
    page.wait_for_function("window.Continental && pxImage.naturalWidth && lvImage.naturalWidth")
    day = page.evaluate("farm.world.day")
    page.locator("#next").tap()
    assert page.evaluate("farm.world.day") == day + 1
    page.locator("summary").tap()
    page.locator("#save").tap()
    page.locator("#next").tap()
    page.locator("#load").tap()
    assert page.evaluate("farm.world.day") == day + 1

    legacy = context.new_page()
    legacy.goto(origin+"/14")
    legacy.wait_for_function("window.Continental")
    old_save = legacy.evaluate("encodeFarmSave(farm,player)")
    migrated = page.evaluate("""save => {
        const {farm:f,player:p}=decodeFarmSave(save);
        return f.predation.schema===2 && pxReport(f).alive===2 &&
            encodeFarmSave(f,p)===encodeFarmSave(decodeFarmSave(encodeFarmSave(f,p)).farm,p);
    }""", old_save)
    assert migrated
    old_kill = legacy.evaluate("""() => {
        let f=farm;
        for(let i=0;i<45;i++){
            f=liveStep(f);
            if(f.predation.ledger.kills)return encodeFarmSave(f,player);
        }
        throw Error('O cenário CP22 perdeu a predação');
    }""")
    assert page.evaluate("""save => {
        const {farm:f}=decodeFarmSave(save);
        const report=pxReport(f);
        return report.ledger.kills>0 && report.alive===2-report.ledger.kills &&
            f.predation.carcasses.length>0 && pxValidate(liveStep(f));
    }""", old_kill)
    legacy.close()
    page.locator("summary").tap()
    initial_x = page.evaluate("player.x")
    page.keyboard.down("ArrowLeft")
    page.wait_for_timeout(220)
    page.keyboard.up("ArrowLeft")
    assert page.evaluate("player.x") < initial_x
    page.locator("#zoom").tap()
    assert page.locator("#zoom").get_attribute("aria-pressed") == "true"
    page.locator("#zoom").tap()

    cdp = context.new_cdp_session(page)
    cdp.send("Performance.enable")
    def metrics():
        return {entry["name"]: entry["value"] for entry in cdp.send("Performance.getMetrics")["metrics"]}
    before = metrics()
    tick_ms = page.evaluate("""() => {
        let f=farm;
        const start=performance.now();
        for(let i=0;i<30;i++) f=liveStep(f);
        return (performance.now()-start)/30;
    }""")
    after = metrics()

    start = perf_counter()
    results = page.evaluate("""() => {
        const expect=(ok,name)=>{if(!ok)throw Error(name); checks.push(name)};
        const checks=[];
        const copy=()=>structuredClone(farm);
        const save=f=>JSON.stringify(decodeFarmSave(encodeFarmSave(f,player)).farm)===JSON.stringify(f);
        const pre=f=>fwStep(rpStep(dcFinish(f,phenologyStep(f,lvStep(stepFarm(dcPrepare(f)))))));
        const advance=(f, options={})=>{
            f=pre(f);
            return pxStep(f,{allowHunt:!options.peace,allowForage:!options.scarce});
        };
        const water=f=>us_world.totals(f.world).water*PX_AREA+f.livestock.water;
        let maxWater=0;
        const validate=(f,before)=>{
            if(before){
                const l=f.world.last.ledger;
                const losses=(l.evap+l.drainage+l.outflow)*PX_AREA;
                const livestock=f.livestock.ledger.evapWater-before.livestock.ledger.evapWater;
                const residual=Math.abs(water(before)+l.precipitation*PX_AREA-water(f)-losses-livestock);
                maxWater=Math.max(maxWater,residual);
                if(!(residual<1e-7))throw Error('balanço de água '+f.world.day+' '+residual);
            }
            pxValidate(f);fwValidate(f);rpValidate(f);dcValidate(f);lvValidate(f.livestock);
            const r=pxReport(f), a=us_farm.farmReport(f);
            const max=Math.max(...[r.residualC,r.residualN,r.berryResidualC,r.berryResidualN,
                a.residualC,a.residualN,...Object.values(lvReport(f.livestock))].map(Math.abs));
            if(!(max<1e-7))throw Error('balanço '+f.world.day+' '+JSON.stringify({max,a,r}));
            for(const route of [f.predation.fox.route,...f.predation.prey.flatMap(a=>a.route.map(r=>r.path))]){
                if(route.slice(1).some((p,i)=>!lvClear(route[i],p)))throw Error('colisão '+f.world.day);
            }
            if(!r.fox.alive&&(r.fox.route.length||r.fox.intakeC||r.fox.C))throw Error('raposa morta ativa');
            return max;
        };
        expect(pxValidate(farm)&&save(farm),'save inicial');
        expect(Object.keys(HERO.images).length===127,'127 sprites do protagonista');
        const invalid=copy();invalid.predation.prey[0].C+=1;
        let rejected=false;try{pxValidate(invalid)}catch{rejected=true}
        expect(rejected,'rejeita estoque adulterado');
        let natural=copy(), repeat=copy(), max=0, deadSave=false, huntSave=false, escape=false, fruit=false;
        for(let i=0;i<730;i++){
            const before=natural;
            natural=liveStep(natural);
            max=Math.max(max,validate(natural,before));
            if(i<90){
                repeat=liveStep(repeat);
                if(JSON.stringify(natural)!==JSON.stringify(repeat))throw Error('determinismo '+i);
            }
            const fox=natural.predation.fox;
            if(!deadSave&&!fox.alive) deadSave=save(natural);
            if(!huntSave&&fox.action==='hunt')huntSave=save(natural);
            escape ||= natural.predation.ledger.escapes>0;
            fruit ||= natural.predation.ledger.berryProducedC>0;
        }
        expect(true,'730 dias de balanço, rotas e 90 dias determinísticos');
        expect(deadSave,'morte da raposa e persistência');
        expect(huntSave&&escape&&natural.predation.flows.meat.C>0&&natural.predation.ledger.carcassDecayC>0,
            'caça, fuga, consumo de carne, decomposição e save');
        expect(fruit,'produção sazonal de frutos preservada');
        let summer=copy();
        summer.predation.fox.C+=summer.predation.fox.reserve.C;
        summer.predation.fox.reserve.C=0;
        let summerBefore=summer;
        for(let i=0;i<6;i++){
            summerBefore=summer;
            const ready=pre(summer);
            ready.world.last.climate={...ready.world.last.climate,month:6,tempC:26,light:.68};
            summer=pxStep(ready,{allowHunt:false});
            validate(summer,summerBefore);
        }
        expect(summer.predation.flows.fruit.C>0&&save(summer),'dieta de frutos em verão controlado');
        let peaceful=copy(), gestation, newborn, grown, old, maxPeace=0;
        for(let i=0;i<365;i++){
            const before=peaceful;
            peaceful=advance(peaceful,{peace:true});
            maxPeace=Math.max(maxPeace,validate(peaceful,before));
            if(!gestation&&peaceful.predation.prey.some(a=>a.pregnancy)) gestation=structuredClone(peaceful);
            if(!newborn&&peaceful.predation.prey.some(a=>a.age===0)) newborn=structuredClone(peaceful);
            grown ||= peaceful.predation.prey.some(a=>a.id>=6 && a.C>.05);
        }
        expect(peaceful.predation.ledger.kills===0,'contrafactual sem caça');
        expect(gestation&&save(gestation),'gestação com reserva materna e save');
        expect(newborn&&save(newborn)&&grown,'nascimento, crescimento e save');
        expect(newborn.predation.prey.filter(a=>a.age===0).every(a=>a.C===FAUNA.kit.C&&a.N===FAUNA.kit.N),
            'estoques de nascimento exatos');
        expect(newborn.predation.prey.some(a=>a.memory&&a.memory.day<=newborn.world.day),
            'memória de forrageio adquirida e persistida');
        old=structuredClone(gestation);
        const female=old.predation.prey.find(a=>a.pregnancy);
        female.age=FAUNA.rabbit.age-1;
        old=advance(old,{peace:true});
        validate(old);
        expect(old.predation.deaths.age>0&&old.predation.interruptions>0&&save(old),
            'morte natural interrompe gestação e transfere estoques');
        let recovery=structuredClone(gestation);
        for(let i=0;i<2;i++) recovery=advance(recovery,{peace:true,scarce:true});
        const survivors=recovery.predation.prey.length;
        const reserves=f=>f.predation.prey.reduce((sum,a)=>sum+a.reserve.C,0);
        const beforeRecovery=reserves(recovery);
        for(let i=0;i<12;i++) recovery=advance(recovery,{peace:true});
        expect(survivors>0&&reserves(recovery)>beforeRecovery&&save(recovery),
            'sobreviventes recuperam reservas após escassez breve');
        let scarce=structuredClone(gestation), scarceMax=0;
        for(let i=0;i<35;i++){
            const before=scarce;
            scarce=advance(scarce,{peace:true,scarce:true});
            scarceMax=Math.max(scarceMax,validate(scarce,before));
        }
        expect(scarce.predation.interruptions>0,'escassez interrompe gestação');
        expect(scarce.predation.prey.length===0&&save(scarce),'extinção por fome com save');
        for(let i=0;i<30;i++) scarce=advance(scarce,{peace:true});
        expect(scarce.predation.prey.length===0,'sem respawn após retorno de alimento');
        window.newbornSample=newborn;
        return {checks,max,maxPeace,scarceMax,maxWater,huntSave,escape,
            natural:pxReport(natural),peaceful:pxReport(peaceful),scarce:pxReport(scarce)};
    }""")
    results["simulation_seconds"] = perf_counter() - start
    results["browser_checks"] = [
        "avanço, save e load por toque", "migração Campo 14 antes e após caça",
        "movimento por teclado e zoom por toque", "largura em retrato", "sem JS errors ou solicitações externas"
    ]
    results["mobile_emulation"] = {
        "mean_tick_ms_30": tick_ms,
        "task_seconds_delta": after["TaskDuration"] - before["TaskDuration"],
        "js_heap_used_bytes_at_end": after["JSHeapUsedSize"],
    }
    page.evaluate("""() => {
        restore(encodeFarmSave(window.newbornSample,player));
        const kit=farm.predation.prey.find(a=>a.age===0);
        camera.x=Math.round(clampField(kit.x-fieldCanvas.width/2,0,MAP_W-fieldCanvas.width));
        camera.y=Math.round(clampField(kit.y-fieldCanvas.height/2,0,MAP_H-fieldCanvas.height));
        schedule();
    }""")
    page.screenshot(path=EVIDENCE / "campo15-paisagem.png")
    page.set_viewport_size({"width":390, "height":844})
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    page.screenshot(path=EVIDENCE / "campo15-retrato.png")
    assert not errors and not requests, (errors, requests)
    results.update(browser=browser.version, bytes=HTML.stat().st_size,
                   sha256=hashlib.sha256(HTML.read_bytes()).hexdigest(), errors=errors, requests=requests)
    (EVIDENCE / "qa15.json").write_text(json.dumps(results, indent=2, ensure_ascii=False))
    print(json.dumps({k:v for k,v in results.items() if k not in {"natural","peaceful","scarce"}}, ensure_ascii=False))
