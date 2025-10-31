# 🌍 Быстрый старт: Мультиязычность в Aurora CRM

## ✅ Что уже работает

Aurora CRM теперь поддерживает **8 языков**:

- 🇬🇧 **English** (en) - Английский
- 🇺🇦 **Українська** (uk) - Украинский
- 🇵🇱 **Polski** (pl) - Польский
- 🇷🇺 **Русский** (ru) - Русский
- 🇷🇴 **Română** (ro) - Румынский
- 🇪🇸 **Español** (es) - Испанский
- 🇫🇷 **Français** (fr) - Французский
- 🇩🇪 **Deutsch** (de) - Немецкий

## 🚀 Как использовать

### Автоматическое определение языка

При первом посещении система автоматически определяет язык из:
1. Настроек браузера (Accept-Language header)
2. Если не найден - используется английский

### Переключение языка

На **всех страницах** есть переключатель языка в правом верхнем углу:

```
Кликните на текущий язык → Выберите нужный → Страница перезагрузится
```

Выбранный язык сохраняется в cookie на 1 год.

## 💻 Для разработчиков

### В PHP коде

```php
// Простой перевод
echo __('nav.dashboard'); // "Dashboard" или "Панель" в зависимости от языка

// С параметрами
echo __('welcome.message', ['name' => 'John']);
// Перевод: "Hello, :name!" → "Hello, John!"

// Получить текущий язык
$currentLang = locale(); // 'en', 'uk', 'ru', etc.
```

### В контроллерах

```php
namespace Aurora\Controllers\Web;

use Aurora\Core\Response;

class MyController
{
    public function index()
    {
        $title = __('page.title');
        $locale = locale();
        
        $html = "<!DOCTYPE html><html lang=\"{$locale}\">
                 <head><title>{$title}</title></head>
                 <body><h1>{$title}</h1></body>
                 </html>";
        
        return Response::html($html);
    }
}
```

### Через API

```bash
# Получить список языков
curl http://localhost:8000/api/v1/locales

# Ответ:
# {
#   "current": "en",
#   "supported": {
#     "en": "English",
#     "uk": "Українська",
#     ...
#   }
# }

# Переключить язык
curl -X POST http://localhost:8000/api/v1/locale \
  -H "Content-Type: application/json" \
  -d '{"locale": "uk"}'
```

### В JavaScript

```javascript
// Переключить язык программно
async function changeLanguage(locale) {
    const response = await fetch('/api/v1/locale', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({locale})
    });
    
    if (response.ok) {
        window.location.reload(); // Перезагрузить страницу
    }
}

// Использование
changeLanguage('uk'); // Переключить на украинский
```

## 📝 Добавление новых переводов

### Шаг 1: Открыть файл переводов

Файлы находятся в `resources/lang/`:

```
resources/lang/
├── en.json  # Английский (базовый)
├── uk.json  # Украинский
├── pl.json  # Польский
└── ...
```

### Шаг 2: Добавить перевод

**English** (`resources/lang/en.json`):
```json
{
  "myfeature": {
    "title": "My New Feature",
    "description": "This is awesome!"
  }
}
```

**Ukrainian** (`resources/lang/uk.json`):
```json
{
  "myfeature": {
    "title": "Моя нова функція",
    "description": "Це чудово!"
  }
}
```

Повторите для всех языков.

### Шаг 3: Использовать в коде

```php
echo __('myfeature.title'); // "My New Feature" или "Моя нова функція"
```

## 🎨 Компонент переключателя языка

Готовый компонент уже доступен: `views/components/language-switcher.html`

### Добавить на любую страницу:

```html
<div class="fixed top-4 right-4 z-50">
    <?php include BASE_PATH . '/views/components/language-switcher.html'; ?>
</div>
```

Компонент использует Alpine.js и выглядит так:

```
[🌐 English ▼]
    │
    ├─ ✓ English
    ├─ Українська
    ├─ Polski
    ├─ Русский
    └─ ...
```

## 📖 Примеры использования

### Пример 1: Главная страница

`src/Controllers/Web/HomeController.php` уже использует переводы:

```php
$html = <<<HTML
<h1>{$this->t('home.welcome')}</h1>
<p>{$this->t('home.subtitle')}</p>
HTML;
```

### Пример 2: Dashboard с переводами

```php
$welcome = __('dashboard.title');
$totalDeals = __('dashboard.total_deals');

$html = "<h1>{$welcome}</h1><p>{$totalDeals}: 150</p>";
```

### Пример 3: Форма с переводами

```php
$firstName = __('contacts.first_name');
$lastName = __('contacts.last_name');
$email = __('contacts.email');
$cancel = __('common.cancel');
$save = __('common.save');

$form = <<<HTML
<form>
    <label>{$firstName}</label>
    <input type="text" name="first_name" required>
    
    <label>{$lastName}</label>
    <input type="text" name="last_name" required>
    
    <label>{$email}</label>
    <input type="email" name="email">
    
    <button type="button">{$cancel}</button>
    <button type="submit">{$save}</button>
</form>
HTML;
```

## 🔍 Структура переводов

Все переводы организованы по модулям:

```json
{
  "app": {         // Общее название приложения
    "name": "Aurora CRM"
  },
  "nav": {         // Навигация
    "home": "Home",
    "dashboard": "Dashboard"
  },
  "auth": {        // Аутентификация
    "login": "Login",
    "password": "Password"
  },
  "contacts": {    // Контакты
    "title": "Contacts",
    "new_contact": "New Contact"
  },
  "common": {      // Общие элементы
    "save": "Save",
    "cancel": "Cancel"
  }
}
```

## ✨ Лучшие практики

### 1. Всегда используйте переводы для UI текста

❌ **Плохо:**
```php
echo "<h1>Dashboard</h1>";
```

✅ **Хорошо:**
```php
echo "<h1>" . __('nav.dashboard') . "</h1>";
```

### 2. Используйте иерархию ключей

```json
{
  "module": {
    "section": {
      "item": "value"
    }
  }
}
```

### 3. Параметры для динамических значений

```json
{
  "user": {
    "greeting": "Hello, :name!"
  }
}
```

```php
echo __('user.greeting', ['name' => 'John']); // "Hello, John!"
```

### 4. Проверяйте валидность JSON

```bash
jq . resources/lang/en.json
```

Если команда выполнилась без ошибок - JSON валиден.

## 🧪 Тестирование

### Проверить переключение языка

1. Откройте http://localhost:8000
2. Кликните на переключатель языка (правый верхний угол)
3. Выберите другой язык
4. Страница должна перезагрузиться с новым языком

### Через API

```bash
# Проверить текущий язык
curl http://localhost:8000/api/v1/locales

# Переключить на украинский
curl -X POST http://localhost:8000/api/v1/locale \
  -H "Content-Type: application/json" \
  -d '{"locale":"uk"}'

# Проверить снова
curl http://localhost:8000/api/v1/locales
```

## 🐛 Устранение проблем

### Переводы не отображаются

1. **Проверьте валидность JSON:**
   ```bash
   jq . resources/lang/en.json
   ```

2. **Проверьте права доступа:**
   ```bash
   chmod 644 resources/lang/*.json
   ```

3. **Очистите кеш сессий:**
   ```bash
   rm -rf storage/sessions/*
   ```

### Язык не переключается

1. Проверьте cookies в DevTools браузера
2. Удалите cookie `aurora_session` и `locale`
3. Перезагрузите страницу

### Ключ перевода не найден

Если вы видите сам ключ вместо перевода (например, `nav.dashboard`):

1. Проверьте, что ключ существует в JSON файле
2. Убедитесь в правильности вложенности
3. Проверьте, что JSON файл загружен (добавьте `var_dump()` для отладки)

## 📚 Полная документация

Подробная документация: [`/docs/i18n.md`](/docs/i18n.md)

---

**🎉 Готово!** Ваша CRM теперь говорит на 8 языках!

Если нужна помощь - см. [docs/i18n.md](docs/i18n.md)
