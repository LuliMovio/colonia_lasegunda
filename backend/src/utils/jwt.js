import crypto from 'crypto';
import dotenv from 'dotenv';

dotenv.config({ quiet: true });

// Estos valores están publicados en el repositorio: con ellos cualquiera podría
// fabricar una sesión de administrador, así que no se aceptan.
const PUBLICOS = ['secreto_desarrollo', 'cambiar_este_secreto_por_uno_seguro'];

function cargarSecreto() {
  const configurado = process.env.JWT_SECRET;
  if (configurado && !PUBLICOS.includes(configurado)) return configurado;
  console.warn(
    'JWT_SECRET falta o es el de ejemplo: uso uno temporal y las sesiones se cierran al reiniciar. ' +
      'Definí uno propio en backend/.env.'
  );
  return crypto.randomBytes(48).toString('hex');
}

export const JWT_SECRET = cargarSecreto();
