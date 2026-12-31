import { Inject, Injectable } from '@nestjs/common';
import type { Transaction } from 'kysely';
import { DatabaseError } from 'pg';
import { IDENTITY } from '../../adapters/ports.js';
import type { IdentityPort, SocialProvider } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { DB } from '../../database/schema.generated.js';
import { JobQueue } from '../jobs/job-queue.js';
import type { Login, Register, Reset, Social } from './auth.schemas.js';
import { EmailCodesService } from './email-codes.service.js';
import type { CodePurpose } from './email-codes.service.js';
import { hashPassword, verifyPassword } from './password.js';
import { SEND_EMAIL_CODE } from './send-email-code.handler.js';
import { SessionsService } from './sessions.service.js';
import type { Tokens } from './sessions.service.js';

export type SignedIn = Tokens & {
  user: {
    id: string;
    email: string;
    displayName: string;
    emailVerified: boolean;
  };
};

type NewAccount = {
  email: string;
  displayName: string;
  timezone: string;
  passwordHash: string | null;
  emailVerified: boolean;
  identity: { provider: 'password' | SocialProvider; subject?: string };
};

const USER_COLUMNS = [
  'id',
  'email',
  'display_name',
  'email_verified_at',
] as const;

@Injectable()
export class AuthService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(IDENTITY) private readonly identities: IdentityPort | null,
    private readonly sessions: SessionsService,
    private readonly codes: EmailCodesService,
    private readonly jobs: JobQueue,
  ) {}

  async register(input: Register): Promise<SignedIn> {
    const passwordHash = await hashPassword(input.password);
    return this.createAccount(
      {
        email: input.email,
        displayName: input.displayName,
        timezone: input.timezone,
        passwordHash,
        emailVerified: false,
        identity: { provider: 'password' },
      },
      'An account with this email already exists. Log in instead',
    );
  }

  async login(input: Login): Promise<SignedIn> {
    const user = await this.db
      .selectFrom('users')
      .select([...USER_COLUMNS, 'password_hash'])
      .where('email', '=', input.email)
      .where('status', '=', 'active')
      .executeTakeFirst();
    const valid = await verifyPassword(input.password, user?.password_hash);
    if (!user || !valid) {
      throw new AppError('UNAUTHENTICATED', 'Email or password is incorrect');
    }
    return this.signIn(this.db, user);
  }

  async social(provider: SocialProvider, input: Social): Promise<SignedIn> {
    if (!this.identities) {
      throw new AppError(
        'SERVICE_UNAVAILABLE',
        'This way to sign in is not available yet',
      );
    }
    const person = await this.identities.verify(
      provider,
      input.idToken,
      input.nonce,
    );
    if (!person) {
      throw new AppError('UNAUTHENTICATED', 'Sign-in could not be confirmed');
    }

    const known = await this.db
      .selectFrom('identities')
      .innerJoin('users', 'users.id', 'identities.user_id')
      .select([
        'users.id',
        'users.email',
        'users.display_name',
        'users.email_verified_at',
        'users.status',
      ])
      .where('identities.provider', '=', provider)
      .where('identities.provider_subject', '=', person.subject)
      .executeTakeFirst();
    if (known) {
      if (known.status !== 'active') {
        throw new AppError('UNAUTHENTICATED', 'This account was deleted');
      }
      return this.signIn(this.db, known);
    }

    // Accounts are never joined by email alone: that could open one person's
    // diary to another.
    return this.createAccount(
      {
        email: person.email,
        displayName: person.displayName?.trim().slice(0, 80) || 'Friend',
        timezone: input.timezone,
        passwordHash: null,
        emailVerified: person.emailVerified,
        identity: { provider, subject: person.subject },
      },
      'This email already has an account. Sign in the way you did before',
    );
  }

  /** Sends a new verification code to the signed-in user. */
  async resendVerification(userId: string): Promise<void> {
    const sent = await this.db.transaction().execute(async (trx) => {
      const pending = await trx
        .selectFrom('users')
        .select('id')
        .where('id', '=', userId)
        .where('email_verified_at', 'is', null)
        .executeTakeFirst();
      return !pending || (await this.sendCode(trx, userId, 'verify_email'));
    });
    if (!sent) {
      throw new AppError(
        'RATE_LIMITED',
        'Wait a little before asking for another code',
      );
    }
  }

  async verifyEmail(userId: string, code: string): Promise<void> {
    const valid = await this.db.transaction().execute(async (trx) => {
      if (!(await this.codes.consume(trx, userId, 'verify_email', code))) {
        return false;
      }
      await trx
        .updateTable('users')
        .set({ email_verified_at: new Date(), updated_at: new Date() })
        .where('id', '=', userId)
        .execute();
      return true;
    });
    if (!valid) throw wrongCode();
  }

  /** Says nothing about whether the email has an account. */
  async forgotPassword(email: string): Promise<void> {
    await this.db.transaction().execute(async (trx) => {
      const user = await this.passwordUser(trx, email);
      if (user) await this.sendCode(trx, user.id, 'reset_password');
    });
  }

  async resetPassword({ email, code, newPassword }: Reset): Promise<void> {
    // Always done, so the response time does not reveal a correct code.
    const passwordHash = await hashPassword(newPassword);
    const valid = await this.db.transaction().execute(async (trx) => {
      const user = await this.passwordUser(trx, email);
      if (
        !user ||
        !(await this.codes.consume(trx, user.id, 'reset_password', code))
      ) {
        return false;
      }
      await trx
        .updateTable('users')
        .set((eb) => ({
          password_hash: passwordHash,
          // Receiving the code proves the address belongs to the user.
          email_verified_at: eb.fn.coalesce(
            'email_verified_at',
            eb.val(new Date()),
          ),
          updated_at: new Date(),
        }))
        .where('id', '=', user.id)
        .execute();
      await this.sessions.endAll(trx, user.id);
      return true;
    });
    if (!valid) throw wrongCode();
  }

  private passwordUser(trx: Transaction<DB>, email: string) {
    return trx
      .selectFrom('users')
      .select('id')
      .where('email', '=', email)
      .where('status', '=', 'active')
      .where('password_hash', 'is not', null)
      .executeTakeFirst();
  }

  private async sendCode(
    trx: Transaction<DB>,
    userId: string,
    purpose: CodePurpose,
  ): Promise<boolean> {
    if (!(await this.codes.request(trx, userId, purpose))) return false;
    await this.jobs.enqueue(trx, {
      type: SEND_EMAIL_CODE,
      userId,
      payload: { purpose },
    });
    return true;
  }

  private async createAccount(
    account: NewAccount,
    conflictMessage: string,
  ): Promise<SignedIn> {
    try {
      return await this.db.transaction().execute(async (trx) => {
        const user = await trx
          .insertInto('users')
          .values({
            email: account.email,
            display_name: account.displayName,
            timezone: account.timezone,
            password_hash: account.passwordHash,
            email_verified_at: account.emailVerified ? new Date() : null,
          })
          .returning(USER_COLUMNS)
          .executeTakeFirstOrThrow();
        const owned = { user_id: user.id };
        await trx
          .insertInto('identities')
          .values({
            ...owned,
            provider: account.identity.provider,
            provider_subject: account.identity.subject ?? user.id,
          })
          .execute();
        await trx.insertInto('preferences').values(owned).execute();
        await trx.insertInto('gamification').values(owned).execute();
        await trx.insertInto('biographies').values(owned).execute();
        if (!account.emailVerified) {
          await this.sendCode(trx, user.id, 'verify_email');
        }
        return this.signIn(trx, user);
      });
    } catch (error) {
      if (
        error instanceof DatabaseError &&
        (error.constraint === 'users_email_uidx' ||
          error.table === 'identities')
      ) {
        throw new AppError('CONFLICT', conflictMessage);
      }
      throw error;
    }
  }

  private async signIn(
    db: Database,
    user: {
      id: string;
      email: string;
      display_name: string;
      email_verified_at: Date | null;
    },
  ): Promise<SignedIn> {
    return {
      user: {
        id: user.id,
        email: user.email,
        displayName: user.display_name,
        emailVerified: user.email_verified_at !== null,
      },
      ...(await this.sessions.create(db, user.id)),
    };
  }
}

const wrongCode = () =>
  new AppError('VALIDATION_ERROR', 'The code is wrong or has expired', [
    { field: 'code', issue: 'The code is wrong or has expired' },
  ]);
