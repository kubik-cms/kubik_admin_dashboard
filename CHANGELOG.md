# Changelog

## 0.1.0

- ActiveAdmin Dashboard page replacing the default blank slate; host apps drop `app/admin/dashboard.rb`.
- Built-in widgets: quick actions, Solid Queue jobs summary, aggregated attention queue, activity feed adapter, recent media.
- Widget registry with stable slot IDs, `replace_widget` / `disable_widget` / `add_widget`, and per-slot Turbo frames with paginated list panels.
- Configurable content resource classes, quick actions, attention sources, and `activity_feed` contract.
- `PublishingScopes` helpers for attention eligibility (publish state, scheduled datetime publishes, content templates).
- Cross-model scheduled / recently published / recently created list panels intentionally omitted until per-resource collation pages exist.