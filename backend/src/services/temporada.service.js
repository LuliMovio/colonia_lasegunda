import db from '../../db.js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const UPLOADS_ROOT = path.resolve(__dirname, '../../uploads');

const GRUPOS_ETARIOS = [
  { nombre: '4 y 5', edad_minima: 4, edad_maxima: 5 },
  { nombre: '6 y 7', edad_minima: 6, edad_maxima: 7 },
  { nombre: '8 y 9', edad_minima: 8, edad_maxima: 9 },
  { nombre: '10, 11 y 12', edad_minima: 10, edad_maxima: 12 },
  { nombre: 'EX COLONO (13 a 17)', edad_minima: 13, edad_maxima: 17 },
];

function error(mensaje, status = 400) {
  const err = new Error(mensaje);
  err.status = status;
  return err;
}

function fechaISO(valor) {
  if (valor == null) return null;
  if (valor instanceof Date) return valor.toISOString().slice(0, 10);
  return String(valor).slice(0, 10);
}

function validarRango(fechaInicio, fechaFin) {
  const inicio = fechaISO(fechaInicio);
  const fin = fechaISO(fechaFin);

  if (!inicio || !fin) {
    throw error('Las fechas de inicio y fin son obligatorias.');
  }
  if (!/^\d{4}-\d{2}-\d{2}$/.test(inicio) || !/^\d{4}-\d{2}-\d{2}$/.test(fin)) {
    throw error('Formato de fecha inválido. Use AAAA-MM-DD.');
  }
  if (inicio > fin) {
    throw error('La fecha de inicio no puede ser posterior a la fecha de fin.');
  }

  return { inicio, fin };
}

function calcularEdad(fechaNacimiento, fechaReferencia) {
  const nacimiento = new Date(fechaNacimiento);
  const referencia = new Date(fechaReferencia);
  let edad = referencia.getUTCFullYear() - nacimiento.getUTCFullYear();
  const diferenciaMeses = referencia.getUTCMonth() - nacimiento.getUTCMonth();

  if (
    diferenciaMeses < 0 ||
    (diferenciaMeses === 0 && referencia.getUTCDate() < nacimiento.getUTCDate())
  ) {
    edad -= 1;
  }

  return edad;
}

async function conTransaccion(callback) {
  const conexion = await db.getConnection();
  try {
    await conexion.beginTransaction();
    const resultado = await callback(conexion);
    await conexion.commit();
    return resultado;
  } catch (err) {
    await conexion.rollback();
    throw err;
  } finally {
    conexion.release();
  }
}

async function asegurarGrupoDeTemporada(idTemporada, idGrupo) {
  const [grupos] = await db.query(
    `SELECT id_grupo, nombre, edad_minima, edad_maxima
       FROM grupo
      WHERE id_grupo = ? AND id_temporada = ?
      LIMIT 1`,
    [idGrupo, idTemporada]
  );
  if (grupos.length === 0) throw error('Grupo no encontrado en la temporada.', 404);
  return grupos[0];
}

async function asegurarTemporada(idTemporada) {
  const [temporadas] = await db.query(
    'SELECT id_temporada, nombre, fecha_inicio, fecha_fin FROM temporada WHERE id_temporada = ? LIMIT 1',
    [idTemporada]
  );
  if (temporadas.length === 0) throw error('Temporada no encontrada.', 404);
  return temporadas[0];
}

export async function listar() {
  const [filas] = await db.query(
    `SELECT t.id_temporada AS id,
            t.nombre,
            t.fecha_inicio,
            t.fecha_fin,
            (SELECT COUNT(*) FROM grupo g WHERE g.id_temporada = t.id_temporada) AS grupos,
            (SELECT COUNT(*)
               FROM asignacion_grupo ag
               JOIN grupo g ON g.id_grupo = ag.id_grupo
              WHERE g.id_temporada = t.id_temporada) AS colonos,
            (SELECT COUNT(DISTINCT ad.id_personal)
               FROM asignacion_docente ad
               JOIN grupo g ON g.id_grupo = ad.id_grupo
              WHERE g.id_temporada = t.id_temporada) AS docentes,
            (SELECT COUNT(DISTINCT tc.id_personal)
               FROM temporada_coordinador tc
              WHERE tc.id_temporada = t.id_temporada) AS coordinadores,
            (SELECT COUNT(DISTINCT rd.id_recorrido)
               FROM recorrido_diario rd
              WHERE rd.fecha BETWEEN t.fecha_inicio AND t.fecha_fin) AS recorridos
       FROM temporada t
      ORDER BY t.fecha_inicio DESC, t.id_temporada DESC`
  );

  return filas.map((fila) => ({
    id: fila.id,
    nombre: fila.nombre,
    fechaInicio: fechaISO(fila.fecha_inicio),
    fechaFin: fechaISO(fila.fecha_fin),
    grupos: Number(fila.grupos) || 0,
    colonos: Number(fila.colonos) || 0,
    docentes: Number(fila.docentes) || 0,
    coordinadores: Number(fila.coordinadores) || 0,
    recorridos: Number(fila.recorridos) || 0,
  }));
}

export async function obtener(id) {
  const [temporadas] = await db.query(
    `SELECT id_temporada, nombre, fecha_inicio, fecha_fin
       FROM temporada WHERE id_temporada = ? LIMIT 1`,
    [id]
  );
  if (temporadas.length === 0) return null;

  const temporada = temporadas[0];
  const inicio = fechaISO(temporada.fecha_inicio);
  const fin = fechaISO(temporada.fecha_fin);

  const [gruposFilas] = await db.query(
    `SELECT g.id_grupo AS id,
            g.nombre,
            g.edad_minima,
            g.edad_maxima
       FROM grupo g
      WHERE g.id_temporada = ?
      ORDER BY g.edad_minima ASC, g.id_grupo ASC`,
    [id]
  );

  const idsGrupos = gruposFilas.map((g) => g.id);

  const [colonosFilas] = idsGrupos.length
    ? await db.query(
        `SELECT ag.id_asignacion AS id,
                ag.id_grupo AS grupoId,
                c.dni,
                c.nombre,
                c.apellido,
                c.fecha_nacimiento,
                ag.desde,
                ag.hasta
           FROM asignacion_grupo ag
           JOIN colono c ON c.dni = ag.dni_colono
          WHERE ag.id_grupo IN (?)
          ORDER BY c.apellido ASC, c.nombre ASC`,
        [idsGrupos]
      )
    : [[]];

  const [docentesFilas] = idsGrupos.length
    ? await db.query(
        `SELECT ad.id_asignacion AS id,
                ad.id_grupo AS grupoId,
                p.id_personal AS idPersonal,
                p.dni,
                p.nombre,
                p.apellido,
                ad.desde,
                ad.hasta
           FROM asignacion_docente ad
           JOIN personal p ON p.id_personal = ad.id_personal
          WHERE ad.id_grupo IN (?)
          ORDER BY p.apellido ASC, p.nombre ASC`,
        [idsGrupos]
      )
    : [[]];

  const [actividadesFilas] = idsGrupos.length
    ? await db.query(
        `SELECT a.id_actividad AS id,
                a.id_grupo AS grupoId,
                a.fecha,
                a.descripcion,
                a.observaciones,
                p.id_personal AS idPersonal,
                p.nombre AS nombrePersonal,
                p.apellido AS apellidoPersonal
           FROM actividad a
           LEFT JOIN personal p ON p.id_personal = a.id_personal
          WHERE a.id_grupo IN (?)
          ORDER BY a.fecha DESC, a.id_actividad DESC`,
        [idsGrupos]
      )
    : [[]];

  let mediaFilas = [];
  if (idsGrupos.length) {
    try {
      const [rows] = await db.query(
        `SELECT m.id_media AS id,
                m.id_grupo AS grupoId,
                m.tipo,
                m.url,
                m.titulo,
                m.fecha_subida
           FROM grupo_media m
          WHERE m.id_grupo IN (?)
          ORDER BY m.fecha_subida DESC, m.id_media DESC`,
        [idsGrupos]
      );
      mediaFilas = rows;
    } catch (_e) {
      // tabla opcional si aún no fue creada
      mediaFilas = [];
    }
  }

  const [recorridosFilas] = await db.query(
    `SELECT r.id_recorrido AS id,
            r.numero,
            r.descripcion,
            r.estado,
            z.nombre AS zona,
            COUNT(DISTINCT rd.id_recorrido_dia) AS dias,
            COUNT(DISTINCT rd.id_vehiculo) AS vehiculos,
            COUNT(DISTINCT rd.id_chofer) AS choferes,
            COUNT(DISTINCT rd.id_coordinador) AS coordinadores,
            COUNT(td.id_transporte) AS pasajeros
       FROM recorrido r
       INNER JOIN recorrido_diario rd
               ON rd.id_recorrido = r.id_recorrido
              AND rd.fecha BETWEEN ? AND ?
       LEFT JOIN zona z ON z.id_zona = r.id_zona
       LEFT JOIN transporte_diario td ON td.id_recorrido_dia = rd.id_recorrido_dia
      GROUP BY r.id_recorrido, r.numero, r.descripcion, r.estado, z.nombre
      ORDER BY r.numero ASC, r.id_recorrido ASC`,
    [inicio, fin]
  );

  const [profesores] = await db.query(
    `SELECT p.id_personal AS id,
            p.dni,
            p.nombre,
            p.apellido,
            p.estado
       FROM personal p
       JOIN personal_rol pr ON pr.id_personal = p.id_personal
       JOIN rol r ON r.id_rol = pr.id_rol
      WHERE r.nombre = 'PROFESOR'
      ORDER BY p.apellido ASC, p.nombre ASC`
  );

  const [coordinadoresDisponibles] = await db.query(
    `SELECT p.id_personal AS id,
            p.dni,
            p.nombre,
            p.apellido,
            p.estado
       FROM personal p
       JOIN personal_rol pr ON pr.id_personal = p.id_personal
       JOIN rol r ON r.id_rol = pr.id_rol
      WHERE r.nombre = 'COORDINADOR'
      ORDER BY p.apellido ASC, p.nombre ASC`
  );

  let coordinadoresAsignados = [];
  try {
    const [rows] = await db.query(
      `SELECT tc.id_asignacion AS id,
              p.id_personal AS idPersonal,
              p.dni,
              p.nombre,
              p.apellido,
              tc.desde,
              tc.hasta
         FROM temporada_coordinador tc
         JOIN personal p ON p.id_personal = tc.id_personal
        WHERE tc.id_temporada = ?
        ORDER BY p.apellido ASC, p.nombre ASC`,
      [id]
    );
    coordinadoresAsignados = rows;
  } catch (_e) {
    coordinadoresAsignados = [];
  }

  const [colonosDisponibles] = await db.query(
    `SELECT c.dni,
            c.nombre,
            c.apellido,
            c.fecha_nacimiento
       FROM colono c
      ORDER BY c.apellido ASC, c.nombre ASC`
  );

  const grupos = gruposFilas.map((fila) => ({
    id: fila.id,
    nombre: fila.nombre,
    edadMinima: fila.edad_minima == null ? null : Number(fila.edad_minima),
    edadMaxima: fila.edad_maxima == null ? null : Number(fila.edad_maxima),
    colonos: [],
    docentes: [],
    actividades: [],
    media: [],
  }));

  const porId = new Map(grupos.map((g) => [g.id, g]));

  for (const fila of colonosFilas) {
    const grupo = porId.get(fila.grupoId);
    if (!grupo) continue;
    grupo.colonos.push({
      asignacionId: fila.id,
      dni: String(fila.dni),
      nombre: fila.nombre,
      apellido: fila.apellido,
      fechaNacimiento: fechaISO(fila.fecha_nacimiento),
      edad: calcularEdad(fila.fecha_nacimiento, inicio),
      desde: fechaISO(fila.desde),
      hasta: fechaISO(fila.hasta),
    });
  }

  for (const fila of docentesFilas) {
    const grupo = porId.get(fila.grupoId);
    if (!grupo) continue;
    grupo.docentes.push({
      asignacionId: fila.id,
      idPersonal: fila.idPersonal,
      dni: String(fila.dni),
      nombre: fila.nombre,
      apellido: fila.apellido,
      desde: fechaISO(fila.desde),
      hasta: fechaISO(fila.hasta),
    });
  }

  for (const fila of actividadesFilas) {
    const grupo = porId.get(fila.grupoId);
    if (!grupo) continue;
    grupo.actividades.push({
      id: fila.id,
      fecha: fechaISO(fila.fecha),
      descripcion: fila.descripcion || '',
      observaciones: fila.observaciones || '',
      idPersonal: fila.idPersonal,
      profesor:
        fila.nombrePersonal && fila.apellidoPersonal
          ? `${fila.apellidoPersonal}, ${fila.nombrePersonal}`
          : '',
    });
  }

  for (const fila of mediaFilas) {
    const grupo = porId.get(fila.grupoId);
    if (!grupo) continue;
    grupo.media.push({
      id: fila.id,
      tipo: fila.tipo,
      url: fila.url,
      titulo: fila.titulo || '',
      fechaSubida: fila.fecha_subida,
    });
  }

  return {
    id: temporada.id_temporada,
    nombre: temporada.nombre,
    fechaInicio: inicio,
    fechaFin: fin,
    grupos,
    totalColonos: grupos.reduce((total, grupo) => total + grupo.colonos.length, 0),
    totalDocentes: grupos.reduce((total, grupo) => total + grupo.docentes.length, 0),
    coordinadoresAsignados: coordinadoresAsignados.map((c) => ({
      asignacionId: c.id,
      idPersonal: c.idPersonal,
      dni: String(c.dni),
      nombre: c.nombre,
      apellido: c.apellido,
      nombreCompleto: `${c.apellido}, ${c.nombre}`,
      desde: fechaISO(c.desde),
      hasta: fechaISO(c.hasta),
    })),
    totalCoordinadores: coordinadoresAsignados.length,
    recorridos: recorridosFilas.map((fila) => ({
      id: fila.id,
      numero: fila.numero == null ? null : Number(fila.numero),
      descripcion: fila.descripcion || '',
      estado: fila.estado || '',
      zona: fila.zona || '',
      dias: Number(fila.dias) || 0,
      vehiculos: Number(fila.vehiculos) || 0,
      choferes: Number(fila.choferes) || 0,
      coordinadores: Number(fila.coordinadores) || 0,
      pasajeros: Number(fila.pasajeros) || 0,
    })),
    profesores: profesores.map((p) => ({
      id: p.id,
      dni: String(p.dni),
      nombre: p.nombre,
      apellido: p.apellido,
      estado: p.estado || '',
      nombreCompleto: `${p.apellido}, ${p.nombre}`,
    })),
    coordinadoresDisponibles: coordinadoresDisponibles.map((p) => ({
      id: p.id,
      dni: String(p.dni),
      nombre: p.nombre,
      apellido: p.apellido,
      estado: p.estado || '',
      nombreCompleto: `${p.apellido}, ${p.nombre}`,
    })),
    colonosDisponibles: colonosDisponibles.map((c) => ({
      dni: String(c.dni),
      nombre: c.nombre,
      apellido: c.apellido,
      fechaNacimiento: fechaISO(c.fecha_nacimiento),
      edad: calcularEdad(c.fecha_nacimiento, inicio),
      nombreCompleto: `${c.apellido}, ${c.nombre}`,
    })),
  };
}

export async function crear(data) {
  const nombre = String(data?.nombre || '').trim();
  if (!nombre) throw error('El nombre de la temporada es obligatorio.');

  const { inicio, fin } = validarRango(
    data.fechaInicio ?? data.fecha_inicio,
    data.fechaFin ?? data.fecha_fin
  );

  const id = await conTransaccion(async (conexion) => {
    const [resultado] = await conexion.query(
      'INSERT INTO temporada (nombre, fecha_inicio, fecha_fin) VALUES (?, ?, ?)',
      [nombre, inicio, fin]
    );
    const idTemporada = resultado.insertId;

    for (const grupo of GRUPOS_ETARIOS) {
      await conexion.query(
        `INSERT INTO grupo (id_temporada, nombre, edad_minima, edad_maxima)
         VALUES (?, ?, ?, ?)`,
        [idTemporada, grupo.nombre, grupo.edad_minima, grupo.edad_maxima]
      );
    }

    return idTemporada;
  });

  return obtener(id);
}

export async function actualizar(id, data) {
  const actual = await obtener(id);
  if (!actual) throw error('Temporada no encontrada.', 404);

  const nombre =
    data.nombre !== undefined ? String(data.nombre).trim() : actual.nombre;
  if (!nombre) throw error('El nombre de la temporada es obligatorio.');

  const { inicio, fin } = validarRango(
    data.fechaInicio ?? data.fecha_inicio ?? actual.fechaInicio,
    data.fechaFin ?? data.fecha_fin ?? actual.fechaFin
  );

  await db.query(
    `UPDATE temporada
        SET nombre = ?, fecha_inicio = ?, fecha_fin = ?
      WHERE id_temporada = ?`,
    [nombre, inicio, fin, id]
  );

  return obtener(id);
}

export async function eliminar(id) {
  const eliminados = await conTransaccion(async (conexion) => {
    const grupos = `SELECT id_grupo FROM grupo WHERE id_temporada = ?`;

    await conexion.query(
      `DELETE FROM alerta_asistencia
        WHERE id_asistencia IN (
          SELECT id_asistencia FROM asistencia_grupo
           WHERE id_grupo IN (${grupos})
        )`,
      [id]
    );
    try {
      await conexion.query(`DELETE FROM grupo_media WHERE id_grupo IN (${grupos})`, [id]);
    } catch (_e) {
      // noop
    }
    try {
      await conexion.query('DELETE FROM temporada_coordinador WHERE id_temporada = ?', [id]);
    } catch (_e) {
      // noop
    }
    await conexion.query(`DELETE FROM asignacion_grupo WHERE id_grupo IN (${grupos})`, [id]);
    await conexion.query(`DELETE FROM asignacion_docente WHERE id_grupo IN (${grupos})`, [id]);
    await conexion.query(`DELETE FROM actividad WHERE id_grupo IN (${grupos})`, [id]);
    await conexion.query(`DELETE FROM asistencia_grupo WHERE id_grupo IN (${grupos})`, [id]);
    await conexion.query('DELETE FROM grupo WHERE id_temporada = ?', [id]);

    const [resultado] = await conexion.query(
      'DELETE FROM temporada WHERE id_temporada = ?',
      [id]
    );
    return resultado.affectedRows;
  });
  return eliminados > 0;
}

export async function actualizarGrupo(idTemporada, idGrupo, data) {
  const actual = await asegurarGrupoDeTemporada(idTemporada, idGrupo);

  const nombre =
    data.nombre !== undefined ? String(data.nombre).trim() : actual.nombre;
  if (!nombre) throw error('El nombre del grupo es obligatorio.');

  const minima =
    data.edadMinima ?? data.edad_minima ?? actual.edad_minima;
  const maxima =
    data.edadMaxima ?? data.edad_maxima ?? actual.edad_maxima;

  if (minima == null || maxima == null) {
    throw error('Las edades mínima y máxima son obligatorias.');
  }
  const min = Number(minima);
  const max = Number(maxima);
  if (!Number.isInteger(min) || !Number.isInteger(max) || min < 0 || max < min || max > 120) {
    throw error('Rango etario inválido.');
  }

  await db.query(
    `UPDATE grupo
        SET nombre = ?, edad_minima = ?, edad_maxima = ?
      WHERE id_grupo = ? AND id_temporada = ?`,
    [nombre, min, max, idGrupo, idTemporada]
  );

  return obtener(idTemporada);
}

export async function asignarColonos(idTemporada) {
  const resultado = await conTransaccion(async (conexion) => {
    const [temporadas] = await conexion.query(
      'SELECT fecha_inicio FROM temporada WHERE id_temporada = ? LIMIT 1',
      [idTemporada]
    );
    if (temporadas.length === 0) throw error('Temporada no encontrada.', 404);

    const inicio = fechaISO(temporadas[0].fecha_inicio);

    const [grupos] = await conexion.query(
      `SELECT id_grupo, edad_minima, edad_maxima
         FROM grupo
        WHERE id_temporada = ?
        ORDER BY edad_minima ASC, id_grupo ASC`,
      [idTemporada]
    );
    if (grupos.length === 0) {
      throw error('La temporada no tiene grupos etarios.', 400);
    }

    const [colonos] = await conexion.query(
      `SELECT dni, fecha_nacimiento FROM colono ORDER BY apellido ASC, nombre ASC`
    );

    await conexion.query(
      `DELETE FROM asignacion_grupo
        WHERE id_grupo IN (SELECT id_grupo FROM grupo WHERE id_temporada = ?)`,
      [idTemporada]
    );

    let asignados = 0;
    let sinGrupo = 0;

    for (const colono of colonos) {
      const edad = calcularEdad(colono.fecha_nacimiento, inicio);
      const grupo = grupos.find(
        (g) => edad >= Number(g.edad_minima) && edad <= Number(g.edad_maxima)
      );

      if (!grupo) {
        sinGrupo += 1;
        continue;
      }

      await conexion.query(
        `INSERT INTO asignacion_grupo (dni_colono, id_grupo, desde, hasta)
         VALUES (?, ?, ?, NULL)`,
        [colono.dni, grupo.id_grupo, inicio]
      );
      asignados += 1;
    }

    return { asignados, sinGrupo };
  });

  return {
    ...resultado,
    temporada: await obtener(idTemporada),
  };
}

export async function asignarColonoManual(idTemporada, idGrupo, data) {
  const temporada = await asegurarTemporada(idTemporada);
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);

  const dni = String(data?.dni || '').trim();
  if (!dni) throw error('Seleccioná un colono.');

  const [colonos] = await db.query('SELECT dni FROM colono WHERE dni = ? LIMIT 1', [dni]);
  if (colonos.length === 0) throw error('Colono no encontrado.', 404);

  await conTransaccion(async (conexion) => {
    await conexion.query(
      `DELETE ag FROM asignacion_grupo ag
        JOIN grupo g ON g.id_grupo = ag.id_grupo
       WHERE g.id_temporada = ? AND ag.dni_colono = ?`,
      [idTemporada, dni]
    );
    await conexion.query(
      `INSERT INTO asignacion_grupo (dni_colono, id_grupo, desde, hasta)
       VALUES (?, ?, ?, NULL)`,
      [dni, idGrupo, fechaISO(temporada.fecha_inicio)]
    );
  });

  return obtener(idTemporada);
}

export async function quitarColono(idTemporada, idGrupo, dni) {
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);
  await db.query(
    'DELETE FROM asignacion_grupo WHERE id_grupo = ? AND dni_colono = ?',
    [idGrupo, String(dni)]
  );
  return obtener(idTemporada);
}

export async function asignarDocente(idTemporada, idGrupo, data) {
  const temporada = await asegurarTemporada(idTemporada);
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);

  const idPersonal = Number(data?.idPersonal ?? data?.id_personal);
  if (!Number.isInteger(idPersonal) || idPersonal <= 0) {
    throw error('Seleccioná un profesor.');
  }

  const [profe] = await db.query(
    `SELECT p.id_personal
       FROM personal p
       JOIN personal_rol pr ON pr.id_personal = p.id_personal
       JOIN rol r ON r.id_rol = pr.id_rol
      WHERE p.id_personal = ? AND r.nombre = 'PROFESOR'
      LIMIT 1`,
    [idPersonal]
  );
  if (profe.length === 0) throw error('Profesor no encontrado.', 404);

  const [existe] = await db.query(
    `SELECT id_asignacion FROM asignacion_docente
      WHERE id_grupo = ? AND id_personal = ? AND hasta IS NULL
      LIMIT 1`,
    [idGrupo, idPersonal]
  );
  if (existe.length > 0) {
    throw error('Ese profesor ya está asignado al grupo.');
  }

  await db.query(
    `INSERT INTO asignacion_docente (id_grupo, id_personal, desde, hasta)
     VALUES (?, ?, ?, NULL)`,
    [idGrupo, idPersonal, fechaISO(temporada.fecha_inicio)]
  );

  return obtener(idTemporada);
}

export async function quitarDocente(idTemporada, idGrupo, idAsignacion) {
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);
  await db.query(
    'DELETE FROM asignacion_docente WHERE id_asignacion = ? AND id_grupo = ?',
    [idAsignacion, idGrupo]
  );
  return obtener(idTemporada);
}

export async function crearActividad(idTemporada, idGrupo, data) {
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);

  const descripcion = String(data?.descripcion || '').trim();
  const fecha = fechaISO(data?.fecha);
  const observaciones = data?.observaciones != null ? String(data.observaciones).trim() : null;
  const idPersonal = Number(data?.idPersonal ?? data?.id_personal);

  if (!descripcion) throw error('La descripción de la actividad es obligatoria.');
  if (!fecha || !/^\d{4}-\d{2}-\d{2}$/.test(fecha)) {
    throw error('La fecha de la actividad es obligatoria.');
  }
  if (!Number.isInteger(idPersonal) || idPersonal <= 0) {
    throw error('Seleccioná el profesor responsable de la actividad.');
  }

  const [profe] = await db.query(
    `SELECT p.id_personal
       FROM personal p
       JOIN personal_rol pr ON pr.id_personal = p.id_personal
       JOIN rol r ON r.id_rol = pr.id_rol
      WHERE p.id_personal = ? AND r.nombre = 'PROFESOR'
      LIMIT 1`,
    [idPersonal]
  );
  if (profe.length === 0) throw error('Profesor no encontrado.', 404);

  await db.query(
    `INSERT INTO actividad (id_grupo, id_personal, fecha, descripcion, observaciones)
     VALUES (?, ?, ?, ?, ?)`,
    [idGrupo, idPersonal, fecha, descripcion, observaciones || null]
  );

  return obtener(idTemporada);
}

export async function eliminarActividad(idTemporada, idGrupo, idActividad) {
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);
  await db.query(
    'DELETE FROM actividad WHERE id_actividad = ? AND id_grupo = ?',
    [idActividad, idGrupo]
  );
  return obtener(idTemporada);
}

function borrarArchivoLocal(url) {
  if (!url || typeof url !== 'string') return;
  // solo borra archivos servidos desde /uploads
  const limpio = url.replace(/^https?:\/\/[^/]+/i, '');
  if (!limpio.startsWith('/uploads/')) return;
  const relativo = limpio.replace(/^\/uploads\//, '');
  const absoluto = path.resolve(UPLOADS_ROOT, relativo);
  if (!absoluto.startsWith(UPLOADS_ROOT)) return;
  try {
    if (fs.existsSync(absoluto)) fs.unlinkSync(absoluto);
  } catch (_e) {
    // no bloquear por fallo de disco
  }
}

export async function crearMedia(idTemporada, idGrupo, data) {
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);

  const tipo = String(data?.tipo || '').trim().toLowerCase();
  const url = String(data?.url || '').trim();
  const titulo = data?.titulo != null ? String(data.titulo).trim() : null;

  if (tipo !== 'foto' && tipo !== 'video') {
    throw error('El tipo debe ser foto o video.');
  }
  if (!url) throw error('El archivo es obligatorio.');
  if (url.length > 500) throw error('La ruta del archivo es demasiado larga.');

  await db.query(
    `INSERT INTO grupo_media (id_grupo, tipo, url, titulo)
     VALUES (?, ?, ?, ?)`,
    [idGrupo, tipo, url, titulo || null]
  );

  return obtener(idTemporada);
}

export async function eliminarMedia(idTemporada, idGrupo, idMedia) {
  await asegurarGrupoDeTemporada(idTemporada, idGrupo);
  const [rows] = await db.query(
    'SELECT url FROM grupo_media WHERE id_media = ? AND id_grupo = ? LIMIT 1',
    [idMedia, idGrupo]
  );
  await db.query('DELETE FROM grupo_media WHERE id_media = ? AND id_grupo = ?', [idMedia, idGrupo]);
  if (rows.length > 0) borrarArchivoLocal(rows[0].url);
  return obtener(idTemporada);
}

export async function asignarCoordinador(idTemporada, data) {
  const temporada = await asegurarTemporada(idTemporada);
  const idPersonal = Number(data?.idPersonal ?? data?.id_personal);
  if (!Number.isInteger(idPersonal) || idPersonal <= 0) {
    throw error('Seleccioná un coordinador.');
  }

  const [coord] = await db.query(
    `SELECT p.id_personal
       FROM personal p
       JOIN personal_rol pr ON pr.id_personal = p.id_personal
       JOIN rol r ON r.id_rol = pr.id_rol
      WHERE p.id_personal = ? AND r.nombre = 'COORDINADOR'
      LIMIT 1`,
    [idPersonal]
  );
  if (coord.length === 0) throw error('Coordinador no encontrado.', 404);

  const [existe] = await db.query(
    `SELECT id_asignacion FROM temporada_coordinador
      WHERE id_temporada = ? AND id_personal = ? AND hasta IS NULL
      LIMIT 1`,
    [idTemporada, idPersonal]
  );
  if (existe.length > 0) throw error('Ese coordinador ya está asignado a la temporada.');

  await db.query(
    `INSERT INTO temporada_coordinador (id_temporada, id_personal, desde, hasta)
     VALUES (?, ?, ?, NULL)`,
    [idTemporada, idPersonal, fechaISO(temporada.fecha_inicio)]
  );

  return obtener(idTemporada);
}

export async function quitarCoordinador(idTemporada, idAsignacion) {
  await asegurarTemporada(idTemporada);
  await db.query(
    'DELETE FROM temporada_coordinador WHERE id_asignacion = ? AND id_temporada = ?',
    [idAsignacion, idTemporada]
  );
  return obtener(idTemporada);
}
