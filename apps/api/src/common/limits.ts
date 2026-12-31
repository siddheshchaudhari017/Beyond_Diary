import { ExecutionContext, SetMetadata } from '@nestjs/common';
import type { ThrottlerModuleOptions } from '@nestjs/throttler';
import type { Env } from '../config/env.js';

const TIGHT = 'tight-limit';
const MINUTE = 60_000;

/** For routes that check passwords or codes, or send email. */
export const LimitTightly = () => SetMetadata(TIGHT, true);

/** Counted per address and route, in the memory of each server. */
export const limits = (env: Env): ThrottlerModuleOptions => [
  { name: 'default', ttl: MINUTE, limit: env.RATE_LIMIT_PER_MINUTE },
  {
    name: 'auth',
    ttl: MINUTE,
    limit: env.AUTH_RATE_LIMIT_PER_MINUTE,
    skipIf: (context: ExecutionContext) =>
      Reflect.getMetadata(TIGHT, context.getHandler()) !== true,
  },
];
