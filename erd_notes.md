Olist Dataset - ERD Notes

1. Table Grain ("One row = ...") & Row Counts
- orders (99,441 rows): one row = one customer order.
- customers (99,441 rows): one row = one order-level customer record (96,096 unique buyers).
- order_items (112,650 rows): one row = one product item inside an order.
- order_payments (103,886 rows): one row = one payment transaction for an order.
- order_reviews (99,224 rows): one row = one customer review for an order.
- products (32,951 rows): one row = one unique product in the catalog.
- sellers (3,095 rows): one row = one registered seller.
- product_category_name_translation (71 rows): one row = one Portuguese-to-English category mapping.
- geolocation (1,000,163 rows): one row = one lat/lng coordinate for a 5-digit zip code prefix.

2. Primary Keys & How They Were Proved
- orders: order_id — Proved via COUNT(*) = COUNT(DISTINCT order_id) = 99,441.
- customers: customer_id — Proved via COUNT(*) = COUNT(DISTINCT customer_id) = 99,441.
- sellers: seller_id — Proved via COUNT(*) = COUNT(DISTINCT seller_id) = 3,095.
- products: product_id — Proved via COUNT(*) = COUNT(DISTINCT product_id) = 32,951.
- product_category_name_translation: product_category_name — Proved via COUNT(*) = COUNT(DISTINCT product_category_name) = 71.
- order_items: Composite PK (order_id, order_item_id) — Proved via GROUP BY ... HAVING COUNT(*) > 1 returning 0 duplicates.
- order_payments: Composite PK (order_id, payment_sequential) — Proved via GROUP BY ... HAVING COUNT(*) > 1 returning 0 duplicates.
- order_reviews: Composite PK (review_id, order_id) — review_id alone had 814 duplicates, while the pair returned 0 duplicates.
- geolocation: No Primary Key — 1,000,163 rows exist for ~19,015 distinct zip code prefixes.

3. Surprises & Data-Quality Issues
- Missing matches: 610 products have NULL category names and 13 products belong to 2 categories missing from the translation table (623 unmatched rows in LEFT JOIN).
- Duplicates (customer_id vs customer_unique_id): Olist creates a new customer_id for each order, so customer_unique_id (96,096) tracks repeat buyers.
- Duplicates (review_id): Multi-seller checkouts split into separate orders, linking one review_id to multiple order_ids.
- Duplicates (geolocation): Multiple lat/lng rows share the same zip_code_prefix, causing row fan-out if joined directly without grouping.
- Strange column names: In products, "length" is misspelled as product_name_lenght and product_description_lenght.

