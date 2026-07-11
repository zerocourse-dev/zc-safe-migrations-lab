# frozen_string_literal: true

# Task 5: rename phase 3 — retire the old `phone` column.
#
# UNSAFE version (dropping a column the app still selects = instant 500s):
#
#   remove_column :users, :phone       # blocked by strong_migrations
#
# The real-world safe pattern has an app-deploy step in the middle:
#   1. Ship `self.ignored_columns += ["phone"]` on the model and deploy,
#      so no running code selects the column anymore.
#   2. THEN drop the column, acknowledging the check with safety_assured —
#      that is exactly what strong_migrations' escape hatch is for, and
#      tasks 5-7 are the only places this lab permits it.
#
# Write the safe version: document the ignored_columns deploy in a comment
# (the specs check for it), then remove_column inside safety_assured.
class RenameColumnPhase3Drop < ActiveRecord::Migration[8.1]
  def up
    raise NotImplementedError, "Task 5: phase 3 — drop users.phone after the ignored_columns deploy"
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
