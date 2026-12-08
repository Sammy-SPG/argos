import {
    BadRequestException,
    Body,
    Controller,
    Get,
    HttpCode,
    HttpStatus,
    Param,
    Post,
    Query,
    Req,
} from '@nestjs/common';
import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
import { CrearAdministradorDto } from './dto/crear-administrador.dto';
import { CrearGerenteDto } from './dto/crear-gerente.dto';
import { CrearOperadorDto } from './dto/crear-operador.dto';
import { ListarUsuariosDto } from './dto/listar-usuarios.dto';
import { UsuarioService } from './usuario.service';

@Controller('usuarios')
export class UsuarioController {
    constructor(private readonly usuarioService: UsuarioService) { }

    @Post('administradores')
    @HttpCode(HttpStatus.CREATED)
    @RequierePermiso('usuario_administrador', 'crear')
    crearAdministrador(@Body() dto: CrearAdministradorDto, @Req() solicitud: any) {
        return this.usuarioService.crearAdministrador(dto, solicitud);
    }

    @Post('gerentes')
    @HttpCode(HttpStatus.CREATED)
    @RequierePermiso('usuario_gerente', 'crear')
    crearGerente(@Body() dto: CrearGerenteDto, @Req() solicitud: any) {
        return this.usuarioService.crearGerente(dto, solicitud);
    }

    @Post('operadores')
    @HttpCode(HttpStatus.CREATED)
    @RequierePermiso('usuario_operador', 'crear')
    crearOperador(@Body() dto: CrearOperadorDto, @Req() solicitud: any) {
        return this.usuarioService.crearOperador(dto, solicitud);
    }

    @Get()
    @RequierePermiso('usuario', 'listar')
    listar(@Query() filtros: ListarUsuariosDto, @Req() solicitud: any) {
        return this.usuarioService.listar(filtros, solicitud);
    }

    @Get(':id')
    @RequierePermiso('usuario', 'consultar')
    obtenerPorId(@Param('id') idRaw: string, @Req() solicitud: any) {
        if (!/^\d+$/.test(idRaw)) {
            throw new BadRequestException('El identificador debe ser un entero positivo.');
        }
        const id = Number(idRaw);
        if (!Number.isSafeInteger(id) || id < 1) {
            throw new BadRequestException('El identificador debe ser un entero positivo.');
        }

        return this.usuarioService.obtenerPorId(id, solicitud);
    }
}