module ApplicationHelper
  def elo_sparkline(portfolio, width: 160, height: 40)
    points = portfolio.elo_snapshots.recent.pluck(:elo_rating)
    return "" if points.size < 2

    min_r = points.min - 20
    max_r = [points.max + 20, min_r + 1].max

    coords = points.each_with_index.map do |r, i|
      x = (i.to_f / (points.size - 1) * width).round(1)
      y = (height - (r - min_r).to_f / (max_r - min_r) * height).round(1)
      "#{x},#{y}"
    end.join(" ")

    trend_color = points.last >= points.first ? "#22c55e" : "#ef4444"

    content_tag(:svg, xmlns: "http://www.w3.org/2000/svg", width: width, height: height,
                viewBox: "0 0 #{width} #{height}", style: "overflow:visible;") do
      content_tag(:polyline, "", fill: "none", stroke: trend_color,
                  "stroke-width": "2", "stroke-linecap": "round",
                  "stroke-linejoin": "round", points: coords)
    end
  end
  AVATAR_PALETTES = [
    ["#1B4F72", "#AED6F1"],
    ["#1A5276", "#85C1E9"],
    ["#117A65", "#A2D9CE"],
    ["#1E8449", "#A9DFBF"],
    ["#6E2F8F", "#D2B4DE"],
    ["#7B241C", "#F1948A"],
    ["#784212", "#FAD7A0"],
    ["#1F618D", "#7FB3D3"],
    ["#2E4053", "#99A3A4"],
    ["#4A235A", "#C39BD3"],
  ].freeze

  # Returns [background_color, text_color] pair deterministically from a string
  def avatar_colors(name)
    idx = name.to_s.bytes.sum % AVATAR_PALETTES.length
    AVATAR_PALETTES[idx]
  end

  # Returns up to 2 uppercase initials from a company/school name
  def initials(name)
    words = name.to_s.strip.split
    if words.length >= 2
      (words.first[0] + words.second[0]).upcase
    else
      name.to_s.first(2).upcase
    end
  end
end
