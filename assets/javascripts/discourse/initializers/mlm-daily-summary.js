import { apiInitializer } from "discourse/lib/api";

export default apiInitializer((api) => {
  if (api.container.lookup("service:site-settings").mlm_daily_summary_enabled) {
    api.addSaveableCustomFields("emails");
  }
});
