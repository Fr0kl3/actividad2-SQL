REVOKE ALL PRIVILEGES ON tienda.* FROM 'app'@'%';
GRANT SELECT,INSERT,UPDATE,DELETE ON tienda.* TO 'app'@'%';
USE tienda;
CREATE TABLE IF NOT EXISTS usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL,
  password VARCHAR(100) NOT NULL
);

INSERT INTO usuarios (nombre, email, password) VALUES
  ('alice', 'alice@tienda.test', 'alice123'),
  ('bob',   'bob@tienda.test',   'bob456'),
  ('carol', 'carol@tienda.test', 'carol789');
