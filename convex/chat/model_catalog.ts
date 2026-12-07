export type ProviderModel = {
  id: string;
  label: string;
  model: string;
  provider: string;
  providerLabel: string;
  baseUrl: string;
};

export const MODEL_CATALOG: ProviderModel[] = [
  {
    id: "groq:llama-3.3-70b-versatile",
    label: "Llama 3.3 70B Versatile",
    model: "llama-3.3-70b-versatile",
    provider: "groq",
    providerLabel: "Groq",
    baseUrl: "https://api.groq.com/openai/v1",
  },
  {
    id: "groq:llama-3.1-8b-instant",
    label: "Llama 3.1 8B Instant",
    model: "llama-3.1-8b-instant",
    provider: "groq",
    providerLabel: "Groq",
    baseUrl: "https://api.groq.com/openai/v1",
  },
  {
    id: "openrouter:openai/gpt-oss-20b:free",
    label: "OpenAI GPT OSS 20B (free)",
    model: "openai/gpt-oss-20b:free",
    provider: "openrouter",
    providerLabel: "OpenRouter",
    baseUrl: "https://openrouter.ai/api/v1",
  },
  {
    id: "openrouter:nvidia/nemotron-3-ultra-550b-a55b:free",
    label: "NVIDIA Nemotron 3 Ultra (free)",
    model: "nvidia/nemotron-3-ultra-550b-a55b:free",
    provider: "openrouter",
    providerLabel: "OpenRouter",
    baseUrl: "https://openrouter.ai/api/v1",
  },
  {
    id: "mistral:mistral-small-latest",
    label: "Mistral Small Latest",
    model: "mistral-small-latest",
    provider: "mistral",
    providerLabel: "Mistral",
    baseUrl: "https://api.mistral.ai/v1",
  },
  {
    id: "mistral:mistral-large-latest",
    label: "Mistral Large Latest",
    model: "mistral-large-latest",
    provider: "mistral",
    providerLabel: "Mistral",
    baseUrl: "https://api.mistral.ai/v1",
  },
  {
    id: "sambanova:Meta-Llama-3.3-70B-Instruct",
    label: "Meta Llama 3.3 70B Instruct",
    model: "Meta-Llama-3.3-70B-Instruct",
    provider: "sambanova",
    providerLabel: "SambaNova",
    baseUrl: "https://api.sambanova.ai/v1",
  },
  {
    id: "sambanova:DeepSeek-V3.2",
    label: "DeepSeek V3.2",
    model: "DeepSeek-V3.2",
    provider: "sambanova",
    providerLabel: "SambaNova",
    baseUrl: "https://api.sambanova.ai/v1",
  },
];

export const DEFAULT_MODEL_ID = "groq:llama-3.3-70b-versatile";

export type ResolvedModel = {
  model: string;
  baseUrl: string;
  provider: string;
};

const MODEL_LOOKUP = new Map(MODEL_CATALOG.map((m) => [m.id, m]));

export function resolveModel(modelId?: string): ResolvedModel | null {
  const id = modelId && modelId.length > 0 ? modelId : DEFAULT_MODEL_ID;
  const entry = MODEL_LOOKUP.get(id);
  if (!entry) return null;
  return {
    model: entry.model,
    baseUrl: entry.baseUrl,
    provider: entry.provider,
  };
}
