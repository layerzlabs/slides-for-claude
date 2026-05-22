#!/usr/bin/env ruby
# frozen_string_literal: true

require 'yaml'
require 'cgi'
require 'fileutils'

DECK_DIR = File.expand_path(ARGV[0] || Dir.pwd)
abort "Error: directory not found: #{DECK_DIR}" unless File.directory?(DECK_DIR)
SOURCE_PATH = File.join(DECK_DIR, 'presentation.yml')
OUTPUT_PATH = File.join(DECK_DIR, 'presentation.rendered.html')
abort "Error: presentation.yml not found in #{DECK_DIR}" unless File.exist?(SOURCE_PATH)

deck = YAML.load_file(SOURCE_PATH)
meta = deck.fetch('meta')
slides = deck.fetch('slides')

def h(text)
  CGI.escapeHTML(text.to_s)
end

def inline(text)
  h(text).gsub('&lt;br&gt;', '<br>')
end

def render_icon(kind)
  case kind
  when 'sync'
    <<~HTML
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
        <path d="M23 4v6h-6"></path><path d="M1 20v-6h6"></path>
        <path d="M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15"></path>
      </svg>
    HTML
  when 'grid'
    <<~HTML
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
        <rect x="3" y="3" width="18" height="18" rx="2"></rect><line x1="3" y1="9" x2="21" y2="9"></line>
        <line x1="9" y1="21" x2="9" y2="9"></line>
      </svg>
    HTML
  when 'clock'
    <<~HTML
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
        <circle cx="12" cy="12" r="10"></circle>
        <polyline points="12 6 12 12 16 14"></polyline>
      </svg>
    HTML
  else
    <<~HTML
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
        <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
        <polyline points="9 12 11 14 15 10"></polyline>
      </svg>
    HTML
  end
end

def render_gold_bar
  '<div class="gold-bar reveal d2"></div>'
end

def render_title_slide(slide, meta)
  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="orb orb-1"></div>
      <div class="orb orb-2"></div>
      <div class="orb orb-3"></div>
      <div class="title-body">
        <div class="eyebrow reveal d1">#{h(slide.fetch('eyebrow'))}</div>
        <h1 class="reveal d2">#{h(slide.fetch('title'))}<span class="hl">#{h(slide.fetch('title_highlight'))}</span></h1>
        <p class="stitle reveal d3">#{h(slide.fetch('subtitle'))}</p>
        <div class="footer reveal d4">
          <div class="spk-row">
            <img class="photo" src="#{h(meta.dig('presenter', 'photo'))}" alt="#{h(meta.dig('presenter', 'name'))}" />
            <div class="spk-info">
              <span class="spk-name">#{h(meta.dig('presenter', 'name'))}</span>
              #{meta.dig('presenter', 'role_lines').map { |line| %(<span class="spk-role">#{h(line)}</span>) }.join}
            </div>
          </div>
          <div class="evt-logo">
            <img class="logo-img" src="#{h(meta.fetch('brand_logo'))}" alt="Layerz" />
            <div class="evt-txt">#{h(meta.fetch('deck_name'))}<br>#{h(meta.fetch('event_date'))}</div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

def render_landscape_slide(slide)
  rows = slide.fetch('adoption_rows').map.with_index do |row, idx|
    tone_class = row['tone'] == 'gold' ? ' gold-row' : ''
    pct_style = row['tone'] == 'gold' ? ' style="color:var(--gold); font-weight:600;"' : ''
    fn_style = row['tone'] == 'gold' ? ' style="color:var(--gold); font-weight:500;"' : ''
    bar_bg = row['tone'] == 'gold' ? 'var(--gold)' : 'rgba(155,155,155,0.28)'
    delay_class = "d#{idx + 3}"
    <<~HTML
      <div class="gap-ctx-row reveal #{delay_class}">
        <span class="gap-ctx-fn"#{fn_style}>#{h(row.fetch('label'))}</span>
        <div class="gap-ctx-track"><div class="gap-ctx-bar" style="--w:#{row.fetch('value')}%; background:#{bar_bg};"></div></div>
        <span class="gap-ctx-pct"#{pct_style}>#{h(row.fetch('value'))}%</span>
      </div>
    HTML
  end.join

  left = slide.fetch('left')
  right = slide.fetch('right')
  left_num_style = left['tone'] == 'gold' ? 'color:var(--gold);' : 'color:var(--txt-2);'
  right_num_style = right['tone'] == 'gold' ? 'color:var(--gold);' : 'color:var(--txt-2);'
  right_label_style = right['tone'] == 'gold' ? ' style="color:var(--gold);"' : ''

  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="slide-title reveal d2">#{h(slide.fetch('title'))}</h2>
          #{render_gold_bar}
          <div class="gap-split reveal d3">
            <div class="gap-split-col gap-split-left">
              <div class="gap-split-label">#{h(left.fetch('label'))}</div>
              <div class="gap-split-num" style="#{left_num_style}">#{h(left.fetch('number'))}</div>
              <div class="gap-split-sub">#{h(left.fetch('sublabel'))}</div>
              <div class="gap-split-source">#{h(left.fetch('source'))}</div>
            </div>
            <div class="gap-split-arrow">→</div>
            <div class="gap-split-col gap-split-right">
              <div class="gap-split-label"#{right_label_style}>#{h(right.fetch('label'))}</div>
              <div class="gap-split-num" style="#{right_num_style}">#{h(right.fetch('number'))}</div>
              <div class="gap-split-sub">#{h(right.fetch('sublabel'))}</div>
              <div class="gap-split-source">#{h(right.fetch('source'))}</div>
            </div>
          </div>
          <div class="gap-context">
            <div class="gap-ctx-label reveal d4">#{h(slide.fetch('adoption_label'))}</div>
            <div class="gap-ctx-bars">
              #{rows}
            </div>
          </div>
          <div class="insight reveal d5">#{h(slide.fetch('insight'))}</div>
        </div>
      </div>
    </section>
  HTML
end

def render_journey_slide(slide)
  body = slide.fetch('stages').map.with_index do |stage, idx|
    classes = ['evo-stage']
    classes << 'evo-current' if stage['current']
    tag_class = case stage['tag_kind']
                when 'done' then 'evo-tag-done'
                when 'here' then 'evo-tag-here'
                else 'evo-tag-future'
                end
    stage_html = <<~HTML
      <div class="#{classes.join(' ')}">
        <div class="evo-era">#{h(stage.fetch('era'))}</div>
        <div class="evo-label">#{h(stage.fetch('name'))}</div>
        <ul class="evo-items">
          #{stage.fetch('items').map { |item| "<li>#{h(item)}</li>" }.join}
        </ul>
        <div class="evo-tag #{tag_class}">#{h(stage.fetch('tag'))}</div>
      </div>
    HTML
    if idx < slide.fetch('stages').length - 1
      "#{stage_html}<div class=\"evo-divider\">→</div>"
    else
      stage_html
    end
  end.join

  note = slide.fetch('note')
  note_html = h(note).sub('Finance teams that start now won\'t be catching up.', '<strong>Finance teams that start now won&#39;t be catching up.</strong>')

  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="slide-title reveal d2">#{h(slide.fetch('title'))}</h2>
          #{render_gold_bar}
          <div class="evo-grid reveal d3">
            #{body}
          </div>
          <div class="evo-note reveal d4">#{note_html}</div>
        </div>
      </div>
    </section>
  HTML
end

def render_feature_screenshot_slide(slide)
  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="slide-title reveal d2">#{h(slide.fetch('title'))}</h2>
          #{render_gold_bar}
          <div class="cfe-layout reveal d3">
            <img class="cie-screenshot" src="#{h(slide.fetch('image'))}" alt="#{h(slide.fetch('image_alt'))}" />
            <div class="cfe-text">
              <ul class="cfe-bullets">
                #{slide.fetch('bullets').map { |item| %(<li class="cfe-bullet"><span class="chk-yes">✓</span><span>#{h(item)}</span></li>) }.join}
              </ul>
              <div class="cfe-contrast">
                #{h(slide.fetch('contrast_lead'))}<br>
                <strong>#{h(slide.fetch('contrast_strong'))}</strong>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

def render_compare_kind(kind)
  case kind
  when 'yes' then ['c-yes', '✓']
  when 'warn' then ['c-warn', '△']
  else ['c-no', '✕']
  end
end

def render_comparison_slide(slide)
  cols = slide.fetch('columns').map do |col|
    col_classes = ['comp3-col']
    col_classes << 'col-winner' if col['winner']
    <<~HTML
      <button class="#{col_classes.join(' ')}" type="button" aria-label="#{h(col.fetch('name'))}" data-flip-card>
        <div class="comp3-card">
          <div class="comp3-face comp3-front">
            <div class="comp3-logo-wrap">
              <img class="comp3-logo" src="#{h(col.fetch('logo'))}" alt="#{h(col.fetch('name'))}" />
            </div>
          </div>
          <div class="comp3-face comp3-back">
            <div class="comp3-head">
              <div class="comp3-logo-wrap">
                <img class="comp3-logo" src="#{h(col.fetch('logo'))}" alt="" />
              </div>
              <div class="comp3-name">#{h(col.fetch('name'))}</div>
            </div>
            <div class="comp3-rows">
              #{col.fetch('items').map do |item|
                  klass, symbol = render_compare_kind(item.fetch('kind'))
                  detail = item['detail'] ? %( <span class="comp3-warn">(#{h(item['detail'])})</span>) : ''
                  %(<div class="comp3-item"><span class="comp3-chk #{klass}">#{symbol}</span><span>#{h(item.fetch('text'))}#{detail}</span></div>)
                end.join}
            </div>
          </div>
        </div>
      </button>
    HTML
  end.join

  prompt_text = slide.fetch('prompt')
  copy_label = slide['prompt_copy_label'] || 'Copy'

  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="slide-title reveal d2">#{h(slide.fetch('title'))}</h2>
          #{render_gold_bar}
          <div class="demo-bar reveal d3">
            <div class="demo-prompt" data-copy-text="#{h(prompt_text)}">
              <button class="demo-copy-btn" type="button" data-copy-btn data-copy-label="#{h(copy_label)}" aria-label="#{h(copy_label)} prompt">
                <svg class="icon-copy" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                  <rect x="9" y="9" width="10" height="10" rx="2"></rect>
                  <path d="M15 9V7a2 2 0 0 0-2-2H7a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h2"></path>
                </svg>
                <svg class="icon-check" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                  <path d="M20 6 9 17l-5-5"></path>
                </svg>
              </button>
              <span class="demo-prompt-lbl">#{h(slide.fetch('prompt_label'))}</span>
              <div class="demo-prompt-body">#{h(prompt_text)}</div>
            </div>
          </div>
          <div class="demo-copy-status-wrap" aria-live="polite">
            <span class="demo-copy-status" data-copy-status></span>
          </div>
          <div class="comp3-grid reveal d4">
            #{cols}
          </div>
        </div>
      </div>
    </section>
  HTML
end

def render_solves_slide(slide)
  cards = slide.fetch('cards').map do |card|
    <<~HTML
      <div class="solve-card">
        <div class="solve-icon">#{render_icon(card.fetch('icon'))}</div>
        <div class="solve-body">
          <div class="solve-problem">#{h(card.fetch('problem'))}</div>
          <div class="solve-answer">#{h(card.fetch('answer'))}</div>
        </div>
      </div>
    HTML
  end.join

  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="slide-title reveal d2">#{h(slide.fetch('title'))}</h2>
          #{render_gold_bar}
          <div class="solves-grid reveal d3">
            #{cards}
          </div>
          <div class="insight reveal d4">#{h(slide.fetch('insight'))}</div>
        </div>
      </div>
    </section>
  HTML
end

def render_options_slide(slide, meta)
  plans = slide.fetch('plans').map do |plan|
    classes = ['opt-card']
    classes << 'opt-deep' if plan['highlight']
    regular_price = plan['regular_price'] ? %( &nbsp;<span class="opt-regular">#{h(plan['regular_price'])}</span>) : ''
    <<~HTML
      <div class="#{classes.join(' ')}">
        <div class="opt-num">#{h(plan.fetch('tier'))}</div>
        <div class="opt-title">#{h(plan.fetch('title'))}</div>
        <div class="opt-price">
          #{h(plan.fetch('price'))}#{regular_price}
          <span class="opt-price-note">#{h(plan.fetch('note'))}</span>
        </div>
        <ul class="opt-features">
          #{plan.fetch('features').map { |feature| %(<li class="opt-feature">#{h(feature)}</li>) }.join}
        </ul>
      </div>
    HTML
  end.join

  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="slide-title reveal d2">#{h(slide.fetch('title'))}</h2>
          #{render_gold_bar}
          <div class="options-row reveal d3">
            #{plans}
          </div>
          <div class="s7-footer reveal d4">
            <div class="s7-contact">
              <div class="s7-contact-url">#{h(meta.fetch('contact_url'))}</div>
              <div>#{h(meta.fetch('contact_email'))}</div>
            </div>
            <div class="s7-qr">
              <img class="s7-qr-img" src="#{h(meta.fetch('qr_image'))}" alt="QR code" />
              <div class="s7-qr-label">Scan to start</div>
            </div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

def render_closing_slide(slide, meta)
  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="closing-quote reveal d2">#{inline(slide.fetch('title'))}</h2>
          <div class="closing-bottom reveal d3">
            <div class="closing-contact">
              <div class="closing-role">#{h(slide.fetch('contact_label'))}:</div>
              <div class="closing-email"><span>#{h(meta.fetch('contact_email'))}</span></div>
            </div>
            <div class="closing-qr">
              <img class="closing-qr-img" src="#{h(meta.fetch('qr_image'))}" alt="QR code" />
              <div class="closing-qr-label" style="color:var(--gold);font-weight:500;">#{h(meta.fetch('contact_url'))}</div>
            </div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

sections = slides.map do |slide|
  case slide.fetch('type')
  when 'title' then render_title_slide(slide, meta)
  when 'landscape' then render_landscape_slide(slide)
  when 'journey' then render_journey_slide(slide)
  when 'feature_screenshot' then render_feature_screenshot_slide(slide)
  when 'comparison' then render_comparison_slide(slide)
  when 'solves' then render_solves_slide(slide)
  when 'options' then render_options_slide(slide, meta)
  when 'closing' then render_closing_slide(slide, meta)
  else
    raise "Unknown slide type: #{slide.fetch('type')}"
  end
end.join("\n\n")

html = <<~HTML
  <!DOCTYPE html>
  <html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>#{h(meta.fetch('page_title'))}</title>
    <meta name="description" content="#{h(meta.fetch('description'))}" />
    <link rel="icon" href="#{h(meta.fetch('brand_logo'))}" type="image/png" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;500;600&family=Inter:wght@300;400;500;600&family=Noto+Sans:wght@400;500;600&family=Noto+Sans+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="./presentation.css" />
  </head>
  <body>
    <div id="progress"></div>
    <div id="counter"></div>
    <button class="nav-btn" id="btn-prev" aria-label="Previous slide">↑</button>
    <button class="nav-btn" id="btn-next" aria-label="Next slide">↓</button>
    <div id="slide-dots" aria-label="Slide navigation"></div>

    #{sections}

    <script>
    (function () {
      const slides = Array.from(document.querySelectorAll('.slide'));
      const total  = slides.length;
      const bar    = document.getElementById('progress');
      const ctr    = document.getElementById('counter');
      const btnP   = document.getElementById('btn-prev');
      const btnN   = document.getElementById('btn-next');
      const dotsEl = document.getElementById('slide-dots');
      let cur = 0;

      slides.forEach((_, i) => {
        const d = document.createElement('button');
        d.className = 'slide-dot';
        d.setAttribute('aria-label', 'Slide ' + (i + 1));
        d.addEventListener('click', () => goTo(i));
        dotsEl.appendChild(d);
      });

      const obs = new IntersectionObserver(entries => {
        entries.forEach(e => {
          if (e.isIntersecting) {
            e.target.classList.add('visible');
            cur = slides.indexOf(e.target);
            updateUI();
          } else {
            e.target.classList.remove('visible');
          }
        });
      }, { threshold: 0.5 });

      slides.forEach(s => obs.observe(s));

      function updateUI() {
        bar.style.width = (cur / Math.max(total - 1, 1) * 100) + '%';
        ctr.textContent = (cur + 1) + ' / ' + total;
        dotsEl.querySelectorAll('.slide-dot').forEach((d, i) => d.classList.toggle('active', i === cur));
        document.body.classList.toggle('on-light-slide', cur > 0 && cur < total - 1);
      }

      function goTo(idx) {
        if (idx < 0 || idx >= total) return;
        slides[idx].scrollIntoView({ behavior: 'smooth', block: 'start' });
      }

      document.addEventListener('keydown', e => {
        if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;
        const fwd = ['ArrowRight','ArrowDown',' ','PageDown'];
        const bwd = ['ArrowLeft','ArrowUp','PageUp'];
        if (fwd.includes(e.key)) { e.preventDefault(); goTo(cur + 1); }
        else if (bwd.includes(e.key)) { e.preventDefault(); goTo(cur - 1); }
        else if (e.key === 'Home') { e.preventDefault(); goTo(0); }
        else if (e.key === 'End')  { e.preventDefault(); goTo(total - 1); }
      });

      btnP.addEventListener('click', () => goTo(cur - 1));
      btnN.addEventListener('click', () => goTo(cur + 1));

      let wheelCooldown = false;
      document.addEventListener('wheel', e => {
        if (wheelCooldown) return;
        wheelCooldown = true;
        setTimeout(() => { wheelCooldown = false; }, 800);
        if (e.deltaY > 30) goTo(cur + 1);
        else if (e.deltaY < -30) goTo(cur - 1);
      }, { passive: true });

      let ty0 = 0, tx0 = 0;
      document.addEventListener('touchstart', e => {
        ty0 = e.touches[0].clientY;
        tx0 = e.touches[0].clientX;
      }, { passive: true });
      document.addEventListener('touchend', e => {
        const dy = ty0 - e.changedTouches[0].clientY;
        const dx = tx0 - e.changedTouches[0].clientX;
        if (Math.abs(dy) > Math.abs(dx) && Math.abs(dy) > 50) {
          if (dy > 0) goTo(cur + 1);
          else goTo(cur - 1);
        }
      }, { passive: true });

      async function copyText(text) {
        if (navigator.clipboard && window.isSecureContext) {
          await navigator.clipboard.writeText(text);
          return;
        }

        const area = document.createElement('textarea');
        area.value = text;
        area.setAttribute('readonly', '');
        area.style.position = 'fixed';
        area.style.opacity = '0';
        area.style.pointerEvents = 'none';
        document.body.appendChild(area);
        area.select();

        if (!document.execCommand('copy')) {
          document.body.removeChild(area);
          throw new Error('Copy failed');
        }

        document.body.removeChild(area);
      }

      document.querySelectorAll('[data-copy-btn]').forEach(btn => {
        let resetTimer;
        btn.addEventListener('click', async () => {
          const bar = btn.closest('.demo-bar');
          const promptEl = bar && bar.querySelector('.demo-prompt');
          const statusWrap = bar && bar.nextElementSibling;
          const statusEl = statusWrap && statusWrap.querySelector('[data-copy-status]');
          if (!promptEl) return;

          try {
            await copyText(promptEl.dataset.copyText || promptEl.innerText.trim());
            btn.classList.add('is-copied');
            if (statusEl) statusEl.textContent = 'Prompt copied';
          } catch (err) {
            btn.classList.remove('is-copied');
            if (statusEl) statusEl.textContent = 'Copy failed';
          }

          window.clearTimeout(resetTimer);
          resetTimer = window.setTimeout(() => {
            btn.classList.remove('is-copied');
            if (statusEl) statusEl.textContent = '';
          }, 1800);
        });
      });

      document.querySelectorAll('[data-flip-card]').forEach(card => {
        card.addEventListener('click', e => {
          if (e.target.closest('.comp3-back')) {
            card.classList.toggle('is-flipped');
            return;
          }
          card.classList.toggle('is-flipped');
        });

        card.addEventListener('keydown', e => {
          if (e.key === 'Enter' || e.key === ' ') {
            e.preventDefault();
            card.classList.toggle('is-flipped');
          }
        });
      });

      updateUI();
      if (slides[0]) slides[0].classList.add('visible');
    })();
    </script>
  </body>
  </html>
HTML

File.write(OUTPUT_PATH, html)
puts OUTPUT_PATH
