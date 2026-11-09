class AddForeignKeyToGamesCrypticId < ActiveRecord::Migration[8.1]
  def change
    add_foreign_key :games, :cryptics
  end
end
