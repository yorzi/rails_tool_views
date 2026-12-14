class ReviewDelivery
  def self.call(payload, delivery_key:)
    surface = RailsToolViews::Surface.find(payload.fetch("surface_id"))
    chat = Chat.for_surface!(payload.fetch("context_ref"), surface)
    if Chat.where(id: chat.id, fail_next_delivery: true).update_all(fail_next_delivery: false) == 1
      raise "Simulated offline delivery failure"
    end

    # Only a local scripted model runs inside this transaction. Reserving the
    # unique key before asking makes the transcript and receipt commit together.
    delivery = ->(key, &turn) do
      chat.with_lock do
        receipt = DeliveryReceipt.create_or_find_by!(delivery_key: key)
        if receipt.previously_new_record? && !turn.call
          raise "The review chat has an unfinished turn"
        end
      end
    end
    resolver = ->(context, interaction) do
      Chat.for_surface!(context, RailsToolViews::Surface.find(interaction.fetch("surface_id"))).prepare_review
    end
    RailsToolViews::Adapters::RubyLLM::Continuation.new(chat_resolver: resolver, delivery: delivery).call(payload, delivery_key: delivery_key)
  end
end
