class AddStatusToMessages < ActiveRecord::Migration[8.1]
  def change
    add_column :messages, :status, :string, null: false, default: "done"
  end
end
