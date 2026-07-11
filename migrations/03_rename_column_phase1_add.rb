# frozen_string_literal: true

# Task 3: rename `users.phone` -> `users.phone_number`, phase 1 of 3.
#
# UNSAFE version (instantly breaks every running app server still
# reading/writing `phone`):
#
#   rename_column :users, :phone, :phone_number
#
# Zero-downtime rename is three deploys: (1) add the new column,
# (2) backfill + dual-write, (3) drop the old column once nothing reads it.
# Phase 1: add `phone_number` (same type, no default, nullable).
class RenameColumnPhase1Add < ActiveRecord::Migration[8.1]
  def change
    raise NotImplementedError, "Task 3: phase 1 — add users.phone_number"
  end
end
