---
layout: default
title: "Release History"
nav_order: 9
description: "Find published versions and the guides for each release."
guide: false
---

# {{ page.title }}

{{ page.description }}
{: .fs-6 .fw-300 }

{% unless site.released %}
The next candidate is [{{ site.version }}]({% link _getting_started/whats-new-in-1-1.md %}). Published versions follow.
{% endunless %}

| Version | Date | Highlights |
| --- | --- | --- |
| [1.1.0](https://github.com/yorzi/rails_tool_views/releases/tag/v1.1.0) | 2026-12-14 | [Delivery from a separate worker, a payload-aware chat resolver and a standalone demo]({% link _getting_started/whats-new-in-1-1.md %}). |
| [1.0.2](https://github.com/yorzi/rails_tool_views/releases/tag/v1.0.2) | 2026-10-30 | The installer keeps an existing Engine mount; [one runtime per process]({% link _getting_started/configuration.md %}#share-one-runtime) is documented. |
| [1.0.1](https://github.com/yorzi/rails_tool_views/releases/tag/v1.0.1) | 2026-10-28 | The RubyLLM adapter requires RubyLLM 2.0 ([Upgrading]({% link _reference/upgrading.md %})), chat integration guides and an agent chat demo. |
| [1.0.0](https://github.com/yorzi/rails_tool_views/releases/tag/v1.0.0) | 2026-10-26 | [Frozen public contract]({% link _getting_started/whats-new-in-1-0.md %}), attested delivery reconciliation and paged cleanup. |
| [0.4.0](https://github.com/yorzi/rails_tool_views/releases/tag/v0.4.0) | 2026-10-20 | [Recovery and diagnostics]({% link _reference/whats-new-in-0-4.md %}). |
| [0.3.0](https://github.com/yorzi/rails_tool_views/releases/tag/v0.3.0) | 2026-10-19 | [Explicit lifecycle and scoped retention]({% link _reference/whats-new-in-0-3.md %}). |
| [0.2.0](https://github.com/yorzi/rails_tool_views/releases/tag/v0.2.0) | 2026-10-18 | [Partial generator and complete HTML correction pages]({% link _reference/whats-new-in-0-2.md %}). |
| [0.1.0](https://github.com/yorzi/rails_tool_views/releases/tag/v0.1.0) | 2026-10-18 | [First public release]({% link _reference/whats-new.md %}): trusted components, durable Surfaces, authorized actions and optional RubyLLM integration. |

The first public release starts at `0.1.0`. Earlier `0.2` and `0.3` labels were unpublished development candidates, not releases or compatibility promises.

1.0.0 starts the compatibility promise in the [Public Contract]({% link _reference/public-contract.md %}). See [Upgrading]({% link _reference/upgrading.md %}) to move from 0.4.

The latest stable tag is built at `/` and the default branch at `/next/`. The newest 0.x release, 0.4.0, stays under `/v0/`.
