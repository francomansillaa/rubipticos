class AddNameKeyToPlayersAndBlockedNames < ActiveRecord::Migration[8.1]
  class MigrationRecord < ActiveRecord::Base
    self.abstract_class = true
  end

  class MigrationPlayer < MigrationRecord
    self.table_name = "players"
  end

  class MigrationBlockedName < MigrationRecord
    self.table_name = "blocked_names"
  end

  def up
    add_column :players, :name_key, :string
    add_column :blocked_names, :name_key, :string

    backfill_name_key(MigrationPlayer, "players")
    backfill_name_key(MigrationBlockedName, "blocked_names")

    change_column_null :players, :name_key, false
    change_column_null :blocked_names, :name_key, false

    remove_index :players, name: "index_players_on_lower_name"
    remove_index :blocked_names, name: "index_blocked_names_on_lower_name"

    add_index :players, :name_key, unique: true
    add_index :blocked_names, :name_key, unique: true
  end

  def down
    remove_index :players, :name_key
    remove_index :blocked_names, :name_key

    add_index :players, "lower(name)", unique: true, name: "index_players_on_lower_name"
    add_index :blocked_names, "lower(name)", unique: true, name: "index_blocked_names_on_lower_name"

    remove_column :players, :name_key
    remove_column :blocked_names, :name_key
  end

  private
    def backfill_name_key(model, table_name)
      colliding_keys = model.all
        .group_by { |record| record.name.downcase }
        .select { |_, records| records.size > 1 }
        .keys

      if colliding_keys.any?
        raise ActiveRecord::IrreversibleMigration, "#{table_name} has names that collide once downcased: #{colliding_keys.join(', ')}"
      end

      model.find_each { |record| record.update_column(:name_key, record.name.downcase) }
    end
end
