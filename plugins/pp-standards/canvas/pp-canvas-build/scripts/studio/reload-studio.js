async (page) => {
  // Reload the Studio tab. The "leave page" dialog stops this script: run wait-studio.js next.
  const url = page.url();
  page.on('dialog', d => d.accept().catch(() => {}));
  await page.keyboard.press('Escape').catch(() => {});
  await page.goto('about:blank').catch(() => {});
  await page.waitForTimeout(2000);
  await page.goto(url).catch(() => {});
  return 'reloading; run wait-studio.js';
}
