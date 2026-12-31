import { ArgumentsHost, Catch, ExceptionFilter, Logger } from '@nestjs/common';
import type { Response } from 'express';
import { AppError, ERROR_STATUS, ErrorCode } from './app-error.js';
import { describeError } from './describe-error.js';
import { requestIdOf } from './request-log.js';

const BY_STATUS: Record<number, [ErrorCode, string]> = {
  401: ['UNAUTHENTICATED', 'Sign in to continue'],
  404: ['NOT_FOUND', 'Not found'],
  413: ['VALIDATION_ERROR', 'The request is too large'],
  429: ['RATE_LIMITED', 'Too many requests. Try again shortly'],
};

/** Turns every failure into the error object from document 08. */
@Catch()
export class ErrorFilter implements ExceptionFilter {
  private readonly logger = new Logger('Error');

  catch(error: unknown, host: ArgumentsHost): void {
    const response = host.switchToHttp().getResponse<Response>();
    const requestId = requestIdOf(response);
    const { status, code, message, details } = this.toResponse(error);

    if (status >= 500) {
      this.logger.error(`${requestId} ${describeError(error)}`);
    }
    if (response.headersSent) {
      response.end();
      return;
    }
    response
      .status(status)
      .json({ error: { code, message, details, requestId } });
  }

  private toResponse(error: unknown) {
    if (error instanceof AppError) {
      const { code, message, details } = error;
      return { status: ERROR_STATUS[code], code, message, details };
    }
    // Framework messages can quote the request, so they are replaced.
    const status = statusOf(error);
    const [code, message]: [ErrorCode, string] =
      BY_STATUS[status] ??
      (status < 500
        ? ['VALIDATION_ERROR', 'The request is not valid']
        : ['INTERNAL_ERROR', 'Something went wrong. Try again']);
    return { status, code, message, details: [] };
  }
}

function statusOf(error: unknown): number {
  if (typeof error !== 'object' || error === null) return 500;
  const status: unknown = 'status' in error ? error.status : undefined;
  return typeof status === 'number' && status >= 400 && status < 600
    ? status
    : 500;
}
