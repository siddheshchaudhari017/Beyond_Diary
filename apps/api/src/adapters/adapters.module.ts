import { Global, Module } from '@nestjs/common';
import { ENV } from '../config/config.module.js';
import type { Env } from '../config/env.js';
import { MockIdentity } from './identity/mock-identity.js';
import { SmtpMail } from './mail/smtp-mail.js';
import { IDENTITY, MAIL } from './ports.js';

@Global()
@Module({
  providers: [
    { provide: MAIL, useClass: SmtpMail },
    {
      provide: IDENTITY,
      inject: [ENV],
      // Null until real Google and Apple sign-in are added.
      useFactory: (env: Env) =>
        env.SOCIAL_LOGIN === 'mock' ? new MockIdentity() : null,
    },
  ],
  exports: [MAIL, IDENTITY],
})
export class AdaptersModule {}
