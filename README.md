# Argos

Monorepositorio para el sistema Argos. El backend usa NestJS y Prisma ORM 7 con MySQL/MariaDB. Las aplicaciones cliente siguen en fase de diseño. El emisor y el receptor DC-09 permiten probar la recepción en local.

| Directorio | Responsabilidad |
| --- | --- |
| [`frontend/`](frontend/) | Clientes Android y Windows, con Flutter como base de código compartida propuesta. |
| [`backend/`](backend/) | API NestJS; esquema y primera migración de Prisma ORM 7 para MySQL/MariaDB. |
| [`dc09-sender/`](dc09-sender/) | Escenarios de prueba para el emisor DC-09. |
| [`dc09-receiver/`](dc09-receiver/) | Receptor DC-09 de laboratorio en Node.js y TypeScript. |

Los [seis diagramas UML de referencia](docs/uml/README.md) incluyen imágenes SVG, fuentes PlantUML editables y notas sobre el alcance implementado y el diseño previsto.

## Flujo propuesto

1. Un receptor existente o uno propio recibe el evento y confirma la recepción según el protocolo aplicable.
2. El receptor entrega el evento al endpoint de entrada del backend.
3. El backend valida y normaliza el mensaje, guarda el evento y lo relaciona con una zona y cámara.
4. El backend avisa a los clientes. Android abre el evento desde una notificación FCM; la aplicación activa de Windows muestra su ventana.
5. El cliente consulta el detalle del evento y reproduce el stream autorizado de la cámara.

La adaptación de formatos HTTP externos pertenece inicialmente al endpoint de entrada de `backend/`. Si aparecen varios emisores, contratos complejos o necesidades de despliegue independientes, se podrá extraer a un servicio separado.
