import { Inject, Injectable, OnApplicationShutdown } from '@nestjs/common';
import { createTransport } from 'nodemailer';
import type { Transporter } from 'nodemailer';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import type { MailPort } from '../ports.js';

/** Sends through any SMTP server: Mailpit locally, a real one when deployed. */
@Injectable()
export class SmtpMail implements MailPort, OnApplicationShutdown {
  private readonly transport: Transporter;

  constructor(@Inject(ENV) private readonly env: Env) {
    const deployed =
      env.NODE_ENV === 'staging' || env.NODE_ENV === 'production';
    this.transport = createTransport({
      host: env.SMTP_HOST,
      port: env.SMTP_PORT,
      secure: env.SMTP_PORT === 465,
      // Refuses to send unencrypted, except to the local test inbox.
      requireTLS: deployed,
      auth: env.SMTP_USER
        ? { user: env.SMTP_USER, pass: env.SMTP_PASS }
        : undefined,
      connectionTimeout: 10_000,
    });
  }

  async send(mail: {
    to: string;
    subject: string;
    text: string;
  }): Promise<void> {
    await this.transport.sendMail({ from: this.env.SMTP_FROM, ...mail });
  }

  onApplicationShutdown(): void {
    this.transport.close();
  }
}
