import { DynamicModule, Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { AdaptersModule } from './adapters/adapters.module.js';
import { limits } from './common/limits.js';
import { ConfigModule } from './config/config.module.js';
import type { Env } from './config/env.js';
import { DatabaseModule } from './database/database.module.js';
import { AuthModule } from './modules/auth/auth.module.js';
import { HealthModule } from './modules/health/health.module.js';
import { CaptureModule } from './modules/capture/capture.module.js';
import { EntriesModule } from './modules/entries/entries.module.js';
import { MediaModule } from './modules/media/media.module.js';
import { BiographyModule } from './modules/biography/biography.module.js';
import { InsightsModule } from './modules/insights/insights.module.js';
import { MentorModule } from './modules/mentor/mentor.module.js';
import { MagicalModule } from './modules/magical/magical.module.js';
import { BillingModule } from './modules/billing/billing.module.js';
import { ExportsModule } from './modules/exports/exports.module.js';
import { AccountController } from './modules/account/account.controller.js';
import { DevicesController } from './modules/devices/devices.controller.js';
import { SearchModule } from './modules/search/search.module.js';
import { UsersModule } from './modules/users/users.module.js';

@Module({})
export class AppModule {
  static forRoot(env: Env): DynamicModule {
    return {
      module: AppModule,
      imports: [
        ConfigModule.forRoot(env),
        DatabaseModule,
        AdaptersModule,
        ThrottlerModule.forRoot(limits(env)),
        HealthModule,
        AuthModule,
        UsersModule,
        MediaModule.forRoot(env),
        CaptureModule,
        EntriesModule,
        SearchModule,
        BiographyModule,
        InsightsModule,
        MentorModule,
        MagicalModule,
        BillingModule,
        ExportsModule,
      ],
      controllers: [DevicesController, AccountController],
      providers: [{ provide: APP_GUARD, useClass: ThrottlerGuard }],
    };
  }
}
