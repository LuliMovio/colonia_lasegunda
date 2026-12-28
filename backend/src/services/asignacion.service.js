// Única definición de "qué tiene a cargo cada persona". La usan las pantallas
// de docentes y coordinadores, las incidencias y los archivos subidos.
import db from '../../db.js';
import { errorHttp } from '../utils/errores.js';

export async function gruposDe(idPersonal) {
  const [filas] = await db.query(
    `SELECT DISTINCT g.id_grupo AS id, g.nombre, t.nombre AS temporada,
            DATE_FORMAT(t.fecha_inicio, '%Y-%m-%d') AS inicioTemporada
       FROM asignacion_docente ad
       JOIN grupo g ON g.id_grupo = ad.id_grupo
       JOIN temporada t ON t.id_temporada = g.id_temporada
      WHERE ad.id_personal = ?
        AND (ad.hasta IS NULL OR ad.hasta >= CURDATE())
        AND t.fecha_fin >= CURDATE()
      ORDER BY inicioTemporada, g.nombre`,
    [idPersonal]
  );
  return filas;
}

export async function recorridosDe(idPersonal) {
  const [filas] = await db.query(
    `SELECT rd.id_recorrido_dia AS id, r.id_recorrido AS idRecorrido, r.numero, r.descripcion,
            r.estado, z.nombre AS zona, DATE_FORMAT(rd.fecha, '%Y-%m-%d') AS fecha
       FROM recorrido_diario rd
       JOIN recorrido r ON r.id_recorrido = rd.id_recorrido
       LEFT JOIN zona z ON z.id_zona = r.id_zona
      WHERE rd.id_coordinador = ? AND rd.fecha >= CURDATE()
      ORDER BY rd.fecha, r.numero
      LIMIT 60`,
    [idPersonal]
  );
  return filas;
}

const COLONO_EN_GRUPO = `
  FROM asignacion_grupo ag
  JOIN colono c ON c.dni = ag.dni_colono
  JOIN grupo g ON g.id_grupo = ag.id_grupo
  JOIN temporada t ON t.id_temporada = g.id_temporada
 WHERE (ag.hasta IS NULL OR ag.hasta >= CURDATE())`;

export async function colonosDeGrupo(idGrupo) {
  const [filas] = await db.query(
    `SELECT DISTINCT c.dni, c.nombre, c.apellido,
            TIMESTAMPDIFF(YEAR, c.fecha_nacimiento, CURDATE()) AS edad,
            (c.datos_interes IS NOT NULL AND TRIM(c.datos_interes) <> '') AS tieneDatosInteres
       ${COLONO_EN_GRUPO} AND ag.id_grupo = ?
      ORDER BY c.apellido, c.nombre`,
    [idGrupo]
  );
  return filas.map((f) => ({
    ...f,
    dni: String(f.dni),
    tieneDatosInteres: Boolean(f.tieneDatosInteres),
  }));
}

export async function exigirGrupo(usuario, idGrupo) {
  const grupo = (await gruposDe(usuario.idPersonal)).find((g) => g.id === Number(idGrupo));
  if (!grupo) throw errorHttp('Ese grupo no está a tu cargo.', 403);
  return grupo;
}

export async function fichaDocente(usuario, dni) {
  const grupos = await gruposDe(usuario.idPersonal);
  const sinAcceso = errorHttp('Ese colono no está en un grupo a tu cargo.', 403);
  if (!grupos.length) throw sinAcceso;

  const [filas] = await db.query(
    `SELECT c.dni, c.nombre, c.apellido, c.datos_interes AS datosInteres,
            DATE_FORMAT(c.fecha_nacimiento, '%Y-%m-%d') AS fechaNacimiento,
            g.id_grupo AS idGrupo, g.nombre AS grupo
       ${COLONO_EN_GRUPO} AND c.dni = ? AND ag.id_grupo IN (?)
      LIMIT 1`,
    [dni, grupos.map((g) => g.id)]
  );
  if (!filas.length) throw sinAcceso;

  const [contactos] = await db.query(
    `SELECT r.telefono, r.email
       FROM colono_responsable cr
       JOIN responsable r ON r.id_responsable = cr.id_responsable
      WHERE cr.dni_colono = ?`,
    [dni]
  );
  return { ...filas[0], dni: String(filas[0].dni), contactos };
}
