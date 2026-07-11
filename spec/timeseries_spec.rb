# frozen_string_literal: true

RSpec.describe "Task 11: time-series DDL (ddl/events_timeseries.sql)" do
  let(:ddl_path) { File.expand_path("../ddl/events_timeseries.sql", __dir__) }

  before(:all) do
    path = File.expand_path("../ddl/events_timeseries.sql", __dir__)
    sql = File.read(path).lines.reject { |l| l.strip.start_with?("--") }.join
    ActiveRecord::Base.connection.execute(sql) unless sql.strip.empty?
  rescue ActiveRecord::StatementInvalid => e
    @ddl_error = e
  end

  it "loads cleanly" do
    expect(@ddl_error).to be_nil, "DDL failed to load: #{@ddl_error}"
    expect(File.read(ddl_path).lines.reject { |l| l.strip.start_with?("--") || l.strip.empty? }).not_to be_empty,
      "ddl/events_timeseries.sql has no statements yet"
  end

  it "creates events_ts as a range-partitioned table" do
    row = conn.select_all(<<~SQL).to_a.first
      SELECT c.relkind, p.partstrat
      FROM pg_class c
      LEFT JOIN pg_partitioned_table p ON p.partrelid = c.oid
      WHERE c.relname = 'events_ts'
    SQL
    expect(row).not_to be_nil, "no table named events_ts"
    expect(row["relkind"]).to eq("p"), "events_ts is not a partitioned table"
    expect(row["partstrat"]).to eq("r"), "events_ts is not RANGE partitioned"
  end

  it "has at least two concrete partitions" do
    n = conn.select_value(<<~SQL).to_i
      SELECT count(*)
      FROM pg_inherits i
      JOIN pg_class parent ON parent.oid = i.inhparent
      WHERE parent.relname = 'events_ts'
    SQL
    expect(n).to be >= 2, "expected >= 2 partitions of events_ts, found #{n}"
  end

  it "indexes occurred_at with BRIN" do
    rows = conn.select_all(<<~SQL).to_a
      SELECT am.amname
      FROM pg_class t
      JOIN pg_index ix ON t.oid = ix.indrelid
      JOIN pg_class i ON i.oid = ix.indexrelid
      JOIN pg_am am ON i.relam = am.oid
      WHERE t.relname LIKE 'events_ts%'
    SQL
    expect(rows.map { |r| r["amname"] }).to include("brin"),
      "no BRIN index found on events_ts or its partitions"
  end
end
