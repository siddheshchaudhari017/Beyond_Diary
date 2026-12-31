/**
 * Phrases that suggest danger to the writer (D-26). They are checked before
 * any AI sees the message, so the answer never depends on a provider. A match
 * only changes the reply; nothing is stored or reported.
 */
const DANGER = [
  /\b(kill|killing|hurt|hurting|harm|harming|cut|cutting) (myself|my self)\b/,
  /\b(suicide|suicidal|self[- ]?harm)\b/,
  /\b(end|ending|take|taking) my (own )?life\b/,
  /\b(want|wish|going|ready|rather) (to )?(die|be dead)\b/,
  /\bwish i (was|were) (dead|never born)\b/,
  /\b(don'?t|do not|no longer) want to (live|be alive|exist|wake up)\b/,
  /\b(no reason|not worth|can'?t go on) (to live|living)\b/,
  /\bbetter off (dead|without me)\b/,
  /\boverdos(e|ing)\b/,
];

export const inCrisis = (message: string): boolean => {
  const text = message.toLowerCase().replaceAll('’', "'");
  return DANGER.some((phrase) => phrase.test(text));
};

/** Generic and not clinical, until the project guide approves final words. */
export const SUPPORT_REPLY =
  'It sounds like you are carrying something very heavy, and I am glad you ' +
  'wrote it down. I am only a diary helper and cannot give the support you ' +
  'deserve. Please talk to someone you trust now, or call your local ' +
  'emergency number or a crisis helpline. You do not have to go through ' +
  'this alone.';
