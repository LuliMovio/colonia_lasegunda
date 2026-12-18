import { obtenerEstadisticas } from '../services/estadisticas.service.js';

export async function estadisticas(_req, res) {
  try {
    const datos = await obtenerEstadisticas();
    return res.json(datos);
  } catch (error) {
    console.error('Error al obtener estadísticas:', error);
    return res.status(500).json({ mensaje: 'No se pudieron cargar las estadísticas.' });
  }
}
