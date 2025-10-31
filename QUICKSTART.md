# 🚀 Aurora CRM - Quick Start Guide

## Быстрый старт для разработки

### 1. Установка зависимостей

```bash
composer install
```

### 2. Настройка окружения

Скопируйте файл конфигурации:

```bash
cp .env.example .env
```

Отредактируйте `.env` и укажите параметры подключения к БД:

```env
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=aurora_crm
DB_USERNAME=your_username
DB_PASSWORD=your_password
```

### 3. Создание базы данных

```bash
# Подключитесь к MySQL
mysql -u root -p

# Создайте базу данных
CREATE DATABASE aurora_crm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
exit;

# Импортируйте схему
mysql -u your_username -p aurora_crm < db/migrations/001_initial_schema.sql
```

### 4. Запуск приложения

#### Вариант А: Встроенный PHP сервер

```bash
php -S localhost:8000
```

Откройте браузер: http://localhost:8000

#### Вариант Б: Apache/Nginx

Убедитесь, что document root указывает на корневую папку проекта (где index.php).

Для Apache mod_rewrite должен быть включен, файл `.htaccess` уже настроен.

### 5. Первый вход

**URL для входа**: http://localhost:8000/login

**Учетные данные по умолчанию**:
- Email: `admin@aurora-crm.local`
- Password: `admin123`

⚠️ **ВАЖНО**: Смените пароль после первого входа!

---

## 📋 Проверка установки

### Тест API

```bash
# Health check
curl http://localhost:8000/api/health

# Должен вернуть:
# {"status":"ok","timestamp":"...","version":"1.0.0"}
```

### Тест авторизации

```bash
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@aurora-crm.local","password":"admin123"}'
```

Должен вернуть access_token.

---

## 🎯 Основные маршруты

### Web (браузер)
- `/` - Главная страница
- `/login` - Страница входа
- `/dashboard` - Панель управления
- `/contacts` - Список контактов
- `/deals` - Список сделок

### API
- `GET /api/health` - Проверка работоспособности
- `POST /api/v1/auth/login` - Авторизация
- `GET /api/v1/auth/me` - Текущий пользователь
- `GET /api/v1/contacts` - Список контактов
- `POST /api/v1/contacts` - Создать контакт

Полная документация API: `/docs/api/openapi.yaml`

---

## 🔧 Разработка

### Запуск линтера

```bash
composer lint
```

### Автоисправление стиля кода

```bash
composer lint:fix
```

### Статический анализ

```bash
composer analyse
```

### Запуск всех проверок

```bash
composer check
```

---

## 📁 Структура проекта

```
aurora-crm/
├── index.php              # Точка входа (корень для вашего сервера!)
├── src/
│   ├── bootstrap.php      # Инициализация приложения
│   ├── Core/              # Ядро (Router, Request, Response, Database)
│   ├── Controllers/       # Контроллеры (Web и API)
│   └── routes/            # Маршруты
├── views/                 # HTML шаблоны
├── docs/                  # Документация
├── db/migrations/         # SQL миграции
└── public/               # Статические файлы (CSS, JS, изображения)
```

---

## ⚡ Следующие шаги

1. **Изучите документацию**: `/docs/architecture.md`
2. **Настройте Telegram бот**: `/docs/integrations/telegram.md`
3. **Ознакомьтесь с Roadmap**: `/roadmap/roadmap.md`
4. **Следуйте стандартам кода**: `/docs/dev/rules.md`

---

## 🐛 Устранение неполадок

### Ошибка: "Composer dependencies not installed"

```bash
composer install
```

### Ошибка подключения к БД

Проверьте:
1. MySQL запущен: `systemctl status mysql` (Linux) или проверьте в диспетчере задач (Windows)
2. Правильные учетные данные в `.env`
3. База данных создана: `SHOW DATABASES;` в MySQL

### Ошибка: "Route not found"

Убедитесь, что:
1. Mod_rewrite включен (Apache)
2. Файл `.htaccess` существует в корне
3. В Nginx настроен `try_files`

### Белая страница / ошибка 500

Проверьте логи:
- PHP error log (обычно `/var/log/php/error.log`)
- Apache/Nginx error log
- Включите `APP_DEBUG=true` в `.env` (только для разработки!)

---

## 📞 Поддержка

- 📖 Документация: `/docs/`
- 🗺️ Roadmap: `/roadmap/roadmap.md`
- 🔒 Безопасность: `/docs/security/threat-model.md`
- 💬 Telegram интеграция: `/docs/integrations/telegram.md`

---

**Готово! Ваш Aurora CRM запущен! 🎉**

Теперь вы можете:
- Войти в систему через `/login`
- Просмотреть Dashboard
- Создавать контакты через API или UI
- Разрабатывать новые функции по Roadmap
