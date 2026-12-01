"""Regression for facade depth and route continuity in mobile Chromium."""
import json
import os
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
BUILD = os.getenv("CAMPO_TEST_BUILD", "20")
OUT = ROOT / "qa/evidence20"
HTML = ROOT / f"Ilha_Viva_Campo_Continental_{BUILD}.html"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH"))
    context = browser.new_context(viewport={"width":844,"height":390}, has_touch=True,
                                  is_mobile=True, offline=True)
    url = "http://ilha-viva.test/"
    context.route(url, lambda route: route.fulfill(path=HTML,content_type="text/html"))
    page = context.new_page()
    errors, requests = [], []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.on("request", lambda r: requests.append(r.url) if r.url != url else None)
    page.goto(url)
    page.wait_for_function("window.Continental && scenery.naturalWidth && Continental.heroDiagnostics().ready===127")
    assert page.evaluate("""() => {
        player={x:719,y:353,dir:'right'};activeRoom=null;follow();
        const events=[];
        const sprite=worldSprite, hero=drawHero;
        try {
            drawHero=(...args)=>{events.push('hero');return hero(...args)};
            worldSprite=(g,image,r,x,y,...size)=>{
                const [ax,ay,aw,ah]=NEW_REGIONS.casa;
                if(image===sceneImages[0]&&r[0]>=ax&&r[0]<ax+aw&&r[1]===ay&&r[3]===ah&&
                    x<=player.x-camera.x&&x+size[0]>player.x-camera.x) events.push('wall');
                return sprite(g,image,r,x,y,...size);
            };
            draw();
        } finally {worldSprite=sprite;drawHero=hero}
        return events.join()==='wall,hero';
    }"""), "A fachada ocultou o protagonista à frente da parede."

    result = page.evaluate("""() => {
        const assert=(condition,message)=>{if(!condition)throw Error(message)};
        const old=Continental.heroDiagnostics();
        const initial=encodeFarmSave(farm,player);
        step();
        const start=lvMotion.start,day=farm.world.day;
        for(let i=0;i<8;i++){
            element('zoom').click();
            assert(lvMotion.start===start&&farm.world.day===day,'zoom reiniciou rota');
        }
        const sample=[{x:0,y:0},{x:0,y:0},{x:4,y:0},{x:4,y:0},{x:4,y:12}];
        assert(lvInterpolate(sample,0).x===0 && lvInterpolate(sample,.5).y===4 &&
            lvInterpolate(sample,1).y===12,'interpolação com pontos repetidos');
        const fox={x:720,y:510,sighting:{x:745,y:510,day:10}};
        assert(faunaSighting(fox,12)?.x===745&&!faunaSighting(fox,13),'memória sem expiração');
        fox.x=744;
        assert(!faunaSighting(fox,11),'memória ao chegar na posição observada');
        restore(initial);
        farm.predation.fox.sighting={x:719,y:353,day:farm.world.day};
        const migrated=decodeFarmSave(encodeFarmSave(farm,player));
        assert(migrated.farm.predation.fox.sighting.x===719,'memória não persistiu');
        const b=FIELD_BUILDINGS[0];
        assert(fieldFacadeDepth(b,719)<353&&fieldFacadeDepth(b,788)>353,'profundidade local');
        const after=Continental.heroDiagnostics();
        assert(after.drawn-old.drawn===after.requested-old.requested&&after.missing===0,'quadros perdidos');
        return {hero:after,sprites:Continental.spriteDiagnostics(),day};
    }""")
    OUT.mkdir(parents=True, exist_ok=True)
    page.screenshot(path=OUT / "fachada-paisagem.png")
    page.set_viewport_size({"width":390,"height":844})
    page.wait_for_timeout(200)
    page.screenshot(path=OUT / "fachada-retrato.png")
    assert not errors and not requests, (errors, requests)
    result.update(browser=browser.version, errors=errors, requests=requests)
    (OUT / "qa20.json").write_text(json.dumps(result,indent=2))
    print(result)
