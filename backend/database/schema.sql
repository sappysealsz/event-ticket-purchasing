-- Eventeny Database Schema
-- MySQL 8.x
-- Run: mysql -u root -p < database/schema.sql

CREATE DATABASE IF NOT EXISTS eventeny
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE eventeny;

-- ─────────────────────────────────────────────────────────────────────────────
-- users
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id            INT          NOT NULL AUTO_INCREMENT,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────────────────────────────────────────
-- events
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS events (
    id          INT           NOT NULL AUTO_INCREMENT,
    title       VARCHAR(200)  NOT NULL,
    description TEXT,
    location    VARCHAR(255),
    event_date  DATETIME      NOT NULL,
    image_url   VARCHAR(500),
    PRIMARY KEY (id),
    KEY idx_events_date (event_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────────────────────────────────────────
-- ticket_types
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS ticket_types (
    id        INT           NOT NULL AUTO_INCREMENT,
    event_id  INT           NOT NULL,
    name      VARCHAR(100)  NOT NULL,
    price     DECIMAL(10,2) NOT NULL,
    quantity  INT           NOT NULL DEFAULT 0,
    available INT           NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    KEY idx_tt_event (event_id),
    CONSTRAINT fk_tt_event FOREIGN KEY (event_id)
        REFERENCES events (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────────────────────────────────────────
-- orders
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
    id           INT                                    NOT NULL AUTO_INCREMENT,
    user_id      INT                                    NOT NULL,
    total_amount DECIMAL(10,2)                          NOT NULL,
    status       ENUM('pending','paid','cancelled')     NOT NULL DEFAULT 'pending',
    created_at   TIMESTAMP                              NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_orders_user (user_id),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id)
        REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────────────────────────────────────────
-- order_items
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
    id             INT           NOT NULL AUTO_INCREMENT,
    order_id       INT           NOT NULL,
    ticket_type_id INT           NOT NULL,
    quantity       INT           NOT NULL,
    unit_price     DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id),
    KEY idx_oi_order  (order_id),
    KEY idx_oi_ticket (ticket_type_id),
    CONSTRAINT fk_oi_order  FOREIGN KEY (order_id)
        REFERENCES orders (id) ON DELETE CASCADE,
    CONSTRAINT fk_oi_ticket FOREIGN KEY (ticket_type_id)
        REFERENCES ticket_types (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
