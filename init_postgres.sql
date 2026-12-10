GRANT SELECT,INSERT,UPDATE,DELETE ON ALL TABLES IN SCHEMA public TO appuser;
GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA public TO appuser;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT,INSERT,UPDATE,DELETE ON TABLES TO appuser;
CREATE TABLE IF NOT EXISTS usuarios (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(100) NOT NULL
);

INSERT INTO usuarios (nombre, email, password) VALUES
  ('alice', 'alice@tienda.test', 'alice123'),
  ('bob',   'bob@tienda.test',   'bob456'),
  ('carol', 'carol@tienda.test', 'carol789');
