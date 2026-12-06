# Icons: where to get them and how to pick one

Used whenever a design or a build needs an icon. How an icon is stored and coloured inside a canvas app is a canvas standard (`pp-canvas-visuals`, *SVG icons*); this file is only about choosing it.

## Contents
- The icon set
- Find an icon by meaning
- Ask when the icon is only a picture
- No icon fits

## The icon set

Use the icon set the project's design names. With no choice made, use **Fluent UI System Icons**, regular style (20px in a canvas app). One set per app: icons from one set share stroke weight and padding, so they line up in menus and buttons; a look-alike from another set does not.

A mock-up or whiteboard sketch uses the same set as the app, so what the user approves is what gets built.

## Find an icon by meaning

Search the Fluent catalog by what the icon means, not by what it looks like: [icons_regular.md](https://github.com/microsoft/fluentui-system-icons/blob/main/icons_regular.md) (MIT licence). Each icon folder's `metadata.json` lists its sizes, styles and search keywords. The SVG files are under `assets/<Icon Name>/SVG/` in the same repository.

Name an icon for what it means (`Save`, `Reload`, `PersonStar`), never for its colour or state (`SaveWhite`, `PublishDisabled`): colour is decided where the icon is used.

## Ask when the icon is only a picture

A screenshot or mock-up doesn't say which icon it shows. If the app already has an icon that is clearly the same drawing, reuse it. Otherwise name the closest candidates (the existing icon you would reuse, and the Fluent icon names that look like it) and ask the user which one before going on. A silently picked look-alike is a wrong icon that a reviewer has to spot.

## No icon fits

Say so, and agree a custom icon with the team rather than borrowing one from another icon set. A custom icon follows the same drawing grid as the set (20 × 20 for the default).
