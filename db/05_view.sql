-- Esta vista muestra usuarios con más de 3 libros sin devolver, usando CTE para el conteo y filtrado posterior
-- se utilizo una CTE para aislar la lógica de agregación, esto permite que se procese primero el conteo sobre la tabla de prestamos antes de realizar el JOIN con la tabla de usuarios
CREATE OR REPLACE VIEW v_usuarios_prestamos_activos AS
WITH conteo_activos AS (
    -- el CTE calcula la cantidad de libros que tiene cada usuario actualmente
    SELECT usuario_id, COUNT(*) AS cantidad_prestamos_activos
    FROM prestamos
    -- el siguiente filtro: devuelto = false antes de agrupar aprovecha un índice creado (idx_prestamos_usuario_activo) reduciendo el volumen de datos
    WHERE devuelto = false
    GROUP BY usuario_id
)
-- El SELECT principal que manda a llamar los datos que queremos mostrar (nombre del usuario, email, y cantidad de préstamos activos) y se aplica el filtro de > 3
SELECT u.nombre, u.email, ca.cantidad_prestamos_activos
FROM usuarios u
JOIN conteo_activos ca ON u.id = ca.usuario_id
---- filtro para >3 prestamos
WHERE ca.cantidad_prestamos_activos > 3;