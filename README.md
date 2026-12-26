# Colonia La Segunda

Sistema integral de gestión para la Colonia de Vacaciones de La Segunda.

- `backend/`: API REST en Node.js + Express + MySQL.
- `frontend/`: aplicación en Flutter (web/móvil/escritorio).

## Base de datos

La API está conectada a la base existente `colonia_lasegunda`.

Credenciales en `backend/.env`:

```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=...
DB_NAME=colonia_lasegunda
DB_PORT=3306
```

El esquema operativo (colono, personal, rol, grupo, recorrido, etc.) es el que ya ten?s.

Tablas **aditivas** creadas (no reemplazan ni modifican el esquema operativo), todas en `backend/sql/schema.sql` y ya aplicadas:

- `usuario`: credenciales de acceso (vinculadas a `id_personal` o `dni_colono`).
- `grupo_media`: fotos/videos subidos por grupo etario. Guarda la ruta relativa del archivo.
- `temporada_coordinador`: coordinadores asignados a una temporada (no a grupos etarios).

Los archivos subidos se guardan en `backend/uploads/grupos/<idGrupo>/` y se sirven desde `http://localhost:3000/uploads/...`.
Únicamente se agregó la tabla `usuario` para guardar credenciales de acceso, porque el esquema original no tenía contraseñas. El script está en `backend/sql/schema.sql` y **ya fue aplicado**.

Usuario inicial:

- Email: `admin@colonia.com`
- Contraseña: `admin123`

## Mapeo de roles

| Rol de la app | Tabla usada | Rol en `rol` |
|---|---|---|
| admin | `personal` | `ADMINISTRATIVO` |
| coordinador | `personal` | `COORDINADOR` |
| profesor | `personal` | `PROFESOR` |
| colono | `colono` | — |

Las credenciales viven en `usuario` y se vinculan con `id_personal` o `dni_colono`.

## Backend

```bash
cd backend
npm install
npm run dev
```

API en `http://localhost:3000`.

Endpoints:

- `POST /api/auth/login`
- `GET /api/auth/perfil`
- `GET /api/estadisticas` — rejunte de datos para el panel de administración (solo admin)
- `GET/POST/PUT/DELETE /api/temporadas` — temporadas, grupos etarios y asignaciones (solo admin)
- `PUT /api/temporadas/:id/grupos/:idGrupo` — editar un grupo etario
- `POST /api/temporadas/:id/asignar-colonos` — asignar colonos por edad
- `POST /api/temporadas/:id/grupos/:idGrupo/colonos` / `DELETE .../:dni` ? asignaci?n manual de colonos
- `POST /api/temporadas/:id/grupos/:idGrupo/docentes` / `DELETE .../:idAsignacion` ? profesores por grupo
- `POST /api/temporadas/:id/grupos/:idGrupo/actividades` / `DELETE .../:idActividad` ? planificaci?n por grupo
- `POST /api/temporadas/:id/grupos/:idGrupo/media` (multipart, campo `archivo`) / `DELETE .../:idMedia` ? fotos/videos subidos (m?x. 25 MB)
- `POST /api/temporadas/:id/coordinadores` / `DELETE .../:idAsignacion` ? coordinadores de la temporada
- `GET/POST/PUT/DELETE /api/admins`
- `GET/POST/PUT/DELETE /api/coordinadores`
- `GET/POST/PUT/DELETE /api/profesores`
- `GET/POST/PUT/DELETE /api/colonos`

Los ABM requieren token JWT de un administrador.

## Frontend

```bash
cd frontend
flutter pub get
flutter create .   # solo la primera vez, si faltan carpetas de plataforma
npm run dev        # atajo que levanta Flutter en http://localhost:5100
```

También podés correr Flutter directamente:

```bash
flutter run -d web-server --web-port 5100
```

Si sale `Failed to bind web development server / failed to create server socket`, es porque ya hay otra instancia usando el puerto 5100 (o el puerto que estés usando). Cerrá esa terminal o liberá el puerto:

```powershell
$p = Get-NetTCPConnection -LocalPort 5100 -State Listen | Select-Object -ExpandProperty OwningProcess
Stop-Process -Id $p -Force
npm run dev
```

Ingreso: `admin@colonia.com` / `admin123`.

La URL de la API se cambia en `frontend/lib/config/api_config.dart`:

- Chrome / Windows / macOS → `http://localhost:3000/api`
- Emulador Android → `http://10.0.2.2:3000/api`
- Dispositivo físico → IP local de la PC

## Módulo de estadísticas

Visible solo para el perfil administrador desde el inicio (`Supervisión → Estadísticas`).

Muestra:

- Temporada activa o última cargada.
- Resumen: colonos, responsables, personal activo, grupos, recorridos, vehículos, paradas y zonas.
- Personal por rol (`PROFESOR`, `COORDINADOR`, etc.).
- Jornada de hoy: asistencia de colonos y personal, recorridos/pasajeros/eventos de transporte, alertas y solicitudes pendientes, reemplazos y actividades.
- Bloque "Informes virtuales" con placeholders para desarrollar después.

Los valores salen directamente de las tablas existentes. Si las tablas están vacías, los contadores aparecen en 0.

## Módulo de temporada

Visible solo para el perfil administrador desde el inicio (`Supervisión → Temporada`).

- Alta de temporada con nombre y rango de fechas (`fecha_inicio` / `fecha_fin`).
- Al crearla se generan automáticamente los 5 grupos etarios:
  `4 y 5`, `6 y 7`, `8 y 9`, `10, 11 y 12` y `EX COLONO (13 a 17)`.
- Los grupos se pueden editar: nombre, edad mínima y edad máxima.
- **Asignar colonos por edad** calcula la edad al `fecha_inicio` de la temporada y guarda cada colono en `asignacion_grupo`. Si volvés a asignar, se reemplazan las asignaciones anteriores de esa temporada. Los colonos fuera de todos los rangos se informan como "sin grupo".
- **Colonos**: asignaci?n autom?tica por edad y tambi?n manual (agregar/quitar dentro de la temporada). Los perfiles persisten al terminar la temporada.
- **Profes, actividades y fotos/videos**: se gestionan dentro de cada grupo etario. Las fotos/videos se **suben como archivos** (no por URL/link).
- **Coordinadores**: se asignan a la **temporada**, nunca a los grupos etarios. Dependen de los recorridos y se muestran en una secci?n propia **debajo de la lista de grupos etarios**.
- **Recorridos**: se muestran los recorridos que tienen `recorrido_diario` con fecha dentro del rango de la temporada. No se agreg? ninguna tabla nueva ni columna a `recorrido`. Tambi?n aparecen **debajo de la lista de grupos etarios**.
- Al eliminar una temporada se limpian sus grupos, asignaciones, profesores, actividades, fotos/videos, coordinadores, asistencias y alertas asociadas.

No se modificó el esquema operativo: se usan las tablas existentes `temporada`, `grupo`, `asignacion_grupo`, `recorrido` y `recorrido_diario`.

## Verificación ya realizada

- Conexión a MySQL OK.
- Login OK con el usuario admin.
- ABM de los 4 roles probados (alta, listado y baja).
- Estadísticas OK en el panel admin.
- Temporada OK: alta, 5 grupos autom?ticos, asignaci?n por edad y manual, profesores, actividades, subida de fotos/videos, coordinadores por temporada, recorridos por rango y baja (probado por API y en navegador).
- `flutter analyze`: sin errores.
- Consola del navegador: sin errores de aplicaci?n luego del login (solo el error de WebSocket del debugger de Flutter y un 401 de un token viejo al recargar la p?gina).
