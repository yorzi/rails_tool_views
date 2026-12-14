class CreateReviewWorkflow < ActiveRecord::Migration[8.1]
  def change
    add_column :chats, :actor_ref, :string, null: false
    add_column :chats, :tenant_ref, :string, null: false
    add_column :chats, :fail_next_delivery, :boolean, null: false, default: false

    create_table :reply_drafts do |t|
      t.references :chat, null: false, foreign_key: true, index: { unique: true }
      t.text :body, null: false
      t.timestamps
    end
    create_table :outbox_entries do |t|
      t.references :reply_draft, null: false, foreign_key: true, index: { unique: true }
      t.text :body, null: false
    end
    create_table :delivery_receipts do |t|
      t.string :delivery_key, null: false, index: { unique: true }
    end
  end
end
