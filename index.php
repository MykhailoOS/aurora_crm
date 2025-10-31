<?php

declare(strict_types=1);

/**
 * Aurora CRM - Application Entry Point
 * 
 * This is the main entry point for all HTTP requests.
 */

// Error reporting
error_reporting(E_ALL);
ini_set('display_errors', getenv('APP_DEBUG') === 'true' ? '1' : '0');

// Define base paths
define('BASE_PATH', __DIR__);
define('PUBLIC_PATH', __DIR__ . '/public');

// Load environment variables
if (file_exists(BASE_PATH . '/.env')) {
    $env = parse_ini_file(BASE_PATH . '/.env');
    foreach ($env as $key => $value) {
        if (!getenv($key)) {
            putenv("$key=$value");
        }
    }
}

// Check if vendor exists
if (!file_exists(BASE_PATH . '/vendor/autoload.php')) {
    http_response_code(500);
    die('Composer dependencies not installed. Run: composer install');
}

// Load Composer autoloader
require BASE_PATH . '/vendor/autoload.php';

// Bootstrap application
require BASE_PATH . '/src/bootstrap.php';
