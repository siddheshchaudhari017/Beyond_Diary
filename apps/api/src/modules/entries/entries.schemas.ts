import { z } from 'zod';
import { CATEGORIES, MOODS } from '../../common/diary-options.js';

const refinedText = z
  .string()
  .trim()
  .min(1, 'Write something first')
  .max(20_000, 'Use at most 20,000 characters');

export const saveSchema = z.object({
  previewId: z.uuid(),
  refinedText: refinedText.optional(),
  mood: z.enum(MOODS).nullable().default(null),
  category: z.enum(CATEGORIES).nullable().default(null),
  isBookmarked: z.boolean().default(false),
  isMilestone: z.boolean().default(false),
  milestoneTitle: z.string().trim().min(1).max(120).optional(),
  photoIds: z.array(z.uuid()).default([]),
});
export type SaveEntry = z.infer<typeof saveSchema>;

export const editSchema = z
  .object({
    refinedText,
    mood: z.enum(MOODS).nullable(),
    category: z.enum(CATEGORIES).nullable(),
    isBookmarked: z.boolean(),
  })
  .partial()
  .refine((value) => Object.keys(value).length > 0, 'Nothing to change');
export type EditEntry = z.infer<typeof editSchema>;

export const listSchema = z.object({
  cursor: z.string().max(300).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
  bookmarked: z.enum(['true']).optional(),
  date: z.iso.date().optional(),
});
export type ListEntries = z.infer<typeof listSchema>;

export const monthSchema = z.object({
  month: z.string().regex(/^\d{4}-(0[1-9]|1[0-2])$/, 'Use YYYY-MM'),
});
export type Month = z.infer<typeof monthSchema>;
