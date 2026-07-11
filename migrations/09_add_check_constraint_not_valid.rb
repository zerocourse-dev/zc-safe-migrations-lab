# frozen_string_literal: true

# Task 9: add a CHECK constraint balance_non_negative (balance_cents >= 0).
#
# UNSAFE version (validates every existing row under a lock as it adds):
#
#   add_check_constraint :accounts, "balance_cents >= 0", name: "balance_non_negative"
#
# Write the safe version in two steps: add it with validate: false
# (instant, enforced for new writes immediately), then
# validate_check_constraint in a separate step (scans existing rows
# holding only SHARE UPDATE EXCLUSIVE, so writes keep flowing). The spec
# checks the constraint exists, is validated, rejects negative balances,
# and that your source uses the two-step NOT VALID + validate pattern.
class AddCheckConstraintNotValid < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    raise NotImplementedError, "Task 9: balance_non_negative via NOT VALID then validate"
  end

  def down
    remove_check_constraint :accounts, "balance_cents >= 0",
      name: "balance_non_negative"
  end
end
