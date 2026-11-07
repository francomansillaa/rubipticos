class CreateAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :attempts do |t|
      t.references :game, null: false, foreign_key: true
      t.string :guess, null: false
      t.boolean :correct, null: false, default: false
      t.timestamps
    end
  end
end
