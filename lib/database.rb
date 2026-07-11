# frozen_string_literal: true

# Connection + baseline "production" schema for the Safe Migrations Lab.
# You never need to touch this file.
require "active_record"
require "pg"
require "strong_migrations"
require "uri"

module Database
  DEFAULT_URL = "postgres://localhost/zc_safe_migrations_test"

  module_function

  def url
    ENV.fetch("DATABASE_URL", DEFAULT_URL)
  end

  def db_name
    URI.parse(url).path.delete_prefix("/")
  end

  # URL pointing at the maintenance database (for CREATE/DROP DATABASE).
  def maintenance_url
    uri = URI.parse(url)
    uri.path = "/postgres"
    uri.to_s
  end

  def recreate!
    conn = PG.connect(maintenance_url)
    conn.exec("DROP DATABASE IF EXISTS #{conn.quote_ident(db_name)} WITH (FORCE)")
    conn.exec("CREATE DATABASE #{conn.quote_ident(db_name)}")
  ensure
    conn&.close
  end

  def connect!
    ActiveRecord::Base.establish_connection(url)
  end

  def connection
    ActiveRecord::Base.connection
  end

  # The "production" baseline the migrations run against. Deliberately
  # created with raw DDL (not migrations) — this is the state you inherit.
  def load_baseline!
    connection.execute(<<~SQL)
      CREATE TABLE users (
        id bigserial PRIMARY KEY,
        email text NOT NULL,
        name text,
        phone text,
        legacy_flags text,
        created_at timestamptz NOT NULL DEFAULT now()
      );

      CREATE TABLE accounts (
        id bigserial PRIMARY KEY,
        user_id bigint NOT NULL REFERENCES users(id),
        balance_cents integer NOT NULL DEFAULT 0,
        plan text NOT NULL DEFAULT 'free',
        created_at timestamptz NOT NULL DEFAULT now()
      );

      CREATE TABLE events (
        id bigserial PRIMARY KEY,
        user_id bigint,
        kind text NOT NULL,
        payload jsonb NOT NULL DEFAULT '{}',
        occurred_at timestamptz NOT NULL DEFAULT now()
      );
    SQL
  end

  def seed!
    connection.execute(<<~SQL)
      INSERT INTO users (email, name, phone, legacy_flags)
      SELECT 'user' || n || '@example.com',
             CASE WHEN n % 11 = 0 THEN NULL ELSE 'User ' || n END,
             CASE WHEN n % 7 = 0 THEN NULL ELSE '+1555' || lpad(n::text, 7, '0') END,
             CASE WHEN n % 3 = 0 THEN 'beta' ELSE NULL END
      FROM generate_series(1, 10000) AS n;

      INSERT INTO accounts (user_id, balance_cents, plan)
      SELECT n, (n * 37) % 100000, CASE WHEN n % 5 = 0 THEN 'pro' ELSE 'free' END
      FROM generate_series(1, 10000) AS n;

      INSERT INTO events (user_id, kind, occurred_at)
      SELECT (n % 10000) + 1,
             CASE n % 3 WHEN 0 THEN 'login' WHEN 1 THEN 'purchase' ELSE 'view' END,
             now() - (n || ' minutes')::interval
      FROM generate_series(1, 5000) AS n;
    SQL
  end

  def reset!
    recreate!
    ActiveRecord::Base.connection_handler.clear_all_connections!
    connect!
    load_baseline!
    seed!
  end
end

StrongMigrations.start_after = 0
StrongMigrations.lock_timeout = 10
StrongMigrations.statement_timeout = 3600
