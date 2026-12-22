# Discourse MLM Daily Summary

Adds a daily activity summary alongside Discourse mailing list mode. Users opt
in under **Preferences → Emails → Send daily email summaries**. The site setting
`mlm_daily_summary_enabled` defaults to true. The hourly job skips delivery
when `disable_mailing_list_mode` is on. It selects opted-in users by the UTC
hour of their first visit, subject to the existing account eligibility checks.
It does not separately require the user's mailing list mode checkbox.

## Standard Docker installation

The branch below must first be available on the fork. For a release, substitute
the reviewed release tag or merged branch. Test on staging and take a Discourse
backup before rebuilding. A rebuild causes downtime and can update core and
other plugins.

As root on the host, save the current configuration and record the running
revisions for rollback. Keep the backup private because it contains credentials.

```sh
cd /var/discourse
cp -a containers/app.yml "containers/app.yml.before-mlm-$(date +%Y%m%d-%H%M%S)"
docker exec app git -C /var/www/discourse rev-parse HEAD
# For upgrades only
docker exec app git -C /var/www/discourse/plugins/discourse-mlm-daily-summary rev-parse HEAD
editor containers/app.yml
```

In the existing `hooks.after_code` command list for the plugins directory,
replace the old clone command or add the last line below. Keep all other
commands. Install only one copy and retain the directory name used by the
mailer.

```yaml
hooks:
  after_code:
    - exec:
        cd: $home/plugins
        cmd:
          - git clone https://github.com/discourse/docker_manager.git
          - git clone --branch fix-issue-18 --single-branch https://github.com/benreu/discourse-mlm-daily-summary.git
```

```sh
cd /var/discourse
./launcher rebuild app
./launcher logs app
```

Confirm the plugin appears in Admin → Plugins. Check the preferences page
and the admin dashboard for template warnings. No plugin migration or custom
field reset is needed.

## Maintenance and tests

The compatibility review used Discourse [2026.12.0-latest at f8f78fa8](https://github.com/discourse/discourse/tree/f8f78fa8df787519e3e119c1fe46659cd7e632eb).
For upgrades, check the `user-preferences-emails` outlet, the `emails` page
in the preferences save transformer and the user custom field serializer.
Keep the boolean key `user_mlm_daily_summary_enabled` and both locale files
for each language.

In a configured Discourse development checkout with this plugin under
`plugins/discourse-mlm-daily-summary`, test database prepared and browser
dependencies installed, run from the core root:

```sh
LOAD_PLUGINS=1 bin/rspec plugins/discourse-mlm-daily-summary/spec/system/email_preferences_spec.rb
```

With the Discourse development Docker container running, use
`bin/docker/rspec plugins/discourse-mlm-daily-summary/spec/system/email_preferences_spec.rb`.
Core automatically enables plugins for this path.

On staging with outgoing mail captured, check an existing opt-in, a new
account and an opt-out. Save, reload and verify unrelated email settings.
Disable the plugin and reload to check the control disappears. Re-enable
it and confirm the stored choice returns. Check English and German labels.
With recent visible posts, inspect HTML and text summaries for an eligible
test account and confirm opted-out accounts are skipped.

The mailer relies on core's internal `build_summary_for` and email helpers.
Check unsubscribe links before rollout. The plugin references
`@unsubscribe_key`, but the reviewed core creates a digest key outside
`build_summary_for`. A digest unsubscribe is distinct from this custom
preference. Users can opt out directly in Email preferences.

## Rollback

Turn off `mlm_daily_summary_enabled` to stop the job while investigating.
Restore the previous clone command (or remove the new line for a first
install) in `/var/discourse/containers/app.yml`. Use the saved configuration
if there have been no unrelated edits. Run `cd /var/discourse` and
`./launcher rebuild app`, then check logs and preferences again. An old
plugin using HBS may still fail on newer core. If necessary leave it removed
until a compatible revision is available. Keep the stored custom fields.
