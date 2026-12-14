Rails.application.routes.draw do
  mount RailsToolViews::Engine => "/rails_tool_views", as: :rails_tool_views
  post "identity", to: "workbench#switch"
  post "drafts/:id/queue", to: "workbench#enqueue", as: :queue_draft
  root "workbench#show"
  post "reviews", to: "workbench#create"
  post "playground", to: "workbench#playground"
end
