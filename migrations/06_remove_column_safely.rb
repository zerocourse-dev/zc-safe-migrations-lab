# frozen_string_literal: true

# Task 6: remove the dead `users.legacy_flags` column.
#
# UNSAFE version:
#
#   remove_column :users, :legacy_flags
#
# Same pattern as task 5: comment documenting that the model shipped
# `self.ignored_columns += ["legacy_flags"]` first, then remove_column
# inside safety_assured (permitted in tasks 5-7 only).
class RemoveColumnSafely < ActiveRecord::Migration[8.1]
  def up
    raise NotImplementedError, "Task 6: drop users.legacy_flags after the ignored_columns deploy"
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
