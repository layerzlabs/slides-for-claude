# YAML Examples

Minimal working snippets. Copy, adapt, render.

## Minimum viable deck

```yaml
meta:
  title: "Demo Deck"
  page_title: "Demo Deck — 2026"
  description: "A minimal Layerz Slides example"
  deck_name: "Demo"
  event_date: "March 2026"
  presenter:
    name: "Jane Doe"
    role_lines:
      - "Founder, Demo Inc"
    photo: "./assets/portrait.jpg"
  brand_logo: "./assets/logo.svg"
  contact_email: "jane@demo.example"
  contact_url: "demo.example"
  qr_image: "./assets/qr.png"

slides:
  - type: title
    id: s1
    eyebrow: "March 2026"
    title: "Hello"
    title_highlight: "World"
    subtitle: "A minimal Layerz Slides demo"

  - type: closing
    id: s2
    label: "End"
    title: "Questions?"
    contact_label: "Reach out anytime"
```

This renders. Add more slides between `s1` and `s2` as needed.

---

## Building a pitch deck — recommended sequence

A typical 7-8 slide pitch deck uses this flow:

1. `title` — cover (problem statement as `title_highlight`)
2. `landscape` — market size or adoption gap
3. `journey` — why now / category evolution
4. `feature_screenshot` — product hero
5. `comparison` — vs alternatives
6. `solves` — problem → answer matrix
7. `options` — pricing or engagement tiers
8. `closing` — Q&A

You can omit any of 2–7 if not relevant. Always end with `closing`.

---

## Common gotchas

### `<br>` line breaks

Only `closing.title` interprets `<br>` as a line break. Everywhere else, `<br>` will appear literally as escaped HTML. To split text:

- In `title.title` / `landscape.title` / etc. — keep titles short, no `<br>`
- In `feature_screenshot.bullets` — use multiple list items
- In `closing.title` — `<br>` works, e.g. `"How could this work<br>for your stores?"`

### Required vs optional fields

The renderer uses Ruby's `.fetch()` for required fields — missing keys raise `KeyError` with the field name. SLIDE_TYPES.md marks every **optional** field explicitly. Common forgotten requirements:

- `meta.presenter.role_lines` — must be an **array**, even with 1 entry
- `meta.qr_image` — even if you don't show it, the path must be valid
- `landscape.adoption_rows` — must be present (can be a short array)
- `options.plans` — exactly 3 entries
- `solves.cards` — exactly 4 entries
- `journey.stages` — exactly 3 entries

### Images and paths

All image paths are relative to `presentation.yml`. The renderer does not embed images — they stay as `<img src="...">` references. So:

- Keep images inside `./assets/` next to `presentation.yml`
- Never use `../` paths (the ACME template used to and broke when copied)
- Supported formats: jpg, png, svg, webp (anything browsers handle)

### Adoption row values

`landscape.adoption_rows[].value` is an integer 0–100 (no `%` sign, no string). The renderer adds `%` for display.

### Comparison columns

- Exactly 3 columns
- One column should have `winner: true` (the recommended pick)
- All columns should have the same number of `items` (visual alignment)
- `items[].kind` is `"yes"`, `"no"`, or `"warn"` — quote them in YAML to avoid being parsed as booleans

### `current` flag in journey

In `journey.stages`, exactly **one** stage can have `current: true` (or none). It visually highlights the "we are here" stage.

### `highlight` flag in options

In `options.plans`, exactly **one** plan can have `highlight: true` (or none). The recommended plan.

---

## Quick render

After writing the YAML, render with:

```bash
ruby "${CLAUDE_SKILL_DIR}/scripts/render.rb" "./presentations/<slug>"
```

The script prints the absolute output path to stdout. Open with `open <path>` on macOS or `xdg-open <path>` on Linux.
