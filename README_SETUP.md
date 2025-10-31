# 🎯 Aurora CRM - Инструкция по установке и запуску

## ✅ Что уже готово

Проект полностью настроен и готов к запуску! Включает:

- ✅ Полная архитектура приложения (MVC pattern)
- ✅ Роутинг (Web + API маршруты)
- ✅ Базовые контроллеры (Auth, Contacts, Deals, etc.)
- ✅ HTML страницы с Pines UI (Dashboard, Login, Contacts)
- ✅ API endpoints для работы с данными
- ✅ Подключение к MySQL через PDO
- ✅ Система аутентификации (sessions + JWT mock)
- ✅ PSR-12 compliant code
- ✅ Полная документация

## 🚀 Быстрый старт

### Шаг 1: Установка Composer зависимостей

```bash
composer install
```

Если composer еще не установлен, установите его с https://getcomposer.org/

### Шаг 2: Настройка окружения

Скопируйте файл конфигурации:

```bash
cp .env.example .env
```

Откройте `.env` и настройте подключение к базе данных:

```env
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=aurora_crm
DB_USERNAME=ваш_пользователь
DB_PASSWORD=ваш_пароль
```

### Шаг 3: Создание базы данных

#### Вариант А: Через MySQL CLI

```bash
mysql -u root -p
```

```sql
CREATE DATABASE aurora_crm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
GRANT ALL PRIVILEGES ON aurora_crm.* TO 'ваш_пользователь'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

#### Вариант Б: Через phpMyAdmin

1. Откройте phpMyAdmin
2. Создайте новую БД с именем `aurora_crm`
3. Выберите кодировку `utf8mb4_unicode_ci`

### Шаг 4: Импорт схемы базы данных

```bash
mysql -u ваш_пользователь -p aurora_crm < db/migrations/001_initial_schema.sql
```

Эта команда создаст:
- 40+ таблиц (users, contacts, accounts, deals, и т.д.)
- Индексы и внешние ключи
- Seed данные (роли, типы активностей, статусы)
- Тестового пользователя admin

### Шаг 5: Настройка прав доступа

```bash
chmod -R 755 storage
chmod -R 755 logs
chmod 600 .env
```

### Шаг 6: Запуск приложения

#### ⚡ Встроенный PHP сервер (для разработки)

```bash
php -S localhost:8000
```

Откройте браузер: **http://localhost:8000**

#### 🌐 Apache (для production)

1. Настройте виртуальный хост на корневую папку проекта (где index.php)
2. Убедитесь, что mod_rewrite включен
3. Файл `.htaccess` уже настроен
4. Перезапустите Apache

#### 🔧 Nginx (для production)

Пример конфигурации:

```nginx
server {
    listen 80;
    server_name your-domain.com;
    root /path/to/aurora-crm;
    index index.php;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php8.2-fpm.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.(env|git) {
        deny all;
        return 404;
    }
}
```

## 🔐 Первый вход в систему

### URL для входа

```
http://localhost:8000/login
```

### Учетные данные по умолчанию

```
Email:    admin@aurora-crm.local
Password: admin123
```

⚠️ **ВАЖНО**: Обязательно смените пароль после первого входа!

## 📋 Проверка работоспособности

### 1. Проверка главной страницы

Откройте: http://localhost:8000

Должна отобразиться красивая страница с описанием Aurora CRM.

### 2. Проверка API Health Check

```bash
curl http://localhost:8000/api/health
```

Ожидаемый ответ:

```json
{
  "status": "ok",
  "timestamp": "2024-01-...",
  "version": "1.0.0"
}
```

### 3. Тест авторизации через API

```bash
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@aurora-crm.local","password":"admin123"}'
```

Должен вернуть `access_token` и информацию о пользователе.

### 4. Получение списка контактов

```bash
curl http://localhost:8000/api/v1/contacts
```

Вернет список контактов (пока пустой).

## 🎨 Доступные страницы

### Web интерфейс

| URL | Описание |
|-----|----------|
| `/` | Главная страница |
| `/login` | Страница входа (с демо логином) |
| `/dashboard` | Панель управления с метриками |
| `/contacts` | Список контактов (с модалкой создания) |
| `/contacts/{id}` | Детальная страница контакта |
| `/deals` | Список сделок (заглушка) |

### API Endpoints

| Method | URL | Описание |
|--------|-----|----------|
| GET | `/api/health` | Health check |
| POST | `/api/v1/auth/login` | Авторизация |
| GET | `/api/v1/auth/me` | Текущий пользователь |
| POST | `/api/v1/auth/logout` | Выход |
| GET | `/api/v1/contacts` | Список контактов |
| POST | `/api/v1/contacts` | Создать контакт |
| GET | `/api/v1/contacts/{id}` | Детали контакта |
| GET | `/api/v1/accounts` | Список организаций |
| GET | `/api/v1/deals` | Список сделок |
| GET | `/api/v1/leads` | Список лидов |
| GET | `/api/v1/activities` | Список активностей |

Полная документация API: `/docs/api/openapi.yaml`

## 🛠️ Разработка

### Структура проекта

```
aurora-crm/
├── index.php                    # ← Точка входа (ROOT!)
├── .htaccess                    # Apache конфигурация
├── composer.json                # PHP зависимости
├── .env.example                 # Шаблон конфигурации
│
├── src/
│   ├── bootstrap.php            # Инициализация приложения
│   ├── Core/                    # Ядро системы
│   │   ├── Application.php      # Главный класс приложения
│   │   ├── Router.php           # Роутинг
│   │   ├── Request.php          # HTTP запросы
│   │   ├── Response.php         # HTTP ответы
│   │   └── Database.php         # Подключение к БД
│   │
│   ├── Controllers/             # Контроллеры
│   │   ├── Web/                 # Web контроллеры (HTML)
│   │   │   ├── HomeController.php
│   │   │   ├── AuthController.php
│   │   │   ├── DashboardController.php
│   │   │   └── ContactsController.php
│   │   └── Api/                 # API контроллеры (JSON)
│   │       ├── AuthController.php
│   │       ├── ContactsController.php
│   │       └── AccountsController.php
│   │
│   └── routes/                  # Маршруты
│       ├── web.php              # Web маршруты
│       └── api.php              # API маршруты
│
├── views/                       # HTML шаблоны
│   ├── dashboard.html
│   ├── contacts.html
│   └── contact-detail.html
│
├── docs/                        # Документация
│   ├── architecture.md
│   ├── api/openapi.yaml
│   ├── security/threat-model.md
│   ├── integrations/telegram.md
│   └── dev/rules.md
│
├── db/migrations/               # SQL миграции
│   └── 001_initial_schema.sql
│
├── public/                      # Статические файлы
│   └── assets/
│
└── storage/                     # Хранилище данных
    ├── keys/                    # JWT ключи
    └── documents/               # Загруженные файлы
```

### Добавление новых маршрутов

#### Web маршрут

Файл: `src/routes/web.php`

```php
$router->get('/my-page', [MyController::class, 'index']);
```

#### API маршрут

Файл: `src/routes/api.php`

```php
$router->get('/api/v1/my-endpoint', [MyApiController::class, 'index']);
```

### Создание контроллера

```php
<?php

declare(strict_types=1);

namespace Aurora\Controllers\Web;

use Aurora\Core\Request;
use Aurora\Core\Response;

class MyController
{
    public function index(Request $request): Response
    {
        return Response::html('<h1>Hello World</h1>');
    }
}
```

### Работа с базой данных

```php
use Aurora\Core\Database;

class MyController
{
    private Database $db;

    public function __construct()
    {
        global $database;
        $this->db = $database;
    }

    public function index()
    {
        $contacts = $this->db->query('SELECT * FROM contacts LIMIT 10');
        return Response::json(['data' => $contacts]);
    }
}
```

## 🧪 Тестирование

### Проверка кода (PSR-12)

```bash
composer lint
```

### Автоисправление стиля

```bash
composer lint:fix
```

### Статический анализ (PHPStan Level 8)

```bash
composer analyse
```

### Запуск всех проверок

```bash
composer check
```

## 🐛 Устранение проблем

### "Composer not found"

Установите Composer: https://getcomposer.org/download/

### "Class not found"

```bash
composer dump-autoload
```

### "Database connection failed"

Проверьте:
1. MySQL запущен
2. Учетные данные в `.env` правильные
3. База данных создана
4. Пользователь имеет права доступа

### "Route not found" / 404 ошибки

Проверьте:
1. Файл `.htaccess` существует
2. Apache mod_rewrite включен: `sudo a2enmod rewrite && sudo service apache2 restart`
3. Для Nginx настроен `try_files`

### Белая страница / 500 ошибка

```bash
# Включите отладку в .env
APP_DEBUG=true

# Проверьте логи
tail -f logs/error.log
# или
tail -f /var/log/apache2/error.log
```

### "Permission denied" для storage/logs

```bash
chmod -R 755 storage
chmod -R 755 logs
chown -R www-data:www-data storage logs  # для Apache/Nginx
```

## 📚 Дальнейшие шаги

1. **Изучите архитектуру**: [`/docs/architecture.md`](/docs/architecture.md)
2. **Просмотрите API документацию**: [`/docs/api/openapi.yaml`](/docs/api/openapi.yaml)
3. **Настройте Telegram бота**: [`/docs/integrations/telegram.md`](/docs/integrations/telegram.md)
4. **Следуйте Roadmap**: [`/roadmap/roadmap.md`](/roadmap/roadmap.md)
5. **Изучите стандарты кода**: [`/docs/dev/rules.md`](/docs/dev/rules.md)
6. **Ознакомьтесь с безопасностью**: [`/docs/security/threat-model.md`](/docs/security/threat-model.md)

## 🔥 Быстрый тест функционала

### 1. Создание контакта через API

```bash
curl -X POST http://localhost:8000/api/v1/contacts \
  -H "Content-Type: application/json" \
  -d '{
    "first_name": "Иван",
    "last_name": "Петров",
    "email": "ivan@example.com",
    "phone": "+7 999 123-45-67",
    "owner_id": 1
  }'
```

### 2. Просмотр в браузере

1. Откройте http://localhost:8000/contacts
2. Увидите созданный контакт в таблице
3. Кликните на имя → откроется детальная страница

### 3. Создание через UI

1. На странице `/contacts` нажмите "+ New Contact"
2. Заполните форму
3. Нажмите "Create Contact"
4. Контакт появится в списке

## 🎉 Готово!

Ваш Aurora CRM успешно установлен и работает!

### Что дальше?

- **Phase 1**: Базовые функции CRM уже реализованы
- **Phase 2**: Deals Pipeline, Telegram Integration (см. Roadmap)
- **Phase 3**: Automation & Workflows
- **Phase 4**: Reports & Analytics
- **Phase 5**: Security Hardening & Performance

### Полезные ссылки

- 📖 **Документация**: `/docs/`
- 🗺️ **Roadmap**: `/roadmap/roadmap.md`
- 🔌 **API Docs**: `/docs/api/openapi.yaml`
- 🔒 **Security**: `/docs/security/threat-model.md`
- 💬 **Telegram**: `/docs/integrations/telegram.md`
- 🎨 **Pines UI**: `/docs/ui/pines-mapping.md`

---

**Сделано с ❤️ для Aurora CRM**

Если нужна помощь - изучите документацию в `/docs/` или создайте issue на GitHub.
