-- Personas y datos ficticios. Contraseña de todas las cuentas: prueba123
INSERT INTO personal (id_personal, dni, nombre, apellido) VALUES
 (11,90000011,'Ana','Ríos'),(12,90000012,'Bruno','Paz'),(13,90000013,'Carla','Sosa');
INSERT INTO personal_rol SELECT 11, id_rol FROM rol WHERE nombre='PROFESOR';
INSERT INTO personal_rol SELECT 12, id_rol FROM rol WHERE nombre='PROFESOR';
INSERT INTO personal_rol SELECT 13, id_rol FROM rol WHERE nombre='COORDINADOR';
INSERT INTO colono VALUES
 (80000001,'Mateo','Ficticio','2020-03-10','Calle Falsa 1','Alergia al maní'),
 (80000002,'Lola','Inventada','2020-07-22','Calle Falsa 2',NULL),
 (80000003,'Tomás','Ejemplo','2017-01-15','Calle Falsa 3','Usa anteojos');
INSERT INTO responsable VALUES (1,'familia1@ejemplo.test','000-0001');
INSERT INTO colono_responsable VALUES (80000001,1);
INSERT INTO usuario (id_usuario,email,password_hash,rol_app,id_personal,dni_colono) VALUES
 (101,'ana@ejemplo.test','__HASH__','profesor',11,NULL),
 (102,'bruno@ejemplo.test','__HASH__','profesor',12,NULL),
 (103,'carla@ejemplo.test','__HASH__','coordinador',13,NULL),
 (104,'mateo@ejemplo.test','__HASH__','colono',NULL,80000001);
INSERT INTO temporada VALUES (1,'Temporada de prueba',CURDATE() - INTERVAL 5 DAY,CURDATE() + INTERVAL 40 DAY);
INSERT INTO grupo VALUES (1,1,'6 y 7',6,7),(2,1,'8 y 9',8,9);
INSERT INTO asignacion_docente (id_grupo,id_personal,desde) VALUES (1,11,CURDATE()),(2,12,CURDATE());
INSERT INTO asignacion_grupo (dni_colono,id_grupo,desde) VALUES
 (80000001,1,CURDATE()),(80000002,1,CURDATE()),(80000003,2,CURDATE());
INSERT INTO zona VALUES (1,'Zona Norte');
INSERT INTO recorrido VALUES (1,1,'Norte por avenida','ACTIVO',1),(2,2,'Sur','ACTIVO',NULL);
INSERT INTO recorrido_diario (id_recorrido,fecha,id_coordinador) VALUES (1,CURDATE(),13),(2,CURDATE(),NULL);
