import express from 'express';
import cors from 'cors';

import authRoutes from './routes/auth.routes.js';
import adminRoutes from './routes/admin.routes.js';
import coordinadorRoutes from './routes/coordinador.routes.js';
import profesorRoutes from './routes/profesor.routes.js';
import colonoRoutes from './routes/colono.routes.js';
import estadisticasRoutes from './routes/estadisticas.routes.js';
import temporadaRoutes from './routes/temporada.routes.js';
import miRoutes from './routes/mi.routes.js';
import incidenciaRoutes from './routes/incidencia.routes.js';
import auditoriaRoutes from './routes/auditoria.routes.js';
import uploadsRoutes from './routes/uploads.routes.js';

const app = express();

app.use(cors());
app.use(express.json());
app.use('/uploads', uploadsRoutes);

app.get('/api/health', (_req, res) => {
  res.json({ ok: true, nombre: 'Colonia La Segunda API' });
});

app.use('/api/auth', authRoutes);
app.use('/api/admins', adminRoutes);
app.use('/api/coordinadores', coordinadorRoutes);
app.use('/api/profesores', profesorRoutes);
app.use('/api/colonos', colonoRoutes);
app.use('/api/estadisticas', estadisticasRoutes);
app.use('/api/temporadas', temporadaRoutes);
app.use('/api/mi', miRoutes);
app.use('/api/incidencias', incidenciaRoutes);
app.use('/api/auditoria', auditoriaRoutes);

app.use((req, res) => {
  res.status(404).json({ mensaje: `Ruta no encontrada: ${req.method} ${req.path}` });
});

export default app;
