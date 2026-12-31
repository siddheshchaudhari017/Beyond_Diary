import {
  Injectable,
  Logger,
  OnApplicationBootstrap,
  OnApplicationShutdown,
} from '@nestjs/common';

export const HEARTBEAT_MS = 60_000;

/** Keeps the worker alive and makes a stopped worker visible in the logs. */
@Injectable()
export class HeartbeatService
  implements OnApplicationBootstrap, OnApplicationShutdown
{
  private readonly logger = new Logger('Worker');
  private timer?: NodeJS.Timeout;

  onApplicationBootstrap(): void {
    this.logger.log('worker started');
    this.timer = setInterval(
      () => this.logger.log('worker heartbeat'),
      HEARTBEAT_MS,
    );
  }

  onApplicationShutdown(): void {
    clearInterval(this.timer);
    this.logger.log('worker stopped');
  }
}
