module ApplicationHelper
  # Форматування грошей: 12 345,50 грн
  def money(amount)
    whole, frac = format("%.2f", amount.to_f).split(".")
    whole = whole.reverse.scan(/\d{1,3}/).join(" ").reverse
    "#{whole},#{frac} грн"
  end

  def stars(rating)
    return "—" if rating.nil?
    full = rating.round
    ("★" * full) + ("☆" * (5 - full))
  end

  def status_badge(status)
    content_tag(:span, Order::STATUSES[status], class: "badge badge-#{status}")
  end

  PHOTO_EXTS = %w[jpg jpeg png webp svg].freeze

  def product_image_src(product)
    url = product.image_url.to_s
    if url.start_with?("/images/products/")
      base = File.basename(url, ".*")
      PHOTO_EXTS.each do |ext|
        return "/images/products/#{base}.#{ext}" if File.exist?(Rails.root.join("public", "images", "products", "#{base}.#{ext}"))
      end
    end
    url.present? ? url : nil
  end

  def product_image(product, size: "card")
    label = "#{product.brand.name} #{product.name}"
    src = product_image_src(product)
    if src.present?
      kind = src.downcase.end_with?(".svg") ? "art" : "photo"
      img = image_tag(src, alt: label, class: "pimg pimg-studio pimg-#{kind}", loading: "lazy")
      content_tag(:div, img, class: "pimg-frame pimg-frame-#{size}")
    else
      hue = (product.id.to_i * 47) % 360
      svg = <<~SVG
        <svg viewBox="0 0 400 500" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
          <rect width="400" height="500" fill="#f4f3f0"/>
          <rect x="184" y="132" width="32" height="20" rx="3" fill="hsl(#{hue},45%,55%)"/>
          <rect x="164" y="88" width="72" height="46" rx="7" fill="hsl(#{hue},30%,25%)"/>
          <rect x="140" y="154" width="120" height="248" rx="14" fill="hsl(#{hue},45%,78%)" stroke="#cfc6b8" stroke-width="2"/>
        </svg>
      SVG
      content_tag(:div, svg.html_safe, class: "pimg-frame pimg-frame-#{size} pimg-placeholder", role: "img", "aria-label": label)
    end
  end

  def favorite?(product) = favorite_ids.include?(product.id)
end
