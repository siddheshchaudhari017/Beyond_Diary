/** The first sentence, used as an entry's title. */
export function headline(text: string, limit = 120): string {
  const line = text.trim().split('\n', 1)[0]!;
  const sentence = /^.*?[.!?।](?=\s|$)/u.exec(line)?.[0] ?? line;
  if (sentence.length <= limit) return sentence;
  return `${sentence.slice(0, limit).replace(/\s+\S*$/, '')}…`;
}
