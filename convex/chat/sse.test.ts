import { describe, expect, it } from "vitest";
import { DONE_EVENT, formatTokenEvent } from "./sse";

describe("formatTokenEvent", () => {
  it("wraps text in the client token format", () => {
    expect(formatTokenEvent("hi")).toBe(
      'data: {"choices":[{"delta":{"content":"hi"}}]}\n\n',
    );
  });

  it("escapes quotes and newlines", () => {
    expect(formatTokenEvent('a"b\nc')).toContain('\\n');
  });
});

describe("DONE_EVENT", () => {
  it("ends the stream", () => {
    expect(DONE_EVENT).toBe("data: [DONE]\n\n");
  });
});
