import "@hotwired/turbo-rails"
import { Application, Controller } from "@hotwired/stimulus"
import railsToolViewsController from "rails_tool_views_controller"

const application = Application.start()
application.register("rails-tool-views", railsToolViewsController(Controller))

// Host-owned: a follow-up adds turns to the chat, so read the transcript again
// after a card's action or retry. The card keeps its own focus and state.
application.register("transcript", class extends Controller {
  static targets = ["frame"]
  static values = { url: String }

  reload() {
    if (this.frameTarget.getAttribute("src")) this.frameTarget.reload()
    else this.frameTarget.src = this.urlValue
  }
})
