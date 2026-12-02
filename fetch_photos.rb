#!/usr/bin/env ruby
# frozen_string_literal: true
# Фото парфумів в ОДНОМУ стилі: флакон на білому тлі (як Valentino Born in Roma Uomo).
#
# Автоматична база (Open Beauty Facts) містить фото від звичайних людей, тому якість різна.
# Тому робота йде у 3 кроки з ручним відбором:
#
#   1) ruby fetch_photos.rb          — збирає кандидатів у папку photos_review/ і відкриває сторінку перегляду
#   2) у Finder ВИДАЛІТЬ із photos_review/ усі «погані» фото (коробка, сіре тло, розмите, чужий аромат).
#      Власні гарні фото можна просто покласти туди ж, назвавши <slug>.jpg (slug — назва SVG-файла).
#   3) ruby fetch_photos.rb --apply  — приводить решту до одного формату (800×1000, біле тло, по центру)
#                                       і встановлює на сайт. Для товарів без фото лишається намальований флакон.
require "net/http"
require "json"
require "uri"
require "fileutils"

ROOT    = __dir__
REVIEW  = File.join(ROOT, "photos_review")
APPLY   = ARGV.include?("--apply")
EXTS    = %w[jpg jpeg png webp].freeze
TARGETS = [File.join(ROOT, "own", "public", "images", "products")]
TARGETS << File.join(ROOT, "perfumeshop", "public", "images", "products") if Dir.exist?(File.join(ROOT, "perfumeshop", "public"))
TARGETS.each { |d| FileUtils.mkdir_p(d) }
FileUtils.mkdir_p(REVIEW)

seeds = File.read(File.join(ROOT, "own", "db", "seeds.rb"), encoding: "UTF-8")
items = seeds.scan(/\["([a-z0-9-]+)", "([^"]+)", "([^"]+)", "(?:male|female|unisex)"/)
abort "Не вдалося прочитати список товарів із own/db/seeds.rb" if items.empty?
SLUGS = items.map(&:first)

def photos_in(dir, slug = nil)
  Dir.glob(File.join(dir, "*")).select do |f|
    ext = File.extname(f).delete(".").downcase
    EXTS.include?(ext) && (slug.nil? ? SLUGS.include?(File.basename(f, ".*")) : File.basename(f, ".*") == slug)
  end
end


# ---------- генерація студійних SVG у єдиному стилі ----------
if ARGV.include?("--generate")
  STYLE_MAP = {
    "ysl-y" => ["#1b2d45", "#3b6998", "#181a1f", "#c5cad1", "sleek-y"],
    "valentino-born-in-roma-donna" => ["#f7c6d4", "#e38ba6", "#1d1c20", "#d4af6a", "studded"],
    "valentino-born-in-roma-donna-intense" => ["#b83b65", "#6e1b3a", "#18171b", "#d4af6a", "studded"],
    "valentino-born-in-roma-uomo" => ["#3a3842", "#1c1b21", "#161519", "#e598b5", "studded"],
    "valentino-born-in-roma-uomo-intense" => ["#2b2438", "#14101c", "#141318", "#c19a5b", "studded"],
    "chanel-coco-mademoiselle" => ["#f4c28c", "#d89252", "#faf7f2", "#e8d5b5", "square"],
    "chanel-bleu-de-chanel" => ["#132238", "#233d63", "#101622", "#9aa5b4", "square"],
    "dior-sauvage" => ["#162a4a", "#0c1629", "#14171f", "#b8c2cc", "round"],
    "chanel-chance-set" => ["#f7d0dc", "#e4a4b8", "#faf7f2", "#c19a5b", "gift-set"]
  }.freeze

  FAMILY_PALETTES = {
    "Східні"    => ["#c98a4b", "#7a461d", "#241b16", "#c19a5b"],
    "Квіткові"  => ["#f5c2d1", "#dc88a2", "#2e2428", "#c19a5b"],
    "Цитрусові" => ["#f7dc79", "#d9a726", "#262318", "#c19a5b"],
    "Фужерні"   => ["#8ab4c9", "#46758f", "#1b242b", "#c5cbd3"],
    "Деревні"   => ["#9e7b56", "#594129", "#211b15", "#c19a5b"]
  }.freeze

  require "digest"
  full_items = seeds.scan(/\["([a-z0-9-]+)",\s*"([^"]+)",\s*"([^"]+)",\s*"(male|female|unisex)",\s*"([^"]+)",\s*"([^"]+)"/)
  full_items.each do |slug, brand, name, _g, _k, family|
    sid = slug.gsub(/[^a-zA-Z0-9_-]/, "_")
    c1, c2, cap_c, accent_c, shape = STYLE_MAP.fetch(slug) {
      b1, b2, cp, ac = FAMILY_PALETTES.fetch(family, ["#d8c7b0", "#9e8568", "#2a221c", "#c19a5b"])
      idx = Digest::MD5.hexdigest(slug).to_i(16)
      [b1, b2, cp, ac, %w[square sleek-y round classic][idx % 4]]
    }
    short_brand = brand.upcase == "YVES SAINT LAURENT" ? "YSL" : brand.upcase
    short_title = name.sub(" (подарунковий набір)", "").upcase
    short_title = "\#{short_title[0, 20]}…" if short_title.length > 22
    label_bg = shape == "studded" ? "#18171b" : "#ffffff"
    label_fg = shape == "studded" ? accent_c : "#241a14"
    label_stroke = shape == "studded" ? accent_c : "#e5dac8"

    bottle = case shape
             when "round"
               <<~SVG
                 <ellipse cx="200" cy="416" rx="86" ry="10" fill="#2a1a14" opacity=".13"/>
                 <rect x="184" y="128" width="32" height="24" rx="4" fill="\#{accent_c}"/>
                 <rect x="168" y="96" width="64" height="36" rx="8" fill="\#{cap_c}"/>
                 <circle cx="200" cy="276" r="118" fill="url(##{sid}-liq)" stroke="#d8cfc2" stroke-width="2"/>
                 <circle cx="200" cy="276" r="114" fill="url(##{sid}-glass)" opacity=".35"/>
                 <rect x="138" y="252" width="124" height="48" rx="6" fill="\#{label_bg}" opacity=".92" stroke="\#{label_stroke}"/>
                 <text x="200" y="272" text-anchor="middle" font-family="Georgia,serif" font-size="10.5" fill="\#{label_fg}" letter-spacing="2">\#{short_brand}</text>
                 <text x="200" y="289" text-anchor="middle" font-family="Georgia,serif" font-size="9.5" fill="\#{label_fg}" opacity=".85">\#{short_title}</text>
               SVG
             else
               <<~SVG
                 <ellipse cx="200" cy="416" rx="82" ry="10" fill="#2a1a14" opacity=".13"/>
                 <rect x="184" y="132" width="32" height="20" rx="3" fill="\#{accent_c}"/>
                 <rect x="162" y="86" width="76" height="48" rx="7" fill="\#{cap_c}"/>
                 <rect x="138" y="152" width="124" height="252" rx="12" fill="url(##{sid}-liq)" stroke="#d6cbb9" stroke-width="2"/>
                 <rect x="138" y="152" width="124" height="252" rx="12" fill="url(##{sid}-glass)" opacity=".38"/>
                 <rect x="150" y="236" width="100" height="52" rx="5" fill="\#{label_bg}" opacity=".94" stroke="\#{label_stroke}"/>
                 <text x="200" y="257" text-anchor="middle" font-family="Georgia,serif" font-size="10.5" fill="\#{label_fg}" letter-spacing="2">\#{short_brand}</text>
                 <text x="200" y="274" text-anchor="middle" font-family="Georgia,serif" font-size="9.5" fill="\#{label_fg}" opacity=".85">\#{short_title}</text>
               SVG
             end

    svg = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 500" role="img" aria-label="\#{brand} \#{name}">
        <defs>
          <linearGradient id="\#{sid}-bg" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stop-color="#f7f6f3"/>
            <stop offset="100%" stop-color="#eceae4"/>
          </linearGradient>
          <linearGradient id="\#{sid}-liq" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stop-color="\#{c1}"/>
            <stop offset="100%" stop-color="\#{c2}"/>
          </linearGradient>
          <linearGradient id="\#{sid}-glass" x1="0" y1="0" x2="1" y2="0">
            <stop offset="0%" stop-color="#ffffff" stop-opacity=".75"/>
            <stop offset="35%" stop-color="#ffffff" stop-opacity=".08"/>
            <stop offset="75%" stop-color="#ffffff" stop-opacity=".18"/>
            <stop offset="100%" stop-color="#ffffff" stop-opacity=".6"/>
          </linearGradient>
        </defs>
        <rect width="400" height="500" fill="url(##{sid}-bg)"/>
        <g transform="translate(200 250) scale(1.06) translate(-200 -250)">
          \#{bottle.strip}
        </g>
      </svg>
    SVG
    TARGETS.each { |t| File.write(File.join(t, "\#{slug}.svg"), svg) }
  end
  puts "Згенеровано студійних SVG: \#{full_items.size}"
  exit
end

# ---------- крок 3: застосувати відібране ----------
if APPLY
  files = photos_in(REVIEW)
  abort "У photos_review/ немає фото. Спершу виконайте: ruby fetch_photos.rb" if files.empty?
  has_sips = system("which sips > /dev/null 2>&1")
  puts "Увага: утиліта sips не знайдена, фото копіюються без вирівнювання." unless has_sips
  files.each do |src|
    slug = File.basename(src, ".*")
    TARGETS.each do |t|
      photos_in(t, slug).each { |old| FileUtils.rm_f(old) }          # прибираємо попередні фото цього товару
      dest = File.join(t, "#{slug}.jpg")
      tmp  = File.join(t, "#{slug}.tmp.jpg")
      ok = has_sips &&
           system("sips", "-s", "format", "jpeg", "--resampleHeightWidthMax", "760", src, "--out", tmp, out: File::NULL, err: File::NULL) &&
           system("sips", "--padToHeightWidth", "1000", "800", "--padColor", "FFFFFF", tmp, "--out", dest, out: File::NULL, err: File::NULL)
      FileUtils.rm_f(tmp)
      FileUtils.cp(src, File.join(t, "#{slug}#{File.extname(src).downcase}")) unless ok
    end
    puts "  + #{slug}"
  end
  puts "\nУстановлено фото: #{files.size} з #{SLUGS.size}. Оновіть сторінку сайту (Cmd+Shift+R)."
  puts "Для решти товарів показується намальований флакон."
  exit
end

# ---------- крок 1а: забираємо вже встановлені фото на перегляд ----------
TARGETS.each do |t|
  photos_in(t).each do |f|
    slug = File.basename(f, ".*")
    if photos_in(REVIEW, slug).empty?
      FileUtils.mv(f, File.join(REVIEW, "#{slug}#{File.extname(f).downcase}"))
    else
      FileUtils.rm_f(f)
    end
  end
end

# ---------- крок 1б: шукаємо нових кандидатів ----------
def norm(text)
  text.to_s.downcase.unicode_normalize(:nfd).gsub(/\p{Mn}/, "").gsub(/[^a-z0-9 ]/, " ").split
end

def get(url, limit = 5)
  raise "забагато перенаправлень" if limit.zero?
  uri = URI(url)
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = uri.scheme == "https"
  http.open_timeout = 10
  http.read_timeout = 20
  res = http.get(uri.request_uri, "User-Agent" => "PerfumeShop-student-project/1.0")
  case res
  when Net::HTTPRedirection then get(URI.join(url, res["location"]).to_s, limit - 1)
  when Net::HTTPSuccess then res.body
  else raise "HTTP #{res.code}"
  end
end

def find_photo(brand, name)
  query = URI.encode_www_form_component("#{brand} #{name}")
  url = "https://world.openbeautyfacts.org/cgi/search.pl?search_terms=#{query}" \
        "&search_simple=1&action=process&json=1&page_size=20&fields=product_name,brands,image_front_url"
  products = JSON.parse(get(url))["products"] || []
  need = norm(name) - %w[de di the la le]
  best = products.find do |p|
    haystack = norm("#{p['brands']} #{p['product_name']}")
    p["image_front_url"].to_s.start_with?("http") && need.all? { |w| haystack.include?(w) } &&
      norm(brand).first(2).any? { |w| haystack.include?(w) }
  end
  best && best["image_front_url"]
end

def short_side(path)
  out = `sips -g pixelWidth -g pixelHeight "#{path}" 2>/dev/null`
  dims = out.scan(/pixel(?:Width|Height): (\d+)/).flatten.map(&:to_i)
  dims.size == 2 ? dims.min : nil
rescue StandardError
  nil
end

missing = []
items.each do |slug, brand, name|
  unless photos_in(REVIEW, slug).empty?
    puts "  = #{slug}: уже є на перегляді"
    next
  end
  begin
    photo_url = find_photo(brand, name)
    if photo_url
      ext = File.extname(URI(photo_url).path).delete(".").downcase
      ext = "jpg" unless EXTS.include?(ext)
      dest = File.join(REVIEW, "#{slug}.#{ext}")
      File.binwrite(dest, get(photo_url))
      side = short_side(dest)
      if side && side < 350
        FileUtils.rm_f(dest)
        puts "  - #{slug}: фото замале (#{side} px), пропущено"
        missing << slug
      else
        puts "  + #{slug}: кандидат завантажено"
      end
    else
      puts "  - #{slug}: у базі не знайдено"
      missing << slug
    end
  rescue StandardError => e
    puts "  ! #{slug}: помилка (#{e.message})"
    missing << slug
  end
  sleep 1
end

# ---------- сторінка перегляду ----------
have = photos_in(REVIEW).sort
cards = have.map do |f|
  slug = File.basename(f, ".*")
  "<figure><div><img src=\"#{File.basename(f)}\" alt=\"#{slug}\"></div><figcaption>#{slug}<br><small>#{File.basename(f)}</small></figcaption></figure>"
end.join("\n")
no_photo = (SLUGS - have.map { |f| File.basename(f, ".*") }).map { |s| "<li>#{s}</li>" }.join
File.write(File.join(REVIEW, "index.html"), <<~HTML)
  <!DOCTYPE html><html lang="uk"><meta charset="utf-8"><title>Відбір фото</title>
  <style>
    body{font-family:-apple-system,Helvetica,Arial,sans-serif;background:#faf6ef;margin:0;padding:24px;color:#2a1a14}
    .grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(190px,1fr));gap:16px}
    figure{margin:0;background:#fff;border:1px solid #e6d8c3;border-radius:12px;padding:10px;text-align:center}
    figure div{aspect-ratio:4/5;display:flex;align-items:center;justify-content:center;background:#fff;border:1px solid #f1e7d8;border-radius:8px;overflow:hidden}
    img{max-width:100%;max-height:100%;object-fit:contain}
    figcaption{font-size:12px;margin-top:8px;word-break:break-all}
    .rule{background:#fff;border:1px solid #e6d8c3;border-radius:12px;padding:14px 18px;margin-bottom:20px;max-width:820px}
  </style>
  <h1>Відбір фото (#{have.size} шт.)</h1>
  <div class="rule"><b>Залиште</b> лише фото як у Born in Roma Uomo: один флакон, світле чисте тло, без коробки й без людей.<br>
  <b>Видаліть</b> у Finder файли з папки <code>photos_review</code> (назва під фото), а потім у терміналі виконайте
  <code>ruby fetch_photos.rb --apply</code>.</div>
  <div class="grid">#{cards}</div>
  <h2>Без фото (буде намальований флакон)</h2><ul>#{no_photo}</ul></html>
HTML
system("open", File.join(REVIEW, "index.html"), out: File::NULL, err: File::NULL)

puts "\nКандидатів на перегляді: #{have.size} з #{SLUGS.size}."
puts "Далі: видаліть погані фото з папки photos_review, потім виконайте  ruby fetch_photos.rb --apply"
