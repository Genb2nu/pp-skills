# Reading a solution

Where each part of a Power Platform solution is, from an exported solution or live. How to export or unpack is Microsoft's (`pac solution export`, `pac solution unpack`, Microsoft Learn); this file is what adoption reads.

## Contents
- From an exported solution
- Canvas apps given only as `.msapp`
- Live, from the environment
- What you can't read

## From an exported solution
Unzip a `.zip` into a working folder outside any repository you commit (a client solution is client data). The parts:

| Part | Where | Read for |
|---|---|---|
| Solution | `solution.xml` | Unique name, version, publisher (name, customisation prefix), the components listed |
| Canvas apps | `CanvasApps/<name>_src/Src/` (`App.pa.yaml`, one `.pa.yaml` per screen, `Components/`, `_EditorState.pa.yaml`) | Everything in `canvas-checklist.md` |
| Cloud flows | `Workflows/<Name>-<GUID>.json` (classic workflows are `.xaml`: list them, don't adopt them) | Everything in `flows-checklist.md` |
| Tables, columns, choices, relationships | `customizations.xml` (`<Entity>` elements; global choices under `<optionsets>`) | Everything in `dataverse-checklist.md` |
| Security roles | `customizations.xml` `<Roles>` or a `Roles/` folder | Role names and how they map to the app |
| Environment variables | `environmentvariabledefinitions/` | Names, types, what the app or flows read |
| Formula columns | `Formulas/` | Calculated logic that lives in Dataverse |

Read many examples before deciding a convention: every screen of an app, every flow. A convention seen in one place is *thin*.

## Canvas apps given only as `.msapp`
The `_src` folder exists only when someone unpacked the app. If there is only a `.msapp`, ask the developer to either:
- unpack it (`pac canvas unpack --msapp <file> --sources <folder>`), or
- open the app in Studio with co-authoring on, so you can connect the canvas tools and `sync_canvas` it.

Don't read the `.msapp` archive's internals: they are not the source format our skills use.

## Live, from the environment
Only when no exported solution is available. Each needs the developer's session:

| Part | How | Needs |
|---|---|---|
| Canvas app | Microsoft's `configure-canvas-mcp`, then `sync_canvas` into an empty folder | The app open in Studio with co-authoring on, the Studio URL |
| Cloud flows | Microsoft's power-automate tools: `list_flows`, `get_flow` | Azure sign-in (`az login`) |
| Tables, choices, roles | Microsoft's `dataverse` skills (`dv-metadata`, `dv-query`, `dv-security`) | A connection to the environment |

Live reading sees the current state, which may be ahead of the last export. Say which source you used.

## What you can't read
List these in your reply and in the insight report, never guess them:
- the look the app shows at run time (only the formulas that produce it); ask for screenshots if the design matters and there is no design system;
- data in the tables (the config row's values, for example), unless the developer allows a query;
- anything outside the solution (a component library or child flow from another solution: name it and ask for it);
- why a convention was chosen.
