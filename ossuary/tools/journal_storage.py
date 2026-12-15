"""Exercise save failures in a disposable local browser profile."""
from playwright.sync_api import sync_playwright

with sync_playwright() as pw:
    browser=pw.chromium.launch(channel='chrome',headless=True)
    p=browser.new_page(viewport={'width':844,'height':390},has_touch=True,is_mobile=True)
    errors=[]
    p.on('pageerror',lambda e:errors.append(str(e)))
    p.goto('http://127.0.0.1:8152/')
    p.evaluate("localStorage.setItem('ossuary.journey.v1','broken')")
    p.reload()
    assert p.locator('#continue').is_hidden()
    assert 'Save unreadable' in p.text_content('#saveWarn')
    p.locator('#begin').tap()
    p.locator('#keep').tap()
    assert p.evaluate("localStorage.getItem('ossuary.journey.v1')")=='broken'
    print('PASS damaged entry does not crash menu or overwrite on cancel')
    p.evaluate("""()=>{
      localStorage.removeItem('ossuary.journey.v1')
      journal.preview()
      journal.record('first')
      localStorage.setItem('ossuary.journey.v1','from another tab')
      journal.record('second')
    }""")
    assert p.evaluate("journal.dirty && localStorage.getItem('ossuary.journey.v1')==='from another tab'")
    print('PASS old tab cannot silently replace a newer save')
    p.evaluate("""()=>{
      Object.defineProperty(window,'localStorage',{get(){throw new Error('disabled')}})
      journal.preview()
      journal.record('new')
    }""")
    assert p.evaluate("journal.dirty && journal.error.includes('Could not save')")
    assert 'Storage unavailable' in p.text_content('#saveWarn')
    print('PASS blocked browser storage handled and warned')
    assert not errors,errors
    browser.close()
