import type { INestApplication } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { ErrorFilter } from './common/error.filter.js';
import { requestLog } from './common/request-log.js';
import { createValidationPipe } from './common/validation.pipe.js';
import { ENV } from './config/config.module.js';
import type { Env } from './config/env.js';

/** Shared by the real server and the API tests, so both behave the same. */
export function setupApp(app: INestApplication): void {
  const env = app.get<Env>(ENV);
  (app as NestExpressApplication).disable('x-powered-by');
  app.use(requestLog);
  app.useGlobalFilters(new ErrorFilter());
  app.useGlobalPipes(createValidationPipe());
  app.setGlobalPrefix('v1', { exclude: ['health', 'ready'] });
  app.enableShutdownHooks();

  // Lets the app run in a browser during development. Phones do not need it.
  if (env.NODE_ENV === 'development') {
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
