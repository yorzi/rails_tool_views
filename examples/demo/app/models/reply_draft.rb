class ReplyDraft < ApplicationRecord
  belongs_to :chat
  has_one :outbox_entry
end
