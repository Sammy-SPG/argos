ALTER TABLE `recepcion_evento` ADD COLUMN `id_recepcion_externa` VARCHAR(36) NULL;

CREATE UNIQUE INDEX `recepcion_evento_origen_id_recepcion_externa_key` ON `recepcion_evento`(`origen`, `id_recepcion_externa`);

CREATE INDEX `particion_sucursal_codigo_cuenta_idx` ON `particion_sucursal`(`codigo_cuenta`);
