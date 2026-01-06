-- Esquema MySQL para "proyecto_incidentes"
-- Compatible con MySQL 8.0+ (InnoDB, utf8mb4)
-- Instrucciones: ejecutar este archivo en la base de datos vacía creada para la aplicación.

CREATE DATABASE IF NOT EXISTS proyecto_incidentes CHARACTER SET = 'utf8mb4' COLLATE = 'utf8mb4_unicode_ci';
USE proyecto_incidentes;

-- Tabla usuarios
CREATE TABLE IF NOT EXISTS usuarios (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dni VARCHAR(20) NOT NULL UNIQUE,
    nombre_completo VARCHAR(150) NOT NULL,
    correo_electronico VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('ciudadano','autoridad','admin') NOT NULL DEFAULT 'ciudadano',
    cargo VARCHAR(100),
    foto_perfil_url VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla incidencias (reports)
CREATE TABLE IF NOT EXISTS incidencias (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ciudadano_id INT UNSIGNED NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT NOT NULL,
    categoria ENUM(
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
    ) NOT NULL,
    latitud DECIMAL(10,7) NOT NULL,
    longitud DECIMAL(10,7) NOT NULL,
    direccion TEXT NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    estado ENUM('Pendiente','En proceso','En espera','Resuelto','Cerrado') NOT NULL DEFAULT 'Pendiente',
    asignado_id INT UNSIGNED DEFAULT NULL,
    evidencia_resolucion_descripcion TEXT,
    calificacion_ciudadano ENUM('Satisfecho','No satisfecho') DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    -- Para consultas geoespaciales opcionales (MySQL Geometry)
    ubicacion POINT GENERATED ALWAYS AS (ST_GeomFromText(CONCAT('POINT(', COALESCE(latitud,0), ' ', COALESCE(longitud,0), ')'))) VIRTUAL,
    SPATIAL INDEX idx_incidencias_ubicacion (ubicacion),
    INDEX idx_incidencias_estado (estado),
    INDEX idx_incidencias_categoria (categoria),
    INDEX idx_incidencias_distrito (distrito),
    INDEX idx_incidencias_ciudadano (ciudadano_id),
    INDEX idx_incidencias_asignado (asignado_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla imagenes
CREATE TABLE IF NOT EXISTS imagenes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    incidencia_id INT UNSIGNED NOT NULL,
    url VARCHAR(500) NOT NULL,
    public_id VARCHAR(255),
    tipo ENUM('incidencia','resolucion') NOT NULL DEFAULT 'incidencia',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_imagenes_incidencia (incidencia_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla historial_incidencias
CREATE TABLE IF NOT EXISTS historial_incidencias (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    incidencia_id INT UNSIGNED NOT NULL,
    usuario_id INT UNSIGNED DEFAULT NULL,
    estado_anterior VARCHAR(50),
    estado_nuevo VARCHAR(50) NOT NULL,
    comentarios TEXT,
    fecha_cambio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_hist_incidencia (incidencia_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla comentarios
CREATE TABLE IF NOT EXISTS comentarios (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    incidencia_id INT UNSIGNED NOT NULL,
    usuario_id INT UNSIGNED NOT NULL,
    contenido TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_comentarios_incidencia (incidencia_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla notificaciones
CREATE TABLE IF NOT EXISTS notificaciones (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT UNSIGNED NOT NULL,
    incidencia_id INT UNSIGNED DEFAULT NULL,
    mensaje TEXT NOT NULL,
    leido TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_notif_usuario (usuario_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Foreign keys (añadidas por separado para claridad)
ALTER TABLE incidencias
    ADD CONSTRAINT fk_incidencias_ciudadano FOREIGN KEY (ciudadano_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_incidencias_asignado FOREIGN KEY (asignado_id) REFERENCES usuarios(id) ON DELETE SET NULL;

ALTER TABLE imagenes
    ADD CONSTRAINT fk_imagenes_incidencia FOREIGN KEY (incidencia_id) REFERENCES incidencias(id) ON DELETE CASCADE;

ALTER TABLE historial_incidencias
    ADD CONSTRAINT fk_hist_incidencia FOREIGN KEY (incidencia_id) REFERENCES incidencias(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_hist_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL;

ALTER TABLE comentarios
    ADD CONSTRAINT fk_comentarios_incidencia FOREIGN KEY (incidencia_id) REFERENCES incidencias(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_comentarios_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE;

ALTER TABLE notificaciones
    ADD CONSTRAINT fk_notif_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_notif_incidencia FOREIGN KEY (incidencia_id) REFERENCES incidencias(id) ON DELETE CASCADE;

-- Triggers para mantener updated_at consistente (opcional si se desea lógica extra)
DROP TRIGGER IF EXISTS before_update_usuarios;
DELIMITER $$
CREATE TRIGGER before_update_usuarios
BEFORE UPDATE ON usuarios
FOR EACH ROW
BEGIN
    SET NEW.updated_at = CURRENT_TIMESTAMP;
END$$
DELIMITER ;

-- Índices adicionales para búsquedas rápidas
CREATE INDEX idx_usuarios_correo ON usuarios (correo_electronico);
CREATE INDEX idx_usuarios_dni ON usuarios (dni);

-- Vistas útiles (ejemplo): vista de reporte completo con conteo de imágenes y último estado
CREATE OR REPLACE VIEW vw_incidencia_resumen AS
SELECT
  i.id,
  i.titulo,
  i.distrito,
  i.categoria,
  i.estado,
  i.created_at,
  u.nombre_completo AS ciudadano_nombre,
  (SELECT COUNT(*) FROM imagenes im WHERE im.incidencia_id = i.id AND im.tipo = 'incidencia') AS fotos_count
FROM incidencias i
LEFT JOIN usuarios u ON u.id = i.ciudadano_id;

-- Seed recomendado: NO insertar password en claro. Use la inicialización desde el backend (bcrypt) o calcule el hash y actualice manualmente.
-- Ejemplo de inserción (reemplazar 'HASH_BCRYPT_AQUI' por un hash bcrypt válido):
-- INSERT INTO usuarios (dni, nombre_completo, correo_electronico, password_hash, rol, cargo) VALUES
-- ('ADMIN001', 'Administrador Municipal', 'admin@gmail.com', 'HASH_BCRYPT_AQUI', 'admin', 'Director de Gestión Urbana');

-- Notas finales:
-- 1) Cree un usuario administrador usando el script de inicialización del backend adaptado a MySQL
-- 2) Ajuste la conexión en `backend/db.js` para usar `mysql2` o un ORM (Sequelize, TypeORM)
-- 3) Para importación de datos desde PostgreSQL, adapte tipos y nombres de columnas si procede

-- Fin del esquema MySQL
