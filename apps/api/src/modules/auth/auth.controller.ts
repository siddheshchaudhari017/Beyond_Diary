import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { LimitTightly } from '../../common/limits.js';
import { CurrentUser, Public } from './auth.guard.js';
import {
  codeSchema,
  forgotSchema,
  loginSchema,
  refreshSchema,
  registerSchema,
  resetSchema,
  socialSchema,
} from './auth.schemas.js';
import type {
  Code,
  Forgot,
  Login,
  Refresh,
  Register,
  Reset,
  Social,
} from './auth.schemas.js';
import { AuthService } from './auth.service.js';
import { SessionsService } from './sessions.service.js';
import type { Identity } from './sessions.service.js';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(
    private readonly auth: AuthService,
    private readonly sessions: SessionsService,
  ) {}

  @Public()
  @LimitTightly()
  @Post('register')
  register(@Body({ schema: registerSchema }) body: Register) {
    return this.auth.register(body);
  }

  @Public()
  @LimitTightly()
  @HttpCode(200)
  @Post('login')
  login(@Body({ schema: loginSchema }) body: Login) {
    return this.auth.login(body);
  }

  @Public()
  @LimitTightly()
  @HttpCode(200)
  @Post('google')
  google(@Body({ schema: socialSchema }) body: Social) {
    return this.auth.social('google', body);
  }

  @Public()
  @LimitTightly()
  @HttpCode(200)
  @Post('apple')
  apple(@Body({ schema: socialSchema }) body: Social) {
    return this.auth.social('apple', body);
  }

  @Public()
  @HttpCode(200)
  @Post('refresh')
  refresh(@Body({ schema: refreshSchema }) body: Refresh) {
    return this.sessions.refresh(body.refreshToken);
  }

  @ApiBearerAuth()
  @HttpCode(204)
  @Post('logout')
  logout(@CurrentUser() identity: Identity) {
    return this.sessions.end(identity);
  }

  @ApiBearerAuth()
  @LimitTightly()
  @HttpCode(204)
  @Post('verify-email')
  verifyEmail(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: codeSchema }) body: Code,
  ) {
    return this.auth.verifyEmail(userId, body.code);
  }

  @ApiBearerAuth()
  @LimitTightly()
  @HttpCode(202)
  @Post('verify-email/resend')
  resend(@CurrentUser() { userId }: Identity) {
    return this.auth.resendVerification(userId);
  }

  @Public()
  @LimitTightly()
  @HttpCode(202)
  @Post('forgot-password')
  forgot(@Body({ schema: forgotSchema }) body: Forgot) {
    return this.auth.forgotPassword(body.email);
  }

  @Public()
  @LimitTightly()
  @HttpCode(204)
  @Post('reset-password')
  reset(@Body({ schema: resetSchema }) body: Reset) {
    return this.auth.resetPassword(body);
  }
}
