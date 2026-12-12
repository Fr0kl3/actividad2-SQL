import os, re, psycopg2, pymysql

pg = psycopg2.connect(host="postgres", dbname="postgres",
    user=os.environ.get("PG_APP_USER"), password=os.environ.get("PG_APP_PASS"), sslmode="verify-full", sslrootcert="/certs/ca.crt")
pg.autocommit = True
my = pymysql.connect(host="mysql", user=os.environ.get("MY_APP_USER"),
    password=os.environ.get("MY_APP_PASS"), database="tienda", autocommit=True, ssl={"ca": "/certs/ca.crt"})

nombre = input("Nombre a buscar: ").strip()
if not re.fullmatch(r"[\w .'-]{1,50}", nombre):
    raise SystemExit("Entrada no válida")

with pg.cursor() as c:
    c.execute("SELECT id,nombre FROM usuarios WHERE nombre=%s", (nombre,))
    print("PG:", c.fetchall())
    c.execute("INSERT INTO usuarios(nombre,email) VALUES (%s,%s)",
              (nombre, f"{nombre}@example.com"))

with my.cursor() as c:
    c.execute("SELECT id,nombre FROM usuarios WHERE nombre=%s", (nombre,))
    print("MY:", c.fetchall())
    c.execute("INSERT INTO usuarios(nombre,email) VALUES (%s,%s)",
              (nombre, f"{nombre}@example.com"))

# ✅ Parametrizado
