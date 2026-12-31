/**
 * Checks AI output against the user's own words (document 10, section 9.2).
 * Whatever has no support is left out, so it is never shown as a fact.
 */
const words = (text: string): string[] =>
  text.toLowerCase().match(/[\p{L}\p{M}\p{N}]+/gu) ?? [];

// Too common to prove anything.
const COMMON = new Set(
  (
    'a an and the of in on at to for from with by my your his her our their ' +
    'i me we you he she it they is was were are be been had has have did do ' +
    'this that first new day today got get went'
  ).split(' '),
);

/** "completed", "completing" and "complete" count as the same word. */
const stem = (word: string): string =>
  word.length > 5 ? word.slice(0, 5) : word;

export function isSupported(claim: string, source: string): boolean {
  const known = new Set(words(source).map(stem));
  const claimed = words(claim);
  const telling = claimed.filter((word) => !COMMON.has(word));
  const checked = telling.length > 0 ? telling : claimed;
  if (checked.length === 0) return false;
  const found = checked.filter((word) => known.has(stem(word))).length;
  return found / checked.length >= 0.5;
}

export function isNamed(person: string, source: string): boolean {
  const known = new Set(words(source));
  const name = words(person).filter((word) => !COMMON.has(word));
  return name.length > 0 && name.every((word) => known.has(word));
}

/** The words that carry meaning, without words such as "the". */
export const tellingWords = (text: string): string[] => [
  ...new Set(words(text).filter((word) => !COMMON.has(word))),
];

/** True when the polished text adds a name, a number or a lot of new text. */
export const addsFacts = (refined: string, source: string): boolean =>
  refined.length > source.length * 2 + 200 || addsNames(refined, source);

/** Whole numbers, so 12 is not found inside 2012. "5,000" equals "5000". */
const numbersIn = (text: string): string[] =>
  text.replace(/(?<=\d)[,.](?=\d{3}\b)/g, '').match(/\d+/g) ?? [];

/** True when the text has a name or a number that the source does not have. */
export function addsNames(refined: string, source: string): boolean {
  const known = new Set(words(source));
  const numbers = new Set(numbersIn(source));
  if (numbersIn(refined).some((number) => !numbers.has(number))) return true;
  // A capital inside a sentence marks a name. "I" is not one.
  const names = refined.match(/(?<=[\p{Ll},;:] )\p{Lu}[\p{L}\p{M}]+/gu) ?? [];
  return names.some((name) => !known.has(name.toLowerCase()));
}
