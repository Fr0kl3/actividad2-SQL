\getenv email_key EMAIL_ENC_KEY

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS pgaudit;

CREATE TABLE IF NOT EXISTS usuarios (
  id        SERIAL PRIMARY KEY,
  nombre    VARCHAR(50) NOT NULL,
  email_enc BYTEA NOT NULL,
  password  VARCHAR(100) NOT NULL
);

INSERT INTO usuarios (nombre, email_enc, password) VALUES
  ('alice', pgp_sym_encrypt('alice@tienda.test', :'email_key'), crypt('alice123', gen_salt('bf'))),
  ('bob',   pgp_sym_encrypt('bob@tienda.test',   :'email_key'), crypt('bob456',   gen_salt('bf'))),
  ('carol', pgp_sym_encrypt('carol@tienda.test', :'email_key'), crypt('carol789', gen_salt('bf')));

REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO appuser;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
GRANT SELECT, INSERT ON usuarios TO appuser;
GRANT USAGE, SELECT ON SEQUENCE usuarios_id_seq TO appuser;
