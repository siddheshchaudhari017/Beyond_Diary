import { Controller, Get } from '@nestjs/common';

@Controller('health')
export class HealthController {
  /** Reports only that the process is up. Database readiness is `/ready`. */
  @Get()
  check(): { status: 'ok' } {
    return { status: 'ok' };
  }
}
