CREATE DATABASE IF NOT EXISTS blinkit;
USE blinkit;

CREATE TABLE IF NOT EXISTS clusters (
    cluster_id INT NOT NULL AUTO_INCREMENT,
    cluster_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    PRIMARY KEY (cluster_id)
);

CREATE TABLE IF NOT EXISTS dark_stores (
    store_id INT NOT NULL AUTO_INCREMENT,
    store_name VARCHAR(100) NOT NULL,
    cluster_id INT NULL,
    pickers_on_shift INT NOT NULL,
    PRIMARY KEY (store_id),
    CONSTRAINT fk_dark_stores_cluster
        FOREIGN KEY (cluster_id) REFERENCES clusters (cluster_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS categories (
    category_id INT NOT NULL AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (category_id)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INT NOT NULL AUTO_INCREMENT,
    store_id INT NULL,
    category_id INT NULL,
    order_week INT NOT NULL,
    order_hour TINYINT UNSIGNED NOT NULL,
    day_part VARCHAR(20) NOT NULL,
    pick_minutes INT NOT NULL,
    ride_minutes INT NOT NULL,
    delivery_minutes INT NOT NULL,
    within_10_min TINYINT(1) NOT NULL,
    order_value_inr INT NOT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_store
        FOREIGN KEY (store_id) REFERENCES dark_stores (store_id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_orders_category
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE INDEX idx_orders_store_hour ON orders (store_id, order_hour);
