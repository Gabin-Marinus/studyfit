class AddAdaptingToChats < ActiveRecord::Migration[8.1]
  def change
    add_column :chats, :adapting, :boolean, null: false, default: false
  end
end
