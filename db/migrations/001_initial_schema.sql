-- Aurora CRM - Initial Database Schema
-- MySQL 8.x+ Required
-- Character Set: utf8mb4 (full Unicode support)
-- Engine: InnoDB (transactions, foreign keys)
-- Normalization: 3NF

-- Database configuration
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================================
-- CORE USER MANAGEMENT
-- ============================================================================

CREATE TABLE IF NOT EXISTS `roles` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `slug` VARCHAR(100) NOT NULL UNIQUE,
    `permissions` JSON NOT NULL COMMENT 'Permission array',
    `level` TINYINT UNSIGNED NOT NULL DEFAULT 10 COMMENT '1-100, higher = more privilege',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_level` (`level`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teams` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(150) NOT NULL,
    `leader_id` BIGINT UNSIGNED NULL,
    `description` TEXT NULL,
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_leader` (`leader_id`),
    INDEX `idx_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `users` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `email` VARCHAR(255) NOT NULL UNIQUE,
    `password_hash` VARCHAR(255) NOT NULL COMMENT 'Argon2id or bcrypt',
    `first_name` VARCHAR(100) NOT NULL,
    `last_name` VARCHAR(100) NOT NULL,
    `telegram_id` BIGINT NULL UNIQUE,
    `status` ENUM('active', 'inactive', 'suspended') NOT NULL DEFAULT 'active',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `created_by` BIGINT UNSIGNED NULL,
    INDEX `idx_email` (`email`),
    INDEX `idx_telegram_id` (`telegram_id`),
    INDEX `idx_status` (`status`),
    INDEX `idx_created_at` (`created_at`),
    FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_role` (
    `user_id` BIGINT UNSIGNED NOT NULL,
    `role_id` INT UNSIGNED NOT NULL,
    `assigned_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `assigned_by` BIGINT UNSIGNED NULL,
    PRIMARY KEY (`user_id`, `role_id`),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`role_id`) REFERENCES `roles`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`assigned_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_team` (
    `user_id` BIGINT UNSIGNED NOT NULL,
    `team_id` INT UNSIGNED NOT NULL,
    `role` ENUM('member', 'lead') NOT NULL DEFAULT 'member',
    `joined_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`user_id`, `team_id`),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`team_id`) REFERENCES `teams`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add FK for team leader after users table exists
ALTER TABLE `teams` ADD FOREIGN KEY (`leader_id`) REFERENCES `users`(`id`) ON DELETE SET NULL;

-- ============================================================================
-- CRM CORE ENTITIES
-- ============================================================================

CREATE TABLE IF NOT EXISTS `account_types` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `industries` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `accounts` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(255) NOT NULL,
    `type_id` INT UNSIGNED NULL,
    `industry_id` INT UNSIGNED NULL,
    `website` VARCHAR(255) NULL,
    `phone` VARCHAR(50) NULL,
    `email` VARCHAR(255) NULL,
    `address` TEXT NULL,
    `owner_id` BIGINT UNSIGNED NOT NULL,
    `parent_account_id` BIGINT UNSIGNED NULL,
    `status` ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_name` (`name`),
    INDEX `idx_owner` (`owner_id`),
    INDEX `idx_status` (`status`),
    INDEX `idx_created_at` (`created_at`),
    FOREIGN KEY (`type_id`) REFERENCES `account_types`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`industry_id`) REFERENCES `industries`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`owner_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`parent_account_id`) REFERENCES `accounts`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `contact_sources` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `contacts` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `account_id` BIGINT UNSIGNED NULL,
    `first_name` VARCHAR(100) NOT NULL,
    `last_name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(255) NULL UNIQUE,
    `phone` VARCHAR(50) NULL,
    `mobile` VARCHAR(50) NULL,
    `position` VARCHAR(150) NULL,
    `telegram_username` VARCHAR(100) NULL,
    `source_id` INT UNSIGNED NULL,
    `owner_id` BIGINT UNSIGNED NOT NULL,
    `status` ENUM('active', 'inactive', 'bounced') NOT NULL DEFAULT 'active',
    `do_not_contact` BOOLEAN NOT NULL DEFAULT FALSE,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_account` (`account_id`),
    INDEX `idx_name` (`first_name`, `last_name`),
    INDEX `idx_email` (`email`),
    INDEX `idx_telegram` (`telegram_username`),
    INDEX `idx_owner` (`owner_id`),
    INDEX `idx_status` (`status`),
    FOREIGN KEY (`account_id`) REFERENCES `accounts`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`source_id`) REFERENCES `contact_sources`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`owner_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lead_sources` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lead_statuses` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL UNIQUE,
    `color` VARCHAR(7) NULL COMMENT 'Hex color code',
    `order` INT NOT NULL DEFAULT 0,
    INDEX `idx_order` (`order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `leads` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `first_name` VARCHAR(100) NOT NULL,
    `last_name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(255) NULL,
    `phone` VARCHAR(50) NULL,
    `company` VARCHAR(255) NULL,
    `source_id` INT UNSIGNED NULL,
    `status_id` INT UNSIGNED NOT NULL,
    `score` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0-100',
    `owner_id` BIGINT UNSIGNED NOT NULL,
    `converted_to_contact_id` BIGINT UNSIGNED NULL,
    `converted_at` DATETIME NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_email` (`email`),
    INDEX `idx_owner` (`owner_id`),
    INDEX `idx_status` (`status_id`),
    INDEX `idx_score` (`score`),
    INDEX `idx_created_at` (`created_at`),
    FOREIGN KEY (`source_id`) REFERENCES `lead_sources`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`status_id`) REFERENCES `lead_statuses`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`owner_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`converted_to_contact_id`) REFERENCES `contacts`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- DEALS & PIPELINE
-- ============================================================================

CREATE TABLE IF NOT EXISTS `pipelines` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(150) NOT NULL UNIQUE,
    `is_default` BOOLEAN NOT NULL DEFAULT FALSE,
    `order` INT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_order` (`order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `pipeline_stages` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `pipeline_id` INT UNSIGNED NOT NULL,
    `name` VARCHAR(150) NOT NULL,
    `order` INT NOT NULL DEFAULT 0,
    `probability` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0-100',
    `stage_type` ENUM('open', 'won', 'lost') NOT NULL DEFAULT 'open',
    `color` VARCHAR(7) NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_pipeline_order` (`pipeline_id`, `order`),
    FOREIGN KEY (`pipeline_id`) REFERENCES `pipelines`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `deals` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `pipeline_id` INT UNSIGNED NOT NULL,
    `stage_id` INT UNSIGNED NOT NULL,
    `account_id` BIGINT UNSIGNED NULL,
    `contact_id` BIGINT UNSIGNED NULL,
    `title` VARCHAR(255) NOT NULL,
    `amount` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `currency` CHAR(3) NOT NULL DEFAULT 'USD',
    `probability` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `expected_close_date` DATE NULL,
    `actual_close_date` DATE NULL,
    `owner_id` BIGINT UNSIGNED NOT NULL,
    `status` ENUM('open', 'won', 'lost', 'abandoned') NOT NULL DEFAULT 'open',
    `description` TEXT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `updated_by` BIGINT UNSIGNED NULL,
    INDEX `idx_pipeline_stage` (`pipeline_id`, `stage_id`),
    INDEX `idx_account` (`account_id`),
    INDEX `idx_contact` (`contact_id`),
    INDEX `idx_owner` (`owner_id`),
    INDEX `idx_status` (`status`),
    INDEX `idx_close_date` (`expected_close_date`),
    INDEX `idx_amount` (`amount`),
    FOREIGN KEY (`pipeline_id`) REFERENCES `pipelines`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`stage_id`) REFERENCES `pipeline_stages`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`account_id`) REFERENCES `accounts`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`contact_id`) REFERENCES `contacts`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`owner_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`updated_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- ACTIVITIES
-- ============================================================================

CREATE TABLE IF NOT EXISTS `activity_types` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(50) NOT NULL UNIQUE,
    `icon` VARCHAR(50) NULL,
    `color` VARCHAR(7) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `activities` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `type_id` INT UNSIGNED NOT NULL,
    `subject` VARCHAR(255) NOT NULL,
    `description` TEXT NULL,
    `related_to_type` ENUM('account', 'contact', 'lead', 'deal') NULL,
    `related_to_id` BIGINT UNSIGNED NULL,
    `assigned_to` BIGINT UNSIGNED NOT NULL,
    `due_date` DATETIME NULL,
    `status` ENUM('pending', 'completed', 'cancelled') NOT NULL DEFAULT 'pending',
    `priority` ENUM('low', 'normal', 'high', 'urgent') NOT NULL DEFAULT 'normal',
    `duration_minutes` INT NULL,
    `completed_at` DATETIME NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `created_by` BIGINT UNSIGNED NOT NULL,
    INDEX `idx_type` (`type_id`),
    INDEX `idx_assigned` (`assigned_to`, `status`),
    INDEX `idx_due_date` (`due_date`),
    INDEX `idx_related` (`related_to_type`, `related_to_id`),
    INDEX `idx_status` (`status`),
    FOREIGN KEY (`type_id`) REFERENCES `activity_types`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`assigned_to`) REFERENCES `users`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- PRODUCTS & PRICING
-- ============================================================================

CREATE TABLE IF NOT EXISTS `product_categories` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(150) NOT NULL UNIQUE,
    `parent_id` INT UNSIGNED NULL,
    FOREIGN KEY (`parent_id`) REFERENCES `product_categories`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `products` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(255) NOT NULL,
    `sku` VARCHAR(100) NOT NULL UNIQUE,
    `category_id` INT UNSIGNED NULL,
    `description` TEXT NULL,
    `price` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `cost` DECIMAL(15,2) NULL,
    `currency` CHAR(3) NOT NULL DEFAULT 'USD',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_name` (`name`),
    INDEX `idx_sku` (`sku`),
    INDEX `idx_category` (`category_id`),
    INDEX `idx_active` (`is_active`),
    FOREIGN KEY (`category_id`) REFERENCES `product_categories`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `deal_products` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `deal_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `quantity` INT NOT NULL DEFAULT 1,
    `unit_price` DECIMAL(15,2) NOT NULL,
    `discount` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    `total` DECIMAL(15,2) NOT NULL,
    INDEX `idx_deal` (`deal_id`),
    FOREIGN KEY (`deal_id`) REFERENCES `deals`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- QUOTES & INVOICES
-- ============================================================================

CREATE TABLE IF NOT EXISTS `quotes` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `quote_number` VARCHAR(50) NOT NULL UNIQUE,
    `account_id` BIGINT UNSIGNED NOT NULL,
    `contact_id` BIGINT UNSIGNED NULL,
    `deal_id` BIGINT UNSIGNED NULL,
    `subtotal` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `tax` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `total` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `currency` CHAR(3) NOT NULL DEFAULT 'USD',
    `valid_until` DATE NULL,
    `status` ENUM('draft', 'sent', 'accepted', 'rejected', 'expired') NOT NULL DEFAULT 'draft',
    `terms` TEXT NULL,
    `owner_id` BIGINT UNSIGNED NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_quote_number` (`quote_number`),
    INDEX `idx_account` (`account_id`),
    INDEX `idx_deal` (`deal_id`),
    INDEX `idx_status` (`status`),
    FOREIGN KEY (`account_id`) REFERENCES `accounts`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`contact_id`) REFERENCES `contacts`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`deal_id`) REFERENCES `deals`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`owner_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `quote_items` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `quote_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NULL,
    `description` VARCHAR(500) NOT NULL,
    `quantity` INT NOT NULL DEFAULT 1,
    `unit_price` DECIMAL(15,2) NOT NULL,
    `discount` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    `total` DECIMAL(15,2) NOT NULL,
    `order` INT NOT NULL DEFAULT 0,
    INDEX `idx_quote` (`quote_id`),
    INDEX `idx_order` (`quote_id`, `order`),
    FOREIGN KEY (`quote_id`) REFERENCES `quotes`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `invoices` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `invoice_number` VARCHAR(50) NOT NULL UNIQUE,
    `quote_id` BIGINT UNSIGNED NULL,
    `account_id` BIGINT UNSIGNED NOT NULL,
    `contact_id` BIGINT UNSIGNED NULL,
    `subtotal` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `tax` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `total` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    `currency` CHAR(3) NOT NULL DEFAULT 'USD',
    `issue_date` DATE NOT NULL,
    `due_date` DATE NOT NULL,
    `status` ENUM('draft', 'sent', 'paid', 'overdue', 'cancelled') NOT NULL DEFAULT 'draft',
    `paid_at` DATETIME NULL,
    `payment_notes` TEXT NULL,
    `owner_id` BIGINT UNSIGNED NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_invoice_number` (`invoice_number`),
    INDEX `idx_account` (`account_id`),
    INDEX `idx_status` (`status`),
    INDEX `idx_due_date` (`due_date`),
    FOREIGN KEY (`quote_id`) REFERENCES `quotes`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`account_id`) REFERENCES `accounts`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`contact_id`) REFERENCES `contacts`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`owner_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `invoice_items` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `invoice_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NULL,
    `description` VARCHAR(500) NOT NULL,
    `quantity` INT NOT NULL DEFAULT 1,
    `unit_price` DECIMAL(15,2) NOT NULL,
    `total` DECIMAL(15,2) NOT NULL,
    `order` INT NOT NULL DEFAULT 0,
    INDEX `idx_invoice` (`invoice_id`),
    INDEX `idx_order` (`invoice_id`, `order`),
    FOREIGN KEY (`invoice_id`) REFERENCES `invoices`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TELEGRAM INTEGRATION
-- ============================================================================

CREATE TABLE IF NOT EXISTS `telegram_accounts` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT UNSIGNED NOT NULL UNIQUE,
    `telegram_user_id` BIGINT NOT NULL UNIQUE,
    `username` VARCHAR(100) NULL,
    `first_name` VARCHAR(100) NULL,
    `last_name` VARCHAR(100) NULL,
    `photo_url` VARCHAR(500) NULL,
    `auth_date` DATETIME NOT NULL,
    `hash` VARCHAR(64) NOT NULL COMMENT 'HMAC-SHA256 signature',
    `is_verified` BOOLEAN NOT NULL DEFAULT TRUE,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_telegram_user` (`telegram_user_id`),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telegram_chats` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `telegram_chat_id` BIGINT NOT NULL UNIQUE,
    `chat_type` ENUM('private', 'group', 'supergroup', 'channel') NOT NULL,
    `linked_contact_id` BIGINT UNSIGNED NULL,
    `linked_account_id` BIGINT UNSIGNED NULL,
    `title` VARCHAR(255) NULL,
    `username` VARCHAR(100) NULL,
    `metadata` JSON NULL COMMENT 'Additional Telegram data',
    `first_message_at` DATETIME NULL,
    `last_message_at` DATETIME NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_telegram_chat` (`telegram_chat_id`),
    INDEX `idx_contact` (`linked_contact_id`),
    INDEX `idx_account` (`linked_account_id`),
    FOREIGN KEY (`linked_contact_id`) REFERENCES `contacts`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`linked_account_id`) REFERENCES `accounts`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `telegram_messages` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `chat_id` BIGINT UNSIGNED NOT NULL,
    `telegram_message_id` BIGINT NOT NULL,
    `from_telegram_user_id` BIGINT NULL,
    `to_telegram_user_id` BIGINT NULL,
    `text` TEXT NULL,
    `message_type` ENUM('text', 'photo', 'document', 'voice', 'video', 'sticker', 'location', 'contact', 'other') NOT NULL DEFAULT 'text',
    `direction` ENUM('inbound', 'outbound') NOT NULL,
    `raw_data` JSON NULL COMMENT 'Full Telegram payload',
    `message_date` DATETIME NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_chat` (`chat_id`, `message_date`),
    INDEX `idx_telegram_message` (`telegram_message_id`),
    INDEX `idx_from_user` (`from_telegram_user_id`),
    INDEX `idx_date` (`message_date`),
    FOREIGN KEY (`chat_id`) REFERENCES `telegram_chats`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- AUTOMATION & WEBHOOKS
-- ============================================================================

CREATE TABLE IF NOT EXISTS `automations` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(255) NOT NULL,
    `entity_type` ENUM('lead', 'contact', 'account', 'deal', 'activity') NOT NULL,
    `trigger_type` ENUM('create', 'update', 'stage_change', 'time_based', 'field_change') NOT NULL,
    `conditions` JSON NULL COMMENT 'Match criteria',
    `actions` JSON NOT NULL COMMENT 'Actions to execute',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
    `execution_order` INT NOT NULL DEFAULT 0,
    `created_by` BIGINT UNSIGNED NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_entity_trigger` (`entity_type`, `trigger_type`, `is_active`),
    INDEX `idx_order` (`execution_order`),
    FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `automation_logs` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `automation_id` BIGINT UNSIGNED NOT NULL,
    `entity_type` ENUM('lead', 'contact', 'account', 'deal', 'activity') NOT NULL,
    `entity_id` BIGINT UNSIGNED NOT NULL,
    `success` BOOLEAN NOT NULL,
    `error_message` TEXT NULL,
    `context` JSON NULL COMMENT 'Input data snapshot',
    `executed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_automation` (`automation_id`, `executed_at`),
    INDEX `idx_entity` (`entity_type`, `entity_id`),
    FOREIGN KEY (`automation_id`) REFERENCES `automations`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `webhooks` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(255) NOT NULL,
    `url` VARCHAR(500) NOT NULL,
    `trigger_event` VARCHAR(100) NOT NULL COMMENT 'e.g., deal.won, contact.created',
    `secret` VARCHAR(255) NULL COMMENT 'For HMAC signature',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
    `retry_count` TINYINT UNSIGNED NOT NULL DEFAULT 3,
    `last_triggered_at` DATETIME NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_event_active` (`trigger_event`, `is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `webhook_logs` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `webhook_id` BIGINT UNSIGNED NOT NULL,
    `http_status` SMALLINT NULL,
    `request_body` TEXT NULL,
    `response_body` TEXT NULL,
    `error_message` TEXT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_webhook` (`webhook_id`, `created_at`),
    FOREIGN KEY (`webhook_id`) REFERENCES `webhooks`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CUSTOM FIELDS
-- ============================================================================

CREATE TABLE IF NOT EXISTS `custom_fields` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `entity_type` ENUM('account', 'contact', 'lead', 'deal') NOT NULL,
    `field_name` VARCHAR(100) NOT NULL,
    `field_label` VARCHAR(150) NOT NULL,
    `field_type` ENUM('text', 'number', 'date', 'select', 'multi_select', 'boolean', 'textarea') NOT NULL,
    `options` JSON NULL COMMENT 'For select/multi_select fields',
    `is_required` BOOLEAN NOT NULL DEFAULT FALSE,
    `order` INT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY `uk_entity_field` (`entity_type`, `field_name`),
    INDEX `idx_entity_order` (`entity_type`, `order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `custom_field_values` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `custom_field_id` INT UNSIGNED NOT NULL,
    `entity_id` BIGINT UNSIGNED NOT NULL,
    `field_value` TEXT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `uk_field_entity` (`custom_field_id`, `entity_id`),
    INDEX `idx_entity` (`entity_id`),
    FOREIGN KEY (`custom_field_id`) REFERENCES `custom_fields`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- DOCUMENTS & FILES
-- ============================================================================

CREATE TABLE IF NOT EXISTS `documents` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `filename` VARCHAR(255) NOT NULL COMMENT 'Stored filename',
    `original_filename` VARCHAR(255) NOT NULL,
    `mime_type` VARCHAR(100) NULL,
    `file_size` BIGINT UNSIGNED NOT NULL COMMENT 'Size in bytes',
    `storage_path` VARCHAR(500) NOT NULL,
    `related_to_type` ENUM('account', 'contact', 'lead', 'deal', 'quote', 'invoice', 'activity') NULL,
    `related_to_id` BIGINT UNSIGNED NULL,
    `uploaded_by` BIGINT UNSIGNED NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_related` (`related_to_type`, `related_to_id`),
    INDEX `idx_uploaded_by` (`uploaded_by`),
    FOREIGN KEY (`uploaded_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- AUDIT & SECURITY
-- ============================================================================

CREATE TABLE IF NOT EXISTS `audit_log` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT UNSIGNED NULL COMMENT 'NULL for system actions',
    `entity_type` VARCHAR(50) NOT NULL,
    `entity_id` BIGINT UNSIGNED NOT NULL,
    `action` ENUM('create', 'update', 'delete', 'view') NOT NULL,
    `old_values` JSON NULL COMMENT 'Before change',
    `new_values` JSON NULL COMMENT 'After change',
    `ip_address` VARCHAR(45) NULL,
    `user_agent` VARCHAR(500) NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_user` (`user_id`, `created_at`),
    INDEX `idx_entity` (`entity_type`, `entity_id`, `created_at`),
    INDEX `idx_action` (`action`, `created_at`),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `sessions` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `session_token` VARCHAR(255) NOT NULL UNIQUE,
    `refresh_token` VARCHAR(255) NULL UNIQUE,
    `expires_at` DATETIME NOT NULL,
    `ip_address` VARCHAR(45) NULL,
    `user_agent` VARCHAR(500) NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_activity_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_user` (`user_id`),
    INDEX `idx_session_token` (`session_token`),
    INDEX `idx_expires` (`expires_at`),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- EMAIL & TEMPLATES
-- ============================================================================

CREATE TABLE IF NOT EXISTS `email_templates` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(150) NOT NULL UNIQUE,
    `subject` VARCHAR(255) NOT NULL,
    `body_html` TEXT NULL,
    `body_text` TEXT NULL,
    `variables` JSON NULL COMMENT 'Available merge fields',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `email_logs` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT UNSIGNED NULL,
    `to_email` VARCHAR(255) NOT NULL,
    `subject` VARCHAR(255) NULL,
    `status` ENUM('sent', 'failed', 'bounced') NOT NULL,
    `template_id` INT UNSIGNED NULL,
    `error_message` TEXT NULL,
    `sent_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_user` (`user_id`, `sent_at`),
    INDEX `idx_status` (`status`, `sent_at`),
    INDEX `idx_to_email` (`to_email`),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`template_id`) REFERENCES `email_templates`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SYSTEM CONFIGURATION
-- ============================================================================

CREATE TABLE IF NOT EXISTS `system_settings` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `setting_key` VARCHAR(100) NOT NULL UNIQUE,
    `setting_value` TEXT NULL,
    `value_type` ENUM('string', 'integer', 'boolean', 'json') NOT NULL DEFAULT 'string',
    `description` TEXT NULL,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `updated_by` BIGINT UNSIGNED NULL,
    FOREIGN KEY (`updated_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SEED DATA
-- ============================================================================

-- Default roles
INSERT INTO `roles` (`name`, `slug`, `permissions`, `level`) VALUES
('Administrator', 'admin', '["*"]', 100),
('Manager', 'manager', '["users.view", "users.create", "accounts.*", "contacts.*", "deals.*", "leads.*", "activities.*", "reports.*", "teams.manage"]', 80),
('Sales', 'sales', '["accounts.*", "contacts.*", "deals.*", "leads.*", "activities.*", "reports.own"]', 50),
('Support', 'support', '["contacts.view", "contacts.update", "activities.*", "accounts.view"]', 30),
('Read Only', 'readonly', '["*.view"]', 10);

-- Default activity types
INSERT INTO `activity_types` (`name`, `icon`, `color`) VALUES
('Call', 'phone', '#3B82F6'),
('Meeting', 'calendar', '#10B981'),
('Task', 'check-square', '#F59E0B'),
('Email', 'mail', '#8B5CF6'),
('Note', 'file-text', '#6B7280');

-- Default lead sources
INSERT INTO `lead_sources` (`name`) VALUES
('Website'), ('Telegram'), ('Referral'), ('Cold Call'), ('Trade Show'), ('Partner'), ('Import'), ('API');

-- Default contact sources
INSERT INTO `contact_sources` (`name`) VALUES
('Website'), ('Telegram'), ('Referral'), ('Import'), ('API'), ('Manual Entry');

-- Default lead statuses
INSERT INTO `lead_statuses` (`name`, `color`, `order`) VALUES
('New', '#3B82F6', 1),
('Contacted', '#8B5CF6', 2),
('Qualified', '#10B981', 3),
('Unqualified', '#EF4444', 4),
('Converted', '#059669', 5);

-- Default account types
INSERT INTO `account_types` (`name`) VALUES
('Customer'), ('Partner'), ('Vendor'), ('Competitor'), ('Investor');

-- Default industries
INSERT INTO `industries` (`name`) VALUES
('Technology'), ('Finance'), ('Healthcare'), ('Manufacturing'), ('Retail'), ('Education'), ('Real Estate'), ('Other');

-- Default product categories
INSERT INTO `product_categories` (`name`, `parent_id`) VALUES
('Software', NULL),
('Hardware', NULL),
('Services', NULL),
('Consulting', 3);

-- Default pipeline
INSERT INTO `pipelines` (`name`, `is_default`, `order`) VALUES
('Standard Sales Pipeline', TRUE, 1);

-- Default pipeline stages
INSERT INTO `pipeline_stages` (`pipeline_id`, `name`, `order`, `probability`, `stage_type`, `color`) VALUES
(1, 'Qualification', 1, 10, 'open', '#3B82F6'),
(1, 'Needs Analysis', 2, 25, 'open', '#8B5CF6'),
(1, 'Proposal', 3, 50, 'open', '#F59E0B'),
(1, 'Negotiation', 4, 75, 'open', '#10B981'),
(1, 'Closed Won', 5, 100, 'won', '#059669'),
(1, 'Closed Lost', 6, 0, 'lost', '#EF4444');

-- Default system settings
INSERT INTO `system_settings` (`setting_key`, `setting_value`, `value_type`, `description`) VALUES
('app_name', 'Aurora CRM', 'string', 'Application name'),
('app_timezone', 'UTC', 'string', 'Default timezone'),
('app_currency', 'USD', 'string', 'Default currency'),
('telegram_bot_token', '', 'string', 'Telegram bot token for webhook'),
('telegram_webhook_url', '', 'string', 'Telegram webhook URL'),
('session_lifetime', '900', 'integer', 'Session lifetime in seconds (15 min)'),
('refresh_token_lifetime', '604800', 'integer', 'Refresh token lifetime in seconds (7 days)'),
('password_min_length', '12', 'integer', 'Minimum password length'),
('enable_telegram_login', 'false', 'boolean', 'Enable Telegram Login Widget'),
('enable_automations', 'true', 'boolean', 'Enable automation engine');

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- OPTIMIZATION NOTES
-- ============================================================================
-- 1. All foreign keys have corresponding indexes for JOIN performance
-- 2. Composite indexes on frequently queried column combinations
-- 3. Covering indexes for common SELECT queries
-- 4. Date/timestamp fields indexed for time-range queries
-- 5. Status/enum fields indexed for filtering
-- 6. Consider partitioning large tables (audit_log, telegram_messages) by date
-- 7. Regular ANALYZE TABLE to update statistics
-- 8. Monitor slow query log and add indexes as needed
-- 9. Connection pooling recommended for production
-- 10. Consider read replicas for heavy reporting workloads
