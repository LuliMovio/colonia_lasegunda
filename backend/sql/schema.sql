-- Compatibilidad de acceso para la base existente `colonia_lasegunda`.
-- Las tablas operativas ya están creadas. Acá solo agregamos credenciales
-- de acceso sin modificarlas.

USE colonia_lasegunda;

CREATE TABLE IF NOT EXISTS usuario (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(120) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  rol_app ENUM('admin', 'coordinador', 'profesor', 'colono') NOT NULL,
  id_personal INT NULL,
  dni_colono BIGINT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_usuario_email (email),
  KEY fk_usuario_personal (id_personal),
  KEY fk_usuario_colono (dni_colono),
  CONSTRAINT fk_usuario_personal FOREIGN KEY (id_personal) REFERENCES personal (id_personal),
  CONSTRAINT fk_usuario_colono FOREIGN KEY (dni_colono) REFERENCES colono (dni)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Usuario admin inicial (password: admin123).
-- Hash generado con bcryptjs (10 rounds).
INSERT INTO personal (dni, nombre, apellido, estado)
VALUES (99999999, 'Admin', 'Principal', 'ACTIVO')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

INSERT INTO personal_rol (id_personal, id_rol)
SELECT p.id_personal, r.id_rol
FROM personal p
CROSS JOIN rol r
WHERE p.dni = 99999999 AND r.nombre = 'ADMINISTRATIVO'
ON DUPLICATE KEY UPDATE id_rol = VALUES(id_rol);

INSERT INTO usuario (email, password_hash, rol_app, id_personal, activo)
SELECT 'admin@colonia.com',
       '$2a$10$a1vxpJJ11T48M4aZHEne4O.6cMTgRTzQPuiAQvNgBG8jEifyBjhva',
       'admin',
       p.id_personal,
       1
FROM personal p
WHERE p.dni = 99999999
ON DUPLICATE KEY UPDATE email = email;
