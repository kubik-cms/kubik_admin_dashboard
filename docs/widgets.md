# Dashboard widgets

## Model

The admin dashboard is a **fixed layout** of **widget slots**. Each slot has a stable symbolic `id` (see `Kubik::AdminDashboard::WidgetIds`). `kubik_admin_dashboard` ships a **default widget** per slot; other gems (or the host app) may **replace** that implementation by registering another widget with the **same id**.

We intentionally do **not** auto-discover widgets from the filesystem. Registration is **explicit** in a Rails initializer so load order and overrides stay predictable.

### Built-in slots

| ID | Default responsibility |
|----|------------------------|
| `quick_actions` | Config-driven shortcuts |
| `attention` | Aggregated “needs attention” mini index |
| `activity` | Activity feed adapter |
| `recent_media` | Recent uploads |
| `jobs` | Solid Queue summary / tabs (queued, failed, scheduled, recurring tasks) |

Layout order is `KubikAdminDashboard.configuration.widget_order` (defaults to the table order above).

## Widget contract

Subclass `Kubik::AdminDashboard::Widgets::Base` (or duck-type the same interface):

- `#id` — `Symbol`, must match the slot being overridden
- `#title` — panel title (empty string allowed, e.g. quick actions bar)
- `#width` — `:full` or `:half` (layout hint / `panel__double`)
- `#visible?(context)` — hide slot when `false`
- `#render(arbre, context)` — build UI with ActiveAdmin/Arbre on `arbre`

Use `Kubik::AdminDashboard::Context` for `config`, `helpers`, `request`, CanCan-style `can?`, and `dashboard_path` for pagination links.

Cross-model list panels (e.g. attention) omit “View all” when there is no single admin index. `render_list_panel` accepts optional `view_all_url` (used by `kubik_auditable` for the activity log). Single-resource panels (recent media, jobs) link to their full screens via header/footer actions.

**Compose, don’t fork:** cross-cutting rows (e.g. booking-link flags) should use `config.register_attention_source`, not a second attention widget.

## Overriding from another gem

In the gem’s engine, run **after** the dashboard gem is loaded:

```ruby
# lib/kubik_media_library/engine.rb
initializer "kubik_media_library.admin_dashboard_widget",
            after: "kubik_admin_dashboard.register_built_ins" do
  next unless defined?(KubikAdminDashboard)

  KubikAdminDashboard.configure do |config|
    config.replace_widget(
      Kubik::AdminDashboard::WidgetIds::RECENT_MEDIA,
      KubikMediaLibrary::Dashboard::RecentUploadsWidget.new
    )
  end
end
```

The media library widget **must** use `id :recent_media` (same as `WidgetIds::RECENT_MEDIA`). Only `#render` (and related private helpers) need differ from the default.

### Precedence

1. **Built-in** — registered in `WidgetRegistry.register_built_ins!`
2. **Overrides** — `config.replace_widget` / `WidgetRegistry.override`
3. **Disabled** — `config.disable_widget(id)` removes a slot from the layout

For the same `id`, **overrides always win** over built-ins; they are never merged.

If both a Kubik gem and the host app replace the same slot, **whoever runs `replace_widget` last wins**. Put host-specific overrides in `config/initializers/kubik_admin_dashboard.rb` and use `after:` on the initializer if you need to override a Kubik gem’s widget.

## Host app

```ruby
KubikAdminDashboard.configure do |config|
  config.replace_widget(:recent_media, MyApp::Dashboard::MediaWidget.new)
  config.disable_widget(:activity) # until activity gem is present
end
```

## New slots (not replacing a built-in)

```ruby
config.add_widget(MyGem::Dashboard::AiUsageWidget.new, after: :jobs)
```

`add_widget` registers the widget and inserts its `id` into `widget_order`.

## What we avoided (on purpose)

- **Zeitwerk/Railtie autoload discovery** — opaque order, hard to debug in multi-gem apps.
- **Partial override hooks** (replace only “the table”) — pushes a micro-plugin API; use a full widget class instead until a real shared need appears.
- **One widget per gem** — a gem may replace multiple slots or add several via `add_widget`.

## Optional upstream pattern

A Kubik gem that owns a dashboard slot typically provides:

- `lib/kubik_<name>/dashboard/<slot>_widget.rb`
- Engine initializer as above
- A note in the gem README: “Enables when `kubik_admin_dashboard` is bundled; replaces `recent_media`.”

No extra flag is required unless the widget is expensive or needs optional deps — then guard with `defined?(KubikAdminDashboard)` and/or a config boolean on the owning gem.