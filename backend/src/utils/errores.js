export function errorHttp(mensaje, status = 400) {
  const error = new Error(mensaje);
  error.status = status;
  return error;
}

// Envuelve un controlador: los errores previstos muestran su mensaje y el
// resto responde un texto genérico, sin filtrar detalles internos.
export function ruta(controlador, mensaje) {
  return async (req, res) => {
    try {
      await controlador(req, res);
    } catch (error) {
      if (error.status) return res.status(error.status).json({ mensaje: error.message });
      console.error(mensaje, error);
      if (error.code === 'ER_NO_SUCH_TABLE' && /app_/.test(error.message)) {
        return res.status(503).json({
          mensaje: 'Falta preparar la base de datos: corré "npm run db:etapa1" en backend.',
        });
      }
      return res.status(500).json({ mensaje });
    }
  };
}
