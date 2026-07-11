# frozen_string_literal: true

require_relative "../lib/database"
require_relative "../lib/migration_runner"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.disable_monkey_patching!
  # The migration specs are a sequence: each builds on the schema state the
  # previous one left behind, exactly like a real migration queue.
  config.order = :defined

  config.before(:suite) do
    Database.reset!
  end
end

# Catalog helpers used across specs. Plain SQL against the system catalogs
# so learners can read exactly what is being asserted.
module CatalogHelpers
  def conn = ActiveRecord::Base.connection

  def column_exists?(table, column)
    conn.select_value(<<~SQL).to_i == 1
      SELECT count(*) FROM information_schema.columns
      WHERE table_name = #{conn.quote(table)} AND column_name = #{conn.quote(column)}
    SQL
  end

  def column_type(table, column)
    conn.select_value(<<~SQL)
      SELECT data_type FROM information_schema.columns
      WHERE table_name = #{conn.quote(table)} AND column_name = #{conn.quote(column)}
    SQL
  end

  def column_default(table, column)
    conn.select_value(<<~SQL)
      SELECT column_default FROM information_schema.columns
      WHERE table_name = #{conn.quote(table)} AND column_name = #{conn.quote(column)}
    SQL
  end

  def column_not_null?(table, column)
    conn.select_value(<<~SQL) == "NO"
      SELECT is_nullable FROM information_schema.columns
      WHERE table_name = #{conn.quote(table)} AND column_name = #{conn.quote(column)}
    SQL
  end

  def index_rows(table)
    conn.select_all(<<~SQL).to_a
      SELECT i.relname AS index_name, ix.indisvalid, am.amname
      FROM pg_class t
      JOIN pg_index ix ON t.oid = ix.indrelid
      JOIN pg_class i ON i.oid = ix.indexrelid
      JOIN pg_am am ON i.relam = am.oid
      WHERE t.relname = #{conn.quote(table)}
    SQL
  end

  def constraint(name)
    conn.select_all(<<~SQL).to_a.first
      SELECT conname, contype, convalidated
      FROM pg_constraint WHERE conname = #{conn.quote(name)}
    SQL
  end

  def migration_source(prefix)
    file = MigrationRunner.files.find { |f| File.basename(f).start_with?(prefix) }
    File.read(file)
  end

  # Runs a block while counting UPDATE statements issued through the
  # ActiveRecord connection.
  def count_updates
    updates = 0
    subscriber = ActiveSupport::Notifications.subscribe("sql.active_record") do |*, payload|
      updates += 1 if payload[:sql].to_s.strip.upcase.start_with?("UPDATE")
    end
    yield
    updates
  ensure
    ActiveSupport::Notifications.unsubscribe(subscriber)
  end
end

RSpec.configure { |c| c.include CatalogHelpers }
