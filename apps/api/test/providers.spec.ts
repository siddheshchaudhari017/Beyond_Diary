import { CohereEmbedding } from '../src/adapters/ai/cohere.js';
import { GroqLlm, GroqSpeechToText } from '../src/adapters/ai/groq.js';
import { BrevoMail } from '../src/adapters/mail/brevo-mail.js';
import { R2Storage } from '../src/adapters/storage/r2-storage.js';
import { testEnv } from './support/test-app.js';

/** The real connections, against prepared answers instead of the internet. */
describe('outside services', () => {
  const env = testEnv({
    GROQ_API_KEY: 'test-key',
    R2_ENDPOINT: 'https://account.r2.example',
    R2_ACCESS_KEY_ID: 'id',
    R2_SECRET_ACCESS_KEY: 'secret-value',
    R2_BUCKET: 'diary',
  });
  const fetched = vi.spyOn(globalThis, 'fetch');
  afterEach(() => fetched.mockReset());

  const reply = (content: string) =>
    Response.json({ choices: [{ message: { content } }] });

  it('sends mail through Brevo and never repeats the address', async () => {
    const mail = { to: 'asha@example.com', subject: 'Code', text: '123456' };
    const brevo = new BrevoMail('brevo-key', 'Beyond Diary <me@example.com>');
    fetched.mockResolvedValueOnce(Response.json({}, { status: 201 }));
    await brevo.send(mail);
    const [url, init] = fetched.mock.calls[0]!;
    expect(url).toBe('https://api.brevo.com/v3/smtp/email');
    expect(new Headers(init!.headers).get('api-key')).toBe('brevo-key');
    expect(JSON.parse(init!.body as string)).toEqual({
      sender: { name: 'Beyond Diary', email: 'me@example.com' },
      to: [{ email: 'asha@example.com' }],
      subject: 'Code',
      textContent: '123456',
    });
    fetched.mockResolvedValueOnce(
      Response.json({ message: mail.to }, { status: 401 }),
    );
    await expect(brevo.send(mail)).rejects.toThrow('Brevo answered 401');
    expect(() => new BrevoMail('key', 'no address')).toThrow(/SMTP_FROM/);
  });

  it('asks Groq for structured JSON', async () => {
    fetched.mockResolvedValueOnce(reply('{"mood":"happy"}'));
    const result = await new GroqLlm(env).completeJson('v1', 'rules', 'entry', {
      type: 'object',
    });
    expect(result).toEqual({ mood: 'happy' });
    const [url, init] = fetched.mock.calls[0]!;
    expect(url).toBe('https://api.groq.com/openai/v1/chat/completions');
    expect(new Headers(init!.headers).get('authorization')).toBe(
      'Bearer test-key',
    );
    expect(JSON.parse(init!.body as string)).toMatchObject({
      model: 'openai/gpt-oss-120b',
      response_format: { type: 'json_schema', json_schema: { strict: true } },
      messages: [
        { role: 'system', content: 'rules' },
        { role: 'user', content: 'entry' },
      ],
    });
  });

  it('tries again after a busy answer, but not after a refusal', async () => {
    fetched
      .mockResolvedValueOnce(new Response('', { status: 429 }))
      .mockResolvedValueOnce(reply('{}'));
    await expect(
      new GroqLlm(env).completeJson('v1', 'a', 'b'),
    ).resolves.toEqual({});
    fetched.mockReset();
    fetched.mockResolvedValue(new Response('', { status: 401 }));
    await expect(
      new GroqLlm(env).completeJson('v1', 'a', 'b'),
    ).rejects.toMatchObject({
      code: 'AI_UNAVAILABLE',
    });
    expect(fetched).toHaveBeenCalledTimes(1);
  });

  it('tells Cohere which texts are documents and which are questions', async () => {
    const vector = Array.from({ length: 1536 }, () => 0.5);
    fetched.mockImplementation(async (_url, init) => {
      const { texts } = JSON.parse(init!.body as string);
      return Response.json({ embeddings: { float: texts.map(() => vector) } });
    });
    const cohere = new CohereEmbedding(env);
    const { vectors } = await cohere.embedDocuments(
      Array.from({ length: 100 }, (_, i) => `entry ${i}`),
    );
    expect(vectors).toHaveLength(100);
    expect((await cohere.embedQuery('when?')).vector).toEqual(vector);
    const sent = fetched.mock.calls.map(([, init]) =>
      JSON.parse(init!.body as string),
    );
    expect(sent.map((body) => [body.texts.length, body.input_type])).toEqual([
      [96, 'search_document'],
      [4, 'search_document'],
      [1, 'search_query'],
    ]);
    expect(sent[0]).toMatchObject({
      model: 'embed-v4.0',
      output_dimension: 1536,
    });
    // Vectors of another size must never be stored.
    fetched.mockImplementation(async () =>
      Response.json({ embeddings: { float: [[1, 2]] } }),
    );
    await expect(cohere.embedQuery('when?')).rejects.toMatchObject({
      code: 'AI_UNAVAILABLE',
    });
  });

  it('sends a recording to Whisper', async () => {
    fetched.mockResolvedValueOnce(
      Response.json({ text: 'hello', language: 'english' }),
    );
    const result = await new GroqSpeechToText(env).transcribe(
      new Uint8Array([1, 2]),
      'audio/webm',
    );
    expect(result.text).toBe('hello');
    const form = fetched.mock.calls[0]![1]!.body as FormData;
    expect(form.get('model')).toBe('whisper-large-v3');
    expect((form.get('file') as File).name).toBe('entry.webm');
    expect(form.get('language')).toBeNull();
  });

  it('signs R2 links that expire, without the secret in them', async () => {
    const storage = new R2Storage(env);
    const url = new URL(
      await storage.signUpload('users/a/audio/b.m4a', 'audio/mp4', 600),
    );
    expect(url.origin + url.pathname).toBe(
      'https://account.r2.example/diary/users/a/audio/b.m4a',
    );
    expect(url.searchParams.get('X-Amz-Expires')).toBe('600');
    expect(url.searchParams.get('X-Amz-SignedHeaders')).toContain(
      'content-type',
    );
    expect(url.href).not.toContain('secret-value');
  });

  it('deletes every file under a folder', async () => {
    const page = (keys: string[], more: boolean) =>
      new Response(
        `${keys.map((key) => `<Key>${key}</Key>`).join('')}<IsTruncated>${more}</IsTruncated>`,
      );
    const deleted: string[] = [];
    const pages = [page(['u/1', 'u/2'], true), page(['u/3'], false)];
    fetched.mockImplementation((input) => {
      const { method, url } = input as Request;
      if (method === 'DELETE') {
        deleted.push(new URL(url).pathname);
        return Promise.resolve(new Response(null, { status: 204 }));
      }
      return Promise.resolve(pages.shift()!);
    });
    await new R2Storage(env).deletePrefix('u/');
    expect(deleted.sort()).toEqual(['/diary/u/1', '/diary/u/2', '/diary/u/3']);
  });
});
