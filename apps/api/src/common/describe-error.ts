import { DatabaseError } from 'pg';
import { AppError } from './app-error.js';

/**
 * Describes an error for logs without its message.
 *
 * Messages can quote user data: PostgreSQL prints whole failing rows and JSON
 * parsers print the input. Type, database code and stack positions are enough
 * to find the cause.
 */
export function describeError(error: unknown): string {
  if (error instanceof AppError) return error.code;
  // Some libraries report plain objects shaped like errors.
  if (!isErrorLike(error)) return typeof error;

  const parts = [error.name ?? 'Error'];
  if ('code' in error && /^\w+$/.test(String(error.code))) {
    parts.push(String(error.code));
  }
  if (error instanceof DatabaseError) {
    parts.push(error.table ?? '', error.constraint ?? '');
  }
  // The stack repeats the message, whose own lines could look like frames.
  const frames = (error.stack ?? '')
    .replace(error.message, '')
    .split('\n')
    .filter((line) => /^\s+at /.test(line));
  const cause = error.cause ? `\ncaused by ${describeError(error.cause)}` : '';
  return [parts.filter(Boolean).join(' '), ...frames].join('\n') + cause;
}

function isErrorLike(value: unknown): value is Partial<Error> & {
  message: string;
} {
  return (
    typeof value === 'object' &&
    value !== null &&
    'message' in value &&
    typeof value.message === 'string'
  );
}
