import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { BILLING } from '../../adapters/ports.js';
import type { BillingPort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

export type Receipt = {
  store: 'google' | 'apple';
  productId: string;
  receipt: string;
};

/** The server alone decides who has Premium. The app is never believed. */
@Injectable()
export class BillingService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(BILLING) private readonly billing: BillingPort | null,
    @Inject(ENV) private readonly env: Env,
  ) {}

  /** Also restores a purchase: the store answers the same for both. */
  async verify(userId: string, { store, productId, receipt }: Receipt) {
    if (!this.billing) {
      throw new AppError(
        'SERVICE_UNAVAILABLE',
        'Purchases are not available yet',
      );
    }
    const purchase =
      productId === this.env.PREMIUM_PRODUCT_ID
        ? await this.billing.verify(store, productId, receipt)
        : null;
    if (!purchase) {
      throw new AppError(
        'VALIDATION_ERROR',
        'The store does not recognise this purchase',
      );
    }
    const values = {
      product_id: productId,
      status: purchase.status,
      expires_at: purchase.expiresAt,
      updated_at: new Date(),
    };
    const saved = await this.db
      .insertInto('subscriptions')
      .values({
        user_id: userId,
        store,
        original_transaction_id: purchase.originalTransactionId,
        ...values,
      })
      .onConflict((conflict) =>
        conflict
          .columns(['store', 'original_transaction_id'])
          .doUpdateSet(values)
          .where('subscriptions.user_id', '=', userId),
      )
      .returning('id')
      .executeTakeFirst();
    // One purchase cannot give Premium to several accounts.
    if (!saved) {
      throw new AppError(
        'CONFLICT',
        'This purchase belongs to another Beyond Diary account',
      );
    }
    return this.entitlement(userId);
  }

  async entitlement(userId: string) {
    const row = await this.db
      .selectFrom('subscriptions')
      .select(['store', 'expires_at'])
      .where('user_id', '=', userId)
      .where('status', '=', 'active')
      .where((eb) =>
        eb.or([
          eb('expires_at', 'is', null),
          eb('expires_at', '>', sql<Date>`now()`),
        ]),
      )
      .orderBy(sql`expires_at DESC NULLS FIRST`)
      .executeTakeFirst();
    return {
      premium: row !== undefined || this.env.FREE_PREMIUM === 'on',
      expiresAt: row?.expires_at ?? null,
      store: row?.store ?? null,
      productId: this.env.PREMIUM_PRODUCT_ID,
      /** False until the store accounts exist. */
      available: this.billing !== null,
      /** Purchases are pretend. Never true on a deployed server. */
      test: this.env.BILLING === 'mock',
    };
  }

  async requirePremium(userId: string): Promise<void> {
    const { premium } = await this.entitlement(userId);
    if (!premium) {
      throw new AppError('PREMIUM_REQUIRED', 'This needs Premium');
    }
  }
}
