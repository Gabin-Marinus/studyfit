class CreatePlans < ActiveRecord::Migration[8.1]
  def change
    create_table :plans do |t|
      t.references :chat, null: false, foreign_key: true
      t.integer :version, null: false, default: 1
      t.jsonb :data, null: false, default: {}
      t.text :changes_summary
      t.timestamps
    end
    add_index :plans, [ :chat_id, :version ], unique: true
  end
end
