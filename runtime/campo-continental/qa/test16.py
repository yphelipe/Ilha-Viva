"""Chromium offline integration and migration from Campo 15."""
import os,json
from pathlib import Path
from playwright.sync_api import sync_playwright
ROOT=Path(__file__).resolve().parents[1]
origin="http://ilha-viva.test"
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"))
    context=browser.new_context(viewport={"width":390,"height":844},has_touch=True,is_mobile=True,offline=True)
    context.route(origin+"/**",lambda r:r.fulfill(path=ROOT/("Ilha_Viva_Campo_Continental_"+r.request.url[-2:]+".html"),content_type="text/html; charset=utf-8") if r.request.is_navigation_request() and r.request.url in {origin+"/15",origin+"/16"} else r.abort())
    page=context.new_page()
    errors=[]
    page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto(origin+"/16")
    page.wait_for_function("window.Continental && pxImage.naturalWidth && lvImage.naturalWidth")
    assert "Oxigênio" in page.locator("#aquatic-status").inner_text()
    day=page.evaluate("farm.world.day")
    page.locator("#next").tap()
    assert page.evaluate("farm.aquatic.day")==day+1
    old=context.new_page()
    old.goto(origin+"/15")
    old.wait_for_function("window.Continental")
    saved=old.evaluate("encodeFarmSave(farm,player)")
    old.close()
    assert page.evaluate("""s=>{const d=decodeFarmSave(s);return aqValidate(d.farm.aquatic,d.farm.world.day)&&!JSON.parse(s).farm.aquatic}""",saved)
    result=page.evaluate("""()=>{let f=structuredClone(farm),max=0;for(let i=0;i<365;i++){f=liveStep(f);aqValidate(f.aquatic,f.world.day);pxValidate(f);for(const n of Object.values(aqReport(f.aquatic).residual))max=Math.max(max,Math.abs(n))}const s=encodeFarmSave(f,player);if(JSON.stringify(decodeFarmSave(s).farm.aquatic)!==JSON.stringify(f.aquatic))throw Error('save');return {days:365,max}}""")
    assert not errors,errors
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    print(json.dumps(result))
    browser.close()
