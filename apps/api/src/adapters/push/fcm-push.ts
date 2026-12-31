import { Logger } from '@nestjs/common';
import { importPKCS8, SignJWT } from 'jose';
import { z } from 'zod';
import type { PushPort } from '../ports.js';

const accountSchema = z.object({
  project_id: z.string(),
  client_email: z.string(),
  private_key: z.string(),
});
const tokenSchema = z.object({
  access_token: z.string(),
  expires_in: z.number(),
});
const TOKEN_URL = 'https://oauth2.googleapis.com/token';
const TIMEOUT_MS = 15_000;

/** Firebase Cloud Messaging. It reaches both Android and iOS. */
export class FcmPush implements PushPort {
  private readonly logger = new Logger('Push');
  private readonly account: z.infer<typeof accountSchema>;
  private access?: { token: string; until: number };

  /** `serviceAccount` is the JSON file that Firebase gives the project. */
  constructor(serviceAccount: string) {
    this.account = accountSchema.parse(JSON.parse(serviceAccount));
  }

  async send(token: string, message: { title: string; body: string }) {
    const response = await fetch(
      `https://fcm.googleapis.com/v1/projects/${this.account.project_id}/messages:send`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${await this.accessToken()}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: {
            token,
            notification: message,
            // Tells the app which screen to open.
            data: { open: 'capture' },
          },
        }),
        signal: AbortSignal.timeout(TIMEOUT_MS),
      },
    );
    await response.body?.cancel();
    if (response.ok) return 'sent' as const;
    // The app was removed, or the phone has a newer token.
    if (response.status === 404) return 'token_invalid' as const;
    this.logger.warn(`failed with ${response.status}`);
    throw new Error('PUSH_FAILED');
  }

  private async accessToken(): Promise<string> {
    if (this.access && this.access.until > Date.now()) return this.access.token;
    const assertion = await new SignJWT({
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
    })
      .setProtectedHeader({ alg: 'RS256' })
      .setIssuer(this.account.client_email)
      .setAudience(TOKEN_URL)
      .setIssuedAt()
      .setExpirationTime('1h')
      .sign(await importPKCS8(this.account.private_key, 'RS256'));
    const response = await fetch(TOKEN_URL, {
      method: 'POST',
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion,
      }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (!response.ok) throw new Error('PUSH_SIGN_IN_FAILED');
    const reply = tokenSchema.parse(await response.json());
    this.access = {
      token: reply.access_token,
      until: Date.now() + (reply.expires_in - 60) * 1000,
    };
    return this.access.token;
  }
}
