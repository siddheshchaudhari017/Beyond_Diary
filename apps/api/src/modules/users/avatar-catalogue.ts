import { z } from 'zod';

const COLOURS = [
  'black',
  'white',
  'grey',
  'navy',
  'blue',
  'sky',
  'teal',
  'green',
  'yellow',
  'orange',
  'red',
  'pink',
  'purple',
  'brown',
  'cream',
] as const;

/** Everything a character can be made of. The app draws each code. */
const PARTS = {
  body: ['male', 'female'],
  skin: [
    'porcelain',
    'fair',
    'peach',
    'honey',
    'tan',
    'caramel',
    'brown',
    'deep',
  ],
  hair: [
    'quiff',
    'side_part',
    'curly',
    'spiky',
    'buzz',
    'bob',
    'straight',
    'wavy',
    'ponytail',
    'bun',
    'pigtails',
    'bald',
    'undercut',
    'mohawk',
    'afro',
    'braid',
    'space_buns',
  ],
  hairColour: [
    'black',
    'espresso',
    'brown',
    'auburn',
    'ginger',
    'blonde',
    'silver',
    'rose',
    'ocean',
    'violet',
  ],
  eyes: ['round', 'almond', 'bright', 'sleepy', 'smiling'],
  eyeColour: ['black', 'brown', 'hazel', 'green', 'blue', 'grey'],
  brows: ['soft', 'thick', 'arched', 'straight'],
  mouth: ['smile', 'grin', 'laugh', 'smirk', 'calm'],
  beard: ['none', 'stubble', 'moustache', 'goatee', 'full'],
  top: [
    'tee',
    'striped_tee',
    'polo',
    'shirt',
    'sweater',
    'hoodie',
    'denim_jacket',
    'kurta',
    'dress',
    'varsity_jacket',
    'blazer',
    'sherwani',
    'gown',
    'sequin_top',
  ],
  topColour: COLOURS,
  bottom: ['jeans', 'joggers', 'chinos', 'shorts', 'skirt', 'cargo', 'pleated'],
  bottomColour: COLOURS,
  shoes: ['sneakers', 'boots', 'sandals', 'loafers', 'high_tops'],
  shoesColour: COLOURS,
  glasses: ['none', 'round', 'square', 'sunglasses', 'stars'],
  hat: ['none', 'cap', 'beanie', 'headphones', 'party', 'crown'],
} as const;

type Part = keyof typeof PARTS;
export type Avatar = Record<Part, string>;

/** Only people with Premium can choose these (D-56). */
const PREMIUM: Partial<Record<Part, readonly string[]>> = {
  hair: ['undercut', 'mohawk', 'afro', 'braid', 'space_buns'],
  hairColour: ['rose', 'ocean', 'violet'],
  top: ['varsity_jacket', 'blazer', 'sherwani', 'gown', 'sequin_top'],
  bottom: ['cargo', 'pleated'],
  shoes: ['high_tops'],
  glasses: ['stars'],
  hat: ['party', 'crown'],
};

const parts = Object.keys(PARTS) as Part[];

export const avatarSchema = z.strictObject(
  Object.fromEntries(
    parts.map((part) => [part, z.enum(PARTS[part] as readonly string[])]),
  ) as unknown as Record<Part, z.ZodType<string>>,
);

export const avatarCatalogue = () => ({
  parts: Object.fromEntries(
    parts.map((part) => [
      part,
      PARTS[part].map((code) => ({
        code,
        premium: PREMIUM[part]?.includes(code) ?? false,
      })),
    ]),
  ),
});

/**
 * Whether [next] wears something that needs Premium and that was not worn
 * before. A look from a time with Premium may stay after it ended.
 */
export const needsPremium = (next: Avatar, worn: Avatar | null): boolean =>
  parts.some(
    (part) =>
      PREMIUM[part]?.includes(next[part]) && worn?.[part] !== next[part],
  );
