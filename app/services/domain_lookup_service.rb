class DomainLookupService
  ENDPOINT = "https://autocomplete.clearbit.com/v1/companies/suggest".freeze

  def self.call(company_name)
    new(company_name).call
  end

  def initialize(company_name)
    @company_name = company_name.to_s.strip
  end

  def call
    return nil if @company_name.blank?

    uri = URI(ENDPOINT)
    uri.query = URI.encode_www_form(query: @company_name)

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 3, read_timeout: 3) do |http|
      http.get(uri.request_uri, "User-Agent" => "CrackedOrWack/1.0")
    end

    return nil unless response.is_a?(Net::HTTPSuccess)

    results = JSON.parse(response.body)
    results.first&.dig("domain")
  rescue
    nil
  end
end
