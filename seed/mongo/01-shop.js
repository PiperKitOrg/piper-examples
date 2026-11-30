const shop = db.getSiblingDB("shop");

shop.customers.insertMany([
  { _id: 1, email: "ada@example.com", profile: { tier: "gold", city: "Phnom Penh" }, created_at: ISODate("2024-01-02T09:00:00Z") },
  { _id: 2, email: "grace@example.com", profile: { tier: "silver", city: "Siem Reap" }, created_at: ISODate("2024-01-03T11:30:00Z") },
  { _id: 3, email: "lin@example.com", profile: { tier: "gold", city: "Battambang" }, created_at: ISODate("2024-01-04T08:15:00Z") },
  { _id: 4, email: "sam@example.com", profile: null, created_at: ISODate("2024-01-05T16:45:00Z") },
]);

shop.orders.insertMany([
  { _id: 1, customer_id: 1, status: "paid", note: null, created_at: ISODate("2024-02-01T10:00:00Z") },
  { _id: 2, customer_id: 2, status: "shipped", note: "leave at the desk", created_at: ISODate("2024-02-02T12:00:00Z") },
  { _id: 3, customer_id: null, status: "open", note: "walk-in", created_at: ISODate("2024-02-03T15:20:00Z") },
  { _id: 4, customer_id: 3, status: "paid", note: null, created_at: ISODate("2024-02-04T09:40:00Z") },
  { _id: 5, customer_id: 1, status: "open", note: null, created_at: ISODate("2024-02-05T18:05:00Z") },
]);

shop.order_items.insertMany([
  { _id: 1, order_id: 1, sku: "MUG-01", qty: 2, unit_price: 12.5, line_total: 25 },
  { _id: 2, order_id: 1, sku: "TEA-04", qty: 1, unit_price: 8, line_total: 8 },
  { _id: 3, order_id: 2, sku: "MUG-01", qty: 1, unit_price: 12.5, line_total: 12.5 },
  { _id: 4, order_id: 3, sku: "POSTER-2", qty: 3, unit_price: 6, line_total: 18 },
  { _id: 5, order_id: 4, sku: "TEA-04", qty: 4, unit_price: 8, line_total: 32 },
  { _id: 6, order_id: 4, sku: "MUG-01", qty: 1, unit_price: 12.5, line_total: 12.5 },
  { _id: 7, order_id: 5, sku: "POSTER-2", qty: 1, unit_price: 6, line_total: 6 },
  { _id: 8, order_id: 5, sku: "TEA-04", qty: 2, unit_price: 8, line_total: 16 },
]);

shop.customers.createIndex({ email: 1 }, { unique: true });
shop.orders.createIndex({ customer_id: 1 });
shop.order_items.createIndex({ order_id: 1 });
