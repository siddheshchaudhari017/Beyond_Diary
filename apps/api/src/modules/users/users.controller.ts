import { Body, Controller, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { CurrentUser } from '../auth/auth.guard.js';
import { displayName, timezone } from '../auth/auth.schemas.js';
import type { Identity } from '../auth/sessions.service.js';
import { avatarCatalogue, avatarSchema } from './avatar-catalogue.js';
import {
  PreferencesRepository,
  preferencesSchema,
} from './preferences.repository.js';
import type { Preferences } from './preferences.repository.js';
import { UsersRepository } from './users.repository.js';

const updateSchema = z
  .object({
    displayName,
    timezone,
    // An empty tagline removes it.
    tagline: z.string().trim().max(80, 'Use at most 80 characters'),
    /** A confirmed `profile_photo`. Null removes the photo. */
    photoMediaId: z.uuid().nullable(),
    /** Null goes back to the standard character. */
    avatar: avatarSchema.nullable(),
    /** The first-time setup was finished or skipped. */
    setupDone: z.literal(true),
  })
  .partial()
  .refine((value) => Object.keys(value).length > 0, 'Nothing to change');

@ApiTags('User')
@ApiBearerAuth()
@Controller('me')
export class UsersController {
  constructor(
    private readonly users: UsersRepository,
    private readonly preferences: PreferencesRepository,
  ) {}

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

  @Get('avatar-catalogue')
  getAvatarCatalogue() {
    return avatarCatalogue();
  }

  @Get('preferences')
  getPreferences(@CurrentUser() { userId }: Identity) {
    return this.preferences.get(userId);
  }

  @Patch('preferences')
  async updatePreferences(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: preferencesSchema }) body: Preferences,
  ) {
    await this.preferences.update(userId, body);
    return this.preferences.get(userId);
  }
}
