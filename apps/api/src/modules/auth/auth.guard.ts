import {
  CanActivate,
  createParamDecorator,
  ExecutionContext,
  Injectable,
  SetMetadata,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { AppError } from '../../common/app-error.js';
import { SessionsService } from './sessions.service.js';
import type { Identity } from './sessions.service.js';

const PUBLIC = 'public';

/** Opens a route to people who are not signed in. All others are private. */
export const Public = () => SetMetadata(PUBLIC, true);

type SignedIn = Request & { identity?: Identity };

@Injectable()
export class AuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly sessions: SessionsService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const isPublic = this.reflector.getAllAndOverride<boolean>(PUBLIC, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) return true;

    const request = context.switchToHttp().getRequest<SignedIn>();
    const token = /^Bearer (\S+)$/i.exec(request.headers.authorization ?? '');
    if (!token) throw new AppError('UNAUTHENTICATED', 'Sign in to continue');
    request.identity = await this.sessions.authenticate(token[1]!);
    return true;
  }
}

/** The signed-in user. This is the only source of a user ID in a request. */
export const CurrentUser = createParamDecorator(
  (_: unknown, context: ExecutionContext): Identity => {
    const { identity } = context.switchToHttp().getRequest<SignedIn>();
    if (!identity) throw new Error('CurrentUser used on a public route');
    return identity;
  },
);
