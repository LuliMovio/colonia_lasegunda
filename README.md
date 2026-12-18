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

El esquema operativo (colono, personal, rol, grupo, recorrido, etc.) es el que ya tenés.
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
flutter run -d chrome
```

Ingreso: `admin@colonia.com` / `admin123`.

La URL de la API se cambia en `frontend/lib/config/api_config.dart`:

- Chrome / Windows / macOS → `http://localhost:3000/api`
- Emulador Android → `http://10.0.2.2:3000/api`
- Dispositivo físico → IP local de la PC

## Verificación ya realizada

- Conexión a MySQL OK.
- Login OK con el usuario admin.
- ABM de los 4 roles probados (alta, listado y baja).
