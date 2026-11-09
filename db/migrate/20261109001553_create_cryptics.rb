class CreateCryptics < ActiveRecord::Migration[8.1]
  def change
    create_table :cryptics do |t|
      t.string :source_id, null: false
      t.text :statement, null: false
      t.string :enumeration, null: false
      t.string :answer, null: false
      t.json :definitions, null: false, default: []
      t.json :indicators, null: false, default: []
      t.json :material, null: false, default: []
      t.string :cryptic_type, null: false
      t.string :difficulty, null: false
      t.text :hint, null: false
      t.text :explanation, null: false
      t.string :author, null: false
      t.boolean :active, null: false, default: true
      t.boolean :daily_eligible, null: false, default: false

      t.timestamps
    end
    add_index :cryptics, :source_id, unique: true
  end
end
