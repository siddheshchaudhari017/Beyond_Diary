import { AppError } from '../../common/app-error.js';
import type { LlmPort, SpeechToTextPort } from '../ports.js';

const missing = () =>
  Promise.reject(
    new AppError('AI_UNAVAILABLE', 'The AI service is not available'),
  );

/** Used in development without a Groq key. Callers take their manual path. */
export class MissingLlm implements LlmPort {
  completeJson(): Promise<never> {
    return missing();
  }
}

export class MissingSpeechToText implements SpeechToTextPort {
  transcribe(): Promise<never> {
    return missing();
  }
}
