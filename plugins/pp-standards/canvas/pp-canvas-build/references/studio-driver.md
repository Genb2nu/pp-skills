# Driving Studio with Playwright

When and how we change an app through Power Apps Studio itself (Playwright in the browser) instead of `compile_canvas`, and how to keep it cheap and checked. The scripts are in `scripts/studio/`. Each has its settings as constants at the top: copy it into the project's working folder, set the constants, and run it with the Playwright `browser_run_code` tool by file name.

## Contents
- When to use it
- The route for an app with library components
- Studio map: what the scripts rely on
- Keeping it cheap
- Checking every step
- Pitfalls

## When to use it

| Situation | Route |
|---|---|
| The app has **no** team-library component instances | `compile_canvas`, as usual |
| The app has team-library instances (`ComponentLibraryUniqueName` in its screens) | Never compile into it (`${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md`). Validate by compiling into a sandbox copy, then apply here by paste |
| A single property or `App.Formulas` change in any app | Formula-bar paste is fine. It creates no controls, so there's no grey screen |
| Seeing it work: Preview, screenshots, sizes | Playwright, always (*5. Check and report* in `SKILL.md`) |

## The route for an app with library components

1. **Sandbox copy.** Ask the user for a copy of the app ("Save as" in the same solution, co-authoring on). It is disposable.
2. **Write and validate.** Write the change in the synced folder of the real app. Then `connect` to the sandbox and compile that folder there: a clean compile validates the whole app. In the sandbox, the library instances collapse and Studio may go grey. That's expected and irrelevant.
3. **Apply in the real app** (Studio open, MCP connected to it for syncs only):
   - New controls: put their YAML on the clipboard and run `paste-controls.js` onto the parent.
   - Changed properties and `App.Formulas`: put the whole new value on the clipboard and run `set-property.js`.
   - Moving a control to another position in the tree is done by dragging it in the tree view. Reorder → Move up/down doesn't move it.
4. **Verify.** Sync and compare with the folder you wrote, by value (`${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md`: a sync leaves out default values). Then the fresh-load check (`SKILL.md` → *5*).
5. **Save.** The user saves, or you press Ctrl+S in Studio. Unsaved work is gone when the session ends.
6. **Report.** Write a change report for the developer ([templates/change-report.md](../templates/change-report.md)).

## Studio map: what the scripts rely on

Checked on Studio 3.26115 (December 2026). If a script stops finding something, re-check these first.

| Thing | How to reach it |
|---|---|
| Studio frame | `page.frames().find(f => f.name() === 'EmbeddedStudio')` |
| Studio ready | Page title contains `(Editing)` and the frame has `.pa-selection-tree-row-name` rows (`wait-studio.js`) |
| Tree view search | `input[placeholder="Search"]` in the frame. Visible only in edit mode, so it doubles as the "not in Preview" check |
| A tree row (screen, control, `App`) | `.pa-selection-tree-row-name` with the exact name |
| Property picker | Role `combobox`, name `Property`, then role `option` with the property name |
| Formula bar | Role `textbox`, name `Power fx formula edit field.`. A change commits when focus leaves it |
| A control on the canvas | `[data-control-name="<name>"]` (also in Preview) |
| Preview | Select a screen in the tree, F5. Escape leaves it |
| Save | Ctrl+S with focus in the tree. The save icon greys out when saved |
| Leave-page dialog on reload | Interrupts the running script: run `wait-studio.js` as a separate call |
| Popups at open (Dataverse offline tip, sign-in) | The tip has an **OK** button. Sign-in needs the user |

## Keeping it cheap

The cost is in what comes back into the conversation, not in the browser.

| Do | Don't |
|---|---|
| Run a saved script by file name, with short return values (a status, a few sizes) | Page snapshots (the accessibility tree is very large), except to find something new once |
| Put large text on the OS clipboard from a file (PowerShell `Set-Clipboard`), then Ctrl+V in the script | Embed YAML or `App.Formulas` in the script: the tool prints the whole script back. Measured: a 90k-character formula embedded cost about 95,000 characters of output; via the clipboard, about 1,500 |
| Read a screenshot only for visual evidence | A screenshot after every step |
| Wait inside the script | Poll with repeated calls |

## Checking every step

- **A script's "done" is not proof.** Measured: a formula-bar paste made while Studio was still in Preview reported success and changed nothing. Only the sync showed it. After every paste: sync and compare by value.
- **Preview keeps state between runs; a reload clears it.** Measured (3 of 3): global variables, context variables and collections set in one Preview run are still there when Preview starts again, and in the editor. Reloading Studio (`reload-studio.js`, then `wait-studio.js`) cleared all three, while the unsaved controls stayed. Before a Preview check that depends on the starting state (first visit, empty collection, a default value), reload first, or the test passes on values left by the last run.
- **Grey screen:** after a compile that created controls, run `grey-check.js`.
- **Sizes instead of pictures:** `measure.js` gives rendered sizes in the editor. A component or field at height 0 is a broken layout, even when the formula looks right.

## Pitfalls

- **Preview leaves the formula bar read-only.** Leave Preview (Escape until the tree search shows) before setting a property. The scripts check this.
- **Stale notifications:** they stay in the page's text. Don't treat page text such as "read-only" as a signal.
- **Where a paste lands:**
  - with a screen or container selected, it goes inside it, last;
  - with a gallery selected, it goes to the gallery's parent;
  - with a plain control selected, it goes after that control in its parent.
- **Paste YAML:** a property value that contains `: ` (a record such as `{ctxCount: 1}`) must be a block (`OnSelect: |-` and the formula on the next line); otherwise Studio rejects the whole paste. `paste-controls.js` reports the error dialog.
- **Name clashes:** pasting a control whose name exists renames the new one (`_1`). Cut isn't available in co-authoring: delete first, then paste.
- **The MCP connection counts as a session.** To end a session (to clear a library break, or to let the app unlock), close every Studio tab **and** `connect` the MCP to another app.
