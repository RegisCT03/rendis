--  Registra automáticamente un movimiento en el historial cada vez que se inserta un préstamo mediante un trigger

-- función del trigger (que hace)
CREATE OR REPLACE FUNCTION fn_registrar_historial_prestamo()
RETURNS TRIGGER AS $$
BEGIN
    -- insertar el registro en la tabla historial_movimientos
    INSERT INTO historial_movimientos (tipo, usuario_id, libro_id, detalle, fecha)
    VALUES ('PRESTAMO', NEW.usuario_id, NEW.libro_id, 'Registro automático de nuevo préstamo', NOW());
    -- se guarda en NEW que representa la fila que acaba de ser insertada en prestamos
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- creacion del trigger: 
----se usa DROP IF EXIST para evitar la re-ejecución del script sin errores si ya existe
DROP TRIGGER IF EXISTS trg_historial_prestamo ON prestamos;
---- se crea el trigger 
CREATE TRIGGER trg_historial_prestamo
---- cuando se crea? despues de insercciones en la tabla prestamos
AFTER INSERT ON prestamos
------- Se elige AFTER porque solo queremos registrar en el historial si el préstamo fue insertado con éxito
---- por cada columna se ejecuta la funcion creada anteriormente, esto por si se insertan varios prestamos en un solo comando, cada uno genere su propia entrada individual
FOR EACH ROW EXECUTE FUNCTION fn_registrar_historial_prestamo();