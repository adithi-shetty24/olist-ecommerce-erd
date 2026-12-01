# Olist E-Commerce Dataset — ERD & Data Quality Notes

# 1. Table Grain ("One Row = ...") & Row Counts
orders (`99,441` rows): One row = one customer order placed on Olist.
customers (`99,441` rows): One row = one order-level customer record (`96,096` unique actual people).
order_items (`112,650` rows): One row = one individual product line item inside an order.
order_payments (`103,886` rows): One row = one payment transaction/method used for an order.
order_reviews (`99,224` rows): One row = one customer satisfaction survey/review tied to an order.
products (`32,951` rows): One row = one unique product listed in the Olist catalog.
sellers (`3,095` rows): One row = one merchant/seller registered on Olist.
product_category_name_translation (`71` rows): One row = one Portuguese-to-English category mapping.
geolocation (`1,000,163` rows): One row = one latitude/longitude coordinate sample for a Brazilian 5-digit zip code prefix.

# 2. Primary Keys & SQL Proof
orders: `order_id` — Proved via `COUNT(*) = COUNT(DISTINCT order_id) = 99,441`.
customers: `customer_id` — Proved via `COUNT(*) = COUNT(DISTINCT customer_id) = 99,441`.
sellers: `seller_id` — Proved via `COUNT(*) = COUNT(DISTINCT seller_id) = 3,095`.
products: `product_id` — Proved via `COUNT(*) = COUNT(DISTINCT product_id) = 32,951`.
product_category_name_translation: `product_category_name` — Proved via `COUNT(*) = COUNT(DISTINCT product_category_name) = 71`.
order_items: Composite PK `(order_id, order_item_id)` — `GROUP BY order_id, order_item_id HAVING COUNT(*) > 1` returns `0` rows.
order_payments: Composite PK `(order_id, payment_sequential)` — `GROUP BY order_id, payment_sequential HAVING COUNT(*) > 1` returns `0` rows.
order_reviews: Composite PK `(review_id, order_id)` — `review_id` alone has 814 duplicates, but `(review_id, order_id)` returns `0` duplicates.
geolocation: **No Primary Key** — Contains 1,000,163 rows for only ~19,015 distinct zip code prefixes because multiple street-level coordinates map to the same 5-digit prefix.

# 3. Surprises & Data-Quality Issues Found
1. `customer_id` vs `customer_unique_id`: `orders` and `customers` have a 1-to-1 relationship (`99,441` rows each). Olist generates a new `customer_id` for every single order, while `customer_unique_id` (`96,096` unique values) tracks repeat customers across multiple orders.
2. Duplicate `review_id` in `order_reviews`: When a customer buys items from multiple sellers in one checkout, Olist splits it into separate `order_id`s, and a single review survey creates multiple rows with the same `review_id` linked to different `order_id`s.
3. Geolocation Many-to-Many Trap: Joining `customers` or `sellers` directly to `geolocation` on `zip_code_prefix` multiplies row counts (fan-out) because `geolocation` is not deduplicated by zip prefix. It must be grouped by zip prefix (e.g., `AVG(lat)`, `AVG(lng)`) before joining.
4. Missing Category Translations: `610` products have `NULL` in `product_category_name`, and `13` products belong to two categories (`pc_gamer` and `portateis_cozinha_e_preparadores_de_alimentos`) that are missing from `product_category_name_translation` (so `LEFT JOIN` must be used instead of `INNER JOIN`).
5. Spelling Typos in Source CSV: In `products`, the columns are spelled `product_name_lenght` and `product_description_lenght` ("lenght" instead of "length").
