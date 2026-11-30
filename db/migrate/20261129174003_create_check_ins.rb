class CreateCheckIns < ActiveRecord::Migration[8.1]
  def change
    create_table :check_ins do |t|
      t.references :plan, null: false, foreign_key: true
      t.string :feeling, null: false
      t.integer :minutes
      t.text :note
      t.timestamps
    end
  end
end
