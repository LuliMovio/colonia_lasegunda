import * as servicio from '../services/temporada.service.js';

function responderError(res, error, mensaje) {
  console.error(mensaje, error);
  return res
    .status(error.status || 500)
    .json({ mensaje: error.status ? error.message : mensaje });
}

export async function listar(_req, res) {
  try {
    return res.json(await servicio.listar());
  } catch (error) {
    return responderError(res, error, 'No se pudieron listar las temporadas.');
  }
}

export async function obtener(req, res) {
  try {
    const temporada = await servicio.obtener(req.params.id);
    if (!temporada) {
      return res.status(404).json({ mensaje: 'Temporada no encontrada.' });
    }
    return res.json(temporada);
  } catch (error) {
    return responderError(res, error, 'No se pudo cargar la temporada.');
  }
}

export async function crear(req, res) {
  try {
    const temporada = await servicio.crear(req.body || {});
    return res.status(201).json(temporada);
  } catch (error) {
    return responderError(res, error, 'No se pudo crear la temporada.');
  }
}

export async function actualizar(req, res) {
  try {
    const temporada = await servicio.actualizar(req.params.id, req.body || {});
    if (!temporada) {
      return res.status(404).json({ mensaje: 'Temporada no encontrada.' });
    }
    return res.json(temporada);
  } catch (error) {
    return responderError(res, error, 'No se pudo actualizar la temporada.');
  }
}

export async function eliminar(req, res) {
  try {
    const eliminada = await servicio.eliminar(req.params.id);
    if (!eliminada) {
      return res.status(404).json({ mensaje: 'Temporada no encontrada.' });
    }
    return res.json({ mensaje: 'Temporada eliminada.' });
  } catch (error) {
    return responderError(res, error, 'No se pudo eliminar la temporada.');
  }
}

export async function actualizarGrupo(req, res) {
  try {
    const temporada = await servicio.actualizarGrupo(
      req.params.id,
      req.params.idGrupo,
      req.body || {}
    );
    return res.json(temporada);
  } catch (error) {
    return responderError(res, error, 'No se pudo actualizar el grupo etario.');
  }
}

export async function asignarColonos(req, res) {
  try {
    return res.json(await servicio.asignarColonos(req.params.id));
  } catch (error) {
    return responderError(res, error, 'No se pudieron asignar los colonos.');
  }
}

export async function asignarColonoManual(req, res) {
  try {
    return res.json(await servicio.asignarColonoManual(req.params.id, req.params.idGrupo, req.body || {}));
  } catch (error) {
    return responderError(res, error, 'No se pudo asignar el colono al grupo.');
  }
}

export async function quitarColono(req, res) {
  try {
    return res.json(await servicio.quitarColono(req.params.id, req.params.idGrupo, req.params.dni));
  } catch (error) {
    return responderError(res, error, 'No se pudo quitar el colono del grupo.');
  }
}

export async function asignarDocente(req, res) {
  try {
    return res.json(await servicio.asignarDocente(req.params.id, req.params.idGrupo, req.body || {}));
  } catch (error) {
    return responderError(res, error, 'No se pudo asignar el profesor.');
  }
}

export async function quitarDocente(req, res) {
  try {
    return res.json(await servicio.quitarDocente(req.params.id, req.params.idGrupo, req.params.idAsignacion));
  } catch (error) {
    return responderError(res, error, 'No se pudo quitar el profesor.');
  }
}

export async function asignarCoordinador(req, res) {
  try {
    return res.json(await servicio.asignarCoordinador(req.params.id, req.body || {}));
  } catch (error) {
    return responderError(res, error, 'No se pudo asignar el coordinador.');
  }
}

export async function quitarCoordinador(req, res) {
  try {
    return res.json(await servicio.quitarCoordinador(req.params.id, req.params.idAsignacion));
  } catch (error) {
    return responderError(res, error, 'No se pudo quitar el coordinador.');
  }
}

export async function crearActividad(req, res) {
  try {
    return res.status(201).json(await servicio.crearActividad(req.params.id, req.params.idGrupo, req.body || {}));
  } catch (error) {
    return responderError(res, error, 'No se pudo crear la actividad.');
  }
}

export async function eliminarActividad(req, res) {
  try {
    return res.json(await servicio.eliminarActividad(req.params.id, req.params.idGrupo, req.params.idActividad));
  } catch (error) {
    return responderError(res, error, 'No se pudo eliminar la actividad.');
  }
}

export async function crearMedia(req, res) {
  try {
    if (!req.file) {
      return res.status(400).json({ mensaje: 'Seleccioná un archivo de foto o video.' });
    }

    const tipoBody = String(req.body?.tipo || '').toLowerCase();
    const tipo = tipoBody === 'video' || req.file.mimetype.startsWith('video/')
      ? 'video'
      : 'foto';
    const url = `/uploads/grupos/${req.params.idGrupo}/${req.file.filename}`;
    const titulo = req.body?.titulo ? String(req.body.titulo).trim() : req.file.originalname || '';

    return res.status(201).json(
      await servicio.crearMedia(req.params.id, req.params.idGrupo, { tipo, url, titulo })
    );
  } catch (error) {
    return responderError(res, error, 'No se pudo guardar la foto/video.');
  }
}

export async function eliminarMedia(req, res) {
  try {
    return res.json(await servicio.eliminarMedia(req.params.id, req.params.idGrupo, req.params.idMedia));
  } catch (error) {
    return responderError(res, error, 'No se pudo eliminar la foto/video.');
  }
}
