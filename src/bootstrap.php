<?php

declare(strict_types=1);

/**
 * Aurora CRM - Application Bootstrap
 */

use Aurora\Core\Application;
use Aurora\Core\Router;
use Aurora\Core\Database;
use Aurora\Core\I18n;

// Set timezone
date_default_timezone_set(getenv('APP_TIMEZONE') ?: 'UTC');

// Initialize i18n
$i18n = I18n::getInstance();
$i18n->initFromRequest();

// Start session
if (session_status() === PHP_SESSION_NONE) {
    ini_set('session.cookie_httponly', '1');
    ini_set('session.cookie_secure', getenv('APP_ENV') === 'production' ? '1' : '0');
    ini_set('session.cookie_samesite', 'Strict');
    ini_set('session.use_strict_mode', '1');
    session_name(getenv('SESSION_COOKIE_NAME') ?: 'aurora_session');
    session_start();
}

// Initialize database connection
$database = new Database(
    getenv('DB_HOST') ?: 'localhost',
    getenv('DB_PORT') ?: '3306',
    getenv('DB_DATABASE') ?: 'aurora_crm',
    getenv('DB_USERNAME') ?: 'root',
    getenv('DB_PASSWORD') ?: ''
);

// Make database available globally for controllers
$GLOBALS['database'] = $database;

// Initialize router
$router = new Router();

// Load routes
require BASE_PATH . '/src/routes/web.php';
require BASE_PATH . '/src/routes/api.php';

// Create application instance
$app = new Application($router, $database);

// Handle request
try {
    $app->run();
} catch (Throwable $e) {
    // Log error
    error_log(sprintf(
        "[%s] %s: %s in %s:%d\n",
        date('Y-m-d H:i:s'),
        get_class($e),
        $e->getMessage(),
        $e->getFile(),
        $e->getLine()
    ));

    // Show error page
    http_response_code(500);
    
    if (getenv('APP_DEBUG') === 'true') {
        echo '<h1>Application Error</h1>';
        echo '<pre>' . htmlspecialchars($e->getMessage()) . '</pre>';
        echo '<pre>' . htmlspecialchars($e->getTraceAsString()) . '</pre>';
    } else {
        echo '<h1>500 Internal Server Error</h1>';
        echo '<p>An error occurred. Please try again later.</p>';
    }
}
