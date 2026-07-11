# frozen_string_literal: true

RSpec.describe "Ops documentation" do
  DOCS = {
    "RUNBOOK.md" => [
      "Connection pool exhaustion",
      "High replication lag",
      "Table bloat remediation",
      "Long-running query termination",
    ],
    "TIMESERIES_DESIGN.md" => [
      "Partitioning strategy",
      "BRIN indexing",
      "Retention policy",
      "Query patterns",
    ],
    "REPLICATION_PITR.md" => [
      "Streaming replication setup",
      "Point-in-time recovery walkthrough",
      "Monitoring",
    ],
  }.freeze

  def doc_body(name)
    File.read(File.expand_path("../docs/#{name}", __dir__))
  end

  def section_content(body, heading, all_headings)
    lines = body.lines
    start = lines.index { |l| l.strip == "## #{heading}" }
    return "" unless start

    rest = lines[(start + 1)..]
    stop = rest.index { |l| l.start_with?("## ") } || rest.length
    rest[...stop].join.gsub(/<!--.*?-->/m, "").strip
  end

  DOCS.each do |doc, sections|
    describe doc do
      it "has no TODO markers left" do
        expect(doc_body(doc)).not_to include("<!-- TODO -->"),
          "#{doc} still contains TODO markers"
      end

      sections.each do |heading|
        it "has a substantive '#{heading}' section" do
          body = doc_body(doc)
          expect(body).to include("## #{heading}"), "missing section: #{heading}"
          content = section_content(body, heading, sections)
          expect(content.length).to be >= 200,
            "'#{heading}' has #{content.length} chars of content (need >= 200)"
        end
      end
    end
  end
end
