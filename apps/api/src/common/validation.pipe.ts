import { StandardSchemaValidationPipe } from '@nestjs/common';
import { AppError } from './app-error.js';

/** Checks `@Body({ schema })`, `@Query` and `@Param` against a Zod schema. */
export const createValidationPipe = () =>
  new StandardSchemaValidationPipe({
    exceptionFactory: (issues) =>
      new AppError(
        'VALIDATION_ERROR',
        'Check the highlighted fields',
        issues.map(({ path = [], message }) => ({
          field: path
            .map((part) => String(typeof part === 'object' ? part.key : part))
            .join('.'),
          issue: message,
        })),
      ),
  });
