CREATE DATABASE shop_dst;

CREATE TYPE order_status AS ENUM ('open', 'paid', 'shipped');

CREATE TABLE customers (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  profile JSONB NULL,
  created_at TIMESTAMP NOT NULL
);

CREATE TABLE orders (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id BIGINT NULL REFERENCES customers (id),
  status order_status NOT NULL,
  note VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL
);

CREATE TABLE order_items (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id BIGINT NOT NULL REFERENCES orders (id),
  sku VARCHAR(64) NOT NULL,
  qty INT NOT NULL,
  unit_price NUMERIC(10, 2) NOT NULL,
  line_total NUMERIC(10, 2) GENERATED ALWAYS AS (qty * unit_price) STORED
);

INSERT INTO customers (email, profile, created_at) VALUES
  ('ada@example.com', '{"tier":"gold","city":"Phnom Penh"}', '2024-01-02 09:00:00'),
  ('grace@example.com', '{"tier":"silver","city":"Siem Reap"}', '2024-01-03 11:30:00'),
  ('lin@example.com', '{"tier":"gold","city":"Battambang"}', '2024-01-04 08:15:00'),
  ('sam@example.com', NULL, '2024-01-05 16:45:00');

INSERT INTO orders (customer_id, status, note, created_at) VALUES
  (1, 'paid', NULL, '2024-02-01 10:00:00'),
  (2, 'shipped', 'leave at the desk', '2024-02-02 12:00:00'),
  (NULL, 'open', 'walk-in', '2024-02-03 15:20:00'),
  (3, 'paid', NULL, '2024-02-04 09:40:00'),
  (1, 'open', NULL, '2024-02-05 18:05:00');

INSERT INTO order_items (order_id, sku, qty, unit_price) VALUES
  (1, 'MUG-01', 2, 12.50),
  (1, 'TEA-04', 1, 8.00),
  (2, 'MUG-01', 1, 12.50),
  (3, 'POSTER-2', 3, 6.00),
  (4, 'TEA-04', 4, 8.00),
  (4, 'MUG-01', 1, 12.50),
  (5, 'POSTER-2', 1, 6.00),
  (5, 'TEA-04', 2, 8.00);
