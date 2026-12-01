import os,json,hashlib
from pathlib import Path
from playwright.sync_api import sync_playwright
ROOT=Path(__file__).resolve().parents[1]; HTML=ROOT/"Ilha_Viva_Campo_Continental_18.html"
E=ROOT/"qa"/"evidence18";E.mkdir(exist_ok=True,parents=True)
origin="http://ilha-viva.test"
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"))
    c=b.new_context(viewport={"width":844,"height":390},has_touch=True,is_mobile=True,offline=True)
    c.route(origin+"/**",lambda r:r.fulfill(path=HTML,content_type="text/html; charset=utf-8") if r.request.is_navigation_request() and r.request.url==origin+"/18" else r.abort())
    page=c.new_page();errors=[];page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto(origin+"/18");page.wait_for_function("window.Continental && Continental.heroDiagnostics().ready===Continental.heroDiagnostics().total && lvImage.naturalWidth && fwImage.naturalWidth")
    result=page.evaluate("""()=>{
        const prior=heroDiagnostics.missing;
        for(const kind of ['walk','run','idle'])for(const dir of ['up','down','left','right']){
            player.dir=dir;isMoving=kind!=='idle';isRunning=kind==='run';
            for(let i=0;i<HERO.atlas[kind][dir].length;i++){gait=i;drawHero()}
        }
        if(heroDiagnostics.missing!==prior)throw Error('quadros ausentes');
        const fake={x:682,y:510},fox={x:662,y:510},t=faunaFlee(fake,fox,[],85);
        if(t.path.length<2||Math.hypot(t.path.at(-1).x-fox.x,t.path.at(-1).y-fox.y)<=20)throw Error('fuga sem distanciamento');
        let f=structuredClone(farm);for(let i=0;i<120;i++){f=liveStep(f);pxValidate(f);fwValidate(f);aqValidate(f.aquatic,f.world.day)}
        const save=encodeFarmSave(f,player);if(!decodeFarmSave(save).farm)throw Error('save');
        isMoving=false;isRunning=false;
        return {frames:Continental.heroDiagnostics(),days:120,escapeDistance:Math.hypot(t.path.at(-1).x-fox.x,t.path.at(-1).y-fox.y)}
    }""")
    page.locator("#next").tap();page.wait_for_timeout(4100)
    assert not errors,errors
    page.screenshot(path=E/"landscape.png")
    page.set_viewport_size({"width":390,"height":844});page.wait_for_timeout(150);assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    page.screenshot(path=E/"portrait.png")
    (E/"qa18.json").write_text(json.dumps(dict(result,sha256=hashlib.sha256(HTML.read_bytes()).hexdigest(),browser=b.version),indent=2))
    b.close()
