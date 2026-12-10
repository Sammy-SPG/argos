# Sucursales

Las rutas requieren `Authorization: Bearer <token>`. El administrador puede crear, listar y cambiar el estado de sucursales. El administrador y el gerente pueden consultar y editar los datos de las sucursales de su alcance, así como configurar sus horarios, descansos y contactos. Para el gerente, el alcance es su sucursal asignada. [Matriz de permisos](../autorizacion/README.md#2-sucursales-y-operación)

| Método | Ruta | Operación |
| --- | --- | --- |
| `POST` | `/sucursales` | Registra una sucursal y devuelve `201`. |
| `GET` | `/sucursales` | Lista sucursales. Admite los filtros `nombre` y `estado`. |
| `GET` | `/sucursales/:id` | Devuelve datos, municipio con su estado geográfico y `horario`. |
| `PATCH` | `/sucursales/:id` | Actualiza los datos enviados. |
| `PATCH` | `/sucursales/:id/estado` | Activa o desactiva la sucursal. |
| `PUT` | `/sucursales/:id/horario` | Reemplaza la semana y devuelve `{ "dias": [...] }`. |
| `GET` | `/sucursales/:id/descansos` | Devuelve `{ "fechas": [...] }`, ordenadas por mes y día. |
| `PUT` | `/sucursales/:id/descansos` | Reemplaza el calendario de descansos. |
| `POST` | `/sucursales/:id/contactos` | Registra un contacto y devuelve `201`. |
| `GET` | `/sucursales/:id/contactos` | Lista los contactos activos. |
| `GET` | `/sucursales/:id/contactos/:contactoId` | Consulta un contacto activo o retirado. |
| `PATCH` | `/sucursales/:id/contactos/:contactoId` | Edita un contacto activo. |
| `DELETE` | `/sucursales/:id/contactos/:contactoId` | Retira el contacto mediante baja lógica. |

## Datos y estado de sucursal

Ejemplo de `POST /sucursales`.

```json
{
  "nombre": "Texcoco Centro",
  "municipioId": 761,
  "calle": "Salinas",
  "numero": "23",
  "colonia": "Niños Héroes",
  "cp": "56160",
  "zonaHoraria": "America/Mexico_City"
}
```

`municipioId` debe existir en el catálogo. `cp` es texto de cinco dígitos. `zonaHoraria` toma el valor `America/Mexico_City` por defecto al crear. Si se envía otro valor al crear o actualizar, la API responde `409 Conflict`. El estado inicial es `activa` si se omite. Para cambiarlo después, usar la ruta `/estado` con `{ "estado": "inactiva" }` o `{ "estado": "activa" }`.

Al desactivar, la respuesta incluye `eventosAbiertos` y `advertencia`. Los estados abiertos son `pendiente`, `enAtencion` y `confirmado`. Si no hay eventos abiertos, `advertencia` es `null`.

## Horario y descansos

`PUT /sucursales/:id/horario` recibe los siete días de la semana. Cada día laborable admite un intervalo `HH:mm` con salida posterior a la entrada en la misma fecha. Para un día no laborable se omiten las horas o se envían como `null`. El detalle de la sucursal devuelve siempre los siete días en `horario`, incluidos los días sin horario configurado.

```json
{
  "dias": [
    { "dia": "lunes", "laborable": true, "entrada": "09:00", "salida": "18:00" },
    { "dia": "martes", "laborable": true, "entrada": "09:00", "salida": "18:00" },
    { "dia": "miércoles", "laborable": true, "entrada": "09:00", "salida": "18:00" },
    { "dia": "jueves", "laborable": true, "entrada": "09:00", "salida": "18:00" },
    { "dia": "viernes", "laborable": true, "entrada": "09:00", "salida": "18:00" },
    { "dia": "sábado", "laborable": false },
    { "dia": "domingo", "laborable": false }
  ]
}
```

`PUT /sucursales/:id/descansos` recibe, por ejemplo, `{ "fechas": [{ "dia": 16, "mes": 9 }] }`. Las fechas son recurrentes y tienen prioridad sobre el horario semanal. El 29 de febrero aplica en años bisiestos. `{ "fechas": [] }` vacía el calendario. Cada reemplazo se guarda en una transacción.

## Contactos

Ejemplo de `POST /sucursales/:id/contactos`.

```json
{
  "nombre": "Central de seguridad",
  "telefono": "5512345678",
  "rol": "seguridad",
  "anomalias": ["intrusión", "falla_sistema"]
}
```

El teléfono tiene diez dígitos y el correo es opcional. `correo: null` en un `PATCH` quita el correo guardado. Los roles admitidos son `emergencia`, `seguridad` y `administrativo`. Las anomalías válidas son `intrusión`, `incendio` y `falla_sistema`. Cuando se envía `anomalias` en un `PATCH`, la lista reemplaza las asociaciones anteriores. Una lista vacía deja al contacto sin anomalías asociadas.

La baja lógica devuelve `activo: false`, `eventosSinContacto` y `advertencia`. El conteo incluye los eventos abiertos de las anomalías del contacto retirado que quedan sin otro contacto activo asociado.

## Base de datos

La migración `20261210044500_configuracion_sucursales_monitoreo` preserva los contactos existentes y los deja activos. En instalaciones con datos, conviene comprobar primero los duplicados que impedirían crear los índices únicos. Las consultas de comprobación deben devolver cero filas.

```sql
SELECT sucursal_id, dia, COUNT(*)
FROM horario_semanal_sucursal
GROUP BY sucursal_id, dia
HAVING COUNT(*) > 1;

SELECT sucursal_id, mes, dia, COUNT(*)
FROM descanso_sucursal
GROUP BY sucursal_id, mes, dia
HAVING COUNT(*) > 1;
```

[Configuración y comandos de Prisma](../../README.md#preparar-una-instalación-local) · [Comprobación de zonas](../monitoreo/README.md#base-de-datos)
