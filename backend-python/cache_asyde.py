import json
import time
import redis
import psycopg2
from psycopg2.extras import RealDictCursor

# Conexiones
r = redis.Redis(host="redis", port=6379, decode_responses=True)

def get_conn():
    return psycopg2.connect(
        host="postgres", dbname="bda", user="bda", password="bda"
    )

TTL = 120  # segundos


def get_prestamos_activos(usuario_id: int):
    key = f"prestamos:activos:{usuario_id}"

    # 1. Intentar cache
    cached = r.get(key)
    if cached:
        print(f"[CACHE HIT]  key={key}")
        return json.loads(cached)

    print(f"[CACHE MISS] key={key} → consultando PostgreSQL...")
    t0 = time.time()

    # 2. Miss → ir a PostgreSQL
    with get_conn() as conn, conn.cursor(cursor_factory=RealDictCursor) as cur:
        cur.execute("""
            SELECT p.id, l.titulo, l.autor, p.fecha_devolucion_esperada
            FROM prestamos p
            JOIN libros l ON l.id = p.libro_id
            WHERE p.usuario_id = %s AND p.devuelto = false
            ORDER BY p.fecha_devolucion_esperada
        """, (usuario_id,))
        rows = [dict(r) for r in cur.fetchall()]

    elapsed = (time.time() - t0) * 1000
    print(f"[DB]         {elapsed:.1f} ms — {len(rows)} filas")

    # 3. Guardar en Redis con TTL
    r.set(key, json.dumps(rows, default=str), ex=TTL)
    print(f"[CACHE SET]  key={key}  TTL={TTL}s")

    return rows


def get_usuarios_sobrecargados():
    key = "usuarios:prestamos_activos:gt3"

    cached = r.get(key)
    if cached:
        print(f"[CACHE HIT]  key={key}")
        return json.loads(cached)

    print(f"[CACHE MISS] key={key} → consultando PostgreSQL...")
    t0 = time.time()

    with get_conn() as conn, conn.cursor(cursor_factory=RealDictCursor) as cur:
        cur.execute("""
            WITH conteo AS (
                SELECT usuario_id, COUNT(*) AS total
                FROM prestamos
                WHERE devuelto = false
                GROUP BY usuario_id
            )
            SELECT u.nombre, u.email, c.total
            FROM usuarios u
            JOIN conteo c ON u.id = c.usuario_id
            WHERE c.total > 3
            ORDER BY c.total DESC
        """)
        rows = [dict(r) for r in cur.fetchall()]

    elapsed = (time.time() - t0) * 1000
    print(f"[DB]         {elapsed:.1f} ms — {len(rows)} filas")

    r.set(key, json.dumps(rows, default=str), ex=TTL)
    print(f"[CACHE SET]  key={key}  TTL={TTL}s")
    return rows


def devolver_libro(prestamo_id: int, usuario_id: int, libro_id: int):
    """Marca el préstamo como devuelto e invalida el cache afectado."""
    with get_conn() as conn, conn.cursor() as cur:
        cur.execute("""
            UPDATE prestamos
            SET devuelto = true, fecha_devolucion_real = CURRENT_DATE
            WHERE id = %s
        """, (prestamo_id,))
        cur.execute("UPDATE libros SET disponible = true WHERE id = %s", (libro_id,))
        conn.commit()

    keys_a_borrar = [
        f"prestamos:activos:{usuario_id}",
        "usuarios:prestamos_activos:gt3",
    ]
    for key in keys_a_borrar:
        deleted = r.delete(key)
        print(f"[CACHE DEL]  key={key}  eliminada={bool(deleted)}")


if __name__ == "__main__":
    print("\n=== Primer hit (miss, va a Postgres) ===")
    t0 = time.time()
    data = get_prestamos_activos(usuario_id=1)
    print(f"Total: {(time.time()-t0)*1000:.1f} ms\n")

    print("=== Segundo hit (cache) ===")
    t0 = time.time()
    data = get_prestamos_activos(usuario_id=1)
    print(f"Total: {(time.time()-t0)*1000:.1f} ms\n")

    print("=== Usuarios con >3 préstamos activos ===")
    print(get_usuarios_sobrecargados())

    print("\n=== Simulando devolución (invalidación) ===")