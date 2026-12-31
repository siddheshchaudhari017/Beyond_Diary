import { EMBEDDING_DIMENSIONS } from '../src/adapters/ports.js';
import {
  FakeEmbedding,
  FakeLlm,
  FakeObjectStorage,
  providerDown,
} from './support/fake-adapters.js';

const similarity = (a: number[], b: number[]) =>
  a.reduce((sum, value, index) => sum + value * b[index]!, 0);

describe('fake adapters', () => {
  it('ranks related text first, in English and Marathi', async () => {
    const embedding = new FakeEmbedding();
    for (const [query, related, other] of [
      ['river walk', 'A long walk by the river', 'Passed the exam'],
      ['नदी', 'आज नदी पाहिली', 'परीक्षा झाली'],
    ] as const) {
      const { vectors } = await embedding.embedDocuments([related, other]);
      const { vector } = await embedding.embedQuery(query);
      expect(vector).toHaveLength(EMBEDDING_DIMENSIONS);
      expect(similarity(vector, vectors[0]!)).toBeGreaterThan(
        similarity(vector, vectors[1]!),
      );
    }
  });

  it('plays back model replies and failures in order', async () => {
    const llm = new FakeLlm();
    llm.replies.add({ mood: 'Calm' }, providerDown());
    await expect(llm.completeJson('v1', '', 'a')).resolves.toEqual({
      mood: 'Calm',
    });
    await expect(llm.completeJson('v1', '', 'b')).rejects.toMatchObject({
      code: 'AI_UNAVAILABLE',
    });
    await expect(llm.completeJson('v1', '', 'c')).rejects.toThrow(/prepared/);
  });

  it("deletes one user's files only", async () => {
    const storage = new FakeObjectStorage();
    for (const key of ['users/a/1', 'users/b/1']) {
      await storage.write(key, new Uint8Array(2), 'image/png');
    }
    await storage.deletePrefix('users/a/');
    await expect(storage.stat('users/a/1')).resolves.toBeNull();
    await expect(storage.stat('users/b/1')).resolves.toEqual({
      byteSize: 2,
      contentType: 'image/png',
    });
  });
});
