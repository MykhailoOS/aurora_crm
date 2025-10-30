<?php

declare(strict_types=1);

/**
 * Aurora CRM - Application Entry Point
 * 
 * This is the main entry point for all HTTP requests.
 * All requests are routed through this file via web server configuration.
 */

// Error reporting (override in production via php.ini)
ini_set('display_errors', '0');
error_reporting(E_ALL);

// Define base paths
define('BASE_PATH', dirname(__DIR__));
define('PUBLIC_PATH', __DIR__);

// Load environment variables
if (file_exists(BASE_PATH . '/.env')) {
    $env = parse_ini_file(BASE_PATH . '/.env');
    foreach ($env as $key => $value) {
        if (!getenv($key)) {
            putenv("$key=$value");
        }
    }
}

// Load Composer autoloader
require BASE_PATH . '/vendor/autoload.php';

// Bootstrap application (to be implemented)
// require BASE_PATH . '/src/bootstrap.php';

// Placeholder response for initial setup
http_response_code(200);
header('Content-Type: application/json');

echo json_encode([
    'name' => 'Aurora CRM',
    'version' => '1.0.0',
    'status' => 'ready',
    'message' => 'Aurora CRM is successfully installed. Refer to documentation to complete setup.',
    'documentation' => [
        'architecture' => '/docs/architecture.md',
        'api' => '/docs/api/openapi.yaml',
        'security' => '/docs/security/threat-model.md',
        'telegram' => '/docs/integrations/telegram.md',
        'roadmap' => '/roadmap/roadmap.md'
    ],
    'next_steps' => [
        '1. Run database migrations: mysql < db/migrations/001_initial_schema.sql',
        '2. Configure .env file with your settings',
        '3. Generate JWT keys: openssl genrsa -out storage/keys/private.pem 2048',
        '4. Set up Telegram bot and configure webhook',
        '5. Implement application bootstrap in src/bootstrap.php',
        '6. Follow roadmap in /roadmap/roadmap.md'
    ]
], JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);
