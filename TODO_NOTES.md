Tareas pendientes / mejoras (prioritarias):

- Reescribir todas las rutas en `backend/routes/` para usar modelos Sequelize (`backend/models`) en lugar de `pool.query`.
- Añadir validación de entrada (`express-validator`) en endpoints críticos (`auth`, `reports`).
- Añadir manejo de transacciones donde corresponda (ej. crear reporte + subir imágenes).
- Confirmar el formato JSON devuelto por MySQL para campos agregados (JSON_ARRAYAGG) y parsearlo en backend antes de enviar al cliente si es necesario.
- Añadir pruebas unitarias/integración y CI.
- Añadir paginación en endpoints que devuelven listas largas (`/api/reports`).
- Mejorar seguridad: rate-limiting, helmet, sanitización.
- Añadir migraciones con Sequelize CLI si quieres versionar cambios al esquema.
- Documentar endpoints (OpenAPI/Swagger).
