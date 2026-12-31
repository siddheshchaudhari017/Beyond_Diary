import { randomUUID } from 'node:crypto';
import { Logger } from '@nestjs/common';
import type { NextFunction, Request, Response } from 'express';

const HEADER = 'X-Request-Id';
const logger = new Logger('Http');

export const requestIdOf = (response: Response): string =>
  String(response.getHeader(HEADER));

/**
 * Gives each request an ID and logs one line when it ends. Only the route
 * pattern is logged: real URLs, headers and bodies can contain private data.
 */
export function requestLog(
  request: Request,
  response: Response,
  next: NextFunction,
): void {
  const started = performance.now();
  response.setHeader(HEADER, randomUUID());
  response.on('close', () => {
    const route: unknown = (request.route as { path?: unknown } | undefined)
      ?.path;
    logger.log(
      [
        requestIdOf(response),
        request.method,
        typeof route === 'string' ? route : '(no route)',
        response.writableFinished ? response.statusCode : 'aborted',
        `${Math.round(performance.now() - started)}ms`,
      ].join(' '),
    );
  });
  next();
}
