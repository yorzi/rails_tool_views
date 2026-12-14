---
layout: default
title: "Getting Started"
nav_order: 1
description: "Install the gem and build an interactive ChoiceCard without an AI provider."
---

# {{ page.title }}

{{ page.description }}
{: .fs-6 .fw-300 }

After reading this guide, you will know:

* Install the engine into a Rails host.
* Register a trusted view and persist its state.
* Enable Turbo updates in an importmap or esbuild application.
* Resolve identity before accepting browser actions.

## Install the Engine

Use Ruby {{ site.requirements.ruby }} and Rails {{ site.requirements.rails }} with a database. {% if site.docs_unreleased %}This is the development guide for `main`. For a published version, choose the stable documentation in the version menu.{% else %}This guide covers version {{ site.version }}.{% endif %}

```sh
{% if site.docs_unreleased %}bundle add rails_tool_views --git https://github.com/yorzi/rails_tool_views --branch main{% else %}bundle add rails_tool_views --version {{ site.version }}{% endif %}
bin/rails generate rails_tool_views:install
bin/rails db:migrate
```

Use Rails 8.1.4.1 or a later patched release. Rails 7.2 has unresolved advisories. See the [compatibility matrix]({% link _reference/public-contract.md %}) before upgrading an older host. The gem also requires patched versions of Ruby default gems used by Rails, including CGI, ERB, URI, Resolv and Zlib; Bundler installs these even when your Ruby includes an older default.

For a local checkout, use `gem "rails_tool_views", path: "/path/to/rails_tool_views"` in the host Gemfile instead. Install `view_component` separately only if you use that renderer. RubyLLM is optional.

The installer creates four tables, a fail-closed initializer, and a mount named `:rails_tool_views`. Keep that name if you change the URL path. When `config/routes.rb` already mounts the Engine, the installer leaves that mount alone and adds no second one. An earlier unpublished development host follows [Upgrading]({% link _reference/upgrading.md %}) instead of running the installer again.

For a new Partial, use the [component generator]({% link _core_features/component-generator.md %}) to create closed schemas and denied policies. The complete registration below also works for an existing Partial.

## Register a ChoiceCard

Put the registration below inside `Rails.application.config.to_prepare do ... end` in the host initializer. Call `RailsToolViews.reset_registry!` at the start of that block so development reloads can register the components again.

```ruby
# docs-example: registration
RailsToolViews.register :choice_card,
  description: "Choose the next step", version: "1",
  partial: "choices/card", expose_to: [:agent],
  schema: {
    type: "object", additionalProperties: false,
    required: ["title"], properties: { title: { type: "string" } }
  },
  policy: ->(access) { access.actor == "alice" && access.tenant == "demo" },
  actions: {
    select_option: {
      schema: {
        type: "object", additionalProperties: false,
        required: ["key"], properties: { key: { type: "string", enum: ["compare", "continue"] } }
      },
      policy: ->(access) { access.actor == "alice" && access.tenant == "demo" },
      handler: ->(access) {
        RailsToolViews::Transition.new(state: { selected: access.arguments.fetch("key") })
      }
    }
  }
```

The fixed `alice`/`demo` identities are an isolated tutorial fixture. Replace both policies with host authorization before using real accounts. Options are defined by trusted application code, not by model-proposed props.

## Add the Existing View

Save this Partial as `app/views/choices/_card.html.erb`:

```erb
<h2><%= props.fetch("title") %></h2>
<p>Selected: <%= state["selected"] || "None" %></p>
<%= rails_tool_views_action_form(surface, :select_option) do |form| %>
  <%= form.select :key, [["Compare", "compare"], ["Continue", "continue"]] %>
  <%= form.submit "Save" %>
<% end %>
```

The form helper includes revision, action, component, and replay fields. The host still provides Rails CSRF protection.

## Enable Turbo Updates

Ordinary forms work without JavaScript: an action redirects back and the page renders the saved state. With Turbo enabled, an action replaces only its Surface. Register the shipped Stimulus controller to add loading feedback, ignore out-of-date replacements and move focus to the result.

In a default Rails 8 application with importmap, pin the controller:

```ruby
# config/importmap.rb
pin "rails_tool_views_controller"
```

Then register it in `app/javascript/controllers/index.js`:

```js
import { Controller } from "@hotwired/stimulus"
import railsToolViewsController from "rails_tool_views_controller"
application.register("rails-tool-views", railsToolViewsController(Controller))
```

For a Sprockets host, expose the module through the host manifest as well:

```js
// app/assets/config/manifest.js
//= link rails_tool_views_controller.js
```

Restart the server after you change `config/importmap.rb`. The asset exports a factory that takes your Stimulus `Controller` class, so the gem never loads a second copy of Stimulus.

### Bundle the Controller with esbuild

If your host uses esbuild, give the bare import an alias to the JavaScript file in the gem selected by Bundler. Run this from the host application root with the host's dependencies installed.

```sh
gem_root=$(bundle show rails_tool_views) || exit 1
./node_modules/.bin/esbuild app/javascript/application.js \
  --bundle --format=esm --outdir=app/assets/builds --public-path=/assets \
  --alias:rails_tool_views_controller="$gem_root/app/assets/javascripts/rails_tool_views_controller.js"
```

Use the same import and registration shown above in the module where you set up your Stimulus `application`. Add the alias to the build command your host runs for `assets:precompile` so production builds resolve the same module.

### Load the Controller with Propshaft

To load the module directly in the browser, import it from `asset_path("rails_tool_views_controller.js")`, as the demo's `test/dummy/app/views/layouts/application.html.erb` does.

## Present and Restore

In a Rails console, after the host has loaded the registration:

```ruby
# docs-example: lifecycle
scope = RailsToolViews::Scope.new(actor: "alice", tenant: "demo")
surface = RailsToolViews.present(:choice_card, props: { title: "Next step" }, scope: scope)
restored = RailsToolViews.restore(surface.id, scope: scope)
restored.revision
# => 1
```

Pass the Surface and authorized scope to your page and render it with `<%= rails_tool_views_surface(surface, scope: scope) %>`. For a reload, restore the stored Surface ID rather than presenting a new one.

Before a browser can post, configure `scope_resolver` to return the authenticated host's identity. See [Configuration]({% link _getting_started/configuration.md %}). The tutorial scope passed in the console does not authenticate a browser.

## Next Steps

* [How It Works]({% link _getting_started/overview.md %}) explains the state boundary.
* [Actions and Forms]({% link _core_features/actions.md %}) adds safe business actions.
