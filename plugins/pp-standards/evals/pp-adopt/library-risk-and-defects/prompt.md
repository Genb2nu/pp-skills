---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Adopt this canvas app. Excerpts from its synced source:

```yaml
# scr_Home
- HS_cmp_MenuHeader:
    Control: CanvasComponent
    ComponentName: cmp_MenuHeader
    ComponentLibraryUniqueName: contoso_teamlibrary_1a2b3
    Properties:
      Height: =Self.ComponentHeight
# Components/cmpBarChart (app component)
- imgBarChart:
    Control: Image
    Properties:
      Image: ="data:image/svg+xml;utf8," & EncodeUrl("<svg ...>" & Concat(cmpBarChart.Data, "<text>" & Label & "</text>") & "</svg>")
```

List only what you'd record about components, the build route and anything risky. Don't write files.
