import { describe, expect, it } from "vitest";
import { buildSystemPrompt } from "./gateway";

describe("buildSystemPrompt", () => {
  it("includes the article text", () => {
    expect(buildSystemPrompt("Some article text", false)).toContain(
      "Some article text",
    );
  });

  it("notes limited context", () => {
    expect(buildSystemPrompt("Title only", true)).toContain("limited");
  });

  it("tells the model when to search", () => {
    expect(buildSystemPrompt("Article", false)).toContain("searchWeb");
  });
});
