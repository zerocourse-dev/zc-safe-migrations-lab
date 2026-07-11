# frozen_string_literal: true

# Task 2: index `users.email` for the login lookup.
#
# UNSAFE version (holds a lock blocking writes for the whole build):
#
#   add_index :users, :email
#
# Write the safe version: CONCURRENTLY — which also means the migration
# cannot run inside a transaction.
class AddIndexConcurrently < ActiveRecord::Migration[8.1]
  def change
    raise NotImplementedError, "Task 2: add a concurrent index on users.email"
  end
end
