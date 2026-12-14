class Message < ApplicationRecord
  acts_as_message

  # The continuation sends the saved action to the model as a JSON user turn.
  def transcript_text
    content.to_s.start_with?('{"type":"agent_interaction"') ? "I confirmed the reply in the review card." : content
  end
end
