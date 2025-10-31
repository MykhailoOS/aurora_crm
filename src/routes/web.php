<?php

declare(strict_types=1);

/**
 * Web Routes
 */

use Aurora\Controllers\Web\HomeController;
use Aurora\Controllers\Web\AuthController;
use Aurora\Controllers\Web\DashboardController;
use Aurora\Controllers\Web\ContactsController;
use Aurora\Controllers\Web\DealsController;

// Home
$router->get('/', [HomeController::class, 'index']);

// Authentication
$router->get('/login', [AuthController::class, 'showLogin']);
$router->post('/login', [AuthController::class, 'login']);
$router->get('/logout', [AuthController::class, 'logout']);

// Dashboard (requires auth)
$router->get('/dashboard', [DashboardController::class, 'index']);

// Contacts
$router->get('/contacts', [ContactsController::class, 'index']);
$router->get('/contacts/{id}', [ContactsController::class, 'show']);

// Deals
$router->get('/deals', [DealsController::class, 'index']);
$router->get('/deals/{id}', [DealsController::class, 'show']);
