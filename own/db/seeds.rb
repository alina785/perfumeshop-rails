# [ВЛАСНИЙ КОД] Початкові дані: rails db:seed (NFR-D5: є адміністратор)
# Назви брендів і ароматів реальні, але ноти й ціни навчальні й можуть відрізнятися від офіційних.
puts "Очищення таблиць..."
[ContactMessage, OrderItem, Order, Review, Favorite, Variant, Product, Brand, User].each(&:delete_all)

# --- бренди ---
brand_names = ["Chanel", "Dior", "Versace", "Yves Saint Laurent", "Giorgio Armani", "Tom Ford", "Paco Rabanne", "Lancôme", "Kilian", "27 87", "Valentino", "Room 1015", "Prada"]
brands = brand_names.to_h { |name| [name, Brand.create!(name: name)] }

# Зображення: якщо в public/images/products лежить фото <slug>.jpg/.png/.webp — береться воно,
# інакше використовується згенерована ілюстрація <slug>.svg
def image_path_for(slug)
  %w[jpg jpeg png webp svg].each do |ext|
    return "/images/products/#{slug}.#{ext}" if File.exist?(Rails.root.join("public", "images", "products", "#{slug}.#{ext}"))
  end
  nil
end

# --- товари: slug, бренд, назва, стать, тип, родина, ноти (верхні / серцеві / базові), [об'єм, ціна, залишок] ---
data = [
  ["chanel-coco-mademoiselle", "Chanel", "Coco Mademoiselle", "female", "parfum", "Східні",
   "Апельсин, бергамот", "Жасмин, троянда", "Пачулі, ваніль", [[30, 3100, 5], [50, 4600, 4], [100, 6900, 3]]],
  ["dior-sauvage", "Dior", "Sauvage", "male", "toilette", "Фужерні",
   "Бергамот, перець", "Лаванда, ветивер", "Амброксан, кедр", [[30, 2700, 6], [50, 3600, 5], [100, 5200, 4]]],
  ["versace-bright-crystal", "Versace", "Bright Crystal", "female", "toilette", "Квіткові",
   "Юдзу, гранат", "Півонія, магнолія", "Мускус, амбра", [[30, 1500, 8], [50, 2100, 6], [90, 2900, 5]]],
  ["ysl-libre", "Yves Saint Laurent", "Libre", "female", "parfum", "Квіткові",
   "Мандарин, лаванда", "Жасмин, апельсиновий цвіт", "Ваніль, мускус", [[30, 2900, 4], [50, 4100, 5], [90, 5600, 2]]],
  ["armani-acqua-di-gio", "Giorgio Armani", "Acqua di Giò", "male", "toilette", "Цитрусові",
   "Лайм, лимон, бергамот", "Жасмин, розмарин", "Пачулі, кедр", [[50, 2800, 7], [100, 3900, 6]]],
  ["tom-ford-black-orchid", "Tom Ford", "Black Orchid", "unisex", "parfum", "Східні",
   "Трюфель, чорна смородина", "Орхідея, спеції", "Пачулі, ваніль", [[50, 6500, 3], [100, 8900, 2]]],
  ["paco-rabanne-1-million", "Paco Rabanne", "1 Million", "male", "toilette", "Східні",
   "Грейпфрут, м'ята", "Кориця, троянда", "Шкіра, деревні ноти", [[50, 2600, 6], [100, 3700, 5]]],
  ["lancome-la-vie-est-belle", "Lancôme", "La Vie Est Belle", "female", "parfum", "Квіткові",
   "Чорна смородина, груша", "Ірис, жасмин", "Праліне, ваніль", [[30, 2600, 5], [50, 3800, 6], [100, 5500, 3]]],
  ["versace-pour-homme", "Versace", "Pour Homme", "male", "cologne", "Цитрусові",
   "Лимон, нероллі", "Гіацинт, кедр", "Мускус, амбра", [[50, 1700, 6], [100, 2400, 4]]],
  ["chanel-chance-set", "Chanel", "Chance (подарунковий набір)", "female", "set", "Квіткові",
   "Грейпфрут, лимон", "Жасмин, гіацинт", "Пачулі, мускус", [[100, 5200, 2]]],
  ["tom-ford-tobacco-vanille", "Tom Ford", "Tobacco Vanille", "unisex", "parfum", "Східні",
   "Тютюнове листя, спеції", "Тютюновий цвіт, ваніль", "Какао, сухофрукти", [[50, 7400, 0], [100, 9800, 0]]],
  ["kilian-angels-share", "Kilian", "Angels' Share", "unisex", "parfum", "Східні",
   "Коньяк, кориця", "Тонка, дубова деревина", "Праліне, ваніль, сандал", [[50, 10900, 3]]],
  ["kilian-love-dont-be-shy", "Kilian", "Love, Don't Be Shy", "female", "parfum", "Квіткові",
   "Неролі, флердоранж", "Ваніль, маршмелоу", "Мускус, амбра", [[50, 10200, 4]]],
  ["kilian-good-girl-gone-bad", "Kilian", "Good Girl Gone Bad", "female", "parfum", "Квіткові",
   "Османтус, жасмин", "Троянда, тубероза", "Кедр, мускус", [[50, 9800, 2]]],
  ["2787-hakuna-matata", "27 87", "Hakuna Matata", "unisex", "parfum", "Цитрусові",
   "", "", "", [[27, 3300, 6], [50, 4900, 4]]],
  ["2787-genetic-bliss", "27 87", "Genetic Bliss", "unisex", "parfum", "Деревні",
   "", "", "", [[27, 3300, 5], [50, 4900, 3]]],
  ["2787-mosaique", "27 87", "Mosaïque", "unisex", "parfum", "Фужерні",
   "", "Ароматичні ноти", "Шкіряні ноти", [[27, 3300, 4], [50, 4900, 5]]],
  ["ysl-black-opium", "Yves Saint Laurent", "Black Opium", "female", "parfum", "Східні",
   "Кава, груша", "Жасмин, апельсиновий цвіт", "Ваніль, пачулі", [[30, 2900, 6], [50, 3900, 5], [90, 5300, 3]]],
  ["ysl-y", "Yves Saint Laurent", "Y", "male", "parfum", "Фужерні",
   "Яблуко, імбир", "Шавлія, герань", "Амбра, кедр", [[60, 3600, 5], [100, 4700, 4]]],
  ["valentino-born-in-roma-donna", "Valentino", "Born in Roma Donna", "female", "parfum", "Квіткові",
   "Чорна смородина, бергамот", "Жасмин, ваніль", "Деревні ноти, мускус", [[30, 2800, 4], [50, 3900, 6], [100, 5400, 3]]],
  ["valentino-born-in-roma-uomo", "Valentino", "Born in Roma Uomo", "male", "toilette", "Фужерні",
   "Мінеральні ноти, шавлія", "Імбир, фіалка", "Ветивер, кедр", [[50, 3600, 5], [100, 5000, 3]]],
  ["valentino-voce-viva", "Valentino", "Voce Viva", "female", "parfum", "Квіткові",
   "Мандарин, бергамот", "Гарденія, жасмин", "Ваніль, мускус", [[30, 2800, 5], [50, 3900, 4], [100, 5400, 2]]],
  ["room1015-electric-wood", "Room 1015", "Electric Wood", "unisex", "parfum", "Деревні",
   "", "Іріс", "Сучасні деревні ноти", [[50, 5400, 4], [100, 7600, 3]]],
  ["room1015-yesterday", "Room 1015", "Yesterday", "unisex", "parfum", "Фужерні",
   "Свіжі ноти", "", "Класична фужерна основа", [[50, 5400, 5], [100, 7600, 2]]],
  ["room1015-cherry-punk", "Room 1015", "Cherry Punk", "unisex", "parfum", "Східні",
   "Вишня", "Шафран", "Чорна шкіра", [[50, 5400, 3], [100, 7600, 4]]],
  ["prada-paradoxe", "Prada", "Paradoxe", "female", "parfum", "Квіткові",
   "Мандарин, неролі", "Жасмин, ароматичні ноти", "Амбра, мускус", [[30, 2900, 4], [50, 4000, 5], [90, 5500, 3]]],
  ["prada-candy", "Prada", "Candy", "female", "parfum", "Східні",
   "Бензоїн, карамель", "Мускус", "Ваніль", [[30, 2600, 6], [50, 3700, 5], [80, 4800, 3]]],
  ["prada-lhomme", "Prada", "L'Homme", "male", "toilette", "Деревні",
   "Неролі, ірис", "Амбра", "Кедр, патчулі", [[50, 3500, 5], [100, 4900, 4]]],
  ["chanel-bleu-de-chanel", "Chanel", "Bleu de Chanel", "male", "parfum", "Деревні",
   "Грейпфрут, лимон, м'ята", "Імбир, жасмин, шавлія", "Кедр, сандал, ладан", [[50, 4800, 5], [100, 6700, 4]]],
  ["chanel-no5", "Chanel", "N°5", "female", "parfum", "Квіткові",
   "Альдегіди, неролі, бергамот", "Жасмин, троянда, іланг-іланг", "Сандал, ваніль, мускус", [[35, 4900, 4], [50, 6600, 3], [100, 9400, 2]]],
  ["chanel-gabrielle", "Chanel", "Gabrielle", "female", "parfum", "Квіткові",
   "Грейпфрут, мандарин, чорна смородина", "Жасмин, флердоранж, тубероза", "Сандал, мускус", [[50, 5200, 5], [100, 7300, 3]]],
  ["chanel-chance-eau-tendre", "Chanel", "Chance Eau Tendre", "female", "toilette", "Квіткові",
   "Грейпфрут, айва", "Жасмин, гіацинт", "Мускус, кедр", [[50, 4400, 5], [100, 6200, 3]]],
  ["chanel-allure-homme-sport", "Chanel", "Allure Homme Sport", "male", "toilette", "Цитрусові",
   "Апельсин, мандарин", "Перець, неролі", "Кедр, тонка, мускус", [[50, 3900, 6], [100, 5500, 4]]],
  ["dior-miss-dior", "Dior", "Miss Dior", "female", "parfum", "Квіткові",
   "Мандарин, півонія", "Троянда, лілія", "Пачулі, мускус", [[30, 3300, 5], [50, 4600, 4], [100, 6400, 3]]],
  ["dior-jadore", "Dior", "J'adore", "female", "parfum", "Квіткові",
   "Груша, мандарин", "Жасмин, троянда", "Мускус, кедр", [[50, 4500, 5], [100, 6300, 4]]],
  ["dior-hypnotic-poison", "Dior", "Hypnotic Poison", "female", "parfum", "Східні",
   "Мигдаль, кокос", "Жасмин, тубероза", "Ваніль, мускус", [[50, 4300, 4], [100, 6000, 3]]],
  ["dior-fahrenheit", "Dior", "Fahrenheit", "male", "toilette", "Фужерні",
   "Лаванда, мандарин", "Фіалка, мускатний горіх", "Шкіра, ветивер", [[50, 3500, 5], [100, 4900, 4]]],
  ["dior-homme-intense", "Dior", "Homme Intense", "male", "parfum", "Деревні",
   "Лаванда, груша", "Ірис, амбретта", "Ветивер, кедр", [[50, 4400, 4], [100, 6100, 3]]],
  ["versace-eros", "Versace", "Eros", "male", "toilette", "Фужерні",
   "М'ята, яблуко, лимон", "Тонка, амброксан", "Ваніль, кедр, дубовий мох", [[50, 2100, 7], [100, 2900, 5]]],
  ["versace-dylan-blue", "Versace", "Dylan Blue", "male", "toilette", "Фужерні",
   "Бергамот, грейпфрут", "Фіалка, чорний перець", "Пачулі, мускус", [[50, 2000, 6], [100, 2800, 5]]],
  ["versace-crystal-noir", "Versace", "Crystal Noir", "female", "toilette", "Східні",
   "Імбир, кардамон", "Півонія, гарденія", "Сандал, амбра", [[50, 2200, 4], [90, 3000, 3]]],
  ["versace-yellow-diamond", "Versace", "Yellow Diamond", "female", "toilette", "Квіткові",
   "Лимон, бергамот", "Фрезія, нарцис", "Мускус, амбра", [[30, 1400, 6], [50, 1900, 5], [90, 2600, 4]]],
  ["tom-ford-oud-wood", "Tom Ford", "Oud Wood", "unisex", "parfum", "Деревні",
   "Палісандр, кардамон", "Уд, сандал", "Ваніль, амбра", [[50, 7600, 3], [100, 10200, 2]]],
  ["tom-ford-lost-cherry", "Tom Ford", "Lost Cherry", "unisex", "parfum", "Східні",
   "Вишня, гіркий мигдаль", "Тубероза, жасмин", "Тонка, сандал", [[50, 8200, 3], [100, 11000, 2]]],
  ["tom-ford-ombre-leather", "Tom Ford", "Ombré Leather", "unisex", "parfum", "Східні",
   "Кардамон", "Шкіра, жасмин", "Мох, пачулі, амбра", [[50, 6900, 4], [100, 9300, 3]]],
  ["tom-ford-neroli-portofino", "Tom Ford", "Neroli Portofino", "unisex", "parfum", "Цитрусові",
   "Лимон, бергамот", "Неролі, жасмин", "Амбра, мускус", [[50, 7800, 3], [100, 10500, 2]]],
  ["armani-acqua-di-gio-profondo", "Giorgio Armani", "Acqua di Giò Profondo", "male", "parfum", "Цитрусові",
   "Морські ноти, бергамот", "Розмарин, шавлія", "Мускус, пачулі", [[50, 3600, 5], [100, 4900, 4]]],
  ["armani-stronger-with-you", "Giorgio Armani", "Stronger With You", "male", "toilette", "Східні",
   "Кардамон, мандарин", "Шавлія, кориця", "Каштан, ваніль", [[50, 3300, 6], [100, 4500, 4]]],
  ["armani-si", "Giorgio Armani", "Sì", "female", "parfum", "Квіткові",
   "Чорна смородина", "Троянда, фрезія", "Ваніль, пачулі", [[30, 2700, 5], [50, 3700, 5], [100, 5100, 3]]],
  ["armani-code", "Giorgio Armani", "Armani Code", "male", "toilette", "Східні",
   "Лимон, бергамот", "Олива, зірчастий аніс", "Тонка, шкіра", [[50, 3100, 5], [75, 3900, 4]]],
  ["armani-my-way", "Giorgio Armani", "My Way", "female", "parfum", "Квіткові",
   "Бергамот, неролі", "Тубероза, жасмин", "Ваніль, кедр", [[30, 2800, 4], [50, 3800, 5], [90, 5000, 3]]],
  ["paco-rabanne-lady-million", "Paco Rabanne", "Lady Million", "female", "parfum", "Квіткові",
   "Малина, неролі", "Жасмин, апельсиновий цвіт", "Мед, пачулі", [[50, 2700, 5], [80, 3500, 4]]],
  ["paco-rabanne-invictus", "Paco Rabanne", "Invictus", "male", "toilette", "Цитрусові",
   "Грейпфрут, морські ноти", "Лавр, жасмин", "Дубовий мох, амбра", [[50, 2500, 6], [100, 3500, 5]]],
  ["paco-rabanne-olympea", "Paco Rabanne", "Olympéa", "female", "parfum", "Східні",
   "Зелений мандарин, жасмин", "Водяна ваніль", "Амбра, кедр", [[30, 2500, 4], [50, 3500, 5], [80, 4500, 3]]],
  ["paco-rabanne-phantom", "Paco Rabanne", "Phantom", "male", "toilette", "Фужерні",
   "Лимон, лаванда", "Шавлія, апельсин", "Ваніль, пачулі", [[50, 2600, 5], [100, 3600, 4]]],
  ["paco-rabanne-pure-xs", "Paco Rabanne", "Pure XS", "male", "toilette", "Східні",
   "Імбир, мандарин", "Ваніль, шафран", "Амбра, тонка", [[50, 2500, 5], [100, 3500, 4]]],
  ["lancome-idole", "Lancôme", "Idôle", "female", "parfum", "Квіткові",
   "Груша, бергамот", "Троянда, жасмин", "Білий мускус, ваніль", [[25, 2300, 5], [50, 3500, 5], [75, 4500, 4]]],
  ["lancome-tresor", "Lancôme", "Trésor", "female", "parfum", "Квіткові",
   "Персик, абрикос", "Троянда, ірис", "Сандал, амбра", [[30, 2500, 4], [50, 3600, 4], [100, 5300, 2]]],
  ["lancome-hypnose", "Lancôme", "Hypnôse", "female", "parfum", "Східні",
   "Ваніль, ананас", "Жасмин, гарденія", "Мускус, сандал", [[30, 2500, 4], [50, 3600, 5]]],
  ["lancome-la-nuit-tresor", "Lancôme", "La Nuit Trésor", "female", "parfum", "Східні",
   "Груша, малина", "Троянда, ваніль", "Праліне, сандал", [[30, 2700, 5], [50, 3900, 4], [75, 4800, 3]]],
  ["lancome-miracle", "Lancôme", "Miracle", "female", "parfum", "Квіткові",
   "Личі, грейпфрут", "Магнолія, імбир", "Мускус, амбра", [[30, 2400, 4], [50, 3500, 4]]],
  ["ysl-mon-paris", "Yves Saint Laurent", "Mon Paris", "female", "parfum", "Квіткові",
   "Полуниця, малина", "Півонія, жасмин", "Пачулі, білий мускус", [[30, 2800, 5], [50, 4000, 5], [90, 5400, 3]]],
  ["ysl-la-nuit-de-lhomme", "Yves Saint Laurent", "La Nuit de L'Homme", "male", "toilette", "Східні",
   "Кардамон", "Лаванда, кедр", "Ветивер, тонка", [[60, 3400, 5], [100, 4500, 4]]],
  ["valentino-born-in-roma-donna-intense", "Valentino", "Born in Roma Donna Intense", "female", "parfum", "Східні",
   "Мандарин, рожевий перець", "Жасмин, ваніль", "Деревні ноти, мускус", [[30, 3000, 4], [50, 4100, 5], [100, 5700, 3]]],
  ["valentino-born-in-roma-uomo-intense", "Valentino", "Born in Roma Uomo Intense", "male", "parfum", "Східні",
   "Шавлія, лаванда", "Ваніль, імбир", "Деревні ноти, амбра", [[50, 3800, 5], [100, 5200, 3]]],
  ["valentino-valentina", "Valentino", "Valentina", "female", "parfum", "Квіткові",
   "Бергамот, мандарин", "Тубероза, жасмин", "Амбра, ваніль", [[30, 2700, 4], [50, 3800, 5], [80, 4800, 3]]],
  ["room1015-sonic-flower", "Room 1015", "Sonic Flower", "unisex", "parfum", "Квіткові",
   "", "Ірис", "Білий мускус", [[50, 5400, 4], [100, 7600, 3]]],
  ["room1015-wavechild", "Room 1015", "Wavechild", "unisex", "parfum", "Цитрусові",
   "Кавун", "Кокос", "Амбра", [[50, 5400, 5], [100, 7600, 3]]],
  ["room1015-jasmine-freak", "Room 1015", "Jasmine Freak", "unisex", "parfum", "Квіткові",
   "Фрукти", "Жасмин", "Мускус", [[50, 5400, 4], [100, 7600, 2]]],
  ["2787-hamaca", "27 87", "Hamaca", "unisex", "parfum", "Деревні",
   "Морські ноти", "Кокос", "Тонка, ваніль", [[27, 3300, 5], [87, 6900, 3]]],
  ["2787-hashtag", "27 87", "#hashtag", "unisex", "parfum", "Деревні",
   "Свіжі ноти", "Ладан", "Димчасті деревні ноти", [[27, 3300, 4], [87, 6900, 3]]],
  ["2787-sonar", "27 87", "Sónar", "unisex", "parfum", "Деревні",
   "Цитрусові ноти", "Металеві деревні ноти", "Амбра", [[27, 3300, 5], [87, 6900, 2]]],
  ["2787-per-se", "27 87", "Per Sē", "unisex", "parfum", "Квіткові",
   "Перець", "Ірис", "Мускус", [[27, 3600, 4], [87, 7400, 3]]],
  ["kilian-black-phantom", "Kilian", "Black Phantom", "unisex", "parfum", "Східні",
   "Ром, кава", "Темний шоколад, мигдаль", "Ваніль, сандал", [[50, 10900, 3]]],
  ["kilian-straight-to-heaven", "Kilian", "Straight to Heaven", "unisex", "parfum", "Східні",
   "Ром, цедра лимона", "Мускатний горіх, кедр", "Ваніль, амбра", [[50, 10900, 2]]],
  ["kilian-playing-with-the-devil", "Kilian", "Playing with the Devil", "female", "parfum", "Квіткові",
   "Груша, бергамот", "Гарденія, жасмин", "Мускус, ваніль", [[50, 9800, 3]]],
  ["prada-luna-rossa-black", "Prada", "Luna Rossa Black", "male", "parfum", "Фужерні",
   "Бергамот, пачулі", "Лаванда, ангеліка", "Амбра, кедр", [[50, 3800, 5], [100, 5200, 4]]],
  ["prada-infusion-diris", "Prada", "Infusion d'Iris", "female", "parfum", "Квіткові",
   "Мандарин, неролі", "Ірис, кедр", "Ветивер, ладан", [[30, 2800, 4], [50, 3900, 5], [100, 5600, 3]]],
  ["prada-la-femme", "Prada", "La Femme Prada", "female", "parfum", "Квіткові",
   "Мандарин, бергамот", "Тубероза, жасмин", "Мед, ваніль, сандал", [[35, 3100, 4], [50, 4100, 4], [100, 5800, 2]]]
]

products = data.map do |slug, brand, name, gender, kind, family, top, heart, base, variants|
  Product.create!(
    brand: brands[brand], name: name, gender: gender, kind: kind, family: family,
    description: "#{brand} #{name} — вишуканий аромат для щоденного носіння та особливих подій.",
    notes_top: top, notes_heart: heart, notes_base: base, image_url: image_path_for(slug),
    variants_attributes: variants.map { |volume, price, stock| { volume: volume, price: price, stock: stock } }
  )
end

# --- користувачі для демонстрації ролей (RBAC) ---
admin    = User.create!(first_name: "Аліна", last_name: "Адміністратор", email: "admin@perfumeshop.example",
                        phone: "+380501111111", password: "admin12345", role: "admin")
manager  = User.create!(first_name: "Марія", last_name: "Менеджер", email: "manager@perfumeshop.example",
                        phone: "+380502222222", password: "manager12345", role: "manager")
customer = User.create!(first_name: "Олена", last_name: "Покупець", email: "buyer@perfumeshop.example",
                        phone: "+380503333333", password: "buyer12345", role: "customer")

# --- виконане замовлення клієнта (дає право на відгук і впливає на «Популярне») ---
variant = products[0].variants.first
order = Order.new(user: customer, status: "completed", contact_name: customer.full_name,
                  contact_phone: customer.phone, contact_email: customer.email,
                  delivery_type: "pickup", payment_method: "cash_pickup", shipping_cost: 0, total: variant.price, paid: true)
order.order_items.build(product_id: products[0].id, variant_id: variant.id,
                        product_name: "#{products[0].brand.name} #{products[0].name}",
                        volume: variant.volume, price: variant.price, quantity: 1)
order.save!

# --- відгуки: один опублікований, один на модерації ---
Review.create!(user: customer, product: products[0], rating: 5, body: "Чудовий аромат, тримається цілий день!", approved: true)
Review.create!(user: manager, product: products[1], rating: 4, body: "Свіжий і впевнений аромат.", approved: false)

# --- звернення з форми зворотного зв'язку ---
ContactMessage.create!(name: "Ірина", email: "iryna@example.com", subject: "Консультація",
                       body: "Підкажіть, будь ласка, який аромат обрати в подарунок.")

puts "Створено: брендів — #{Brand.count}, товарів — #{Product.count}, об'ємів — #{Variant.count}, " \
     "користувачів — #{User.count}, замовлень — #{Order.count}, відгуків — #{Review.count}"
