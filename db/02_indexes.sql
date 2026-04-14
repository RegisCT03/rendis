-- Índices para los JOINs
CREATE INDEX idx_prestamos_usuario_id ON prestamos(usuario_id);
CREATE INDEX idx_prestamos_libro_id ON prestamos(libro_id);
-- Indice para usuarios con prestamos 
CREATE INDEX idx_prestamos_usuario_activo ON prestamos(usuario_id) WHERE devuelto = false; = false;
-- Indice para libros disponibles
CREATE INDEX idx_libros_disponibles ON libros(disponible) WHERE disponible = true;
-- Indice para las categorías
CREATE INDEX idx_libros_categoria ON libros(categoria);
-- Indice para el historial
CREATE INDEX idx_historial_fecha ON historial_movimientos(fecha DESC);
-- Indice de usuarios con multas pendientes
CREATE INDEX idx_multas_usuario_pendiente ON multas(usuario_id) WHERE estado = 'PENDIENTE';