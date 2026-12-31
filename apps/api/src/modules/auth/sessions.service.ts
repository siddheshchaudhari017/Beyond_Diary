import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { jwtVerify, SignJWT } from 'jose';
import type { Kysely } from 'kysely';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { DB } from '../../database/schema.generated.js';

export type Tokens = { accessToken: string; refreshToken: string };
export type Identity = { userId: string; familyId: string };

const ISSUER = 'beyond-diary';
const hash = (token: string) =>
  createHash('sha256').update(token).digest('hex');

/**
 * Sign-ins and their tokens. Each refresh replaces the session row; rows from
 * one sign-in share a family, which is what the access token names.
 */
@Injectable()
export class SessionsService {
  private readonly key: Uint8Array;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(ENV) private readonly env: Env,
  ) {
    this.key = new TextEncoder().encode(env.JWT_ACCESS_SECRET);
  }

  async create(
    db: Kysely<DB>,
    userId: string,
    familyId: string = randomUUID(),
  ): Promise<Tokens> {
    const refreshToken = randomBytes(32).toString('base64url');
    await db
      .insertInto('sessions')
      .values({
        user_id: userId,
        family_id: familyId,
        refresh_token_hash: hash(refreshToken),
        expires_at: new Date(Date.now() + this.env.JWT_REFRESH_TTL * 1000),
      })
      .execute();
    const accessToken = await new SignJWT({ sid: familyId })
      .setProtectedHeader({ alg: 'HS256' })
      .setIssuer(ISSUER)
      .setSubject(userId)
      .setIssuedAt()
      .setExpirationTime(`${this.env.JWT_ACCESS_TTL}s`)
      .sign(this.key);
    return { accessToken, refreshToken };
  }

  async refresh(refreshToken: string): Promise<Tokens> {
    const tokenHash = hash(refreshToken);
    const tokens = await this.db.transaction().execute(async (trx) => {
      const used = await trx
        .updateTable('sessions')
        .set({ revoked_at: new Date() })
        .where('refresh_token_hash', '=', tokenHash)
        .where('revoked_at', 'is', null)
        .where('expires_at', '>', new Date())
        .where('user_id', 'in', (eb) =>
          eb.selectFrom('users').select('id').where('status', '=', 'active'),
        )
        .returning(['user_id', 'family_id'])
        .executeTakeFirst();
      if (used) return this.create(trx, used.user_id, used.family_id);

      // A replaced token was used again, so it may have been stolen. End that
      // sign-in for everyone holding its tokens.
      await trx
        .updateTable('sessions')
        .set({ revoked_at: new Date() })
        .where('revoked_at', 'is', null)
        .where('family_id', 'in', (eb) =>
          eb
            .selectFrom('sessions')
            .select('family_id')
            .where('refresh_token_hash', '=', tokenHash),
        )
        .execute();
      return null;
    });
    if (!tokens) throw signInAgain();
    return tokens;
  }

  /** Checks the token, the sign-in and the account on every request. */
  async authenticate(accessToken: string): Promise<Identity> {
    let userId: string | undefined;
    let familyId: unknown;
    try {
      const { payload } = await jwtVerify(accessToken, this.key, {
        issuer: ISSUER,
        algorithms: ['HS256'],
      });
      userId = payload.sub;
      familyId = payload.sid;
    } catch {
      throw signInAgain();
    }
    if (!userId || typeof familyId !== 'string') throw signInAgain();

    const live = await this.db
      .selectFrom('sessions')
      .innerJoin('users', 'users.id', 'sessions.user_id')
      .select('sessions.id')
      .where('sessions.family_id', '=', familyId)
      .where('sessions.user_id', '=', userId)
      .where('sessions.revoked_at', 'is', null)
      .where('sessions.expires_at', '>', new Date())
      .where('users.status', '=', 'active')
      .executeTakeFirst();
    if (!live) throw signInAgain();
    return { userId, familyId };
  }

  async end({ userId, familyId }: Identity): Promise<void> {
    await this.db
      .updateTable('sessions')
      .set({ revoked_at: new Date() })
      .where('user_id', '=', userId)
      .where('family_id', '=', familyId)
      .where('revoked_at', 'is', null)
      .execute();
  }

  async endAll(db: Kysely<DB>, userId: string): Promise<void> {
    await db
      .updateTable('sessions')
      .set({ revoked_at: new Date() })
      .where('user_id', '=', userId)
      .where('revoked_at', 'is', null)
      .execute();
  }
}

const signInAgain = () =>
  new AppError('UNAUTHENTICATED', 'Sign in to continue');
