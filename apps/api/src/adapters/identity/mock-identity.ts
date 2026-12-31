import type { IdentityPort, SocialProvider } from '../ports.js';

/**
 * Stands in for Google and Apple during development. Anyone can sign in to
 * these test accounts, so configuration refuses it in staging and production.
 */
export class MockIdentity implements IdentityPort {
  async verify(provider: SocialProvider, idToken: string) {
    if (idToken !== `mock-${provider}`) return null;
    return {
      subject: `mock-${provider}`,
      email: `${provider}.test@example.com`,
      emailVerified: true,
      displayName: provider === 'google' ? 'Google Tester' : 'Apple Tester',
    };
  }
}
