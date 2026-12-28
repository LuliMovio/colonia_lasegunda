-- SOLO PARA PRUEBAS. Reconstrucción mínima deducida de las consultas del código:
-- no es la estructura real de la base y no debe aplicarse sobre ella.
CREATE TABLE rol (id_rol INT AUTO_INCREMENT PRIMARY KEY, nombre VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE personal (
  id_personal INT AUTO_INCREMENT PRIMARY KEY, dni BIGINT NOT NULL UNIQUE,
  nombre VARCHAR(100) NOT NULL, apellido VARCHAR(100) NOT NULL,
  estado ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO');
CREATE TABLE personal_rol (id_personal INT NOT NULL, id_rol INT NOT NULL, PRIMARY KEY (id_personal, id_rol));
CREATE TABLE colono (
  dni BIGINT PRIMARY KEY, nombre VARCHAR(100) NOT NULL, apellido VARCHAR(100) NOT NULL,
  fecha_nacimiento DATE NOT NULL, direccion VARCHAR(200) NOT NULL, datos_interes TEXT NULL);
CREATE TABLE responsable (id_responsable INT AUTO_INCREMENT PRIMARY KEY, email VARCHAR(120), telefono VARCHAR(40));
CREATE TABLE colono_responsable (dni_colono BIGINT NOT NULL, id_responsable INT NOT NULL,
  PRIMARY KEY (dni_colono, id_responsable), FOREIGN KEY (dni_colono) REFERENCES colono (dni));
CREATE TABLE temporada (id_temporada INT AUTO_INCREMENT PRIMARY KEY, nombre VARCHAR(100) NOT NULL,
  fecha_inicio DATE NOT NULL, fecha_fin DATE NOT NULL);
CREATE TABLE grupo (id_grupo INT AUTO_INCREMENT PRIMARY KEY, id_temporada INT NOT NULL,
  nombre VARCHAR(100) NOT NULL, edad_minima INT, edad_maxima INT);
CREATE TABLE asignacion_grupo (id_asignacion INT AUTO_INCREMENT PRIMARY KEY, dni_colono BIGINT NOT NULL,
  id_grupo INT NOT NULL, desde DATE NOT NULL, hasta DATE NULL);
CREATE TABLE asignacion_docente (id_asignacion INT AUTO_INCREMENT PRIMARY KEY, id_grupo INT NOT NULL,
  id_personal INT NOT NULL, desde DATE NOT NULL, hasta DATE NULL);
CREATE TABLE zona (id_zona INT AUTO_INCREMENT PRIMARY KEY, nombre VARCHAR(100) NOT NULL);
CREATE TABLE recorrido (id_recorrido INT AUTO_INCREMENT PRIMARY KEY, numero INT, descripcion VARCHAR(200),
  estado VARCHAR(20), id_zona INT);
CREATE TABLE recorrido_diario (id_recorrido_dia INT AUTO_INCREMENT PRIMARY KEY, id_recorrido INT NOT NULL,
  fecha DATE NOT NULL, id_vehiculo INT, id_chofer INT, id_coordinador INT);
CREATE TABLE actividad (id_actividad INT AUTO_INCREMENT PRIMARY KEY, id_grupo INT NOT NULL,
  id_personal INT NOT NULL, fecha DATE NOT NULL, descripcion TEXT, observaciones TEXT);
CREATE TABLE asistencia_grupo (id_asistencia INT AUTO_INCREMENT PRIMARY KEY, id_grupo INT, fecha DATE, estado VARCHAR(20));
CREATE TABLE asistencia_personal (id_asistencia INT AUTO_INCREMENT PRIMARY KEY, fecha DATE, estado VARCHAR(20));
CREATE TABLE alerta_asistencia (id_alerta INT AUTO_INCREMENT PRIMARY KEY, id_asistencia INT, estado VARCHAR(20));
CREATE TABLE transporte_diario (id_transporte INT AUTO_INCREMENT PRIMARY KEY, id_recorrido_dia INT, fecha DATE);
CREATE TABLE evento_transporte (id_evento INT AUTO_INCREMENT PRIMARY KEY, fecha_hora DATETIME);
CREATE TABLE solicitud_familiar (id_solicitud INT AUTO_INCREMENT PRIMARY KEY, estado VARCHAR(20));
CREATE TABLE reemplazo (id_reemplazo INT AUTO_INCREMENT PRIMARY KEY, fecha DATE);
CREATE TABLE vehiculo (id_vehiculo INT AUTO_INCREMENT PRIMARY KEY, estado VARCHAR(20));
CREATE TABLE parada (id_parada INT AUTO_INCREMENT PRIMARY KEY);
INSERT INTO rol (nombre) VALUES ('ADMINISTRATIVO'), ('COORDINADOR'), ('PROFESOR');
