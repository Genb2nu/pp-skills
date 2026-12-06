async (page) => {
  // Set CONTROL.PROPERTY to the text on the OS clipboard (formula bar: Ctrl+A, Ctrl+V), then commit by leaving the bar.
  // Fill the clipboard first from a file (no '=' at the start), so no content is embedded here (PowerShell):
  //   Set-Clipboard -Value ([IO.File]::ReadAllText('<file>', [Text.Encoding]::UTF8))
  // Preview makes the formula bar read-only and a paste is silently ignored: the guard leaves Preview first.
  // Verify with sync_canvas afterwards: the result text alone is not proof.
  const CONTROL = 'App', PROPERTY = 'Formulas';
  const fr = page.frames().find(f => f.name() === 'EmbeddedStudio');
  const sb = fr.locator('input[placeholder="Search"]').first();
  for (let i = 0; i < 5 && !(await sb.isVisible().catch(() => false)); i++) { await page.keyboard.press('Escape'); await page.waitForTimeout(1500); }
  if (!(await sb.isVisible().catch(() => false))) return 'NOT DONE: Studio is not in edit mode (still in Preview?)';
  await sb.fill(CONTROL === 'App' ? '' : CONTROL); await page.waitForTimeout(1500);
  await fr.locator('.pa-selection-tree-row-name').filter({ hasText: new RegExp('^' + CONTROL + '$') }).first().click({ timeout: 8000 });
  await page.waitForTimeout(1200);
  await fr.getByRole('combobox', { name: 'Property' }).click(); await page.waitForTimeout(700);
  await fr.getByRole('option', { name: PROPERTY, exact: true }).first().click(); await page.waitForTimeout(1200);
  const bar = fr.getByRole('textbox', { name: 'Power fx formula edit field.' });
  await bar.focus(); await page.keyboard.press('Control+A'); await page.waitForTimeout(300);
  await page.keyboard.press('Control+V'); await page.waitForTimeout(4000);
  await sb.click(); await page.waitForTimeout(3000);
  await sb.fill('');
  return CONTROL + '.' + PROPERTY + ' pasted (verify with a sync)';
}
