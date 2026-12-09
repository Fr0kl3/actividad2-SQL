import psycopg2, pymysql
pg = psycopg2.connect(host="postgres", dbname="postgres", user="postgres", password="postgres")
my = pymysql.connect(host="mysql", user="root", password="", database="tienda", autocommit=True)
nombre = input("Nombre a buscar: ")
cur = pg.cursor()
cur.execute(f"SELECT id,nombre FROM usuarios WHERE nombre='{nombre}';")  # ❌ SQLi
print(cur.fetchall())
