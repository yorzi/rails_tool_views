# RailsToolViews

Turn trusted Rails Partials and ViewComponents into persistent, interactive tools. Your Rails application owns authentication, permissions and business data. RubyLLM integration is optional.

[Documentation](https://rails-tool-views.wangyaodi.com) · [Getting started](https://rails-tool-views.wangyaodi.com/getting-started/) · [API](https://rails-tool-views.wangyaodi.com/api/) · [Roadmap](https://github.com/yorzi/rails_tool_views/blob/main/ROADMAP.md)

## Install

Requires Ruby 3.3 or later and a patched Rails release.

```sh
bundle add rails_tool_views
bin/rails generate rails_tool_views:install
bin/rails db:migrate
```

Continue with [Getting Started](https://rails-tool-views.wangyaodi.com/getting-started/) to configure authenticated scope and register your first component. Component and action policies deny access until you configure them.

## Try the demo

From this checkout:

```sh
bin/demo
```

Open http://127.0.0.1:3100 to review a reply in a persisted RubyLLM chat. Try both component renderers, retry a failed follow-up, and switch to the team lead to queue the confirmed reply locally. The demo runs offline. Start it with `DEMO_DELIVERY=worker` and run `bin/demo-worker` to deliver follow-ups from a second process. Use `bin/demo-workbench` for the original customer, ticket and lifecycle examples. See the [walkthrough](https://rails-tool-views.wangyaodi.com/demo/).

## Contribute

Read [Contributing](https://github.com/yorzi/rails_tool_views/blob/main/CONTRIBUTING.md) for development and documentation commands. Report vulnerabilities through the [private security channel](SECURITY.md).

Released under the [MIT license](LICENSE.txt). RailsToolViews is an unofficial community project, without affiliation or endorsement. Rails marks belong to David Heinemeier Hansson and are exclusively licensed to the Rails Foundation; see the [trademark policy](https://rubyonrails.org/trademarks).
