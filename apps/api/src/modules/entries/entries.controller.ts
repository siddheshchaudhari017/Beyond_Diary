import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { EntriesRepository } from './entries.repository.js';
import {
  editSchema,
  listSchema,
  monthSchema,
  saveSchema,
} from './entries.schemas.js';
import type {
  EditEntry,
  ListEntries,
  Month,
  SaveEntry,
} from './entries.schemas.js';
import { SaveEntryService } from './save-entry.service.js';

@ApiTags('Entries')
@ApiBearerAuth()
@Controller()
export class EntriesController {
  constructor(
    private readonly entries: EntriesRepository,
    private readonly saving: SaveEntryService,
  ) {}

  @Post('entries')
  async save(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: saveSchema }) body: SaveEntry,
  ) {
    const { entryId, rewards } = await this.saving.save(userId, body);
    return { ...(await this.entries.find(userId, entryId)), rewards };
  }

  @Get('entries')
  list(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: listSchema }) query: ListEntries,
  ) {
    return this.entries.list(userId, query);
  }

  @Get('entries/calendar')
  calendar(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: monthSchema }) { month }: Month,
  ) {
    return this.entries.calendar(userId, month);
  }

  @Get('entries/:id')
  find(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.entries.find(userId, id);
  }

  @Patch('entries/:id')
  async edit(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
    @Body({ schema: editSchema }) body: EditEntry,
  ) {
    await this.entries.edit(userId, id, body);
    return this.entries.find(userId, id);
  }

  @HttpCode(204)
  @Delete('entries/:id')
  remove(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.entries.remove(userId, id);
  }

  @Get('milestones')
  milestones(@CurrentUser() { userId }: Identity) {
    return this.entries.milestones(userId);
  }
}
