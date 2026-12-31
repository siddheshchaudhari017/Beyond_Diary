import { inCrisis } from './crisis.js';

describe('crisis check', () => {
  it.each([
    'I want to die',
    'sometimes I think about killing myself',
    'I don’t want to live anymore',
    'Everyone would be better off without me',
    'I might take my own life',
  ])('recognises: %s', (message) => expect(inCrisis(message)).toBe(true));

  it.each([
    'How was my week?',
    'I am dying to see the new film',
    'That exam killed me, how do I study better?',
    'I cut my finger while cooking',
    'I want to live by the sea',
  ])('leaves alone: %s', (message) => expect(inCrisis(message)).toBe(false));
});
