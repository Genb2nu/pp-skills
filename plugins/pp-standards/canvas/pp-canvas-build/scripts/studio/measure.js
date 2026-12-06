async (page) => {
  // Open SCREEN in the editor and report the rendered size of every control whose name matches PATTERN (no Preview needed).
  // Sizes are at the canvas zoom; compare controls with each other, or before and after a change.
  const SCREEN = 'scr_Example', PATTERN = '^[A-Z]{2,3}_cmp_';
  const fr = page.frames().find(f => f.name() === 'EmbeddedStudio');
  await page.keyboard.press('Escape'); await page.waitForTimeout(800);
  await fr.locator('input[placeholder="Search"]').first().fill(''); await page.waitForTimeout(800);
  await fr.locator('.pa-selection-tree-row-name').filter({ hasText: new RegExp('^' + SCREEN + '$') }).first().click();
  await page.waitForTimeout(3500);
  return await fr.evaluate((pattern) => {
    const re = new RegExp(pattern), r = {};
    document.querySelectorAll('[data-control-name]').forEach(e => {
      const n = e.getAttribute('data-control-name');
      if (re.test(n) && !r[n]) { const b = e.getBoundingClientRect(); r[n] = Math.round(b.width) + 'x' + Math.round(b.height); }
    });
    return r;
  }, PATTERN);
}
