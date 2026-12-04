-- Base de datos de SensorCampus: Monitoreo ambiental del campus.
-- Se ejecuta solo la primera vez que PostgreSQL arranca con el volumen vacio.

-- Sensores
CREATE TABLE IF NOT EXISTS items (
  id        SERIAL PRIMARY KEY,
  nombre    TEXT NOT NULL,          -- Sensor
  detalle   TEXT NOT NULL,          -- Variable medida
  categoria TEXT NOT NULL,          -- Ubicación
  cantidad  NUMERIC(14,2) NOT NULL   -- Última lectura
);

-- Lecturas
CREATE TABLE IF NOT EXISTS registros (
  id      SERIAL PRIMARY KEY,
  item_id INTEGER REFERENCES items(id),
  persona TEXT NOT NULL,            -- Origen (gateway)
  monto   NUMERIC(14,2),
  fecha   TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO items (nombre, detalle, categoria, cantidad) VALUES
  ('Temperatura biblioteca', 'Temperatura (°C)', 'Biblioteca piso 2', 23.5),
  ('Humedad laboratorio', 'Humedad relativa (%)', 'Laboratorio de química', 61),
  ('CO2 auditorio', 'CO2 (ppm)', 'Auditorio principal', 780),
  ('Ruido cafetería', 'Ruido (dB)', 'Cafetería central', 68),
  ('Temperatura sala de servidores', 'Temperatura (°C)', 'Bloque de sistemas', 19.2);
