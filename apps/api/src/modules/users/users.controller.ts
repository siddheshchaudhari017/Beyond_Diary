import { Body, Controller, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { CurrentUser } from '../auth/auth.guard.js';
import { displayName, timezone } from '../auth/auth.schemas.js';
import type { Identity } from '../auth/sessions.service.js';
import { UsersRepository } from './users.repository.js';

const updateSchema = z
  .object({ displayName, timezone })
  .partial()
  .refine((value) => Object.keys(value).length > 0, 'Nothing to change');

@ApiTags('User')
@ApiBearerAuth()
@Controller('me')
export class UsersController {
  constructor(private readonly users: UsersRepository) {}

  @Get()
  get(@CurrentUser() { userId }: Identity) {
    return this.users.profile(userId);
  }

  @Patch()
  async update(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: updateSchema }) body: z.infer<typeof updateSchema>,
  ) {
    await this.users.update(userId, body);
    return this.users.profile(userId);
  }
}
