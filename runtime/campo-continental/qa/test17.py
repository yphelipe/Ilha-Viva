import os,json,hashlib
from pathlib import Path
from playwright.sync_api import sync_playwright
ROOT=Path(__file__).resolve().parents[1]; HTML=ROOT/"Ilha_Viva_Campo_Continental_17.html"
E=ROOT/"qa"/"evidence17";E.mkdir(exist_ok=True,parents=True)
origin="http://ilha-viva.test"
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"))
    c=b.new_context(viewport={"width":844,"height":390},has_touch=True,is_mobile=True,offline=True)
    c.route(origin+"/**",lambda r:r.fulfill(path=HTML,content_type="text/html; charset=utf-8") if r.request.is_navigation_request() and r.request.url==origin+"/17" else r.abort())
    page=c.new_page();errors=[];page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto(origin+"/17");page.wait_for_function("window.Continental && pxImage.naturalWidth && lvImage.naturalWidth")
    assert page.locator("#panel-farm").is_visible() and not page.locator("#panel-journal").is_visible()
    assert page.locator("#location").inner_text()
    day=page.evaluate("farm.world.day");page.locator("#next").tap();assert page.evaluate("farm.world.day")==day+1
    page.locator("#zoom").tap();assert page.locator("#zoom").get_attribute("aria-pressed")=="true";page.locator("#zoom").tap()
    x=page.evaluate("player.x");page.keyboard.down("ArrowLeft");page.wait_for_timeout(240);page.keyboard.up("ArrowLeft");assert page.evaluate("player.x")<x
    page.locator("#tab-map").tap();assert page.locator("#overview").is_visible() and not page.locator("#panel-farm").is_visible()
    assert page.evaluate("document.getElementById('overview').getContext('2d').getImageData(10,10,1,1).data[3]")>0
    page.locator("#tab-animals").tap();assert page.locator("#lv-water").is_visible() and not page.locator("#overview").is_visible()
    page.locator("#tab-journal").tap();assert not page.locator("#aquatic-status").is_visible()
    page.locator("summary").first.tap();assert "Oxigênio" in page.locator("#aquatic-status").inner_text()
    page.locator("#save").tap();page.locator("#next").tap();page.locator("#load").tap();assert page.evaluate("farm.world.day")==day+1
    assert page.evaluate("aqValidate(farm.aquatic,farm.world.day)&&pxValidate(farm)")
    page.locator("#tab-farm").tap();page.evaluate("window.scrollTo(0,0)");page.screenshot(path=E/"landscape.png")
    page.set_viewport_size({"width":390,"height":844});page.wait_for_timeout(200)
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    assert page.locator("#stick").is_visible();page.screenshot(path=E/"portrait.png")
    assert not errors,errors
    (E/"qa17.json").write_text(json.dumps({"browser":b.version,"checks":["tabs","map","controls","save","daily tick","aquatic and fauna validation","mobile width","no JS errors"],"sha256":hashlib.sha256(HTML.read_bytes()).hexdigest(),"bytes":HTML.stat().st_size},indent=2))
    b.close()
