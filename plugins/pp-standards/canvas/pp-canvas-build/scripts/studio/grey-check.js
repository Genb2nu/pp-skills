async (page) => {
  // After a compile_canvas that created controls: watch Studio for 30 s. Grey = the tree view and canvas are empty.
  // The change is on the server already; if grey, run reload-studio.js + wait-studio.js, then sync and compare. Don't recompile.
  const seen = [];
  for (let i = 0; i < 6; i++) {
    await page.waitForTimeout(5000);
    const fr = page.frames().find(f => f.name() === 'EmbeddedStudio');
    const s = fr ? await fr.evaluate(() => ({ rows: document.querySelectorAll('.pa-selection-tree-row-name').length, controls: document.querySelectorAll('[data-control-name]').length })).catch(() => ({ rows: 0, controls: 0 })) : { rows: 0, controls: 0 };
    seen.push(s.rows === 0 || s.controls === 0 ? 'grey' : 'ok');
  }
  return { grey: seen.includes('grey'), seen: seen.join(' ') };
}
