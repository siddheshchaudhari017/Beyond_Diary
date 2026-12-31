import { Body, Controller, Get, HttpCode, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { LimitTightly } from '../../common/limits.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { BillingService } from './billing.service.js';

const receiptSchema = z.object({
  store: z.enum(['google', 'apple']),
  productId: z.string().min(1).max(200),
  receipt: z.string().min(1).max(20_000),
});

@ApiTags('Billing')
@ApiBearerAuth()
@Controller('billing')
export class BillingController {
  constructor(private readonly billing: BillingService) {}

  @LimitTightly()
  @HttpCode(200)
  @Post('verify')
  verify(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: receiptSchema }) body: z.infer<typeof receiptSchema>,
  ) {
    return this.billing.verify(userId, body);
  }

  @Get('entitlement')
  entitlement(@CurrentUser() { userId }: Identity) {
    return this.billing.entitlement(userId);
  }
}
