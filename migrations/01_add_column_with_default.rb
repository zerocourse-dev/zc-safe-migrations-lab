# frozen_string_literal: true

# Task 1: add `users.timezone` (text) with default 'UTC', NOT NULL later.
#
# UNSAFE version (locks the table on old PostgreSQL, and even on modern PG
# combining default + NOT NULL + backfill in one step is where outages
# come from):
#
#   add_column :users, :timezone, :text, default: "UTC", null: false
#
# Write the safe version: on PostgreSQL 11+ adding a column WITH a default
# is metadata-only — do that here, leave NOT NULL to task 8's pattern.
class AddColumnWithDefault < ActiveRecord::Migration[8.1]
  def change
    raise NotImplementedError, "Task 1: add users.timezone with default 'UTC' (no NOT NULL here)"
  end
end
