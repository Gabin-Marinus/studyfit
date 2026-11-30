class AddOwnerAndTokenToChats < ActiveRecord::Migration[8.1]
  def change
    # nullable so chats created before accounts existed don't block the migration;
    # they simply belong to nobody and can't be opened
    add_reference :chats, :user, foreign_key: true, null: true
    add_column :chats, :token, :string
    add_column :chats, :plan_status, :string, null: false, default: "none"
    add_index :chats, :token, unique: true
  end
end
