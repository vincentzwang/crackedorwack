require "net/http"
require "json"

namespace :portfolios do
  desc "Backfill missing company domains on work_experiences using Clearbit autocomplete"
  task backfill_domains: :environment do
    missing = WorkExperience.where(domain: [nil, ""])
    total   = missing.count

    if total.zero?
      puts "All work experiences already have domains. Nothing to do."
      next
    end

    puts "Backfilling domains for #{total} work experience#{"s" if total != 1}...\n\n"

    updated = 0
    failed  = 0

    missing.find_each do |we|
      domain = clearbit_lookup(we.company)

      if domain
        we.update_column(:domain, domain)
        puts "  ✓  #{we.company.ljust(35)} → #{domain}"
        updated += 1
      else
        puts "  ✗  #{we.company.ljust(35)} (not found)"
        failed += 1
      end

      sleep 0.15  # be polite to Clearbit's free endpoint
    end

    puts "\nDone. #{updated} updated, #{failed} not found."
  end

  def clearbit_lookup(company_name)
    return nil if company_name.blank?

    uri = URI("https://autocomplete.clearbit.com/v1/companies/suggest")
    uri.query = URI.encode_www_form(query: company_name)

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 5) do |http|
      http.get(uri.request_uri, "User-Agent" => "CrackedOrWack/1.0")
    end

    return nil unless response.is_a?(Net::HTTPSuccess)

    results = JSON.parse(response.body)
    results.first&.dig("domain")
  rescue => e
    puts "  !  Error looking up #{company_name}: #{e.message}"
    nil
  end
end
