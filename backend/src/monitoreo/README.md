# Configuración de monitoreo

Las rutas requieren `Authorization: Bearer <token>`. El administrador tiene alcance global y el gerente accede a los recursos de su sucursal asignada. Un recurso debe pertenecer a todos los padres indicados en la ruta. [Matriz de permisos](../autorizacion/README.md#3-arquitectura-de-monitoreo)

| Recurso | Ruta de colección | Ruta de detalle |
| --- | --- | --- |
| Partición | `/sucursales/:sucursalId/particiones` | `/sucursales/:sucursalId/particiones/:id` |
| Zona | `/sucursales/:sucursalId/zonas` | `/sucursales/:sucursalId/zonas/:id` |
| Sensor | `/sucursales/:sucursalId/zonas/:zonaId/sensores` | `/sucursales/:sucursalId/zonas/:zonaId/sensores/:id` |

Las colecciones admiten `GET` para listar y `POST` para crear (`201`). Las rutas de detalle admiten `GET` para consultar y `PATCH` para actualizar los campos enviados. Una sucursal fuera del alcance produce `403`, un recurso ausente en la ruta indicada produce `404` y un número de zona o una identidad de partición duplicados producen `409`.

## Particiones

Ejemplo de alta en la colección de particiones.

```json
{ "codigoCuenta": "1234", "numero": "01", "estado": "activa" }
```

`codigoCuenta` y `numero` se guardan como texto y deben ser únicos en conjunto dentro de la sucursal. Los ceros a la izquierda se conservan. El estado inicial es `activa` si se omite. Los estados admitidos son `activa` e `inactiva`. El detalle incluye las zonas asociadas.

## Zonas

Ejemplo de alta en la colección de zonas.

```json
{
  "particionId": 1,
  "tipo": "perimetral",
  "nombre": "Acceso principal",
  "numero": "001",
  "descripcion": "Puerta principal"
}
```

`particionId` puede omitirse al dar de alta una zona adscrita directamente a la sucursal. En un `PATCH`, enviar `particionId: null` desvincula la partición. Cualquier partición indicada debe pertenecer a la misma sucursal. El número se conserva como texto y es único dentro de su partición o entre las zonas sin partición de la sucursal. La colección admite el filtro `?particionId=1` y el detalle incluye los sensores. El estado inicial es `activa` si se omite. Los estados admitidos son `activa` e `inactiva`.

## Sensores

Ejemplo de alta en la colección de sensores de una zona.

```json
{
  "tipo": "magnético",
  "identificadorSenal": "P01-001",
  "etiqueta": "Sensor de puerta",
  "descripcion": "Contacto magnético del acceso principal"
}
```

`numeroSerie` e `identificadorSenal` son opcionales. En un `PATCH`, enviar `null` en cualquiera de ellos quita el valor guardado. El identificador se registra cuando el equipo lo aporta. Los estados configurables son `activo`, `inactivo` y `mantenimiento`. El estado inicial es `activo` si se omite.

## Base de datos

La migración `20261210044500_configuracion_sucursales_monitoreo` conserva las particiones y sensores existentes. El número de partición y el tipo del sensor pueden aparecer como `null` en registros anteriores y son obligatorios en las altas nuevas.

Esta consulta permite revisar los números duplicados por sucursal y partición antes de desplegar. Los duplicados bajo una partición impedirían crear el índice. La API serializa la validación de las zonas sin partición dentro de cada sucursal.

```sql
SELECT sucursal_id, particion_id, numero, COUNT(*)
FROM zona_particion
GROUP BY sucursal_id, particion_id, numero
HAVING COUNT(*) > 1;
```

[Comprobación de horarios y descansos](../sucursal/README.md#base-de-datos)
