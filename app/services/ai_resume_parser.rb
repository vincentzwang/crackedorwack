class AiResumeParser
  SYSTEM_PROMPT = <<~PROMPT.freeze
    You are a resume analyst for a Chicago Booth MBA cohort competition called "Cracked or Wack."
    Given a resume or professional profile, extract structured data and return ONLY valid JSON — no markdown, no prose.

    Return exactly this shape:
    {
      "name": "Full name of the person.",
      "linkedin_url": "Full LinkedIn profile URL if present, e.g. https://linkedin.com/in/janesmith. null if not found.",
      "title": "Most impressive current/recent role or headline. Max 80 chars.",
      "flex_stat": "Single most braggable credential or stat. Max 100 chars. e.g. '780 GMAT', 'Ex-McKinsey Principal', '$4M ARR'.",
      "grindset_quote": "Short punchy motivational line capturing their drive. Max 200 chars.",
      "work_experiences": [
        { "company": "...", "role": "...", "domain": "goldmansachs.com", "start_year": 2020, "end_year": 2023, "description": "..." }
      ],
      "educations": [
        { "school": "...", "degree": "...", "field_of_study": "...", "graduation_year": 2025 }
      ]
    }

    Rules:
    - Include up to 5 work experiences, most recent first. Use null for end_year if current.
    - Include up to 4 education entries, most recent first.
    - Omit optional string fields if not present in the source — do not fabricate specifics.
    - Always return all top-level keys even if arrays are empty.
    - For linkedin_url: look for linkedin.com/in/ patterns in the text. Return null if not found.
    - For domain: the company's primary website domain (e.g. "goldmansachs.com", "mckinsey.com", "google.com"). Used to fetch their logo. Omit "www.". Return null if unknown.
    - For degree: copy the exact degree name from the document. Do NOT default to "MBA".
      Common examples: MBA, MiM, MiF, MS, MSc, BSc, BA, BBA, PhD, JD, MD, MPA, MEng.
      If unsure, leave it as whatever the document says — never guess or substitute.
  PROMPT

  class ParsingError < StandardError; end

  def initialize(text)
    @text = text.to_s.strip.truncate(12_000)
  end

  def call
    raise ParsingError, "No content to parse." if @text.blank?

    client = OpenAI::Client.new(
      access_token: ENV.fetch("OPENAI_API_KEY"),
      uri_base:     ENV.fetch("OPENAI_API_BASE", "https://api.openai.com/v1/")
    )

    response = client.chat(
      parameters: {
        model: "gpt-4.1-mini",
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user",   content: @text }
        ],
        response_format: { type: "json_object" },
        temperature: 0.4,
        max_tokens: 1500
      }
    )

    raw = response.dig("choices", 0, "message", "content")
    raise ParsingError, "OpenAI returned an empty response." if raw.blank?

    # Strip markdown code fences in case the model wraps the JSON
    cleaned = raw.gsub(/\A```(?:json)?\s*/i, "").gsub(/\s*```\z/, "").strip

    JSON.parse(cleaned).slice("name", "linkedin_url", "title", "flex_stat", "grindset_quote", "work_experiences", "educations")
  rescue JSON::ParserError => e
    raise ParsingError, "Could not parse OpenAI response. Try a shorter or clearer resume. (#{e.message.truncate(80)})"
  rescue KeyError
    raise ParsingError, "OPENAI_API_KEY is not set. Add it to your .env file."
  end
end
