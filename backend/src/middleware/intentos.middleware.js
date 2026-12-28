const MAXIMO = 10;
const VENTANA_MS = 15 * 60 * 1000;
const fallos = new Map();

// Frena la prueba automática de contraseñas. Vive en memoria: alcanza para un
// solo servidor y se reinicia con él.
export function limitarIntentos(req, res, next) {
  const ahora = Date.now();
  for (const [clave, dato] of fallos) if (dato.vence <= ahora) fallos.delete(clave);

  const clave = `${req.ip}|${String(req.body?.email || '').trim().toLowerCase()}`;
  if ((fallos.get(clave)?.cantidad || 0) >= MAXIMO) {
    return res.status(429).json({ mensaje: 'Demasiados intentos. Probá de nuevo en 15 minutos.' });
  }

  res.on('finish', () => {
    if (res.statusCode === 401) {
      const dato = fallos.get(clave) || { cantidad: 0, vence: Date.now() + VENTANA_MS };
      dato.cantidad += 1;
      fallos.set(clave, dato);
    } else if (res.statusCode < 300) {
      fallos.delete(clave);
    }
  });
  return next();
}
