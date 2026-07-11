# frozen_string_literal: true

RSpec.describe "Safe migrations" do
  describe "no-cheat rules" do
    it "implements every migration (no NotImplementedError left) and keeps safety_assured out of tasks 1-4 and 7-10" do
      MigrationRunner.files.each do |file|
        src = File.read(file)
        base = File.basename(file)
        expect(src).not_to include("NotImplementedError"), "#{base} is still the skeleton"
        unless base.start_with?("05", "06", "07")
          expect(src).not_to include("safety_assured"),
            "#{base} uses safety_assured — only the column-drop tasks (5, 6) and the type-swap moment (7) may"
        end
      end
    end
  end

  describe "Task 1: add column with default" do
    it "adds users.timezone with default 'UTC' and leaves it nullable" do
      MigrationRunner.run("01")
      expect(column_exists?("users", "timezone")).to be(true)
      expect(column_default("users", "timezone")).to include("UTC")
      expect(column_not_null?("users", "timezone")).to be(false)
      expect(conn.select_value("SELECT timezone FROM users WHERE id = 1")).to eq("UTC")
    end
  end

  describe "Task 2: concurrent index" do
    it "declares disable_ddl_transaction! and builds a valid index on users.email" do
      klass = MigrationRunner.run("02")
      expect(klass.disable_ddl_transaction).to be(true),
        "a CONCURRENTLY index build cannot run inside a transaction"
      row = index_rows("users").find { |r| r["index_name"].include?("email") }
      expect(row).not_to be_nil, "no index on users.email found"
      expect(row["indisvalid"]).to be(true)
      expect(migration_source("02")).to match(/concurrently/i)
    end
  end

  describe "Tasks 3-5: zero-downtime rename" do
    it "phase 1 adds phone_number without touching phone" do
      MigrationRunner.run("03")
      expect(column_exists?("users", "phone_number")).to be(true)
      expect(column_exists?("users", "phone")).to be(true)
      expect(column_not_null?("users", "phone_number")).to be(false)
    end

    it "phase 2 backfills in batches (many small UPDATEs, not one)" do
      updates = count_updates { MigrationRunner.run("04") }
      expect(updates).to be > 5,
        "expected a batched backfill (saw #{updates} UPDATE statements)"
      mismatched = conn.select_value(<<~SQL).to_i
        SELECT count(*) FROM users
        WHERE phone IS DISTINCT FROM phone_number
      SQL
      expect(mismatched).to eq(0), "#{mismatched} rows have phone <> phone_number"
    end

    it "phase 3 drops the old column and documents the ignored_columns deploy" do
      expect(migration_source("05")).to include("ignored_columns")
      MigrationRunner.run("05")
      expect(column_exists?("users", "phone")).to be(false)
      expect(column_exists?("users", "phone_number")).to be(true)
    end
  end

  describe "Task 6: remove a dead column" do
    it "drops users.legacy_flags with the ignored_columns step documented" do
      expect(migration_source("06")).to include("ignored_columns")
      MigrationRunner.run("06")
      expect(column_exists?("users", "legacy_flags")).to be(false)
    end
  end

  describe "Task 7: phased int -> bigint" do
    it "moves accounts.balance_cents to bigint preserving every value" do
      checksum_before = conn.select_value("SELECT sum(balance_cents::bigint) FROM accounts")
      count_before = conn.select_value("SELECT count(*) FROM accounts")
      MigrationRunner.run("07")
      expect(column_type("accounts", "balance_cents")).to eq("bigint")
      expect(conn.select_value("SELECT sum(balance_cents) FROM accounts")).to eq(checksum_before)
      expect(conn.select_value("SELECT count(*) FROM accounts")).to eq(count_before)
      expect(column_not_null?("accounts", "balance_cents")).to be(true)
    end

    it "backfilled the new column in batches" do
      expect(migration_source("07")).to match(/while|loop|in_batches|each_slice|LIMIT/i)
    end
  end

  describe "Task 8: NOT NULL via NOT VALID + VALIDATE" do
    it "ends with users.timezone NOT NULL, added the two-step way" do
      src = migration_source("08")
      expect(src).to match(/validate:\s*false|NOT VALID/i)
      expect(src).to match(/validate_check_constraint|VALIDATE CONSTRAINT/i)
      MigrationRunner.run("08")
      expect(column_not_null?("users", "timezone")).to be(true)
    end
  end

  describe "Task 9: CHECK constraint NOT VALID then VALIDATE" do
    it "creates balance_non_negative and validates it as a separate step" do
      src = migration_source("09")
      expect(src).to match(/validate:\s*false|NOT VALID/i)
      expect(src).to match(/validate_check_constraint|VALIDATE CONSTRAINT/i)
      MigrationRunner.run("09")
      row = constraint("balance_non_negative")
      expect(row).not_to be_nil, "constraint balance_non_negative not found"
      expect(row["contype"]).to eq("c")
      expect(row["convalidated"]).to be(true)
      expect {
        conn.execute("INSERT INTO accounts (user_id, balance_cents) VALUES (1, -5)")
      }.to raise_error(ActiveRecord::StatementInvalid, /balance_non_negative/)
    end
  end

  describe "Task 10: batched data backfill" do
    it "fills NULL names in many small UPDATEs" do
      nulls_before = conn.select_value("SELECT count(*) FROM users WHERE name IS NULL").to_i
      expect(nulls_before).to be > 0
      updates = count_updates { MigrationRunner.run("10") }
      expect(updates).to be > 5,
        "expected a batched backfill (saw #{updates} UPDATE statements)"
      expect(conn.select_value("SELECT count(*) FROM users WHERE name IS NULL").to_i).to eq(0)
      expect(conn.select_value(
        "SELECT count(*) FROM users WHERE name = 'Anonymous'"
      ).to_i).to eq(nulls_before)
    end
  end
end
