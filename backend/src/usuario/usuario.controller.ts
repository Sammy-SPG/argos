import {
    Body,
    Controller,
    Get,
    HttpCode,
                    HttpStatus,
                    Param,
                    Patch,
                    Post,
                    Query,
                    Req,
                } from '@nestjs/common';
                import { RequierePermiso } from '@src/autorizacion/decorators/requiere-permiso.decorator';
                import { IdConfiguracionPipe, validarDto } from '@src/utils/validacion';
                import { ActualizarEstadoUsuarioDto } from './dto/actualizar-estado-usuario.dto';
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
                    crearAdministrador(@Body(validarDto) dto: CrearAdministradorDto, @Req() solicitud: any) {
                        return this.usuarioService.crearAdministrador(dto, solicitud);
                    }

                    @Post('gerentes')
                    @HttpCode(HttpStatus.CREATED)
                    @RequierePermiso('usuario_gerente', 'crear')
                    crearGerente(@Body(validarDto) dto: CrearGerenteDto, @Req() solicitud: any) {
                        return this.usuarioService.crearGerente(dto, solicitud);
                    }

                    @Post('operadores')
                    @HttpCode(HttpStatus.CREATED)
                    @RequierePermiso('usuario_operador', 'crear')
                    crearOperador(@Body(validarDto) dto: CrearOperadorDto, @Req() solicitud: any) {
                        return this.usuarioService.crearOperador(dto, solicitud);
                    }

                    @Get()
                    @RequierePermiso('usuario', 'listar')
                    listar(@Query(validarDto) filtros: ListarUsuariosDto, @Req() solicitud: any) {
                        return this.usuarioService.listar(filtros, solicitud);
                    }

                    @Get(':id')
                    @RequierePermiso('usuario', 'consultar')
                    obtenerPorId(@Param('id', IdConfiguracionPipe) id: number, @Req() solicitud: any) {
                        return this.usuarioService.obtenerPorId(id, solicitud);
                    }
                    @Patch(':id/estado')
                    @RequierePermiso('usuario_estado', 'actualizar')
                    actualizarEstado(
                        @Param('id', IdConfiguracionPipe) id: number,
                        @Body(validarDto) dto: ActualizarEstadoUsuarioDto,
                        @Req() solicitud: any,
                    ) {
                        return this.usuarioService.actualizarEstado(id, dto.estado, solicitud);
                    }
                }
