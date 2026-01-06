# Proyecto Incidentes

Proyecto web para reporte y gestión de incidencias ciudadanas.

Estructura principal:
- `backend/`: servidor Express + Sequelize (MySQL)
- `frontend/`: archivos estáticos HTML/CSS/JS
- `models/`: modelos migrados a Sequelize (coherentes con `backend/models`)
- `mysql_schema.sql`: esquema SQL para MySQL 8+

Requisitos
- Node.js 18+ (o LTS)
- MySQL 8+
- npm

Instalación (desde la raíz):

```powershell
# Instalar dependencias raíz y backend
npm install
cd backend
npm install
cd ..

# Crear base de datos y aplicar esquema
mysql -u <usuario> -p < mysql_schema.sql

# Crear .env en la raíz usando .env.example
copy .env.example .env
# Edita .env con tus credenciales
```

Arrancar

- Backend sólo:
```powershell
cd backend
npm run start
```

- Desarrollo (frontend + backend, desde la raíz):
```powershell
npm install -g live-server concurrently
npm run dev
```

Notas importantes
- Rutas del frontend usan rutas relativas `/api/*`.
- El middleware de autenticación acepta `x-auth-token` y `Authorization: Bearer <token>`.
- Hay dos conjuntos de modelos: `backend/models` (usados por el backend) y `models/` (para referencia o migración). El backend inicializa Sequelize y sincroniza las tablas.
- No subas tu `.env` a control de versiones.

Siguientes mejoras recomendadas
- Reemplazar consultas `pool` por uso directo de modelos Sequelize en todas las rutas.
- Añadir validación con `express-validator` y sanitización.
- Añadir tests y CI.
- Añadir manejo de roles más robusto y permisos por endpoint.

Si quieres, puedo:
- Ejecutar `npm install` y probar levantar el backend aquí (necesitaré que confirmes las credenciales de la base de datos o que la base esté disponible en la máquina).
- Reescribir todas las rutas para usar los modelos Sequelize en lugar de `pool`.
- Ajustar el frontend para parsear JSON devuelto por MySQL si fuera necesario.
