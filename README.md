# slides-for-claude

A [Claude Code](https://claude.ai/code) plugin that generates self-contained HTML presentations from YAML + CSS. Zero JS dependencies, viewport-fit slides, single-file output you can email, host anywhere, or print to PDF.

Install once. Then `/layerz-slides build a pitch deck for my SaaS company, audience seed VC` writes the YAML, renders the HTML, and tells you where to open it.

---

## Install

This is a self-contained Claude Code skill. Pick whichever install path fits your workflow — they're equivalent.

### Option 0 — Just clone and test (no install)

The repo ships with `.claude/skills/layerz-slides` (symlinked to `skills/layerz-slides`). Clone, `cd`, launch Claude Code — the skill is auto-discovered:

```bash
git clone https://github.com/layerzlabs/slides-for-claude.git
cd slides-for-claude
claude
# Then in the session:
/layerz-slides build a Series A pitch for Acme Vision
```

Best for: trying it out, contributing, debugging.

### Option 1 — As a plugin (recommended for daily use)

The plugin ships in the same marketplace as [`layerz`](https://github.com/layerzlabs/layerz-for-claude). One marketplace add gets you both plugins.

```bash
claude plugin marketplace add layerzlabs/layerz-for-claude
```

Then in Claude Code:

```
/plugin install layerz-slides
```

### Option 2 — As a personal skill (available in every project)

Clone the repo and drop the skill into your global `~/.claude/skills/` directory:

```bash
git clone https://github.com/layerzlabs/slides-for-claude.git
cp -R slides-for-claude/skills/layerz-slides ~/.claude/skills/
```

Or symlink it (so `git pull` updates the skill in place):

```bash
ln -s "$(pwd)/slides-for-claude/skills/layerz-slides" ~/.claude/skills/layerz-slides
```

### Option 3 — As a project skill (one project only)

Drop the skill into your project's `.claude/skills/`:

```bash
git clone https://github.com/layerzlabs/slides-for-claude.git
cp -R slides-for-claude/skills/layerz-slides .claude/skills/
```

All three options give you the same `/layerz-slides` command. No API key, no environment variable.

---

## Requirements

- [Claude Code](https://claude.ai/code) installed
- **Ruby ≥ 2.7** — preinstalled on macOS, available on every Linux distro. Check with `ruby --version`.

No gems, no `Gemfile`, no `bundle install`. The renderer uses Ruby's standard library only (`yaml`, `cgi`).

---

## Usage

In any Claude Code session:

```
/layerz-slides build a Series A pitch for Acme Vision, audience seed VC
/layerz-slides Q3 board update — focus on growth metrics and runway
/layerz-slides 30-min conference talk on agentic finance, audience CFOs
/layerz-slides product launch deck for our shelf-gap detection feature
```

Claude Code will:

1. Create `./presentations/<slug>/` in your current directory
2. Bootstrap from the ACME template (`presentation.yml` + `presentation.css` + placeholder assets)
3. Rewrite `presentation.yml` for your topic
4. Run the Ruby renderer
5. Tell you where the rendered HTML lives — open it with `open <path>` (macOS) or `xdg-open <path>` (Linux)

To update the deck later, edit `presentation.yml` or `presentation.css` by hand, then ask Claude Code: `re-render the acme-seed deck`. Or run the renderer directly — the script path depends on how you installed:

```bash
# If installed as plugin:
ruby ~/.claude/plugins/cache/layerzlabs/layerz-slides/*/skills/layerz-slides/scripts/render.rb "./presentations/<slug>"

# If installed as personal skill:
ruby ~/.claude/skills/layerz-slides/scripts/render.rb "./presentations/<slug>"

# If installed as project skill:
ruby .claude/skills/layerz-slides/scripts/render.rb "./presentations/<slug>"
```

---

## What you get

For each deck, a self-contained folder:

```
./presentations/<slug>/
├── presentation.yml             # your content (edit this)
├── presentation.css             # styling (edit :root for theming)
├── presentation.rendered.html   # final output — open in browser
└── assets/                      # images, logos, QR codes, screenshots
```

The rendered HTML is a single file with embedded JS, navigation (arrow keys, space, click), reveal animations, and viewport-fit slides (each slide = exactly 100vh, no scroll inside).

---

## The 8 slide types

The renderer accepts 8 slide types. The closed list (don't invent new types):

| Type | Purpose |
|------|---------|
| `title` | Cover slide with eyebrow, title, accent highlight, subtitle |
| `landscape` | Two-stat market framing + adoption bar chart + insight |
| `journey` | 3-stage timeline (past → present → future) with items per stage |
| `feature_screenshot` | Product hero: large image + bullets + two-tone contrast line |
| `comparison` | 3-column competitive table with checks/crosses/warnings + copyable prompt |
| `solves` | 4-card problem→answer grid with icons + closing insight |
| `options` | 3 pricing tiers (one optionally highlighted) with features + contact footer |
| `closing` | Final Q&A slide with `<br>`-aware title and contact info |

Full schema for each type in [`skills/layerz-slides/SLIDE_TYPES.md`](./skills/layerz-slides/SLIDE_TYPES.md).
Minimal YAML snippets and common gotchas in [`skills/layerz-slides/EXAMPLES.md`](./skills/layerz-slides/EXAMPLES.md).

---

## Theming

The CSS uses CSS variables at the top of `presentation.css`. To rebrand, edit the `:root` block:

```css
:root {
  --gold: #818cf8;     /* primary accent — buttons, highlights, bar chart */
  --bg-0: #0F172A;     /* deepest background */
  --bg-1: #1E293B;     /* card backgrounds */
  --txt-1: #F1F5F9;    /* primary text */
  --txt-2: #CBD5E1;    /* secondary text */
  --font-title: 'Playfair Display', serif;
  --font-body: 'Inter', sans-serif;
  /* ... see top of presentation.css for the full list */
}
```

Fonts come from Google Fonts CDN (no install). If you're offline at presentation time, the deck still renders with the system fallback fonts.

---

## Tips

- **Keep your repo clean** — add `*.rendered.html` to your project's `.gitignore`. The output is regenerable, no need to commit it.
- **Replace the placeholders** — the ACME template ships SVG placeholders for the logo, portrait, product screenshot, QR code, and competitor logos. Swap them with your real assets in `./assets/`.
- **Print to PDF** — Chrome/Safari `Print → Save as PDF` produces clean PDF slides. Set page size to landscape, margins to none.
- **One slide = 100vh, no scroll** — keep content concise per slide. If a slide overflows, split it.

---

## License

MIT — see [LICENSE](./LICENSE).

---

*By [Layerz Labs](https://layerz.cc) · part of the [layerzlabs](https://github.com/layerzlabs) plugin family*
