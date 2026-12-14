# The delivery side of a split deployment: one scan over saved follow-ups.
# A production host runs the same scan from its scheduler or job queue.
class FollowUpWorker
  # Yields each interaction with its saved status or the code that rejected it.
  def self.run(retry_failed: false)
    statuses = retry_failed ? %w[pending failed] : %w[pending]
    RailsToolViews::AgentInteraction.where(status: statuses).includes(:surface).order(:id).each do |interaction|
      yield interaction, deliver(interaction, retry_failed: retry_failed)
    end
  end

  # The scope comes from the chat this host saved, never from the payload. One
  # rejected follow-up, such as a changed contract, must not stop the others.
  def self.deliver(interaction, retry_failed:)
    chat = Chat.for_surface!(interaction.surface.context_ref, interaction.surface)
    RailsToolViews.deliver(interaction.id, scope: chat.scope, adapter: ReviewDelivery, retry_failed: retry_failed).status
  rescue RailsToolViews::Error => error
    error.code
  end
  private_class_method :deliver
end
