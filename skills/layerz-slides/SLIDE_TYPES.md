# Slide Types Reference

9 slide types, closed list. Every field below is required unless marked **optional**.

Common to every slide:

- `type` — one of the 8 names below
- `id` — HTML id (e.g. `s1`, `s2`, …). **optional** but recommended for anchor links
- `classes` — array of CSS classes applied to the `<section>`. **optional**. Common value: `slide-light` (light theme variant)

## `meta` (top-level, required once per deck)

```yaml
meta:
  title: string              # short deck title (used in <title> tag and hero)
  page_title: string         # full HTML <title> tag
  description: string        # HTML meta description
  deck_name: string          # shown in footer
  event_date: string         # shown in footer
  presenter:
    name: string
    role_lines: [string]     # array of one or more lines under the name
    photo: string            # relative path to portrait image (jpg/png)
  brand_logo: string         # relative path to brand logo (svg/png)
  contact_email: string
  contact_url: string        # shown in closing slide & options footer
```

All paths are relative to `presentation.yml`. Keep everything inside `./assets/`.

---

## 1. `title`

Opening slide. Big title with optional highlight span.

```yaml
- type: title
  id: s1
  eyebrow: "Series A · March 2026"
  title: "Computer Vision"
  title_highlight: "for Physical Retail"   # rendered in accent color
  subtitle: "What store managers actually see"
```

Fields: `eyebrow`, `title`, `title_highlight`, `subtitle` — all required strings.

---

## 2. `landscape`

Two big numbers side-by-side + an adoption bar chart + an insight line. Use for "state of the market" framing.

```yaml
- type: landscape
  id: s2
  label: "The Landscape"
  title: "Retail analytics adoption"
  left:
    label: "Stores without analytics"
    number: "87%"
    sublabel: "Of physical retail locations"
    source: "NRF, 2025"
    tone: muted               # muted | gold | neutral
  right:
    label: "Stores with deployed AI"
    number: "12%"
    sublabel: "Production deployments"
    source: "McKinsey, 2025"
    tone: gold
  adoption_label: "Adoption by retailer size"
  adoption_rows:
    - { label: "Enterprise", value: 35, tone: gold }
    - { label: "Mid-market", value: 14, tone: neutral }
    - { label: "SMB", value: 4, tone: neutral }
  insight: "The barrier isn't tech. It's operational cost per store."
```

`tone` values: `muted` (subdued), `gold` (accent, brand color), `neutral` (default).
`adoption_rows[].value` is an integer 0–100 (percentage, drives bar width).

---

## 3. `journey`

3-stage timeline (past → present → future) with items and tags per stage.

```yaml
- type: journey
  id: s3
  label: "Evolution"
  title: "From counters to predictive merchandising"
  stages:
    - era: "2010"
      name: "Foot traffic counters"
      tag: "Acquired"
      tag_kind: done            # done | here | future
      items:
        - "Door sensors"
        - "Daily traffic reports"
    - era: "2018 → 2024"
      name: "Heatmaps & dwell time"
      current: true             # marks the highlighted stage
      tag: "Standard today"
      tag_kind: here
      items:
        - "Ceiling cameras"
        - "Zone analytics"
    - era: "2026 →"
      name: "AI behavior analytics"
      tag: "Emerging"
      tag_kind: future
      items:
        - "Shelf-gap detection"
        - "Conversion prediction"
  note: "Each wave took ~8 years. AI compresses that to ~2."
```

3 stages exactly. `current: true` on the highlighted middle one (optional, omit for none).

---

## 4. `feature_screenshot`

Product hero: a large image with bullets and a contrast pair.

```yaml
- type: feature_screenshot
  id: s4
  label: "March 2026 — Shipped"
  title: "Real-time shelf gap detection"
  image: "./assets/product-screenshot.png"
  image_alt: "Acme dashboard showing live shelf alerts"
  bullets:
    - "Edge box scans every aisle 4x/minute"
    - "Alert latency < 30s from event to phone"
    - "Plug & play install — no IT integration"
    - "GDPR-ready: no face data leaves the store"
  contrast_lead: "The fastest shelf-out detection on the market today."
  contrast_strong: "And the only one that runs offline."
```

`bullets` should hold 3–5 entries. `contrast_lead` + `contrast_strong` build a punchy two-tone line.

---

## 5. `comparison`

3-column competitive table with rows of pros/cons + a prompt block to copy.

```yaml
- type: comparison
  id: s5
  label: "How we compare"
  title: "Same use case. Different depth."
  prompt_label: "Try the same prompt"
  prompt_copy_label: "Copy"
  prompt: "Detect shelf gaps across 200 stores and alert the right manager within 1 minute."
  columns:
    - name: "Generic CV"
      logo: "./assets/competitor-a.png"
      winner: false
      items:
        - { text: "Object detection", kind: "yes" }
        - { text: "Vertical models", kind: "no" }
        - { text: "Zero-config deploy", kind: "no" }
    - name: "Incumbent"
      logo: "./assets/competitor-b.png"
      winner: false
      items:
        - { text: "Retail-trained models", kind: "yes" }
        - { text: "Multi-store dashboard", kind: "yes" }
        - { text: "Edge install ≥ 2 weeks", detail: "vs <1 day", kind: "warn" }
    - name: "Acme"
      logo: "./assets/logo.png"
      winner: true              # highlighted winner column
      items:
        - { text: "Retail-trained models", kind: "yes" }
        - { text: "Zero-config plug & play", kind: "yes" }
        - { text: "Offline-capable", kind: "yes" }
```

`kind` values: `yes` (green check), `no` (red cross), `warn` (amber warning, can add `detail` for clarification).
Exactly 3 columns. Same number of `items` rows across columns recommended.

---

## 6. `solves`

4 problem→answer cards in a 2×2 grid with icons + a closing insight.

```yaml
- type: solves
  id: s6
  label: "The Product"
  title: "What we solve"
  cards:
    - { problem: "Shelf-outs invisible", answer: "Real-time alerts to the right manager", icon: grid }
    - { problem: "No ops staff to install", answer: "Plug & play edge box, 30 min setup", icon: sync }
    - { problem: "Cost per store", answer: "Pay-per-store, no upfront capex", icon: clock }
    - { problem: "Compliance pushback", answer: "GDPR-ready by design, no face data", icon: shield }
  insight: "Built for retail ops teams, not data scientists."
```

`icon` values: `sync`, `grid`, `clock`, `shield`. 4 cards exactly.

---

## 7. `options`

Pricing tiers (3 plans). One can be highlighted with `highlight: true`. Includes a footer with contact info pulled from `meta`.

```yaml
- type: options
  id: s7
  label: "What's next"
  title: "Three ways to start"
  plans:
    - tier: "Pilot"
      title: "Try it in 1 store"
      price: "Free — 3 months"
      note: "Edge box on us"
      features:
        - "1 store · 1 use case"
        - "Setup support included"
        - "Cancel anytime"
    - tier: "Growth"
      title: "Scale across your fleet"
      price: "$499 / store / mo"
      regular_price: "$799"      # optional crossed-out price
      note: "Annual commitment"
      highlight: true            # marks the recommended plan
      features:
        - "Unlimited stores"
        - "Real-time alerts via SMS / Slack"
        - "Quarterly business review"
    - tier: "Enterprise"
      title: "Custom deployment"
      price: "Contact us"
      note: "≥ 500 stores"
      features:
        - "Dedicated CSM"
        - "On-prem option"
        - "SLA & custom training"
```

3 plans exactly. `regular_price` and `highlight` are **optional**. Footer pulls from `meta.contact_url`, `meta.contact_email`, `meta.qr_image`.

---

## 8. `closing`

Final Q&A slide. The `title` field supports `<br>` for line breaks (unique to this slide type — other types HTML-escape `<br>`).

```yaml
- type: closing
  id: s8
  label: "Q & A"
  title: "How could this work<br>for your stores?"
  contact_label: "Reach out after this call"
```

Fields: `label`, `title`, `contact_label`. The footer uses `meta.contact_email`, `meta.contact_url`, `meta.qr_image`.

---

## 9. `dataviz`

Financial data visualization slide. Contains 1–4 charts arranged in a flex row. Use 1 chart for full-width, 2 for side-by-side.

```yaml
- type: dataviz
  id: s5
  label: "Compte de résultat"
  title: "P&L simplifié 2026 – 2028"
  charts:
    - kind: table
      ...
    - kind: bars
      ...
```

`label`, `title`, and `charts` are required. Each entry in `charts` requires a `kind` field.

---

### `kind: table`

P&L-style table with styled row variants.

```yaml
- kind: table
  title: "P&L 2026–2028"         # optional
  headers: ["", "2026", "2027", "2028"]
  rows:
    - { label: "CA Total",     values: ["36K€", "2 544K€", "11 275K€"], style: subtotal }
    - { label: "Marge brute",  values: ["21K€", "1 479K€",  "6 554K€"], style: subtotal }
    - { label: "Coûts logist", values: ["-13K€", "-887K€", "-3 932K€"], style: muted }
    - { label: "EBITDA",       values: ["-104K€", "+392K€", "+5 121K€"], style: total }
```

`style` values (all **optional**): `subtotal` (bold, separator line), `total` (accent color, double border), `muted` (italic, dimmed). Omit for a plain row.

---

### `kind: bars`

Horizontal bar chart. Bar widths are normalized to the largest value.

```yaml
- kind: bars
  title: "Croissance du CA"   # optional
  unit: "K€"                  # optional, appended to value labels
  bars:
    - { label: "2026", value: 36,    tone: muted }
    - { label: "2027", value: 2544,  tone: neutral }
    - { label: "2028", value: 11275, tone: gold }
```

`tone` values: `gold` (accent), `neutral` (default text color), `muted` (dimmed). Bars animate in on scroll.

---

### `kind: line`

SVG line chart with optional zero-crossing dashed line.

```yaml
- kind: line
  title: "EBITDA annuel"   # optional
  unit: "K€"               # optional, appended to point labels
  zero_line: true          # optional — draws a dashed baseline at y=0
  points:
    - { label: "2026", value: -104 }
    - { label: "2027", value: 392 }
    - { label: "2028", value: 5121 }
```

`value` is a number (integer or float). Positive values are prefixed with `+` in the label. `zero_line` only renders if values span both negative and positive.

---

### `kind: share`

SVG donut chart with inline legend.

```yaml
- kind: share
  title: "Mix CA 2028"   # optional
  segments:
    - { label: "Abonnements", value: 56, tone: gold }
    - { label: "Logistique",  value: 44, tone: neutral }
```

`value` is any positive number; the renderer computes percentages from the total. `tone` values: `gold`, `neutral`, `muted`.
