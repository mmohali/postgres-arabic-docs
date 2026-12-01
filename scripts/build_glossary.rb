#!/usr/bin/env ruby
# frozen_string_literal: true

require "cgi"
require "json"
require "yaml"

ROOT = File.expand_path("..", __dir__)
GLOSSARY = File.join(ROOT, "glossary")
INPUT = File.join(GLOSSARY, "terms.yaml")
TEXT_USAGES = %w[translated preserve bilingual].freeze

def require_hash(parent, key, location)
  value = parent[key]
  raise "#{location}.#{key} must be an object" unless value.is_a?(Hash)

  value
end

def require_string(parent, key, location)
  value = parent[key]
  raise "#{location}.#{key} must be a non-empty string" unless value.is_a?(String) && !value.strip.empty?

  value
end

def require_string_array(parent, key, location)
  value = parent[key]
  valid = value.is_a?(Array) && value.all? { |item| item.is_a?(String) && !item.strip.empty? }
  raise "#{location}.#{key} must be an array of non-empty strings" unless valid
  raise "#{location}.#{key} contains duplicates" unless value.uniq.length == value.length

  value
end

def validate!(data)
  raise "Glossary root must be an object" unless data.is_a?(Hash)
  raise "version must be 1" unless data["version"] == 1
  raise "language must be ar" unless data["language"] == "ar"

  source = require_hash(data, "source", "root")
  %w[project version branch].each { |key| require_string(source, key, "source") }

  terms = data["terms"]
  raise "terms must be an array" unless terms.is_a?(Array)

  ids = []
  terms.each_with_index do |term, index|
    location = "terms[#{index}]"
    raise "#{location} must be an object" unless term.is_a?(Hash)

    id = require_string(term, "id", location)
    raise "#{location}.id has an invalid format" unless id.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/)
    ids << id

    english = require_hash(term, "english", location)
    require_string(english, "term", "#{location}.english")
    require_string_array(english, "aliases", "#{location}.english")

    arabic = require_hash(term, "arabic", location)
    preferred = require_string(arabic, "preferred", "#{location}.arabic")
    alternatives = require_string_array(arabic, "alternatives", "#{location}.arabic")
    raise "#{location}.arabic alternatives include the preferred term" if alternatives.include?(preferred)

    definition = require_hash(term, "definition", location)
    %w[en ar].each { |key| require_string(definition, key, "#{location}.definition") }

    guidance = require_hash(term, "guidance", location)
    %w[use avoid].each { |key| require_string(guidance, key, "#{location}.guidance") }
    text_usage = require_string(term, "text_usage", location)
    unless TEXT_USAGES.include?(text_usage)
      raise "#{location}.text_usage must be one of #{TEXT_USAGES.join(', ')}"
    end

    sources = term["sources"]
    raise "#{location}.sources must contain at least one source" unless sources.is_a?(Array) && !sources.empty?
    sources.each_with_index do |source_item, source_index|
      source_location = "#{location}.sources[#{source_index}]"
      raise "#{source_location} must be an object" unless source_item.is_a?(Hash)
      require_string(source_item, "kind", source_location)
      url = require_string(source_item, "url", source_location)
      raise "#{source_location}.url must use HTTPS" unless url.start_with?("https://")
    end
  end

  raise "Term IDs must be unique" unless ids.uniq.length == ids.length
end

def markdown_for(data)
  source = data.fetch("source")
  lines = [
    "<!-- Generated from terms.yaml by scripts/build_glossary.rb. Do not edit directly. -->",
    "# PostgreSQL Arabic Terminology",
    "",
    "Shared terminology for the Arabic translation of #{source['project']} #{source['version']} documentation.",
    "",
    "- Canonical source: [`terms.yaml`](terms.yaml)",
    "- Every published entry is approved through a merged pull request.",
    ""
  ]

  data.fetch("terms").each do |term|
    english = term.fetch("english")
    arabic = term.fetch("arabic")
    lines.concat([
      "## #{english['term']} — #{arabic['preferred']}",
      "",
      "- **ID:** `#{term['id']}`",
      "- **English aliases:** #{english['aliases'].empty? ? 'None' : english['aliases'].join(', ')}",
      "- **Arabic alternatives:** #{arabic['alternatives'].empty? ? 'None' : arabic['alternatives'].join('، ')}",
      "- **Text usage:** `#{term['text_usage']}`",
      "",
      "**English definition:** #{term.dig('definition', 'en')}",
      "",
      "<div lang=\"ar\" dir=\"rtl\">",
      "",
      "**التعريف:** #{term.dig('definition', 'ar')}",
      "",
      "**الاستخدام:** #{term.dig('guidance', 'use')}",
      "",
      "**تجنّب:** #{term.dig('guidance', 'avoid')}",
      "",
      "</div>",
      "",
      "**Sources:**"
    ])
    term.fetch("sources").each do |source_item|
      detail = [source_item["version"] && "version #{source_item['version']}", source_item["section"], source_item["file"], source_item["line"] && "line #{source_item['line']}"].compact.join(", ")
      label = detail.empty? ? source_item["kind"] : "#{source_item['kind']} (#{detail})"
      lines << "- [#{label}](#{source_item['url']})"
    end
    lines << ""
  end

  lines.join("\n")
end

def h(value)
  CGI.escapeHTML(value.to_s)
end

def html_for(data)
  source = data.fetch("source")
  cards = data.fetch("terms").map do |term|
    english = term.fetch("english")
    arabic = term.fetch("arabic")
    search = [term["id"], english["term"], *english["aliases"], arabic["preferred"], *arabic["alternatives"], term.dig("definition", "en"), term.dig("definition", "ar")].join(" ").downcase
    sources = term.fetch("sources").map { |item| %(<li><a href="#{h(item['url'])}">#{h(item['kind'])}</a></li>) }.join
    alternatives = arabic["alternatives"].empty? ? "لا توجد" : arabic["alternatives"].map { |item| h(item) }.join("، ")
    <<~CARD
      <article class="term" data-search="#{h(search)}">
        <div class="term-head">
          <div><span class="id">#{h(term['id'])}</span><h2>#{h(english['term'])}</h2></div>
        </div>
        <p class="arabic-term" lang="ar" dir="rtl">#{h(arabic['preferred'])}</p>
        <div class="definitions">
          <section><h3>Definition</h3><p>#{h(term.dig('definition', 'en'))}</p></section>
          <section lang="ar" dir="rtl"><h3>التعريف</h3><p>#{h(term.dig('definition', 'ar'))}</p></section>
        </div>
        <dl>
          <div><dt>Arabic alternatives</dt><dd lang="ar" dir="rtl">#{alternatives}</dd></div>
          <div><dt>Text usage</dt><dd>#{h(term['text_usage'])}</dd></div>
        </dl>
        <div class="guidance" lang="ar" dir="rtl"><p><strong>الاستخدام:</strong> #{h(term.dig('guidance', 'use'))}</p><p><strong>تجنّب:</strong> #{h(term.dig('guidance', 'avoid'))}</p></div>
        <details><summary>Sources</summary><ul>#{sources}</ul></details>
      </article>
    CARD
  end.join("\n")

  <<~HTML
    <!doctype html>
    <html lang="en" dir="ltr">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>PostgreSQL Arabic Terminology</title>
      <style>
        :root{--ink:#172f40;--muted:#5c6f7b;--blue:#245a7b;--line:#d8e2e5;--paper:#fff;--canvas:#f3f6f5}*{box-sizing:border-box}body{margin:0;background:var(--canvas);color:var(--ink);font:15px/1.55 system-ui,-apple-system,"Segoe UI",sans-serif}.shell{max-width:1080px;margin:auto;padding:36px 24px 60px}header{margin-bottom:26px}h1{font-size:clamp(28px,5vw,44px);letter-spacing:-.04em;margin:0 0 8px}.subtitle{color:var(--muted);margin:0}.tools{display:flex;gap:12px;flex-wrap:wrap;margin:24px 0}.tools label{display:flex;flex:1;min-width:250px;flex-direction:column;gap:5px;color:var(--muted);font-size:12px}input{width:100%;background:white;border:1px solid var(--line);border-radius:8px;color:var(--ink);font:inherit;height:44px;padding:8px 12px}.count{font-size:13px;color:var(--muted);margin-bottom:12px}.grid{display:grid;gap:16px}.term{background:var(--paper);border:1px solid var(--line);border-radius:14px;padding:22px}.term-head{display:flex;align-items:flex-start;justify-content:space-between;gap:16px}.term-head h2{margin:3px 0 0;font-size:23px}.id{color:var(--muted);font:11px ui-monospace,monospace}.arabic-term{color:var(--blue);font-family:"Geeza Pro","Noto Naskh Arabic",Tahoma,sans-serif;font-size:28px;margin:14px 0}.definitions{display:grid;grid-template-columns:1fr 1fr;gap:20px;border-block:1px solid var(--line);padding:14px 0}.definitions h3{font-size:11px;text-transform:uppercase;letter-spacing:.07em;color:var(--muted);margin:0 0 5px}.definitions p{margin:0}.definitions [dir=rtl]{font-family:"Geeza Pro","Noto Naskh Arabic",Tahoma,sans-serif;font-size:17px}dl{display:flex;gap:24px;flex-wrap:wrap;margin:16px 0}dl div{min-width:150px}dt{color:var(--muted);font-size:11px}dd{margin:2px 0 0}.guidance{background:#f4f8f9;border-radius:9px;padding:10px 14px;font-family:"Geeza Pro","Noto Naskh Arabic",Tahoma,sans-serif}.guidance p{margin:5px 0}details{margin-top:14px}summary{cursor:pointer;color:var(--blue);font-weight:650}a{color:var(--blue)}.empty{background:white;border:1px solid var(--line);border-radius:12px;padding:30px;text-align:center;color:var(--muted)}footer{color:var(--muted);font-size:12px;margin-top:24px}@media(max-width:700px){.definitions{grid-template-columns:1fr}.shell{padding:24px 14px}.term{padding:17px}}
      </style>
    </head>
    <body>
      <main class="shell">
        <header><h1>PostgreSQL Arabic Terminology</h1><p class="subtitle">Shared terminology for #{h(source['project'])} #{h(source['version'])} · <span lang="ar" dir="rtl">مصطلحات PostgreSQL العربية</span></p></header>
        <div class="tools"><label>Search English or Arabic<input id="search" type="search" placeholder="Database or قاعدة بيانات"></label></div>
        <p class="count" id="count"></p>
        <div class="grid" id="terms">#{cards}</div>
        <p class="empty" id="empty" hidden>No matching terms.</p>
        <footer>Generated from <code>terms.yaml</code>. Edit the YAML source, then run <code>ruby scripts/build_glossary.rb</code>.</footer>
      </main>
      <script>
        (() => { const search=document.querySelector('#search'),cards=[...document.querySelectorAll('.term')],count=document.querySelector('#count'),empty=document.querySelector('#empty'); function render(){const q=search.value.trim().toLocaleLowerCase();let shown=0;for(const card of cards){const visible=!q||card.dataset.search.toLocaleLowerCase().includes(q);card.hidden=!visible;if(visible)shown++;}count.textContent=`${shown} of ${cards.length} terms`;empty.hidden=shown!==0;}search.addEventListener('input',render);render();})();
      </script>
    </body>
    </html>
  HTML
end

data = YAML.safe_load(File.read(INPUT))
validate!(data)

json_data = data.merge("$schema" => "terms.schema.json")
json_output = JSON.pretty_generate(json_data).gsub(/\[\n\s*\]/, "[]")
File.write(File.join(GLOSSARY, "glossary.json"), json_output + "\n")
File.write(File.join(GLOSSARY, "glossary.md"), markdown_for(data))
File.write(File.join(GLOSSARY, "glossary.html"), html_for(data))

puts "Validated #{data.fetch('terms').length} term(s) from glossary/terms.yaml"
puts "Generated glossary/glossary.json, glossary/glossary.md, and glossary/glossary.html"
