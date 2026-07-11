# frozen_string_literal: true

# Loads and runs the numbered migrations in migrations/ one at a time,
# with strong_migrations enforcement active. You never need to touch
# this file.
module MigrationRunner
  MIGRATIONS_DIR = File.expand_path("../migrations", __dir__)

  module_function

  def files
    Dir.glob(File.join(MIGRATIONS_DIR, "*.rb")).sort
  end

  def class_for(file)
    basename = File.basename(file, ".rb")
    load file
    # 01_add_column_with_default -> AddColumnWithDefault
    const = basename.sub(/\A\d+_/, "").split("_").map(&:capitalize).join
    Object.const_get(const)
  end

  # Runs a single migration (by its number prefix, e.g. "01") in the up
  # direction. Raises whatever the migration raises — including
  # StrongMigrations::UnsafeMigration for unsafe operations.
  def run(prefix, direction: :up)
    file = files.find { |f| File.basename(f).start_with?(prefix) }
    raise ArgumentError, "no migration with prefix #{prefix}" unless file

    klass = class_for(file)
    klass.migrate(direction)
    klass
  end
end
