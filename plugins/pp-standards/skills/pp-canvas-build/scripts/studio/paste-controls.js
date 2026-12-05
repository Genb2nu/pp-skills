async (page) => {
  // Paste the YAML on the OS clipboard as controls, onto TARGET (a screen or a container in the tree view).
  // Fill the clipboard first from a file, so no content is embedded here (PowerShell):
  //   Set-Clipboard -Value ([IO.File]::ReadAllText('<file>', [Text.Encoding]::UTF8))
  // Where it lands: a screen or container selected -> inside it, last; a plain control selected -> after it in its parent.
  // Verify with sync_canvas afterwards.
  const TARGET = 'scr_Example';
  const fr = page.frames().find(f => f.name() === 'EmbeddedStudio');
  const sb = fr.locator('input[placeholder="Search"]').first();
  for (let i = 0; i < 5 && !(await sb.isVisible().catch(() => false)); i++) { await page.keyboard.press('Escape'); await page.waitForTimeout(1500); }
  if (!(await sb.isVisible().catch(() => false))) return 'NOT DONE: Studio is not in edit mode (still in Preview?)';
  await sb.fill(TARGET.startsWith('scr_') ? '' : TARGET); await page.waitForTimeout(1500);
  await fr.locator('.pa-selection-tree-row-name').filter({ hasText: new RegExp('^' + TARGET + '$') }).first().click({ timeout: 8000 });
  await page.waitForTimeout(1500);
  await page.keyboard.press('Control+V');
  await page.waitForTimeout(8000);
  // A YAML error shows a dialog and pastes nothing.
  if (await fr.getByText(/something wrong with the pasted code/i).count()) {
    await fr.getByRole('button', { name: 'Close' }).first().click().catch(() => {});
    return 'NOT DONE: Studio rejected the YAML (paste error dialog). Fix the file and paste again';
  }
  await sb.fill('');
  return 'pasted onto ' + TARGET + ' (verify with a sync)';
}
