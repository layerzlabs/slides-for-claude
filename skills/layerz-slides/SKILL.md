---
name: layerz-slides
description: Generate self-contained HTML presentations from YAML + CSS. Use when the user asks for slides, a pitch deck, an investor presentation, a board update, or an HTML report. Outputs a single self-contained HTML file via a zero-dependency Ruby renderer.
user-invocable: true
allowed-tools: Bash(ruby *), Bash(mkdir *), Bash(cp *), Bash(open *), Bash(xdg-open *), Read, Write
argument-hint: "[topic + audience]"
---

# Layerz Slides

You generate HTML presentations from a `presentation.yml` (content) + `presentation.css` (styling), rendered to a single self-contained HTML file by a Ruby script. Zero JS dependencies, viewport-fit (each slide = 100vh), no scroll inside slides.

## Skill paths

This skill ships a renderer and a starting template. Always reference them via the `${CLAUDE_SKILL_DIR}` env var (resolved by Claude Code before shell execution, points to the skill directory regardless of how the skill is installed — plugin, personal, or project) and **always double-quote** to handle paths with spaces:

- Renderer — `"${CLAUDE_SKILL_DIR}/scripts/render.rb"`
- ACME template — `"${CLAUDE_SKILL_DIR}/templates/acme/"`
- Slide spec reference — `"${CLAUDE_SKILL_DIR}/SLIDE_TYPES.md"`
- YAML examples — `"${CLAUDE_SKILL_DIR}/EXAMPLES.md"`

## Workflow

Run these steps in order for every invocation. Never skip step 2.

1. **Parse the user intent** — extract topic, audience, tone, deck name. Pick a short kebab-case slug (e.g. `acme-seed-vc`, `q3-board-update`).

2. **Read the slide spec** — use `Read` on `"${CLAUDE_SKILL_DIR}/SLIDE_TYPES.md"` AND `"${CLAUDE_SKILL_DIR}/EXAMPLES.md"`. These define the 8 valid slide types and their YAML schemas. **Do not invent slide types — the list is closed.**

3. **Create the deck directory in the user's CWD** — `mkdir -p ./presentations/<slug>`. Never write outside the user's current working directory.

4. **Bootstrap from the ACME template** — `cp -R "${CLAUDE_SKILL_DIR}/templates/acme/." "./presentations/<slug>/"`. The trailing `/.` copies the contents (including `presentation.css` and `assets/`), not the folder itself.

5. **Customize the YAML** — use `Write` to replace `./presentations/<slug>/presentation.yml` with content adapted to the user's topic. Reuse the 8 types and respect their required fields (every `meta.*` field and slide-type field listed in SLIDE_TYPES.md is required — missing fields raise a Ruby `KeyError`).

6. **Render** — `Bash`: `ruby "${CLAUDE_SKILL_DIR}/scripts/render.rb" "./presentations/<slug>"`. The script prints the absolute output path to stdout.

7. **Report to the user** — print the absolute path to `presentation.rendered.html` and suggest: `open <path>` (macOS) or `xdg-open <path>` (Linux). Mention that they can edit `presentation.yml` or `presentation.css` and re-run step 6 to update.

## Re-render only

If the user asks to update an existing deck (the directory already exists), skip steps 3–5 and run only step 6. Do not overwrite their `presentation.yml` unless they explicitly ask.

## Theming

The ACME template uses a neutral indigo/slate palette. To customize, edit the `:root` CSS variables at the top of `./presentations/<slug>/presentation.css` (colors, fonts). The rest of the stylesheet uses these variables. See README for variable names.

## Constraints

- **Closed type list**: only `title`, `landscape`, `journey`, `feature_screenshot`, `comparison`, `solves`, `options`, `closing`. Inventing a type raises `RuntimeError: Unknown slide type`.
- **Required fields**: every `.fetch()` call in the renderer is mandatory. SLIDE_TYPES.md marks optional fields explicitly.
- **`<br>` line breaks** work only in `closing.title`. Other text fields HTML-escape them. Use multiple slides or shorter copy elsewhere.
- **Assets**: keep image paths inside `./assets/` (relative to `presentation.yml`). Never reference `../` paths.
- **Viewport-fit**: each slide must fit in 100vh. The CSS handles it; just keep content concise per slide (≤6 bullets, ≤3 paragraphs, ≤10 lines code).

$ARGUMENTS
