import { z } from 'zod';

const email = z.string().trim().max(254).pipe(z.email('Enter a valid email'));

/** The upper limit stops very long input from slowing down the server. */
const newPassword = z
  .string()
  .min(8, 'Use at least 8 characters')
  .max(128, 'Use at most 128 characters');

const code = z.string().regex(/^\d{6}$/, 'Enter the 6-digit code');

export const displayName = z
  .string()
  .trim()
  .min(1, 'Enter your name')
  .max(80, 'Use at most 80 characters');

export const timezone = z.string().refine((value) => {
  try {
    new Intl.DateTimeFormat('en', { timeZone: value });
    return true;
  } catch {
    return false;
  }
}, 'Unknown timezone');

export const registerSchema = z.object({
  displayName,
  email,
  password: newPassword,
  timezone: timezone.default('UTC'),
});
export type Register = z.infer<typeof registerSchema>;

export const loginSchema = z.object({
  email,
  password: z.string().min(1, 'Enter your password').max(128),
});
export type Login = z.infer<typeof loginSchema>;

export const socialSchema = z.object({
  idToken: z.string().min(1).max(8192),
  nonce: z.string().max(256).optional(),
  timezone: timezone.default('UTC'),
});
export type Social = z.infer<typeof socialSchema>;

export const refreshSchema = z.object({
  refreshToken: z.string().min(1).max(256),
});
export type Refresh = z.infer<typeof refreshSchema>;

export const codeSchema = z.object({ code });
export type Code = z.infer<typeof codeSchema>;

export const forgotSchema = z.object({ email });
export type Forgot = z.infer<typeof forgotSchema>;

export const resetSchema = z.object({ email, code, newPassword });
export type Reset = z.infer<typeof resetSchema>;
