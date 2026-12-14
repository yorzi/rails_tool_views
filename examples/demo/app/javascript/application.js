import "@hotwired/turbo-rails"
import { Application, Controller } from "@hotwired/stimulus"
import railsToolViewsController from "rails_tool_views_controller"

Application.start().register("rails-tool-views", railsToolViewsController(Controller))
