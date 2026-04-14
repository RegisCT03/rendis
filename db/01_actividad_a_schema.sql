-- ============================================================
-- ACTIVIDAD A: Sistema de Biblioteca Universitaria
-- Base de Datos Avanzadas · UP Chiapas
-- Mtro. Ramsés Alejandro Camas Nájera
-- ============================================================
-- Ejecutar con: psql -f actividad_a_schema.sql
-- ============================================================

DROP TABLE IF EXISTS historial_movimientos CASCADE;
DROP TABLE IF EXISTS multas CASCADE;
DROP TABLE IF EXISTS prestamos CASCADE;
DROP TABLE IF EXISTS libros CASCADE;
DROP TABLE IF EXISTS usuarios CASCADE;

-- ==================== TABLAS ====================

CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    carrera VARCHAR(100),
    semestre INT CHECK (semestre BETWEEN 1 AND 12),
    activo BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE libros (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    autor VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) UNIQUE,
    categoria VARCHAR(50),
    disponible BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE prestamos (
    id SERIAL PRIMARY KEY,
    usuario_id INT NOT NULL REFERENCES usuarios(id),
    libro_id INT NOT NULL REFERENCES libros(id),
    fecha_prestamo TIMESTAMP DEFAULT now(),
    fecha_devolucion_esperada DATE NOT NULL,
    fecha_devolucion_real DATE,
    devuelto BOOLEAN DEFAULT false
);

CREATE TABLE multas (
    id SERIAL PRIMARY KEY,
    usuario_id INT NOT NULL REFERENCES usuarios(id),
    prestamo_id INT REFERENCES prestamos(id),
    monto NUMERIC(10,2) NOT NULL CHECK (monto > 0),
    estado VARCHAR(20) DEFAULT 'PENDIENTE' CHECK (estado IN ('PENDIENTE', 'PAGADA')),
    fecha TIMESTAMP DEFAULT now()
);

CREATE TABLE historial_movimientos (
    id SERIAL PRIMARY KEY,
    tipo VARCHAR(30) NOT NULL,
    usuario_id INT,
    libro_id INT,
    detalle TEXT,
    fecha TIMESTAMP DEFAULT now()
);

-- ==================== DATOS DE PRUEBA ====================

-- Usuarios (12 estudiantes)
INSERT INTO usuarios (nombre, email, carrera, semestre) VALUES
('Ana García López', 'ana.garcia@upchiapas.edu.mx', 'Ing. Software', 5),
('Carlos Mendoza Ruiz', 'carlos.mendoza@upchiapas.edu.mx', 'Ing. Software', 7),
('Diana Torres Vega', 'diana.torres@upchiapas.edu.mx', 'Ing. Mecatrónica', 3),
('Eduardo Ramírez Cruz', 'eduardo.ramirez@upchiapas.edu.mx', 'Ing. Software', 6),
('Fernanda López Díaz', 'fernanda.lopez@upchiapas.edu.mx', 'Ing. Biomédica', 4),
('Gabriel Hernández Paz', 'gabriel.hernandez@upchiapas.edu.mx', 'Ing. Software', 8),
('Helena Morales Kim', 'helena.morales@upchiapas.edu.mx', 'Ing. Mecatrónica', 2),
('Iván Castillo Ramos', 'ivan.castillo@upchiapas.edu.mx', 'Ing. Software', 5),
('Julia Navarro Solís', 'julia.navarro@upchiapas.edu.mx', 'Ing. Biomédica', 6),
('Kevin Domínguez Ríos', 'kevin.dominguez@upchiapas.edu.mx', 'Ing. Agroindustrial', 3),
('Laura Jiménez Pinto', 'laura.jimenez@upchiapas.edu.mx', 'Ing. Software', 7),
('Miguel Sánchez Luna', 'miguel.sanchez@upchiapas.edu.mx', 'Ing. Mecatrónica', 4);

-- Libros (15 libros)
INSERT INTO libros (titulo, autor, isbn, categoria, disponible) VALUES
('Clean Code', 'Robert C. Martin', '978-0132350884', 'Programación', true),
('Design Patterns', 'Gang of Four', '978-0201633610', 'Programación', true),
('Database Systems', 'Ramez Elmasri', '978-0133970777', 'Bases de Datos', true),
('Introduction to Algorithms', 'Thomas Cormen', '978-0262033848', 'Algoritmos', false),
('Artificial Intelligence', 'Stuart Russell', '978-0136042594', 'IA', true),
('Computer Networks', 'Andrew Tanenbaum', '978-0132126953', 'Redes', true),
('Operating Systems', 'Abraham Silberschatz', '978-1118063330', 'Sistemas', false),
('The Pragmatic Programmer', 'David Thomas', '978-0135957059', 'Programación', true),
('Python Crash Course', 'Eric Matthes', '978-1593279288', 'Programación', true),
('SQL Performance Explained', 'Markus Winand', '978-3950307825', 'Bases de Datos', true),
('Hands-On Machine Learning', 'Aurélien Géron', '978-1492032649', 'IA', true),
('Structure and Interpretation', 'Harold Abelson', '978-0262510875', 'Programación', true),
('Computer Architecture', 'John Hennessy', '978-0128119051', 'Arquitectura', true),
('Discrete Mathematics', 'Kenneth Rosen', '978-0073383095', 'Matemáticas', true),
('Linear Algebra Done Right', 'Sheldon Axler', '978-3319110790', 'Matemáticas', true);

-- Préstamos activos (algunos usuarios con varios)
-- Ana tiene 4 préstamos activos (será visible en la view)
INSERT INTO prestamos (usuario_id, libro_id, fecha_devolucion_esperada, devuelto) VALUES
(1, 1, CURRENT_DATE + 10, false),
(1, 5, CURRENT_DATE + 8, false),
(1, 9, CURRENT_DATE + 12, false),
(1, 10, CURRENT_DATE + 5, false);

-- Carlos tiene 4 préstamos activos
INSERT INTO prestamos (usuario_id, libro_id, fecha_devolucion_esperada, devuelto) VALUES
(2, 2, CURRENT_DATE + 7, false),
(2, 6, CURRENT_DATE + 14, false),
(2, 8, CURRENT_DATE + 3, false),
(2, 12, CURRENT_DATE + 9, false);

-- Libros 4 y 7 ya prestados (disponible = false)
INSERT INTO prestamos (usuario_id, libro_id, fecha_devolucion_esperada, devuelto) VALUES
(3, 4, CURRENT_DATE + 6, false),
(4, 7, CURRENT_DATE + 11, false);

-- Algunos préstamos devueltos (históricos)
INSERT INTO prestamos (usuario_id, libro_id, fecha_devolucion_esperada, fecha_devolucion_real, devuelto) VALUES
(5, 3, CURRENT_DATE - 5, CURRENT_DATE - 7, true),
(6, 11, CURRENT_DATE - 10, CURRENT_DATE - 12, true);

-- Multas: Eduardo (id=4) tiene multa pendiente
INSERT INTO multas (usuario_id, prestamo_id, monto, estado) VALUES
(4, 10, 50.00, 'PENDIENTE');

-- Fernanda tiene multa ya pagada (no debe bloquear)
INSERT INTO multas (usuario_id, prestamo_id, monto, estado) VALUES
(5, 11, 25.00, 'PAGADA');

-- ==================== VERIFICACIÓN ====================
DO $$
BEGIN
    RAISE NOTICE '=== Schema Actividad A cargado correctamente ===';
    RAISE NOTICE 'Usuarios: %', (SELECT COUNT(*) FROM usuarios);
    RAISE NOTICE 'Libros: %', (SELECT COUNT(*) FROM libros);
    RAISE NOTICE 'Préstamos: %', (SELECT COUNT(*) FROM prestamos);
    RAISE NOTICE 'Multas: %', (SELECT COUNT(*) FROM multas);
    RAISE NOTICE 'Libros disponibles: %', (SELECT COUNT(*) FROM libros WHERE disponible = true);
    RAISE NOTICE 'Usuarios con multa pendiente: %', (SELECT COUNT(DISTINCT usuario_id) FROM multas WHERE estado = 'PENDIENTE');
END $$;
