import { AppError } from '../../common/app-error.js';
import type { EmbeddingPort, LlmPort, SpeechToTextPort } from '../ports.js';

const missing = () =>
  Promise.reject(
    new AppError('AI_UNAVAILABLE', 'The AI service is not available'),
  );

/** Stands in for a service whose key is not set. Callers have another way. */
export abstract class Missing {}

export class MissingLlm extends Missing implements LlmPort {
  completeJson(): Promise<never> {
    return missing();
  }
}

export class MissingSpeechToText extends Missing implements SpeechToTextPort {
  transcribe(): Promise<never> {
    return missing();
  }
}

export class MissingEmbedding extends Missing implements EmbeddingPort {
  embedDocuments(): Promise<never> {
    return missing();
  }

  embedQuery(): Promise<never> {
    return missing();
  }
}
