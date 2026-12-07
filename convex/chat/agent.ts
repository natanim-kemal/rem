import { ChatOpenAI } from "@langchain/openai";
import { createAgent, tool } from "langchain";
import { z } from "zod";
import type { ResolvedModel } from "./model_catalog";
import { formatSearchResults, searchWeb } from "./search";

export type AgentInput = {
  messages: Array<{ role: string; content: string }>;
  model: ResolvedModel;
  apiKey: string;
  systemPrompt: string;
  searchApiKey?: string;
  searchProvider?: string;
  enableSearch: boolean;
};

export async function* streamAgent(
  input: AgentInput,
): AsyncGenerator<string, void, void> {
  const model = new ChatOpenAI({
    model: input.model.model,
    apiKey: input.apiKey,
    configuration: { baseURL: input.model.baseUrl },
    maxRetries: 1,
    timeout: 60000,
  });

  const search = tool(
    async ({ query }: { query: string }) => {
      const result = await searchWeb(
        query,
        input.searchProvider ?? "tavily",
        input.searchApiKey ?? "",
      );
      return result
        ? formatSearchResults(result.results, result.provider)
        : "Web search is not configured or returned no results.";
    },
    {
      name: "searchWeb",
      description:
        "Search the web for current or missing facts the article does not cover.",
      schema: z.object({
        query: z.string().describe("A concise web search query."),
      }),
    },
  );

  const agent = createAgent({
    model,
    tools: input.enableSearch ? [search] : [],
    systemPrompt: input.systemPrompt,
  });

  const stream = await agent.stream(
    {
      messages: input.messages.map((message) => ({
        role: message.role as "user" | "assistant",
        content: message.content,
      })),
    },
    { streamMode: "messages" },
  );

  for await (const [chunk, metadata] of stream) {
    if (metadata.langgraph_node && metadata.langgraph_node !== "model") {
      continue;
    }
    const text = chunk.text;
    if (text) yield text;
  }
}
