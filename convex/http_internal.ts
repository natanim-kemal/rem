import { internalMutation, internalQuery } from "./_generated/server";
import { v } from "convex/values";

export const findItemByUrl = internalQuery({
    args: { userId: v.id("users"), url: v.string() },
    handler: async (ctx, args) => {
        const item = await ctx.db
            .query("items")
            .withIndex("by_user_status", (q) => q.eq("userId", args.userId))
            .filter((q) => q.eq(q.field("url"), args.url))
            .first();
        return item?._id ?? null;
    },
});

export const createItemForUser = internalMutation({
    args: {
        userId: v.id("users"),
        type: v.union(
            v.literal("link"),
            v.literal("image"),
            v.literal("video"),
            v.literal("book"),
            v.literal("note")
        ),
        url: v.optional(v.string()),
        title: v.string(),
        description: v.optional(v.string()),
        thumbnailUrl: v.optional(v.string()),
        priority: v.union(v.literal("high"), v.literal("medium"), v.literal("low")),
        tags: v.array(v.string()),
    },
    handler: async (ctx, args) => {
        const now = Date.now();
        const itemId = await ctx.db.insert("items", {
            userId: args.userId,
            type: args.type,
            url: args.url,
            title: args.title,
            description: args.description,
            thumbnailUrl: args.thumbnailUrl,
            priority: args.priority,
            tags: args.tags,
            status: "unread",
            remindCount: 0,
            visibility: "private",
            syncStatus: "synced",
            createdAt: now,
            updatedAt: now,
        });

        const stats = await ctx.db
            .query("userStats")
            .withIndex("by_user", (q) => q.eq("userId", args.userId))
            .first();

        if (stats) {
            await ctx.db.patch(stats._id, {
                itemsSavedTotal: stats.itemsSavedTotal + 1,
                itemsSavedThisWeek: stats.itemsSavedThisWeek + 1,
                updatedAt: now,
            });
        }

        return itemId;
    },
});
