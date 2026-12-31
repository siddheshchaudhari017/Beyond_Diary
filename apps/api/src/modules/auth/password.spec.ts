import { hashPassword, verifyPassword } from './password.js';

describe('passwords', () => {
  it('accepts only the right password, including other scripts', async () => {
    const hash = await hashPassword('माझी डायरी 123');
    expect(hash).toMatch(/^\$argon2id\$v=19\$m=19456,t=2,p=1\$/);
    await expect(verifyPassword('माझी डायरी 123', hash)).resolves.toBe(true);
    await expect(verifyPassword('माझी डायरी 124', hash)).resolves.toBe(false);
  });

  it('gives equal passwords different hashes', async () => {
    expect(await hashPassword('same-password')).not.toBe(
      await hashPassword('same-password'),
    );
  });

  // Made with the reference implementation:
  // argon2 somesalt -id -t 2 -m 16 -p 1 -l 32
  it('reads hashes made by other Argon2 software', async () => {
    const reference =
      '$argon2id$v=19$m=65536,t=2,p=1$c29tZXNhbHQ$CTFhFdXPJO1aFaMaO6Mm5c8y7cJHAph8ArZWb2GRPPc';
    await expect(verifyPassword('password', reference)).resolves.toBe(true);
  });

  it('refuses everything when no hash is stored', async () => {
    await expect(verifyPassword('', null)).resolves.toBe(false);
  });
});
