# frozen_string_literal: true

# Task 4: rename phase 2 — copy `phone` into `phone_number` IN BATCHES.
#
# UNSAFE version (one giant UPDATE: long transaction, table-wide row locks,
# WAL burst, replica lag):
#
#   execute "UPDATE users SET phone_number = phone"
#
# Write the safe version the strong_migrations way: define a lightweight
# model inside the migration (self.table_name = "users") and copy with
# `in_batches(of: 1000) { |batch| batch.update_all(...) }` — data work
# goes through models, never raw execute (strong_migrations flags every
# execute because it can't inspect SQL). In a real app the deploy between
# phases 1 and 2 also dual-writes both columns.
class RenameColumnPhase2Backfill < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    raise NotImplementedError, "Task 4: phase 2 — batched backfill of phone_number"
  end

  def down
    # backfill is not reversible; nothing to do
  end
end
