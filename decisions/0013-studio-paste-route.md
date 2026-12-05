# 0013: Apply changes by Studio paste in apps with team-library components

**Status:** proposed (2026-12-04)

## Context
On an adopted client app, one `compile_canvas` collapsed every team-library header, tab bar and button to height 0. To separate cause from coincidence, we tested on a disposable copy of the app, repeating each test 3 times (Canvas Authoring MCP 1.2.11, `canvas-apps` 3.1.1).

**Library components:**
- Any compile breaks every library instance whose size reads a component output, on all screens. That includes an unchanged folder, and a change on a screen with no library instance.
- App components with the same pattern don't break.
- The break lives in the live co-authoring session. It heals after about 20 minutes with no client, and the saved app is fine.
- Microsoft says the MCP doesn't support components yet (power-platform-skills #86).
- Pasting controls and pasting into the formula bar left the library instances healthy.

**Grey screen:**
- Compiles that created controls turned Studio grey (3 of 3).
- The change was already on the server, and a reload recovered Studio.

**Unsaved work:**
- Neither compile nor paste saves.
- When the session ends, unsaved work is discarded.

**Paste versus compile:**
- My earlier belief that paste drops properties equal to their defaults was wrong: paste and compile render the same.
- The real cause of a collapsed layout was a container child with no `AlignInContainer`. It stretches by default (3 of 3).

**Clipboard and cost:**
- Large text pasted through the OS clipboard landed exactly (3 of 3, once Studio was in edit mode).
- It costs about 60 times less conversation output than text embedded in the script.

**Preview state:**
- Variables and collections set in one Preview run are still there in the next (3 of 3); a Studio reload clears them (3 of 3). Starting-state checks reload first.

## Decision
- **Apps with team-library instances:** changes are validated by compiling into a sandbox copy and applied by Studio paste through Playwright scripts (`pp-canvas-build/scripts/studio/`). Every paste is verified by a sync, and the layout by a fresh-load check.
- **Apps without library instances:** they keep using `compile_canvas`.
- **Reports and rules:**
  - every change to an existing app produces a change report (Before/After per property);
  - container children always carry `AlignInContainer`.

## Consequences
- **Tokens:** Playwright work stays cheap only through saved scripts, clipboard input and short return values. Page snapshots and embedded content are avoided (`studio-driver.md`).
- **Upkeep:** the scripts depend on Studio's markup. `studio-driver.md` records the version they were checked on, and they need re-checking when Studio changes.
- **When to revisit:** when Microsoft ships component support in the MCP, re-test. If compiles stop breaking library instances, this route becomes optional.

## Evidence
Proof log and scripts are kept with the client samples, outside the repo. Evals:
- `pp-canvas-build/library-app-no-compile`, `grey-screen-recovery`, `change-report`, `data-meaning-ask`, `preview-state-reset`;
- `pp-canvas-visuals/icon-from-screenshot-ask`;
- `pp-canvas/align-in-container-explicit`;
- `pp-adopt/library-risk-and-defects`.
