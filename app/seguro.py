import psycopg2, pymysql, os
pg = psycopg2.connect(host="postgres", dbname="postgres",
                      user=os.getenv("PG_APP_USER","appuser"),
                      password=os.getenv("PG_APP_PASS","Fuerte#2025"))
my = pymysql.connect(host="mysql", user=os.getenv("MY_APP_USER","app"),
                     password=os.getenv("MY_APP_PASS","Fuerte#2025"),
                     database="tienda", autocommit=True)
nombre = input("Nombre a buscar: ")
cur = pg.cursor()
cur.execute("SELECT id,nombre FROM usuarios WHERE nombre=%s", (nombre,))  # ✅ Parametrizado
print(cur.fetchall())
