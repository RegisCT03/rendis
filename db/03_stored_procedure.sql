--Realiza el préstamo de un libro validando multas y disponibilidad.
CREATE OR REPLACE PROCEDURE sp_prestar_libro(IN p_usuario_id INT, IN p_libro_id INT, OUT p_prestamo_id INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_multas_pendientes INT;
    v_libro_disponible BOOLEAN;
BEGIN
    -- primero verificamos si el usuario tiene multas pendientes
    ------ Se consulta la tabla multas filtrando por el ID del usuario y estado 'PENDIENTE', esta consulta utiliza el índice: idx_multas_usuario_pendiente
    SELECT COUNT(*) INTO v_multas_pendientes
    FROM multas
    WHERE usuario_id = p_usuario_id AND estado = 'PENDIENTE';

    ------ mediante una condional evaluamos si existen deudas, el proceso se interrumpe
    IF v_multas_pendientes > 0 THEN
        RAISE EXCEPTION 'El usuario con ID % tiene multas pendientes. No puede realizar préstamos.', p_usuario_id;
    END IF;

    -- vemos si el libro está disponible
    ------ obtenemos los valores de la columna disponible por medio de un SELECT
    SELECT disponible INTO v_libro_disponible
    FROM libros
    WHERE id = p_libro_id;

    -- se valida el estado del libro 
    ------ mediante una condicional, se manejan dos escenarios de error: que el libro no exista (NULL) o que ya esté prestado (false)
    IF v_libro_disponible IS NULL THEN RAISE EXCEPTION 'El libro con ID % no existe.', p_libro_id;
        ELSIF v_libro_disponible = false THEN RAISE EXCEPTION 'El libro con ID % no está disponible actualmente.', p_libro_id;
    END IF;

    -- insertar el registro del préstamo
    INSERT INTO prestamos (usuario_id, libro_id, fecha_devolucion_esperada, devuelto)
    ------ Fecha devolución: fecha actual + 14 días
    VALUES (p_usuario_id, p_libro_id, CURRENT_DATE + 14, false)
    ------ El uso de RETURNING id nos permite devolver al usuario el folio del préstamo
    RETURNING id INTO p_prestamo_id;

    -- actualizar disponibilidad del libro
    ------ el libro se marca en no disponible (false), para evitar errores en caso concurrencia
    UPDATE libros 
    SET disponible = false 
    WHERE id = p_libro_id;
    -- segun la sintaxis de las diapositivas aqui iria un COMMIT para guardar loc cambios (control + G), ya que se necesitan guardar los cambios, pero en el ejercicio de la clase anterior me dio error, ya que los cambios se confirman automáticamente al terminar el bloque

-- errores y ROLLBACK
EXCEPTION
    WHEN OTHERS THEN
        ------ En caso de cualquier falla, se notifica el error
        RAISE NOTICE 'Error al procesar el préstamo: %', SQLERRM;
        ------ se limpia el parámetro de salida para evitar confusiones
        p_prestamo_id := NULL;
        ------ ROLLBACK asegura que si el UPDATE falló, el INSERT también se deshaga (control + z)
        ROLLBACK;
        ------ re-lanza el error para que la aplicación sepa que fallo
        RAISE;
END;
$$;