import os, random, re, time
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import psycopg2

REP = int(os.environ.get("REP", 80))
W = int(os.environ.get("W", 20))
VALIDAR = os.environ.get("VALIDAR", "1") == "1"
payloads = [l.rstrip("\n") for l in open("sqli_payloads.txt") if l.strip()]
PATRON = re.compile(r"[\w .'-]{1,50}")

def conn():
    kw = dict(host="postgres", dbname="postgres",
              user=os.environ["PG_APP_USER"], password=os.environ["PG_APP_PASS"])
    if os.path.exists("/certs/ca.crt"):
        kw.update(sslmode="verify-full", sslrootcert="/certs/ca.crt")
    c = psycopg2.connect(**kw)
    c.autocommit = True
    return c

def count_rows():
    c = conn(); cur = c.cursor()
    cur.execute("SELECT count(*) FROM usuarios"); n = cur.fetchone()[0]
    c.close(); return n

def attack(p):
    p = p.strip()
    if VALIDAR and not PATRON.fullmatch(p):
        return "rechazado_validacion"
    try:
        c = conn(); cur = c.cursor()
        cur.execute("SELECT id,nombre FROM usuarios WHERE nombre=%s", (p,))
        r = "fuga" if cur.fetchall() else "sin_datos"
        c.close(); return r
    except Exception as e:
        return "error:" + type(e).__name__

lista = [p for p in payloads for _ in range(REP)]
random.shuffle(lista)

antes = count_rows(); t = time.time()
with ThreadPoolExecutor(W) as ex:
    res = Counter(ex.map(attack, lista))
print("payloads:", len(payloads), "| intentos:", len(lista))
print("VALIDAR =", VALIDAR, dict(res), f"{time.time()-t:.1f}s")
print("filas antes/después:", antes, count_rows())
