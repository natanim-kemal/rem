export function buildSystemPrompt(context: string, limited: boolean): string {
  const notice = limited
    ? "\nThe saved content for this item is limited. Say so if it affects your answer."
    : "";
  return `You are rem, a reading assistant. Answer the user's questions about the saved item using the article text below. Use searchWeb only when the article cannot answer and the user needs current or missing facts.\n\nArticle content:\n${context}${notice}`;
}
