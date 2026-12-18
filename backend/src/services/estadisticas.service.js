import db from '../../db.js';

async function contar(sql, params = []) {
  const [rows] = await db.query(sql, params);
  const fila = rows[0] || {};
  return Number(Object.values(fila)[0] || 0);
}

function formatoFecha(valor) {
  if (!valor) return null;
  if (valor instanceof Date) return valor.toISOString().slice(0, 10);
  return String(valor).slice(0, 10);
}

async function temporadaActual() {
  const [rows] = await db.query(
    `SELECT id_temporada, nombre, fecha_inicio, fecha_fin
     FROM temporada
     WHERE CURDATE() BETWEEN fecha_inicio AND fecha_fin
     ORDER BY fecha_inicio DESC
     LIMIT 1`
  );

  if (rows.length > 0) return rows[0];

  const [ultimas] = await db.query(
    `SELECT id_temporada, nombre, fecha_inicio, fecha_fin
     FROM temporada
     ORDER BY fecha_inicio DESC
     LIMIT 1`
  );
  return ultimas[0] || null;
}

export async function obtenerEstadisticas() {
  const temporada = await temporadaActual();
  const idTemporada = temporada?.id_temporada ?? null;

  const [
    colonos,
    responsables,
    personalActivo,
    grupos,
    recorridosActivos,
    vehiculosActivos,
    paradas,
    zonas,
    personalPorRol,
    asistenciaFilas,
    asistenciaPersonalFilas,
    recorridosHoy,
    pasajerosHoy,
    eventosHoy,
    alertasPendientes,
    solicitudesPendientes,
    reemplazosHoy,
    actividadesHoy,
  ] = await Promise.all([
    contar('SELECT COUNT(*) AS total FROM colono'),
    contar('SELECT COUNT(*) AS total FROM responsable'),
    contar("SELECT COUNT(*) AS total FROM personal WHERE estado = 'ACTIVO'"),
    idTemporada
      ? contar('SELECT COUNT(*) AS total FROM grupo WHERE id_temporada = ?', [idTemporada])
      : contar('SELECT COUNT(*) AS total FROM grupo'),
    contar("SELECT COUNT(*) AS total FROM recorrido WHERE estado = 'ACTIVO'"),
    contar("SELECT COUNT(*) AS total FROM vehiculo WHERE estado = 'ACTIVO'"),
    contar('SELECT COUNT(*) AS total FROM parada'),
    contar('SELECT COUNT(*) AS total FROM zona'),
    db.query(
      `SELECT r.nombre AS rol, COUNT(*) AS cantidad
       FROM personal p
       JOIN personal_rol pr ON pr.id_personal = p.id_personal
       JOIN rol r ON r.id_rol = pr.id_rol
       WHERE p.estado = 'ACTIVO'
       GROUP BY r.nombre
       ORDER BY r.nombre`
    ).then(([rows]) => rows.map((f) => ({ rol: f.rol, cantidad: Number(f.cantidad) }))),
    db.query(
      `SELECT estado, COUNT(*) AS cantidad
       FROM asistencia_grupo
       WHERE fecha = CURDATE()
       GROUP BY estado
       ORDER BY estado`
    ).then(([rows]) => rows),
    db.query(
      `SELECT estado, COUNT(*) AS cantidad
       FROM asistencia_personal
       WHERE fecha = CURDATE()
       GROUP BY estado
       ORDER BY estado`
    ).then(([rows]) => rows),
    contar('SELECT COUNT(*) AS total FROM recorrido_diario WHERE fecha = CURDATE()'),
    contar('SELECT COUNT(*) AS total FROM transporte_diario WHERE fecha = CURDATE()'),
    contar('SELECT COUNT(*) AS total FROM evento_transporte WHERE DATE(fecha_hora) = CURDATE()'),
    contar("SELECT COUNT(*) AS total FROM alerta_asistencia WHERE estado = 'PENDIENTE'"),
    contar("SELECT COUNT(*) AS total FROM solicitud_familiar WHERE estado = 'PENDIENTE'"),
    contar('SELECT COUNT(*) AS total FROM reemplazo WHERE fecha = CURDATE()'),
    contar('SELECT COUNT(*) AS total FROM actividad WHERE fecha = CURDATE()'),
  ]);

  const asistenciaHoy = { fecha: formatoFecha(new Date()), total: 0, porEstado: {} };
  for (const fila of asistenciaFilas) {
    const cantidad = Number(fila.cantidad || 0);
    asistenciaHoy.porEstado[fila.estado] = cantidad;
    asistenciaHoy.total += cantidad;
  }

  const asistenciaPersonalHoy = { total: 0, porEstado: {} };
  for (const fila of asistenciaPersonalFilas) {
    const cantidad = Number(fila.cantidad || 0);
    asistenciaPersonalHoy.porEstado[fila.estado] = cantidad;
    asistenciaPersonalHoy.total += cantidad;
  }

  return {
    generadoEn: new Date().toISOString(),
    temporada: temporada
      ? {
          id: temporada.id_temporada,
          nombre: temporada.nombre,
          fechaInicio: formatoFecha(temporada.fecha_inicio),
          fechaFin: formatoFecha(temporada.fecha_fin),
        }
      : null,
    resumen: {
      colonos,
      responsables,
      personalActivo,
      grupos,
      recorridosActivos,
      vehiculosActivos,
      paradas,
      zonas,
    },
    personalPorRol,
    asistenciaHoy,
    asistenciaPersonalHoy,
    transporteHoy: {
      recorridosProgramados: recorridosHoy,
      pasajeros: pasajerosHoy,
      eventos: eventosHoy,
    },
    alertasPendientes,
    solicitudesPendientes,
    reemplazosHoy,
    actividadesHoy,
  };
}
