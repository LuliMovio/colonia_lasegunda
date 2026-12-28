-- Etapa 1: auditoría y novedades/incidencias.
-- Solo agrega tablas nuevas (prefijo app_). No modifica ni borra nada existente.
-- Aplicar con: npm run db:etapa1  (se puede correr más de una vez)

CREATE TABLE IF NOT EXISTS app_auditoria (
  id_auditoria BIGINT AUTO_INCREMENT PRIMARY KEY,
  id_usuario INT NULL,
  usuario_nombre VARCHAR(255) NOT NULL,
  rol_app VARCHAR(20) NOT NULL,
  accion VARCHAR(20) NOT NULL,
  recurso VARCHAR(255) NOT NULL,
  detalle JSON NULL,
  fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY ix_aud_fecha (fecha_hora),
  KEY ix_aud_recurso (recurso)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- El autor se guarda también por nombre para que el registro siga siendo
-- legible si después se da de baja la cuenta.
CREATE TABLE IF NOT EXISTS app_incidencia (
  id_incidencia INT AUTO_INCREMENT PRIMARY KEY,
  clase ENUM('novedad', 'incidencia') NOT NULL,
  categoria VARCHAR(30) NOT NULL,
  descripcion TEXT NOT NULL,
  comunicado_a VARCHAR(255) NULL,
  estado ENUM('abierta', 'en_seguimiento', 'cerrada') NOT NULL DEFAULT 'abierta',
  ocurrida_en DATETIME NOT NULL,
  dni_colono BIGINT NULL,
  id_grupo INT NULL,
  id_recorrido INT NULL,
  id_autor INT NOT NULL,
  autor_nombre VARCHAR(255) NOT NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY ix_inc_estado (estado, ocurrida_en),
  KEY ix_inc_colono (dni_colono),
  KEY ix_inc_grupo (id_grupo),
  KEY ix_inc_recorrido (id_recorrido),
  CONSTRAINT fk_inc_colono FOREIGN KEY (dni_colono) REFERENCES colono (dni),
  CONSTRAINT fk_inc_grupo FOREIGN KEY (id_grupo) REFERENCES grupo (id_grupo) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS app_incidencia_seguimiento (
  id_seguimiento INT AUTO_INCREMENT PRIMARY KEY,
  id_incidencia INT NOT NULL,
  texto TEXT NOT NULL,
  estado_nuevo ENUM('abierta', 'en_seguimiento', 'cerrada') NULL,
  id_autor INT NOT NULL,
  autor_nombre VARCHAR(255) NOT NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY ix_seg_incidencia (id_incidencia),
  CONSTRAINT fk_seg_incidencia FOREIGN KEY (id_incidencia) REFERENCES app_incidencia (id_incidencia)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
