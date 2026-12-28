# kubik_admin_dashboard

Read-only ActiveAdmin home page for Kubik CMS apps: mini-index widgets for content health, publishing, media, jobs, and quick actions.

## Install

```ruby
gem "kubik_admin_dashboard", github: "kubik-cms/kubik_admin_dashboard", branch: "master"
```

Remove your host app's `app/admin/dashboard.rb` so the gem registers the Dashboard page.

```ruby
# config/initializers/kubik_admin_dashboard.rb
KubikAdminDashboard.configure do |config|
  config.content_resource_classes = %w[Page Distillery Itinerary Venue NewsArticle]

  config.quick_actions << {
    label: "Media library",
    url: ->(_ctx) { Rails.application.routes.url_helpers.admin_kubik_media_uploads_path }
  }

  # kubik_auditable (when installed and migrated) registers this automatically:
  # config.activity_feed = Kubik::Auditable::Dashboard::ActivityFeed

  config.register_attention_source DistilleryTours::Dashboard::BrokenBookingLinksAttentionSource
end
```

Add styles to your Active Admin bundle:

```scss
@import "kubik_admin_dashboard/dashboard";
```

The engine pins `admin/controllers/kubik_admin_dashboard_controller` on the host `kubik_importmap` for Turbo Frame pagination when Active Admin disables Drive.

## Activity feed contract

Configure `config.activity_feed` with an object that responds to `recent(limit:)` and returns an enumerable of objects responding to:

- `at` — `Time`
- `label` — `String`
- `url` — `String`
- `actor_name` — optional `String`

Or use `Kubik::AdminDashboard::ActivityEvent` values.

## Attention sources

Register a callable `call(context, limit:)` returning `Kubik::AdminDashboard::AttentionItem` structs.

## Widget overrides (Kubik gems)

Other gems replace a built-in slot by registering a widget with the **same `id`** (for example `Kubik::AdminDashboard::WidgetIds::RECENT_MEDIA`). Overrides take precedence over defaults; last `replace_widget` wins across initializers.

See [docs/widgets.md](docs/widgets.md) for the full convention, contract, and examples (including `kubik_media_library`).

## Upstream

This gem is designed for [kubik-cms](https://github.com/kubik-cms) and expects optional Kubik gems (`kubik_metatagable`, `kubik_publishable`, `kubik_templatable`, `kubik_media_library`) at runtime.