import { AwsClient } from 'aws4fetch';
import type { Env } from '../../config/env.js';
import type { ObjectStoragePort } from '../ports.js';
import { steadyTime } from './steady-time.js';

/** Cloudflare R2, or any service that speaks S3. The bucket is private. */
export class R2Storage implements ObjectStoragePort {
  private readonly client: AwsClient;
  private readonly base: string;

  constructor(env: Env) {
    this.client = new AwsClient({
      accessKeyId: env.R2_ACCESS_KEY_ID ?? '',
      secretAccessKey: env.R2_SECRET_ACCESS_KEY ?? '',
      service: 's3',
      region: 'auto',
    });
    this.base = `${env.R2_ENDPOINT?.replace(/\/$/, '')}/${env.R2_BUCKET}`;
  }

  signUpload(key: string, contentType: string, expiresInSeconds: number) {
    return this.sign('PUT', key, expiresInSeconds, {
      'Content-Type': contentType,
    });
  }

  signDownload(key: string, expiresInSeconds: number) {
    return this.sign(
      'GET',
      key,
      expiresInSeconds,
      {},
      steadyTime(expiresInSeconds),
    );
  }

  async stat(key: string) {
    const response = await this.client.fetch(`${this.base}/${key}`, {
      method: 'HEAD',
    });
    if (response.status === 404) return null;
    if (!response.ok) throw new Error(`Storage answered ${response.status}`);
    return {
      byteSize: Number(response.headers.get('content-length')),
      contentType: response.headers.get('content-type') ?? '',
    };
  }

  async read(key: string) {
    const response = await this.request('GET', key);
    return new Uint8Array(await response.arrayBuffer());
  }

  async write(key: string, body: Uint8Array, contentType: string) {
    await this.request('PUT', key, new Uint8Array(body), {
      'Content-Type': contentType,
    });
  }

  async deletePrefix(prefix: string) {
    for (;;) {
      const url = `${this.base}?list-type=2&prefix=${encodeURIComponent(prefix)}`;
      const response = await this.client.fetch(url);
      if (!response.ok) throw new Error(`Storage answered ${response.status}`);
      const xml = await response.text();
      const keys = [...xml.matchAll(/<Key>([^<]+)<\/Key>/g)].map((m) => m[1]!);
      await Promise.all(keys.map((key) => this.request('DELETE', key)));
      if (!xml.includes('<IsTruncated>true</IsTruncated>')) return;
    }
  }

  private async sign(
    method: string,
    key: string,
    expiresInSeconds: number,
    headers: Record<string, string> = {},
    signedAt = new Date(),
  ): Promise<string> {
    const url = `${this.base}/${key}?X-Amz-Expires=${expiresInSeconds}`;
    const signed = await this.client.sign(url, {
      method,
      headers,
      aws: {
        signQuery: true,
        allHeaders: true,
        // Such as 20260525T100000Z.
        datetime: signedAt.toISOString().replace(/[-:]|\.\d+/g, ''),
      },
    });
    return signed.url;
  }

  private async request(
    method: string,
    key: string,
    body?: BodyInit,
    headers?: Record<string, string>,
  ): Promise<Response> {
    const response = await this.client.fetch(`${this.base}/${key}`, {
      method,
      body,
      headers,
    });
    if (!response.ok) throw new Error(`Storage answered ${response.status}`);
    return response;
  }
}
