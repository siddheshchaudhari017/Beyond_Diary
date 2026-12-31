import { addsFacts, addsNames, isNamed, isSupported } from './faithfulness.js';

const RAW = 'completed my placement interview today, then tea with rohan';

describe('faithfulness', () => {
  it.each([
    ['placement interview', true],
    ['Completing the interview', true],
    ['wedding in Goa', false],
    ['promotion at work', false],
    ['the', false],
    ['', false],
  ])('event "%s" supported: %s', (event, expected) => {
    expect(isSupported(event, RAW)).toBe(expected);
  });

  it('keeps only people who were mentioned', () => {
    expect(isNamed('Rohan', RAW)).toBe(true);
    expect(isNamed('Rohan Mehta', RAW)).toBe(false);
    expect(isNamed('Priya', RAW)).toBe(false);
    expect(isNamed('my', RAW)).toBe(false);
  });

  it.each([
    [
      'I completed my placement interview today, then had tea with Rohan.',
      false,
    ],
    ['I completed my interview at Google today.', true],
    ['I completed 3 interviews today.', true],
    [`${RAW}. ${'It was a truly remarkable day. '.repeat(20)}`, true],
  ])('new facts in "%s": %s', (refined, expected) => {
    expect(addsFacts(refined, RAW)).toBe(expected);
  });

  it('works for other alphabets', () => {
    expect(isSupported('इंटरव्यू पूरा', 'आज मेरा इंटरव्यू पूरा हुआ')).toBe(true);
    expect(isNamed('रोहन', 'रोहन के साथ चाय पी')).toBe(true);
  });
});

describe('numbers', () => {
  it.each([
    ['I won 12 prizes.', 'born in 2012', true],
    ['I paid 5000 rupees.', 'paid 5,000 rupees', false],
    ['I ran 3.5 km.', 'ran 3.5 km', false],
  ])('%s from "%s"', (text, source, adds) =>
    expect(addsNames(text, source)).toBe(adds),
  );
});
