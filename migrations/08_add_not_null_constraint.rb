# frozen_string_literal: true

# Task 8: make users.timezone NOT NULL.
#
# UNSAFE version (a full blocking table scan holding ACCESS EXCLUSIVE):
#
#   change_column_null :users, :timezone, false
#
# Write the safe version: add a CHECK (timezone IS NOT NULL) with
# validate: false (instant), validate it separately (scans without
# blocking writes), then set the column NOT NULL — on PostgreSQL 12+ this
# reuses the validated check instead of scanning again. The spec looks for
# `validate: false` / `NOT VALID` and a separate validate step in your
# source, and checks the column ends up NOT NULL.
class AddNotNullConstraint < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    raise NotImplementedError, "Task 8: users.timezone NOT NULL the two-step way"
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
