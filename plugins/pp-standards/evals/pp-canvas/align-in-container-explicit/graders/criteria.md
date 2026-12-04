---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Every field container (a container inside the row) has `AlignInContainer` written explicitly (`SetByContainer`, `Start` or `Center`), not left out.
- The row does not stretch the fields on the cross axis: the row uses `LayoutAlignItems.Start` or `Center` (or each field uses `Start`/`Center`), and no field uses `Stretch` while the row's height reads the fields.
- The row's `Height` is computed from the fields (for example padding plus the tallest field's height), and each field's `Height` from its label and value.
