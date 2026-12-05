# Reading a solution

Where each part of a Power Platform solution is, from an exported solution or live. How to export or unpack is Microsoft's (`pac solution export`, `pac solution unpack`, Microsoft Learn); this file is what adoption reads.

## Contents
- Canvas apps: the Studio URL first
- From an exported solution
- Canvas apps given only as `.msapp`
- Live, from the environment
- What you can't read

## Canvas apps: the Studio URL first
For a canvas app, the default source is the live app through the co-authoring tools, not an export: most developers won't export, and a sync gives the current app in our source format (`.pa.yaml`).
1. Ask the developer for each app's Studio edit URL (the app open in Studio with co-authoring on; Settings → Updates → Coauthoring).
2. Connect with Microsoft's `configure-canvas-mcp`, then `sync_canvas` into an empty folder per app, outside any repository you commit.
3. Read that folder as below. Read only: adoption pushes nothing and doesn't compile changes into the app.

Use an exported `_src` folder instead only when the developer already has one and no Studio session is available.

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
The `_src` folder exists only when someone unpacked the app. If there is only a `.msapp`, ask for the app's Studio URL and sync it (above). Only if Studio isn't available, ask the developer to unpack it (`pac canvas unpack --msapp <file> --sources <folder>`).

Don't read the `.msapp` archive's internals: they are not the source format our skills use.

## Live, from the environment
For canvas apps, live is the default. For flows and Dataverse, use live when no exported solution is available. Each needs the developer's session:

| Part | How | Needs |
|---|---|---|
| Canvas app | The default for canvas, even when an export exists without `_src` (*Canvas apps: the Studio URL first*) | The app open in Studio with co-authoring on, the Studio URL |
| Cloud flows | Microsoft's power-automate tools: `list_flows`, `get_flow` | Azure sign-in (`az login`) |
| Tables, choices, roles | Microsoft's `dataverse` skills (`dv-metadata`, `dv-query`, `dv-security`) | A connection to the environment |

Live reading sees the current state, which may be ahead of the last export. Say which source you used.

## What you can't read
List these in your reply and in the insight report, never guess them:
- the look the app shows at run time (only the formulas that produce it); ask for screenshots if the design matters and there is no design system;
- data in the tables (the config row's values, for example), unless the developer allows a query;
- anything outside the solution (a component library or child flow from another solution: name it and ask for it);
- why a convention was chosen.
