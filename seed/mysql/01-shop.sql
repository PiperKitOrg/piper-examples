CREATE DATABASE IF NOT EXISTS shop_dst;
GRANT ALL ON shop_dst.* TO 'playground'@'%';

USE shop;

CREATE TABLE customers (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  email VARCHAR(255) NOT NULL,
  profile JSON NULL,
  created_at DATETIME NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY customers_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orders (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NULL,
  status ENUM('open', 'paid', 'shipped') NOT NULL,
  note VARCHAR(255) NULL,
  created_at DATETIME NOT NULL,
  PRIMARY KEY (id),
  KEY orders_customer (customer_id),
  CONSTRAINT orders_customer_fk FOREIGN KEY (customer_id) REFERENCES customers (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE order_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  sku VARCHAR(64) NOT NULL,
  qty INT NOT NULL,
  unit_price DECIMAL(10, 2) NOT NULL,
  line_total DECIMAL(10, 2) GENERATED ALWAYS AS (qty * unit_price) STORED,
  PRIMARY KEY (id),
  KEY order_items_order (order_id),
  CONSTRAINT order_items_order_fk FOREIGN KEY (order_id) REFERENCES orders (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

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
