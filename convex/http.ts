import { httpRouter } from "convex/server";
import { httpAction } from "./_generated/server";
import { api, internal } from "./_generated/api";
import { chatStream } from "./chat";

const http = httpRouter();

http.route({
    path: "/items",
    method: "POST",
    handler: httpAction(async (ctx, request) => {
        try {
            const authHeader = request.headers.get("Authorization");
            if (!authHeader || !authHeader.startsWith("Bearer ")) {
                return new Response(JSON.stringify({ error: "Unauthorized" }), {
                    status: 401,
                    headers: { "Content-Type": "application/json" },
                });
            }

            const identity = await ctx.auth.getUserIdentity();
            if (!identity) {
                return new Response(JSON.stringify({ error: "Invalid token" }), {
                    status: 401,
                    headers: { "Content-Type": "application/json" },
                });
            }

            let body;
            try {
                body = await request.json();
            } catch (e) {
                return new Response(JSON.stringify({ error: "Invalid JSON body" }), {
                    status: 400,
                    headers: { "Content-Type": "application/json" },
                });
            }

            if (!body.title || typeof body.title !== "string" || body.title.trim().length === 0) {
                return new Response(JSON.stringify({ error: "Title is required" }), {
                    status: 400,
                    headers: { "Content-Type": "application/json" },
                });
            }

            if (body.title.length > 200) {
                return new Response(JSON.stringify({ error: "Title too long (max 200 chars)" }), {
                    status: 400,
                    headers: { "Content-Type": "application/json" },
                });
            }

            if (!body.type || !["link", "image", "video", "book", "note"].includes(body.type)) {
                return new Response(JSON.stringify({ error: "Valid type is required" }), {
                    status: 400,
                    headers: { "Content-Type": "application/json" },
                });
            }

            if (body.url !== undefined) {
                if (typeof body.url !== "string") {
                    return new Response(JSON.stringify({ error: "URL must be a string" }), {
                        status: 400,
                        headers: { "Content-Type": "application/json" },
                    });
                }
                if (body.url.length > 2048) {
                    return new Response(JSON.stringify({ error: "URL too long (max 2048 chars)" }), {
                        status: 400,
                        headers: { "Content-Type": "application/json" },
                    });
                }
                try {
                    const url = new URL(body.url);
                    if (!["http:", "https:"].includes(url.protocol)) {
                        return new Response(JSON.stringify({ error: "Invalid URL scheme" }), {
                            status: 400,
                            headers: { "Content-Type": "application/json" },
                        });
                    }
                } catch (e) {
                    return new Response(JSON.stringify({ error: "Invalid URL format" }), {
                        status: 400,
                        headers: { "Content-Type": "application/json" },
                    });
                }
            }

            if (body.description !== undefined) {
                if (typeof body.description !== "string" || body.description.length > 2000) {
                    return new Response(JSON.stringify({ error: "Description too long (max 2000 chars)" }), {
                        status: 400,
                        headers: { "Content-Type": "application/json" },
                    });
                }
            }

            if (body.thumbnailUrl !== undefined) {
                if (typeof body.thumbnailUrl !== "string" || body.thumbnailUrl.length > 2048) {
                    return new Response(JSON.stringify({ error: "Thumbnail URL too long" }), {
                        status: 400,
                        headers: { "Content-Type": "application/json" },
                    });
                }
            }

            if (body.priority !== undefined) {
                if (!["high", "medium", "low"].includes(body.priority)) {
                    return new Response(JSON.stringify({ error: "Invalid priority" }), {
                        status: 400,
                        headers: { "Content-Type": "application/json" },
                    });
                }
            }

            if (body.tags !== undefined) {
                if (!Array.isArray(body.tags) || body.tags.length > 50) {
                    return new Response(JSON.stringify({ error: "Invalid tags (max 50)" }), {
                        status: 400,
                        headers: { "Content-Type": "application/json" },
                    });
                }
                for (const tag of body.tags) {
                    if (typeof tag !== "string" || tag.length > 15) {
                        return new Response(JSON.stringify({ error: "Invalid tag format (max 15 chars)" }), {
                            status: 400,
                            headers: { "Content-Type": "application/json" },
                        });
                    }
                }
            }

            const userId = await ctx.runMutation(api.users.getOrCreateUser, {});

            if (body.url) {
                const existing = await ctx.runQuery(
                    internal.http_internal.findItemByUrl,
                    { userId, url: body.url }
                );

                if (existing) {
                    return new Response(
                        JSON.stringify({ error: "Item with this URL already exists" }),
                        {
                            status: 409,
                            headers: { "Content-Type": "application/json" },
                        }
                    );
                }
            }

            const itemId = await ctx.runMutation(
                internal.http_internal.createItemForUser,
                {
                    userId,
                    type: body.type,
                    url: body.url,
                    title: body.title,
                    description: body.description,
                    thumbnailUrl: body.thumbnailUrl,
                    priority: body.priority ?? "medium",
                    tags: body.tags ?? [],
                }
            );

            return new Response(
                JSON.stringify({
                    success: true,
                    itemId: itemId.toString(),
                }),
                {
                    status: 201,
                    headers: { "Content-Type": "application/json" },
                }
            );
        } catch (error) {
            return new Response(
                JSON.stringify({ error: "Internal server error" }),
                {
                    status: 500,
                    headers: { "Content-Type": "application/json" },
                }
            );
        }
    }),
});

http.route({
    path: "/users/me",
    method: "GET",
    handler: httpAction(async (ctx, request) => {
        try {
            const authHeader = request.headers.get("Authorization");
            if (!authHeader || !authHeader.startsWith("Bearer ")) {
                return new Response(JSON.stringify({ error: "Unauthorized" }), {
                    status: 401,
                    headers: { "Content-Type": "application/json" },
                });
            }

            const identity = await ctx.auth.getUserIdentity();
            if (!identity) {
                return new Response(JSON.stringify({ error: "Invalid token" }), {
                    status: 401,
                    headers: { "Content-Type": "application/json" },
                });
            }

            const existing = await ctx.runQuery(api.users.getCurrentUser, {});
            const userId = await ctx.runMutation(api.users.getOrCreateUser, {});
            const user =
                existing ?? (await ctx.runQuery(api.users.getCurrentUser, {}));

            if (!user) {
                return new Response(
                    JSON.stringify({ error: "Failed to create user" }),
                    {
                        status: 500,
                        headers: { "Content-Type": "application/json" },
                    }
                );
            }

            return new Response(
                JSON.stringify({
                    id: userId.toString(),
                    email: user.email,
                    displayName: user.displayName,
                    isPremium: user.isPremium,
                    created: existing === null,
                }),
                {
                    status: 200,
                    headers: { "Content-Type": "application/json" },
                }
            );
        } catch (error) {
            return new Response(
                JSON.stringify({ error: "Internal server error" }),
                {
                    status: 500,
                    headers: { "Content-Type": "application/json" },
                }
            );
        }
    }),
});

http.route({
    path: "/chat/stream",
    method: "POST",
    handler: chatStream,
});

export default http;
