ALTER TABLE `contacto_sucursal` ADD COLUMN `activo` BOOLEAN NOT NULL DEFAULT true,
    MODIFY `correo` VARCHAR(60) NULL;

ALTER TABLE `particion_sucursal` ADD COLUMN `numero` VARCHAR(191) NULL;

ALTER TABLE `sensor_zona` ADD COLUMN `identificador_senal` VARCHAR(191) NULL,
    ADD COLUMN `tipo` VARCHAR(191) NULL,
    MODIFY `numero_serie` VARCHAR(191) NULL;

CREATE TABLE `anomalia_contacto_sucursal` (
    `contacto_id` INTEGER NOT NULL,
    `anomalia` ENUM('intrusión', 'incendio', 'falla_sistema') NOT NULL,

    PRIMARY KEY (`contacto_id`, `anomalia`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE UNIQUE INDEX `descanso_sucursal_sucursal_id_mes_dia_key` ON `descanso_sucursal`(`sucursal_id`, `mes`, `dia`);
CREATE UNIQUE INDEX `horario_semanal_sucursal_sucursal_id_dia_key` ON `horario_semanal_sucursal`(`sucursal_id`, `dia`);
CREATE UNIQUE INDEX `particion_sucursal_sucursal_id_codigo_cuenta_numero_key` ON `particion_sucursal`(`sucursal_id`, `codigo_cuenta`, `numero`);
CREATE UNIQUE INDEX `zona_particion_sucursal_id_particion_id_numero_key` ON `zona_particion`(`sucursal_id`, `particion_id`, `numero`);

ALTER TABLE `anomalia_contacto_sucursal` ADD CONSTRAINT `anomalia_contacto_sucursal_contacto_id_fkey` FOREIGN KEY (`contacto_id`) REFERENCES `contacto_sucursal`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
