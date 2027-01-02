import type { INestApplication } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import type { NextFunction, Request, Response } from 'express';
import { ErrorFilter } from './common/error.filter.js';
import { requestLog } from './common/request-log.js';
import { createValidationPipe } from './common/validation.pipe.js';
import { ENV } from './config/config.module.js';
import type { Env } from './config/env.js';

/** A diary must not stay in the cache of a browser or a proxy. */
function privateAnswers(
  _request: Request,
  response: Response,
  next: NextFunction,
): void {
  response.set({
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  next();
}

/** Shared by the real server and the API tests, so both behave the same. */
export function setupApp(app: INestApplication): void {
  const env = app.get<Env>(ENV);
  (app as NestExpressApplication)
    .disable('x-powered-by')
    // Behind a proxy, the request limits must count the real visitor.
    .set('trust proxy', env.TRUSTED_PROXIES);
  // Room for the drawn character on the cover of a book.
  (app as NestExpressApplication).useBodyParser('json', { limit: '512kb' });
  app.use(requestLog, privateAnswers);
  app.useGlobalFilters(new ErrorFilter());
  app.useGlobalPipes(createValidationPipe());
  app.setGlobalPrefix('v1', { exclude: ['health', 'health/jobs', 'ready'] });
  app.enableShutdownHooks();

  // Lets the website call the API from a browser. Phones do not need it.
  if (env.WEB_ORIGINS.length > 0) {
    app.enableCors({ origin: env.WEB_ORIGINS });
  } else if (env.NODE_ENV === 'development') {
    app.enableCors({ origin: /^http:\/\/localhost:\d+$/ });
  }

  // Not published in production, where it would only help an attacker.
  if (env.NODE_ENV !== 'production') {
    const config = new DocumentBuilder()
      .setTitle('Beyond Diary API')
      .setVersion('1')
      .addBearerAuth()
      .build();
    SwaggerModule.setup('docs', app, () =>
      SwaggerModule.createDocument(app, config),
    );
  }
}
