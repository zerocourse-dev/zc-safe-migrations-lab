# frozen_string_literal: true

# Task 7: change accounts.balance_cents from integer to bigint.
#
# UNSAFE version (rewrites the whole table under an ACCESS EXCLUSIVE lock):
#
#   change_column :accounts, :balance_cents, :bigint
#
# Write the safe, phased version: add a new bigint column (metadata-only),
# copy the data across a chunk at a time, then take one brief reviewed
# lock to swap the columns and restore the default + NOT NULL. The spec
# checks the final column is bigint, NOT NULL, every value preserved, and
# that your copy step processes rows in small groups rather than one
# statement over the whole table.
class ChangeColumnTypePhased < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    raise NotImplementedError, "Task 7: phased int -> bigint for accounts.balance_cents"
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
