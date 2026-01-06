-- Extensión para soporte geoespacial si se utiliza PostGIS
-- CREATE EXTENSION IF NOT EXISTS postgis;

-- Tabla de Usuarios
CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    dni VARCHAR(20) UNIQUE NOT NULL,
    nombre_completo VARCHAR(100) NOT NULL,
    correo_electronico VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(50) NOT NULL CHECK (rol IN ('ciudadano', 'autoridad', 'admin')),
    cargo VARCHAR(100), -- Solo para autoridades
    foto_perfil_url VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Incidencias
CREATE TABLE incidencias (
    id SERIAL PRIMARY KEY,
    ciudadano_id INTEGER NOT NULL REFERENCES usuarios(id),
    titulo VARCHAR(150) NOT NULL,
    descripcion TEXT NOT NULL,
    categoria VARCHAR(100) NOT NULL CHECK (categoria IN (
        'Basura acumulada',
        'Alumbrado defectuoso',
        'Semáforos dañados',
        'Agujeros / baches en la vía',
        'Robo / inseguridad',
        'Mal estado de parques',
        'Señalización caída',
        'Ruidos molestos',
        'Animales callejeros',
        'Fugas de agua o alcantarillado',
        'Otros'
    )),
    latitud NUMERIC(9,6) NOT NULL,
    longitud NUMERIC(9,6) NOT NULL,
    direccion TEXT NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    estado VARCHAR(50) NOT NULL DEFAULT 'Pendiente' CHECK (estado IN ('Pendiente', 'En proceso', 'En espera', 'Resuelto', 'Cerrado')),
    asignado_-id INTEGER REFERENCES usuarios(id), -- Puede ser NULL si no ha sido asignado
    evidencia_resolucion_descripcion TEXT,
    calificacion_ciudadano VARCHAR(50) CHECK (calificacion_ciudadano IN ('Satisfecho', 'No satisfecho')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    -- Si se usa PostGIS:
    -- geom GEOMETRY(Point, 4326) -- Punto geoespacial (Lat/Lng)
);

-- Tabla de Imágenes para Incidencias y Evidencia
CREATE TABLE imagenes (
    id SERIAL PRIMARY KEY,
    incidenci-id INTEGER NOT NULL REFERENCES incidencias(id) ON DELETE CASCADE,
    url VARCHAR(255) NOT NULL,
    public_id VARCHAR(255), -- Para servicios de almacenamiento en la nube como Cloudinary
    tipo VARCHAR(50) NOT NULL CHECK (tipo IN ('incidencia', 'resolucion')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Historial de Incidencias
CREATE TABLE historial_incidencias (
    id SERIAL PRIMARY KEY,
    incidenci-id INTEGER NOT NULL REFERENCES incidencias(id) ON DELETE CASCADE,
    usuario_id INTEGER REFERENCES usuarios(id), -- Quien realizó el cambio (admin/autoridad)
    cambio_estado VARCHAR(50) NOT NULL,
    comentarios TEXT,
    fecha_cambio TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Comentarios (para interactuar sobre un reporte)
CREATE TABLE comentarios (
    id SERIAL PRIMARY KEY,
    incidenci-id INTEGER NOT NULL REFERENCES incidencias(id) ON DELETE CASCADE,
    usuario_id INTEGER NOT NULL REFERENCES usuarios(id),
    contenido TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Notificaciones (para usuarios)
CREATE TABLE notificaciones (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    incidenci-id INTEGER REFERENCES incidencias(id) ON DELETE CASCADE,
    mensaje TEXT NOT NULL,
    leido BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Índice para búsquedas rápidas por correo electrónico y DNI en usuarios
CREATE INDEX idx_usuarios_correo_dni ON usuarios (correo_electronico, dni);

-- Índices para búsquedas y filtrados en incidencias
CREATE INDEX idx_incidencias_estado ON incidencias (estado);
CREATE INDEX idx_incidencias_categoria ON incidencias (categoria);
CREATE INDEX idx_incidencias_distrito ON incidencias (distrito);
CREATE INDEX idx_incidencias_ciudadano_id ON incidencias (ciudadano_id);
CREATE INDEX idx_incidencias_asignado_-id ON incidencias (asignado_-id);
-- Si se usa PostGIS:
-- CREATE INDEX idx_incidencias_geom ON incidencias USING GIST (geom);

