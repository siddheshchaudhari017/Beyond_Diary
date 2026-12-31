import {
  Logger,
  OnApplicationBootstrap,
  OnApplicationShutdown,
} from '@nestjs/common';
import { describeError } from './describe-error.js';

/** Work the worker repeats. A run never starts while the last one is busy. */
export abstract class Periodic
  implements OnApplicationBootstrap, OnApplicationShutdown
{
  protected abstract readonly everyMs: number;
  protected readonly logger = new Logger(this.constructor.name);
  private timer?: NodeJS.Timeout;
  private running?: Promise<void>;

  abstract run(now?: Date): Promise<void>;

  onApplicationBootstrap(): void {
    this.tick();
    this.timer = setInterval(() => this.tick(), this.everyMs);
  }

  async onApplicationShutdown(): Promise<void> {
    clearInterval(this.timer);
    await this.running;
  }

  private tick(): void {
    this.running ??= this.run()
      .catch((error: unknown) => this.logger.error(describeError(error)))
      .finally(() => (this.running = undefined));
  }
}
