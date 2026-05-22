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
              <div class="closing-email">#{h(meta.fetch('contact_email'))}</div>
              <div class="closing-url">#{h(meta.fetch('contact_url'))}</div>
            </div>
          </div>
        </div>
      </div>
    </section>
  HTML
end

# ---- dataviz helpers ---------------------------------------------------------

CHART_TONES = {
  'gold'    => 'var(--gold)',
  'neutral' => 'var(--txt-2)',
  'muted'   => 'var(--txt-3)',
}.freeze

def chart_color(tone)
  CHART_TONES[tone.to_s] || 'var(--txt-2)'
end

def fmt_num(v)
  v.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\1 ').reverse
end

def render_chart_table(chart)
  headers  = chart.fetch('headers')
  rows     = chart.fetch('rows')
  title_html = chart['title'] ? %(<div class="dv-chart-title">#{h(chart['title'])}</div>) : ''

  th_cells = headers.map { |col| "<th>#{h(col)}</th>" }.join
  tr_rows  = rows.map do |row|
    cls = case row['style']
          when 'subtotal' then ' class="dv-row-subtotal"'
          when 'total'    then ' class="dv-row-total"'
          when 'muted'    then ' class="dv-row-muted"'
          else ''
          end
    tds = row.fetch('values').map { |v| "<td>#{h(v.to_s)}</td>" }.join
    "<tr#{cls}><th scope=\"row\">#{h(row.fetch('label'))}</th>#{tds}</tr>"
  end.join

  <<~HTML
    <div class="dv-chart dv-table-wrap">
      #{title_html}
      <table class="dv-table">
        <thead><tr>#{th_cells}</tr></thead>
        <tbody>#{tr_rows}</tbody>
      </table>
    </div>
  HTML
end

def render_chart_bars(chart)
  bars  = chart.fetch('bars')
  max_v = bars.map { |b| b.fetch('value').to_f.abs }.max.to_f
  unit  = chart['unit'] || ''
  title_html = chart['title'] ? %(<div class="dv-chart-title">#{h(chart['title'])}</div>) : ''

  items = bars.map do |bar|
    pct   = max_v > 0 ? (bar.fetch('value').to_f.abs / max_v * 100).round(1) : 0
    color = chart_color(bar['tone'])
    val_label = "#{fmt_num(bar.fetch('value').to_f.abs)}#{unit}"
    <<~HTML
      <div class="dv-bar-row">
        <span class="dv-bar-label">#{h(bar.fetch('label'))}</span>
        <div class="dv-bar-track">
          <div class="dv-bar-fill" style="--w:#{pct}%; background:#{color};"></div>
        </div>
        <span class="dv-bar-val" style="color:#{color};">#{h(val_label)}</span>
      </div>
    HTML
  end.join

  <<~HTML
    <div class="dv-chart dv-bars-wrap">
      #{title_html}
      <div class="dv-bars">#{items}</div>
    </div>
  HTML
end

def render_chart_line(chart)
  points    = chart.fetch('points')
  vals      = points.map { |p| p.fetch('value').to_f }
  min_v     = vals.min
  max_v     = vals.max
  span      = (max_v - min_v).nonzero? || 1.0
  lo        = min_v - span * 0.12
  hi        = max_v + span * 0.12
  range     = hi - lo
  zero_line = chart.fetch('zero_line', false)
  unit      = chart['unit'] || ''

  w = 460; h_svg = 200
  pad_l = 20; pad_r = 20; pad_t = 38; pad_b = 32
  plot_w = w - pad_l - pad_r
  plot_h = h_svg - pad_t - pad_b
  n = points.length

  y_for = ->(v) { pad_t + plot_h - ((v - lo) / range * plot_h) }
  x_for = ->(i) { pad_l + (n > 1 ? i.to_f / (n - 1) * plot_w : plot_w / 2.0) }

  grid_svg = (1..3).map { |i|
    gy = (pad_t + plot_h * i / 4.0).round(1)
    %(<line class="dv-line-grid" x1="#{pad_l}" y1="#{gy}" x2="#{w - pad_r}" y2="#{gy}" />)
  }.join

  zero_svg = ''
  if zero_line && lo < 0 && hi > 0
    zy = y_for.call(0).round(1)
    zero_svg = %(<line class="dv-line-zero" x1="#{pad_l}" y1="#{zy}" x2="#{w - pad_r}" y2="#{zy}" />)
  end

  coords = points.each_with_index.map { |pt, i| [x_for.call(i).round(1), y_for.call(pt.fetch('value').to_f).round(1)] }
  path_d = coords.each_with_index.map { |(cx, cy), i| "#{i == 0 ? 'M' : 'L'}#{cx},#{cy}" }.join(' ')
  bottom_y = (pad_t + plot_h).round(1)
  area_d   = path_d + " L#{coords.last[0]},#{bottom_y} L#{coords.first[0]},#{bottom_y} Z"

  grad_id = "dvlg#{chart.object_id.abs}"

  dots = coords.each_with_index.map do |(cx, cy), i|
    v = vals[i]
    raw = fmt_num(v.to_i)
    val_str = (v >= 0 ? "+#{raw}" : raw.to_s) + unit
    above = cy > pad_t + plot_h * 0.45
    lbl_y = above ? (cy - 12).round(1) : (cy + 17).round(1)
    tip = "#{points[i].fetch('label')}: #{val_str}"
    <<~SVG
      <g class="dv-line-point" data-tip="#{h(tip)}">
        <circle class="dv-line-dot-ring" cx="#{cx}" cy="#{cy}" r="8" />
        <circle class="dv-line-dot" cx="#{cx}" cy="#{cy}" r="3.5" />
        <text class="dv-line-val" x="#{cx}" y="#{lbl_y}" text-anchor="middle">#{h(val_str)}</text>
        <title>#{h(tip)}</title>
      </g>
    SVG
  end.join

  xlabels = coords.each_with_index.map do |(cx, _), i|
    "<text class=\"dv-line-xlabel\" x=\"#{cx}\" y=\"#{h_svg - 5}\" text-anchor=\"middle\">#{h(points[i].fetch('label'))}</text>"
  end.join

  title_html = chart['title'] ? %(<div class="dv-chart-title">#{h(chart['title'])}</div>) : ''

  <<~HTML
    <div class="dv-chart dv-line-wrap">
      #{title_html}
      <svg class="dv-line-svg" viewBox="0 0 #{w} #{h_svg}">
        <defs>
          <linearGradient id="#{grad_id}" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stop-color="var(--gold)" stop-opacity="0.4"/>
            <stop offset="60%" stop-color="var(--gold)" stop-opacity="0.1"/>
            <stop offset="100%" stop-color="var(--gold)" stop-opacity="0"/>
          </linearGradient>
        </defs>
        #{grid_svg}
        <path class="dv-line-area" d="#{area_d}" fill="url(##{grad_id})" />
        #{zero_svg}
        <path class="dv-line-path" d="#{path_d}" />
        #{dots}
        #{xlabels}
      </svg>
    </div>
  HTML
end

def render_chart_share(chart)
  segments = chart.fetch('segments')
  total    = segments.sum { |s| s.fetch('value').to_f }
  r = 52; cx = 70; cy = 70
  circ  = 2 * Math::PI * r
  offset = 0.0

  dominant  = segments.max_by { |s| s.fetch('value').to_f }
  dom_pct   = (dominant.fetch('value').to_f / total * 100).round(0)
  dom_color = chart_color(dominant['tone'])

  segs_svg = segments.map do |seg|
    pct     = seg.fetch('value').to_f / total
    dash    = (pct * circ).round(2)
    gap     = (circ - dash).round(2)
    rot     = -90 + (offset / total * 360)
    color   = chart_color(seg['tone'])
    seg_pct = (seg.fetch('value').to_f / total * 100).round(0)
    tip     = "#{h(seg.fetch('label'))} : #{seg_pct}%"
    offset += seg.fetch('value').to_f
    %(<circle class="dv-share-seg" r="#{r}" cx="#{cx}" cy="#{cy}" stroke="#{color}" stroke-dasharray="#{dash} #{gap}" transform="rotate(#{rot.round(2)}, #{cx}, #{cy})" data-tip="#{tip}"><title>#{tip}</title></circle>)
  end.join

  legend = segments.map do |seg|
    pct_label = (seg.fetch('value').to_f / total * 100).round(0)
    color = chart_color(seg['tone'])
    <<~HTML
      <div class="dv-share-legend-item">
        <span class="dv-share-dot" style="background:#{color};"></span>
        <span class="dv-share-lbl">#{h(seg.fetch('label'))}</span>
        <span class="dv-share-pct" style="color:#{color};">#{pct_label}%</span>
      </div>
    HTML
  end.join

  title_html = chart['title'] ? %(<div class="dv-chart-title">#{h(chart['title'])}</div>) : ''
  hole_r = (r * 0.54).round

  <<~HTML
    <div class="dv-chart dv-share-wrap">
      #{title_html}
      <div class="dv-share-inner">
        <svg class="dv-share-svg" viewBox="0 0 140 140">
          <circle class="dv-share-bg" r="#{r}" cx="#{cx}" cy="#{cy}" />
          #{segs_svg}
          <circle class="dv-share-hole" r="#{hole_r}" cx="#{cx}" cy="#{cy}" />
          <text class="dv-share-center-pct" x="#{cx}" y="#{cy - 4}" text-anchor="middle" style="fill:#{dom_color};">#{dom_pct}%</text>
          <text class="dv-share-center-lbl" x="#{cx}" y="#{cy + 13}" text-anchor="middle">#{h(dominant.fetch('label'))}</text>
        </svg>
        <div class="dv-share-legend">#{legend}</div>
      </div>
    </div>
  HTML
end

def render_dataviz_slide(slide)
  charts = slide.fetch('charts')
  charts_html = charts.map { |c|
    case c.fetch('kind')
    when 'table' then render_chart_table(c)
    when 'bars'  then render_chart_bars(c)
    when 'line'  then render_chart_line(c)
    when 'share' then render_chart_share(c)
    else raise "Unknown chart kind: #{c.fetch('kind')}"
    end
  }.join

  grid_mod = charts.length == 1 ? 'dv-single' : 'dv-multi'

  <<~HTML
    <section class="slide #{slide.fetch('classes', []).join(' ')}" id="#{h(slide.fetch('id'))}">
      <div class="slide-content">
        <div class="content-inner">
          <div class="slide-label reveal d1">#{h(slide.fetch('label'))}</div>
          <h2 class="slide-title reveal d2">#{h(slide.fetch('title'))}</h2>
          #{render_gold_bar}
          <div class="dv-grid #{grid_mod} reveal d3">#{charts_html}</div>
        </div>
      </div>
    </section>
  HTML
end

# ---- slide dispatch ----------------------------------------------------------

sections = slides.map do |slide|
  case slide.fetch('type')
  when 'title' then render_title_slide(slide, meta)
  when 'landscape' then render_landscape_slide(slide)
  when 'journey' then render_journey_slide(slide)
  when 'feature_screenshot' then render_feature_screenshot_slide(slide)
  when 'comparison' then render_comparison_slide(slide)
  when 'solves' then render_solves_slide(slide)
  when 'options'  then render_options_slide(slide, meta)
  when 'dataviz'  then render_dataviz_slide(slide)
  when 'closing'  then render_closing_slide(slide, meta)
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
    <link href="https://fonts.googleapis.com/css2?family=DM+Serif+Display:ital@0;1&family=Inter:wght@300;400;500;600&family=Noto+Sans:wght@400;500;600&family=Noto+Sans+Mono:wght@400;500&display=swap" rel="stylesheet" />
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

      // Data tooltip
      (function() {
        var tip = document.createElement('div');
        tip.id = 'dv-tip';
        document.body.appendChild(tip);
        document.querySelectorAll('[data-tip]').forEach(function(el) {
          el.style.cursor = 'default';
          el.addEventListener('mouseenter', function() {
            tip.textContent = el.dataset.tip;
            tip.classList.add('dv-tip-on');
          });
          el.addEventListener('mousemove', function(e) {
            tip.style.left = (e.clientX + 14) + 'px';
            tip.style.top  = (e.clientY - 38) + 'px';
          });
          el.addEventListener('mouseleave', function() {
            tip.classList.remove('dv-tip-on');
          });
        });
      })();

      updateUI();
      if (slides[0]) slides[0].classList.add('visible');
    })();
    </script>
  </body>
  </html>
HTML

File.write(OUTPUT_PATH, html)
puts OUTPUT_PATH
