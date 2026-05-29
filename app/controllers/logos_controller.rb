class LogosController < ApplicationController
  TIMEOUT    = 4
  MIN_BYTES  = 100
  CACHE_HIT  = 7.days
  CACHE_MISS = 1.day

  def show
    domain = params[:domain].to_s.gsub(/[^a-z0-9.\-]/, "").downcase
    return head :bad_request if domain.blank?

    cache_key = "logo/v1/#{domain}"

    cached = Rails.cache.read(cache_key)
    if cached == :miss
      return head :not_found
    elsif cached
      return send_data cached[:body], type: cached[:type], disposition: "inline"
    end

    body, content_type = fetch_logo(domain)

    if body && body.bytesize >= MIN_BYTES
      Rails.cache.write(cache_key, { body: body, type: content_type }, expires_in: CACHE_HIT)
      send_data body, type: content_type, disposition: "inline"
    else
      Rails.cache.write(cache_key, :miss, expires_in: CACHE_MISS)
      head :not_found
    end
  end

  private

  def fetch_logo(domain)
    uri = URI("https://icon.horse/icon/#{domain}")
    response = Net::HTTP.start(uri.host, 443, use_ssl: true, open_timeout: TIMEOUT, read_timeout: TIMEOUT) do |http|
      http.get(uri.path)
    end
    return nil unless response.is_a?(Net::HTTPSuccess)

    [response.body, response["content-type"] || "image/png"]
  rescue
    nil
  end
end
