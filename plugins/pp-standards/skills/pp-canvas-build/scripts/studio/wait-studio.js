async (page) => {
  // Wait until Power Apps Studio's tree view is ready (after opening the Studio URL, or after reload-studio.js).
  // Returns a short status; leaves Studio in edit mode.
  for (let i = 0; i < 18; i++) {
    await page.waitForTimeout(10000);
    const fr = page.frames().find(f => f.name() === 'EmbeddedStudio');
    if (/\(Editing\)/.test(await page.title()) && fr && await fr.locator('.pa-selection-tree-row-name').count()) {
      await page.waitForTimeout(8000);
      await page.keyboard.press('Escape'); await page.waitForTimeout(1500);
      return 'ready after ' + (i + 1) * 10 + 's';
    }
  }
  return 'NOT READY: ' + await page.title();
}
