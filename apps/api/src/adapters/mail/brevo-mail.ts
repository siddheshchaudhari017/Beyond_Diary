import type { MailPort } from '../ports.js';

const ADDRESS = /^\s*(?:"?([^"<]*?)"?\s*<([^<>\s]+)>|([^<>\s]+))\s*$/;

/** Sends over HTTPS, because some hosts block the ports of SMTP. */
export class BrevoMail implements MailPort {
  private readonly sender: { name?: string; email: string };

  constructor(
    private readonly key: string,
    from: string,
  ) {
    const parts = ADDRESS.exec(from);
    const email = parts?.[2] ?? parts?.[3];
    if (!email) throw new Error('SMTP_FROM is not an email address');
    this.sender = parts?.[1] ? { name: parts[1], email } : { email };
  }

  async send(mail: {
    to: string;
    subject: string;
    text: string;
  }): Promise<void> {
    const response = await fetch('https://api.brevo.com/v3/smtp/email', {
      method: 'POST',
      headers: { 'api-key': this.key, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        sender: this.sender,
        to: [{ email: mail.to }],
        subject: mail.subject,
        textContent: mail.text,
      }),
      signal: AbortSignal.timeout(10_000),
    });
    await response.body?.cancel();
    // The reply can repeat the address, so only the status is told.
    if (!response.ok) throw new Error(`Brevo answered ${response.status}`);
  }
}
