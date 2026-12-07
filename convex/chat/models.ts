import { query } from "../_generated/server";
import { DEFAULT_MODEL_ID, MODEL_CATALOG } from "./model_catalog";

export const listModels = query({
  args: {},
  handler: () => {
    const providers = new Map<string, string>();
    for (const model of MODEL_CATALOG) {
      providers.set(model.provider, model.providerLabel);
    }
    return {
      providers: Array.from(providers.entries()).map(([id, label]) => ({
        id,
        label,
      })),
      models: MODEL_CATALOG.map((m) => ({
        id: m.id,
        label: m.label,
        provider: m.provider,
      })),
      defaultModelId: DEFAULT_MODEL_ID,
    };
  },
});
