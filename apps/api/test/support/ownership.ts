type Read = (userId: string) => Promise<unknown>;

const isEmpty = (result: unknown): boolean =>
  result === undefined ||
  result === null ||
  (Array.isArray(result) && result.length === 0);

/**
 * Proves that private data reaches its owner and nobody else. Use it for every
 * repository method that reads private rows, passing the owner's record ID in
 * both calls. For methods that change rows, return the changed rows.
 */
export async function expectOwnerOnly(
  users: { owner: string; stranger: string },
  read: Read,
): Promise<void> {
  // The stranger goes first, because a change made by the owner could hide it.
  if (!isEmpty(await read(users.stranger))) {
    throw new Error("A stranger reached the owner's data");
  }
  // Without this, a query that never finds anything would pass.
  if (isEmpty(await read(users.owner))) {
    throw new Error('The owner could not reach their own data');
  }
}
