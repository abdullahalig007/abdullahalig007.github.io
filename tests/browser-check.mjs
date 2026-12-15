import { chromium } from 'playwright';
import assert from 'node:assert/strict';
import fs from 'node:fs';
const browser = await chromium.launch({headless:true});
const pages = fs.readdirSync('.').filter(x=>x.endsWith('.html'));
const origin='http://127.0.0.1:8000';
try {
  for (const width of [1440,390]) {
    const ctx=await browser.newContext({viewport:{width,height:900}});
    const page=await ctx.newPage();
    for (const file of pages) {
      const errors=[]; const onerror=e=>errors.push(String(e));
      page.on('pageerror',onerror);
      const res=await page.goto(origin+'/'+encodeURIComponent(file),{waitUntil:'domcontentloaded'});
      assert.equal(res.status(),200,file);
      assert.equal(await page.locator('h1').count(),1,file);
      if(width===390){
        await page.locator('#site-menu-toggle').click();
        assert.equal(await page.locator('#site-menu-toggle').getAttribute('aria-expanded'),'true',file);
        assert.equal(await page.locator('#site-nav a:visible').count(),8,file);
        await page.keyboard.press('Escape');
        assert.equal(await page.locator('#site-menu-toggle').getAttribute('aria-expanded'),'false',file);
      } else {
        assert.equal(await page.locator('#site-nav a:visible').count(),8,file);
      }
      page.off('pageerror',onerror);
      assert.deepEqual(errors,[],file);
    }
    await page.goto(origin+'/efficiency-lab.html');
    assert.match(await page.locator('#scale-out').innerText(),/0\.8000/);
    assert.match(await page.locator('#meta-out').innerText(),/0\.7500/);
    assert.match(await page.locator('#malm-out').innerText(),/1\.0815/);
    assert.match(await page.locator('#cost-out').innerText(),/0\.7200.*0\.9000/);
    await page.locator('#scale-crs').fill('0.95');
    assert.match(await page.locator('#scale-out').innerText(),/Enter/);
    await page.goto(origin+'/microdata-lab.html');
    await page.locator('#dataset-query').fill('ASUSE');
    assert.equal(await page.locator('#dataset-grid article:visible').count(),1);
    if(width===390) await page.locator('#site-menu-toggle').click();
    await page.locator('#site-theme-toggle').click();
    const dark=await page.locator('html').evaluate(el=>el.classList.contains('dark'));
    await page.reload();
    assert.equal(await page.locator('html').evaluate(el=>el.classList.contains('dark')),dark);
    await ctx.close();
  }
  const cv=await browser.newPage();
  await cv.goto(origin+'/cv.html',{waitUntil:'networkidle'});
  await cv.locator('html').evaluate(el=>el.classList.remove('dark'));
  await cv.pdf({path:'public-cv.pdf',format:'A4',printBackground:false,margin:{top:'12mm',bottom:'12mm',left:'13mm',right:'13mm'}});
  console.log('Browser smoke checks passed; printable public CV generated.');
} finally {await browser.close();}
