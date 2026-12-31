import { argon2, randomBytes, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';

const hashAsync = promisify(argon2);
const ALGORITHM = 'argon2id';
const COST = { memory: 19_456, passes: 2, parallelism: 1 };
const FORMAT =
  /^\$argon2id\$v=19\$m=(\d+),t=(\d+),p=(\d+)\$([\w+/]+)\$([\w+/]+)$/;

const encode = (bytes: Uint8Array) =>
  Buffer.from(bytes).toString('base64').replaceAll('=', '');

/** Returns the standard text form, which other Argon2 libraries can read. */
export async function hashPassword(password: string): Promise<string> {
  const nonce = randomBytes(16);
  const tag = await hashAsync(ALGORITHM, {
    message: password,
    nonce,
    tagLength: 32,
    ...COST,
  });
  const { memory, passes, parallelism } = COST;
  return `$${ALGORITHM}$v=19$m=${memory},t=${passes},p=${parallelism}$${encode(nonce)}$${encode(tag)}`;
}

let decoy: Promise<string> | undefined;

/**
 * Without a stored hash it still does the same work, so the response time does
 * not reveal whether an account exists.
 */
export async function verifyPassword(
  password: string,
  stored: string | null | undefined,
): Promise<boolean> {
  decoy ??= hashPassword(randomBytes(16).toString('hex'));
  const parts = FORMAT.exec(stored ?? (await decoy));
  if (!parts) throw new Error('Unknown password hash format');
  const [memory, passes, parallelism] = parts.slice(1, 4).map(Number) as [
    number,
    number,
    number,
  ];
  const expected = Buffer.from(parts[5]!, 'base64');
  const actual = await hashAsync(ALGORITHM, {
    message: password,
    nonce: Buffer.from(parts[4]!, 'base64'),
    tagLength: expected.length,
    memory,
    passes,
    parallelism,
  });
  return timingSafeEqual(actual, expected) && Boolean(stored);
}
