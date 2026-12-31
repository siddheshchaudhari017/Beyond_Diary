import { Inject, Injectable, Logger } from '@nestjs/common';
import { LLM, OBJECT_STORAGE, SPEECH_TO_TEXT } from '../../adapters/ports.js';
import type {
  LlmPort,
  ObjectStoragePort,
  SpeechToTextPort,
} from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { describeError } from '../../common/describe-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { PreviewRequest } from './capture.controller.js';
import { extract, manual, PROMPT_VERSION } from './extraction.js';

const QUESTIONS = {
  smile: 'What made you smile today?',
  toughest: 'What was the toughest part?',
  learned: 'Did you learn something new?',
} as const;

@Injectable()
export class CaptureService {
  private readonly logger = new Logger('Capture');

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(LLM) private readonly llm: LlmPort,
    @Inject(SPEECH_TO_TEXT) private readonly speech: SpeechToTextPort,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
  ) {}

  /** Creates a preview only. The diary changes when the user saves it. */
  async preview(userId: string, request: PreviewRequest) {
    const audioKey =
      request.inputType === 'voice' ? request.audioObjectKey : null;
    const spoken = audioKey
      ? await this.transcribe(userId, audioKey, request.language)
      : null;
    const rawText =
      request.inputType === 'text' ? typedText(request) : spoken!.text;
    const language = request.language ?? spoken?.language ?? 'en';

    let extraction = null;
    try {
      extraction = await extract(this.llm, rawText, language);
    } catch (error) {
      this.logger.warn(`extraction failed: ${describeError(error)}`);
    }
    const fallback = extraction === null;
    const result = extraction ?? manual(rawText);

    const expiresAt = new Date(Date.now() + this.env.PREVIEW_TTL * 1000);
    const { id } = await this.db
      .insertInto('preview_sessions')
      .values({
        user_id: userId,
        input_type: request.inputType,
        raw_text: rawText,
        refined_text: result.refinedText,
        language,
        mood: result.mood,
        category: result.category,
        is_milestone: result.isMilestone,
        milestone_title: result.milestoneTitle,
        extraction: JSON.stringify(result),
        prompt_version: fallback ? null : PROMPT_VERSION,
        audio_object_key: audioKey,
        expires_at: expiresAt,
      })
      .returning('id')
      .executeTakeFirstOrThrow();
    return {
      previewId: id,
      fallback,
      rawText,
      ...result,
      expiresAt: expiresAt.toISOString(),
    };
  }

  private async transcribe(userId: string, key: string, language?: string) {
    const media = await this.db
      .selectFrom('media_objects')
      .select('content_type')
      .where('object_key', '=', key)
      .where('user_id', '=', userId)
      .where('purpose', '=', 'entry_audio')
      .where('status', '=', 'ready')
      .executeTakeFirst();
    if (!media) throw new AppError('NOT_FOUND', 'Not found');

    const audio = await this.storage.read(key);
    const result = await this.speech.transcribe(
      audio,
      media.content_type,
      language,
    );
    const text = result.text.trim();
    // Not VALIDATION_ERROR: the recording is fine, but nothing was understood.
    if (!text) {
      throw new AppError('AI_UNAVAILABLE', 'No words were heard', [
        { field: 'audio', issue: 'No words were heard' },
      ]);
    }
    return { text, language: result.language };
  }
}

function typedText(
  request: Extract<PreviewRequest, { inputType: 'text' }>,
): string {
  const answers = Object.entries(QUESTIONS).flatMap(([key, question]) => {
    const answer = request.prompts?.[key as keyof typeof QUESTIONS];
    return answer ? [`${question} ${answer}`] : [];
  });
  const text = [request.text, ...answers].filter(Boolean).join('\n');
  if (!text) {
    throw new AppError('VALIDATION_ERROR', 'Write something first', [
      { field: 'text', issue: 'Write something first' },
    ]);
  }
  return text;
}
