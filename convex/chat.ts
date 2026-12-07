import { httpAction } from "./_generated/server";
import { internal } from "./_generated/api";
import type { Id } from "./_generated/dataModel";
import { streamAgent } from "./chat/agent";
import { fetchUrlContent } from "./chat/extract";
import { buildSystemPrompt } from "./chat/gateway";
import { resolveModel } from "./chat/model_catalog";
import { DONE_EVENT, formatTokenEvent, SSE_HEADERS } from "./chat/sse";

function json(status: number, error: string): Response {
  return new Response(JSON.stringify({ error }), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

export const chatStream = httpAction(async (ctx, request) => {
  const authHeader = request.headers.get("Authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return json(401, "Unauthorized");
  }
  let identity;
  try {
    identity = await ctx.auth.getUserIdentity();
  } catch {
    return json(401, "Invalid or expired token");
  }
  if (!identity) {
    return json(401, "Invalid token");
  }

  const user = await ctx.runQuery(internal.chat.internal.getUserByClerkId, {
    clerkId: identity.subject,
  });
  if (!user) {
    return json(401, "User not found");
  }

  let body: {
    itemId?: unknown;
    history?: unknown;
    modelId?: unknown;
    apiKey?: unknown;
    searchApiKey?: unknown;
    searchProvider?: unknown;
    webSearch?: unknown;
  };
  try {
    body = (await request.json()) as {
      itemId?: unknown;
      history?: unknown;
      modelId?: unknown;
      apiKey?: unknown;
      searchApiKey?: unknown;
      searchProvider?: unknown;
      webSearch?: unknown;
    };
  } catch {
    return json(400, "Invalid JSON body");
  }

  if (typeof body.itemId !== "string" || body.itemId.length === 0) {
    return json(400, "itemId is required");
  }
  if (!Array.isArray(body.history) || body.history.length > 20) {
    return json(400, "history must be an array of at most 20 messages");
  }
  const history = body.history as Array<{ role: string; content: string }>;
  for (const message of history) {
    if (
      !message ||
      typeof message.role !== "string" ||
      !["user", "assistant"].includes(message.role)
    ) {
      return json(400, "invalid history message role");
    }
    if (
      typeof message.content !== "string" ||
      message.content.length === 0 ||
      message.content.length > 4000
    ) {
      return json(400, "invalid history message content");
    }
  }
  if (body.modelId !== undefined && typeof body.modelId !== "string") {
    return json(400, "modelId must be a string");
  }
  if (typeof body.apiKey !== "string" || body.apiKey.trim().length === 0) {
    return json(400, "apiKey is required");
  }
  if (
    body.searchApiKey !== undefined &&
    typeof body.searchApiKey !== "string"
  ) {
    return json(400, "searchApiKey must be a string");
  }
  if (
    body.searchProvider !== undefined &&
    typeof body.searchProvider !== "string"
  ) {
    return json(400, "searchProvider must be a string");
  }
  if (body.webSearch !== undefined && typeof body.webSearch !== "boolean") {
    return json(400, "webSearch must be a boolean");
  }

  const resolvedModel = resolveModel(body.modelId as string | undefined);
  if (!resolvedModel) {
    return json(400, "Unknown model");
  }

  const item = await ctx.runQuery(internal.chat.internal.getItemById, {
    itemId: body.itemId as Id<"items">,
  });
  if (!item) {
    return json(404, "Item not found. Sync the app and try again.");
  }
  if (item.userId !== user._id) {
    return json(403, "Not authorized");
  }

  const maxStreams = Number(process.env.CHAT_MAX_STREAMS_PER_USER || "30") || 30;
  const active = await ctx.runQuery(internal.chat.internal.countActiveStreams, {
    userId: user._id,
    cutoff: Date.now() - 2 * 60 * 1000,
  });
  if (active >= maxStreams) {
    return json(429, "Too many active chats. Try again in a moment.");
  }
  const streamId = await ctx.runMutation(
    internal.chat.internal.startChatStream,
    { userId: user._id },
  );

  try {
    let contextText = "";
    let limited = false;
    const url = item.url;
    if (url && /^https?:\/\//i.test(url)) {
      const cached = await ctx.runQuery(internal.chat.internal.getChatContent, {
        url,
      });
      if (cached) {
        contextText = cached.text;
      } else {
        const result = await fetchUrlContent(url);
        if (result.text) {
          contextText = result.text;
          await ctx.runMutation(internal.chat.internal.setChatContent, {
            url,
            text: result.text,
          });
        } else {
          limited = true;
        }
      }
    } else {
      limited = true;
    }
    if (!contextText) {
      contextText = [item.title, item.description].filter(Boolean).join("\n");
      if (!contextText) {
        await ctx
          .runMutation(internal.chat.internal.endChatStream, { id: streamId })
          .catch(() => {});
        return json(500, "No content available for this item.");
      }
    }

    const systemPrompt = buildSystemPrompt(contextText, limited);
    const passthrough = new TransformStream<Uint8Array, Uint8Array>();
    const writer = passthrough.writable.getWriter();
    const encoder = new TextEncoder();

    void (async () => {
      try {
        for await (const token of streamAgent({
          messages: history,
          model: resolvedModel,
          apiKey: body.apiKey as string,
          systemPrompt,
          searchApiKey: body.searchApiKey as string | undefined,
          searchProvider: body.searchProvider as string | undefined,
          enableSearch:
            body.webSearch === true &&
            typeof body.searchApiKey === "string" &&
            body.searchApiKey.length > 0,
        })) {
          await writer.write(encoder.encode(formatTokenEvent(token)));
        }
        await writer.write(encoder.encode(DONE_EVENT));
      } catch {
        await writer.write(
          encoder.encode(
            formatTokenEvent("\n\nChat failed. Check your key and try again."),
          ),
        );
        await writer.write(encoder.encode(DONE_EVENT));
      } finally {
        await writer.close().catch(() => {});
        await ctx
          .runMutation(internal.chat.internal.endChatStream, { id: streamId })
          .catch(() => {});
      }
    })();

    return new Response(passthrough.readable, {
      status: 200,
      headers: SSE_HEADERS,
    });
  } catch {
    await ctx
      .runMutation(internal.chat.internal.endChatStream, { id: streamId })
      .catch(() => {});
    return json(500, "Chat failed. Try again.");
  }
});
