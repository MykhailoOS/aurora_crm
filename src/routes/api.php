<?php

declare(strict_types=1);

/**
 * API Routes
 */

use Aurora\Controllers\Api\AuthController;
use Aurora\Controllers\Api\UsersController;
use Aurora\Controllers\Api\ContactsController;
use Aurora\Controllers\Api\AccountsController;
use Aurora\Controllers\Api\DealsController;
use Aurora\Controllers\Api\LeadsController;
use Aurora\Controllers\Api\ActivitiesController;

// Health check
$router->get('/api/health', function ($request) {
    return \Aurora\Core\Response::json([
        'status' => 'ok',
        'timestamp' => date('c'),
        'version' => '1.0.0'
    ]);
});

// Language switching
$router->post('/api/v1/locale', function ($request) {
    $data = $request->json();
    $locale = $data['locale'] ?? 'en';
    
    $i18n = \Aurora\Core\I18n::getInstance();
    $i18n->setLocale($locale);
    
    // Set cookie for 1 year
    setcookie('locale', $locale, time() + 31536000, '/');
    
    return \Aurora\Core\Response::json([
        'locale' => $locale,
        'message' => 'Language changed successfully'
    ]);
});

$router->get('/api/v1/locales', function ($request) {
    $i18n = \Aurora\Core\I18n::getInstance();
    
    return \Aurora\Core\Response::json([
        'current' => $i18n->getLocale(),
        'supported' => $i18n->getSupportedLocales()
    ]);
});

// Authentication
$router->post('/api/v1/auth/login', [AuthController::class, 'login']);
$router->post('/api/v1/auth/refresh', [AuthController::class, 'refresh']);
$router->post('/api/v1/auth/logout', [AuthController::class, 'logout']);
$router->get('/api/v1/auth/me', [AuthController::class, 'me']);

// Users
$router->get('/api/v1/users', [UsersController::class, 'index']);
$router->post('/api/v1/users', [UsersController::class, 'store']);
$router->get('/api/v1/users/{id}', [UsersController::class, 'show']);
$router->put('/api/v1/users/{id}', [UsersController::class, 'update']);
$router->delete('/api/v1/users/{id}', [UsersController::class, 'destroy']);

// Contacts
$router->get('/api/v1/contacts', [ContactsController::class, 'index']);
$router->post('/api/v1/contacts', [ContactsController::class, 'store']);
$router->get('/api/v1/contacts/{id}', [ContactsController::class, 'show']);
$router->put('/api/v1/contacts/{id}', [ContactsController::class, 'update']);
$router->delete('/api/v1/contacts/{id}', [ContactsController::class, 'destroy']);

// Accounts
$router->get('/api/v1/accounts', [AccountsController::class, 'index']);
$router->post('/api/v1/accounts', [AccountsController::class, 'store']);
$router->get('/api/v1/accounts/{id}', [AccountsController::class, 'show']);
$router->put('/api/v1/accounts/{id}', [AccountsController::class, 'update']);
$router->delete('/api/v1/accounts/{id}', [AccountsController::class, 'destroy']);

// Deals
$router->get('/api/v1/deals', [DealsController::class, 'index']);
$router->post('/api/v1/deals', [DealsController::class, 'store']);
$router->get('/api/v1/deals/{id}', [DealsController::class, 'show']);
$router->put('/api/v1/deals/{id}', [DealsController::class, 'update']);
$router->delete('/api/v1/deals/{id}', [DealsController::class, 'destroy']);

// Leads
$router->get('/api/v1/leads', [LeadsController::class, 'index']);
$router->post('/api/v1/leads', [LeadsController::class, 'store']);
$router->get('/api/v1/leads/{id}', [LeadsController::class, 'show']);
$router->put('/api/v1/leads/{id}', [LeadsController::class, 'update']);
$router->delete('/api/v1/leads/{id}', [LeadsController::class, 'destroy']);
$router->post('/api/v1/leads/{id}/convert', [LeadsController::class, 'convert']);

// Activities
$router->get('/api/v1/activities', [ActivitiesController::class, 'index']);
$router->post('/api/v1/activities', [ActivitiesController::class, 'store']);
$router->get('/api/v1/activities/{id}', [ActivitiesController::class, 'show']);
$router->put('/api/v1/activities/{id}', [ActivitiesController::class, 'update']);
$router->delete('/api/v1/activities/{id}', [ActivitiesController::class, 'destroy']);
$router->post('/api/v1/activities/{id}/complete', [ActivitiesController::class, 'complete']);
