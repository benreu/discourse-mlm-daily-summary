import Component from "@glimmer/component";
import { service } from "@ember/service";
import PreferenceCheckbox from "discourse/components/preference-checkbox";
import { i18n } from "discourse-i18n";

export default class MlmDailySummary extends Component {
  @service siteSettings;

  <template>
    {{#if this.siteSettings.mlm_daily_summary_enabled}}
      <div class="control-group">
        <div class="control-label">{{i18n "mlm_daily_summary.daily"}}</div>
        <PreferenceCheckbox
          data-setting-name="user-mlm-daily-summary-enabled"
          @checked={{@outletArgs.model.custom_fields.user_mlm_daily_summary_enabled}}
          @labelKey="mlm_daily_summary.preference_label"
        />
        <div class="instructions">{{i18n
            "mlm_daily_summary.instructions"
          }}</div>
      </div>
    {{/if}}
  </template>
}
