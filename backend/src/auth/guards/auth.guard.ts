import { createHash, timingSafeEqual } from 'node:crypto';
import {
  CanActivate,
  ExecutionContext,
  Inject,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { AuthService } from '@src/auth/auth.service';
import {
  POLITICA_ACCESO,
  type PoliticaAcceso,
} from '@src/autorizacion/decorators/requiere-permiso.decorator';
import type {
  SolicitudAutenticada,
  SolicitudServicio,
} from '@src/autorizacion/solicitud-autenticada';

@Injectable()
export class AuthGuard implements CanActivate {
  constructor(
    @Inject(Reflector) private readonly reflector: Reflector,
    @Inject(AuthService) private readonly authService: AuthService,
  ) {}

  async canActivate(contexto: ExecutionContext): Promise<boolean> {
    const politica = this.reflector.getAllAndOverride<PoliticaAcceso>(
      POLITICA_ACCESO,
      [contexto.getHandler(), contexto.getClass()],
    );
    if (politica?.tipo === 'publica') {
      return true;
    }

    const solicitud = contexto
      .switchToHttp()
      .getRequest<SolicitudAutenticada & SolicitudServicio>();
    const authorization = solicitud.headers.authorization;
    const coincidencia =
      typeof authorization === 'string'
        ? /^Bearer ([^\s]+)$/i.exec(authorization)
        : null;

    if (politica?.tipo === 'servicio') {
      solicitud.servicio = this.validarServicio(coincidencia?.[1]);
      return true;
    }
    if (!coincidencia) {
      throw new UnauthorizedException('Sesión no válida.');
    }

    solicitud.sesion = await this.authService.validarSesion(coincidencia[1]);
    return true;
  }

  private validarServicio(
    token: string | undefined,
  ): SolicitudServicio['servicio'] {
    const esperado = process.env.DC09_API_TOKEN;
    const origen = (process.env.DC09_ORIGEN ?? 'receptor-laboratorio').trim();
    if (
      !token ||
      !esperado ||
      /\s/.test(esperado) ||
      !origen ||
      origen.length > 191
    ) {
      throw new UnauthorizedException('Servicio no autorizado.');
    }
    const hash = (valor: string) => createHash('sha256').update(valor).digest();
    if (!timingSafeEqual(hash(token), hash(esperado))) {
      throw new UnauthorizedException('Servicio no autorizado.');
    }
    return { origen };
  }
}
