# frozen_string_literal: true

# Task 10: backfill NULL users.name values to 'Anonymous'.
#
# UNSAFE version (one giant UPDATE that locks every affected row for the
# duration and bloats the table in a single transaction):
#
#   User.where(name: nil).update_all(name: "Anonymous")
#
# Write the safe version: walk the rows in id-ordered batches (in_batches
# / each_slice / a LIMIT loop) so each UPDATE is its own short transaction
# over at most ~1000 rows — brief locks, and replicas + autovacuum keep
# pace. The spec counts your UPDATE statements (expects many, not one) and
# checks every NULL name ended up 'Anonymous'.
class BackfillInBatches < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    raise NotImplementedError, "Task 10: batched backfill of NULL users.name"
  end

  def down
    # not reversible; nothing to do
  end
end
