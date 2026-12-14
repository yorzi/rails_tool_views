class ChoiceComponent < ViewComponent::Base
  def initialize(surface:, state:)
    @surface, @state = surface, state
  end

  def call
    render partial: "workbench/choice", locals: { surface: @surface, state: @state }
  end
end
