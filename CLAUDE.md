# slides-for-claude — agent briefing

Plugin Claude Code de [Layerz Labs](https://layerz.cc) qui génère des présentations HTML autonomes depuis un YAML + CSS via un script Ruby.

## What this is (and isn't)

**Is** — a self-contained Claude Code skill (`layerz-slides`) packaged as a plugin. The skill ships its own renderer (`render.rb`, Ruby stdlib only), templates, and assets. Zero JS dependencies in the output HTML.

**Isn't** — a generic slide framework. The renderer accepts a closed list of 8 slide types (`title`, `landscape`, `journey`, `feature_screenshot`, `comparison`, `solves`, `options`, `closing`). Inventing a new type raises `RuntimeError`. To add a type, edit `render.rb` directly.

## Positioning

This is the 2nd plugin under `layerzlabs/` on GitHub, alongside [`layerz-for-claude`](https://github.com/layerzlabs/layerz-for-claude). Together they form the **Layerz Labs** family — small focused plugins for the agent-finance ecosystem. The marketplace manifest is **shared**: it lives in `layerz-for-claude/.claude-plugin/marketplace.json` and lists both plugins, each pointing to its own repo.

So **this repo has no `marketplace.json` locally**. Just `.claude-plugin/plugin.json`. When publishing a new version, you must also bump the entry in the marketplace manifest of `layerz-for-claude`.

## Architecture

```
slides-for-claude/
├── .claude/skills/layerz-slides → ../../skills/layerz-slides   (symlink)
├── .claude-plugin/plugin.json
├── skills/
│   └── layerz-slides/                ← SINGLE SOURCE OF TRUTH
│       ├── SKILL.md                  (what Claude reads)
│       ├── SLIDE_TYPES.md            (reference, loaded on-demand)
│       ├── EXAMPLES.md               (YAML snippets, loaded on-demand)
│       ├── scripts/render.rb         (Ruby renderer, ARGV[0] = deck dir)
│       └── templates/acme/           (starter template: Acme Vision SaaS Series A)
├── README.md, LICENSE, .gitignore
```

**Key invariant**: everything the skill needs lives inside `skills/layerz-slides/`. Paths in SKILL.md use `${CLAUDE_SKILL_DIR}` (resolves to the skill dir regardless of install mode), never `${CLAUDE_PLUGIN_ROOT}`. This is what makes the skill installable 4 ways without code changes.

**The symlink**: `.claude/skills/layerz-slides` → `../../skills/layerz-slides`. Git stores it as mode `120000`. Purpose: cloning the repo and running `claude` inside it auto-discovers the skill (project-level convention). Don't replace with a copy — that would silently divergre.

## Install modes (covered in README)

1. **Clone + `claude`** — symlink does the work, no install command
2. **Plugin marketplace** — via `layerzlabs/layerz-for-claude`
3. **Personal skill** — copy `skills/layerz-slides/` into `~/.claude/skills/`
4. **Project skill** — copy `skills/layerz-slides/` into `<project>/.claude/skills/`

All four expose the same `/layerz-slides` command.

## Renderer contract (non-obvious from reading the code)

- **All `.fetch()` calls in `render.rb` are required** (no default). Missing a key in `presentation.yml` raises `KeyError` with the field name at render time. Audit the template against `grep -n 'fetch(' render.rb` after any schema change.
- **`<br>` asymmetry**: only `closing.title` interprets `<br>` as a line break (via `inline()` helper that un-escapes after `h()`). Every other text field HTML-escapes `<br>` and you'll see the literal tag. Documented in EXAMPLES.md.
- **Fonts**: loaded from Google Fonts CDN at render time (Playfair Display, Inter, Noto Sans, Noto Sans Mono). Offline rendering still works with system fallbacks.
- **Images**: never embedded as base64. Stay as `<img src="./assets/...">` relative references. The deck must remain self-contained inside its own folder — **no `../` paths** (the original AMT source used them; we deliberately don't).
- **Output filename**: always `presentation.rendered.html` next to `presentation.yml`. The script `puts` the absolute path on stdout — skills downstream capture that.

## Template conventions

- **ACME = neutral indigo/slate palette**, not Layerz gold. Reason: signals to users "this is your brand to define" and prevents the Layerz brand from leaking into unrelated decks. The original gold (#C8A74D) source lives separately in `/Users/imini/Code/prez/AMT/`.
- **Asset placeholders** are SVGs with visible "PLACEHOLDER" text where it makes sense (portrait, product). Encourages users to replace them.
- **All asset paths in `templates/acme/presentation.yml` are `./assets/*.svg`** — strictly self-contained inside the template folder.
- **Adding a template**: copy `templates/acme/` to `templates/<name>/`, swap content. Tomorrow we could ship `templates/board-update/`, `templates/conf-talk/`, `templates/pricing-review/`. The skill currently bootstraps from ACME only — to support multiple templates, add a parameter and update SKILL.md step 4.

## Local verification before push

The smoke test that's worth running after any change:

```bash
rm -rf /tmp/slides-test
cp -R /Users/imini/Code/slides/skills/layerz-slides/templates/acme /tmp/slides-test
ruby /Users/imini/Code/slides/skills/layerz-slides/scripts/render.rb /tmp/slides-test
open /tmp/slides-test/presentation.rendered.html
```

Checks: no `KeyError`, HTML generates, navigation works in browser, palette stays indigo (no gold leak), all 8 slides render. Takes 20 seconds.

For end-to-end testing of the skill itself (the `/layerz-slides` flow), launch Claude Code in a scratch dir (`/tmp/user-project`) where the skill is installed (any of the 4 modes) and invoke `/layerz-slides ...`. Verify the deck lands in `./presentations/<slug>/` of that scratch dir.

## What NOT to do

- **Don't put real client content** (decks, emails, names) in the repo. The original AMT (American Towers) deck stays in `/Users/imini/Code/prez/` permanently. This repo is public-eligible from day one.
- **Don't add Ruby gem dependencies**. Stdlib only (`yaml`, `cgi`, `fileutils`). Adding a `Gemfile` breaks the "Ruby 2.7+ and you're done" promise.
- **Don't create a local `marketplace.json`**. The marketplace is shared via `layerz-for-claude`.
- **Don't replace `.claude/skills/layerz-slides` with a copy** of the skill directory. Keep the symlink — it's the entire point of the testability story.
- **Don't add `${CLAUDE_PLUGIN_ROOT}`** anywhere. The skill is meant to be install-mode-agnostic; `${CLAUDE_SKILL_DIR}` is the only path env var to use.
- **Don't paywall, license-restrict, or add telemetry**. MIT, free, no callbacks home.

## Audience and use cases

Primary user (today): **Arthur Dodin** — co-fondateur potentiel de Layerz, équipe modélisation chez 2Cfinance. Use case: générer rapidement des présentations pour ses clients.

Secondary: **ICP 06** (tech-savvy financiers IA — Arnaud Lemaire, Valère Adril type), **ICP 04** (M&A advisory analysts), and any Claude Code user who needs a quick HTML deck. The plugin is meant to lower the barrier from "I need slides" to "I have a navigable HTML file" to ~60 seconds.

## Project history (terse)

- Created May 2026 as the 2nd plugin in the Layerz Labs family
- Origin: internal slide tool used for Layerz presentations (Anthony's AMT/American Towers deck source, kept private)
- Decision log: option B refactor (skill self-contained) chosen over plugin-rooted paths to support all 4 install modes
- Plan archive: `/Users/imini/.claude/plans/cr-e-un-plan-le-tingly-kurzweil.md`

## Quick commands

```bash
# Sanity check renderer syntax
ruby -c skills/layerz-slides/scripts/render.rb

# Find every required YAML field
grep -nE "fetch\(['\"]" skills/layerz-slides/scripts/render.rb | sort -u

# Render the ACME template to /tmp for visual check
cp -R skills/layerz-slides/templates/acme /tmp/slides-test \
  && ruby skills/layerz-slides/scripts/render.rb /tmp/slides-test \
  && open /tmp/slides-test/presentation.rendered.html

# Validate the symlink is intact
test -L .claude/skills/layerz-slides && echo "symlink OK" || echo "BROKEN"
```
