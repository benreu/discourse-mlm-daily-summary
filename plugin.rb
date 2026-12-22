# name: discourse-mlm-daily-summary
# about: Brings back the daily summary email for mailing list mode users.
# version: 0.1
# author: Joe Buhlig joebuhlig.com
# url: https://www.github.com/joebuhlig/discourse-mlm-daily-summary

enabled_site_setting :mlm_daily_summary_enabled

require_relative "lib/discourse_mlm_daily_summary/engine"

after_initialize do
  field = "user_mlm_daily_summary_enabled"
  register_user_custom_field_type(field, :boolean)
  register_editable_user_custom_field(field)
  DiscoursePluginRegistry.serialized_current_user_fields << field

  # Preserve the original top-level attribute without writing during serialization.
  add_to_serializer(:user, :user_mlm_daily_summary_enabled, respect_plugin_enabled: false) do
    object.custom_fields[field] || false
  end
end
