
-- =====================================================
-- OLIST PROJECT: STAGING SCHEMA
-- Purpose: Temporary landing area for original CSV data
-- All columns are TEXT to preserve raw source values
-- =====================================================

CREATE SCHEMA IF NOT EXISTS staging;


-- 1. CUSTOMERS
CREATE TABLE staging.stg_customers (
    customer_id TEXT,
    customer_unique_id TEXT,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);


-- 2. GEOLOCATION
CREATE TABLE staging.stg_geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat TEXT,
    geolocation_lng TEXT,
    geolocation_city TEXT,
    geolocation_state TEXT
);


-- 3. ORDER ITEMS
CREATE TABLE staging.stg_order_items (
    order_id TEXT,
    order_item_id TEXT,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TEXT,
    price TEXT,
    freight_value TEXT
);


-- 4. PAYMENTS
CREATE TABLE staging.stg_payments (
    order_id TEXT,
    payment_sequential TEXT,
    payment_type TEXT,
    payment_installments TEXT,
    payment_value TEXT
);


-- 5. REVIEWS
CREATE TABLE staging.stg_reviews (
    review_id TEXT,
    order_id TEXT,
    review_score TEXT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TEXT,
    review_answer_timestamp TEXT
);


-- 6. ORDERS
CREATE TABLE staging.stg_orders (
    order_id TEXT,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT
);


-- 7. PRODUCTS
CREATE TABLE staging.stg_products (
    product_id TEXT,
    product_category_name TEXT,
    product_name_lenght TEXT,
    product_description_lenght TEXT,
    product_photos_qty TEXT,
    product_weight_g TEXT,
    product_length_cm TEXT,
    product_height_cm TEXT,
    product_width_cm TEXT
);


-- 8. SELLERS
CREATE TABLE staging.stg_sellers (
    seller_id TEXT,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
);


-- 9. CATEGORY TRANSLATION
CREATE TABLE staging.stg_category_translation (
    product_category_name TEXT,
    product_category_name_english TEXT
);
