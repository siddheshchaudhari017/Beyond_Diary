import { createHash } from 'node:crypto';

/** What is searched by meaning (document 11, section 4). */
export function documentText(refinedText: string, summary: string | null) {
  return summary && !refinedText.includes(summary)
    ? `${refinedText}\n${summary}`
    : refinedText;
}

export const textHash = (text: string): string =>
  createHash('sha256').update(text).digest('hex');
