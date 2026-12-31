import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Post,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { MediaService, UPLOAD_PURPOSES } from './media.service.js';
import type { Upload } from './media.service.js';

const uploadSchema = z.object({
  purpose: z.enum(UPLOAD_PURPOSES),
  contentType: z.string().max(100),
  byteSize: z.number().int().positive(),
});
const confirmSchema = z.object({ mediaId: z.uuid() });

@ApiTags('Media')
@ApiBearerAuth()
@Controller('media')
export class MediaController {
  constructor(private readonly media: MediaService) {}

  @HttpCode(200)
  @Post('sign-upload')
  sign(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: uploadSchema }) body: Upload,
  ) {
    return this.media.signUpload(userId, body);
  }

  @HttpCode(200)
  @Post('confirm')
  confirm(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: confirmSchema }) body: z.infer<typeof confirmSchema>,
  ) {
    return this.media.confirm(userId, body.mediaId);
  }

  @Get(':id/sign-download')
  download(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.media.signDownload(userId, id);
  }
}
