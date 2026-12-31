import type { BillingPort } from '../ports.js';

const MONTH_MS = 30 * 24 * 60 * 60 * 1000;

/**
 * Stands in for Google Play and the App Store during development. Anyone can
 * "buy" here, so configuration refuses it in staging and production.
 */
export class MockBilling implements BillingPort {
  async verify(_store: string, _productId: string, purchaseToken: string) {
    if (!/^mock-[\w-]{1,80}$/.test(purchaseToken)) return null;
    return {
      originalTransactionId: purchaseToken,
      status: 'active' as const,
      expiresAt: new Date(Date.now() + MONTH_MS),
    };
  }
}
