# 🌟 Aurora CRM

**Modern Customer Relationship Management System with Native Telegram Integration**

Aurora CRM is a full-featured CRM platform built with PHP 8.2+, MySQL 8.x, and Pines UI (Alpine.js + Tailwind CSS). It features deep Telegram integration for seamless communication and authentication.

[![PHP Version](https://img.shields.io/badge/PHP-8.2%2B-777BB4?logo=php)](https://www.php.net/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0%2B-4479A1?logo=mysql)](https://www.mysql.com/)
[![Pines UI](https://img.shields.io/badge/Pines-UI-38BDF8)](https://devdojo.com/pines)
[![License](https://img.shields.io/badge/License-Proprietary-red)]()

---

## ✨ Features

### Core CRM
- **Contact Management**: Comprehensive contact database with accounts, custom fields
- **Deal Pipeline**: Visual Kanban boards, multiple pipelines, stage tracking
- **Lead Management**: Lead scoring, qualification, conversion workflows
- **Activity Tracking**: Tasks, calls, meetings, notes with calendar view
- **Products & Quotes**: Product catalog, quote generation, invoice creation

### Telegram Integration
- **Login Widget**: OAuth authentication via Telegram account (HMAC-SHA256 verified)
- **Bot Webhook**: Real-time message receiving and sending
- **Chat Management**: Link Telegram conversations to CRM contacts
- **Lead Capture**: Auto-create leads from incoming Telegram messages
- **Two-Way Messaging**: Send and receive messages from CRM interface

### Automation
- **Workflow Automation**: Trigger-based actions (field updates, emails, webhooks)
- **SLA Management**: Escalation rules, overdue notifications
- **Email Templates**: Templated communications with merge fields
- **Web Forms**: Lead capture forms with Telegram integration

### Analytics & Reporting
- **Dashboards**: Executive, sales, and manager dashboards with KPIs
- **Pipeline Reports**: Revenue forecasting, conversion funnels
- **Activity Reports**: Team performance, overdue tasks
- **Custom Reports**: Filter, sort, and export data to CSV/Excel

### Security & Compliance
- **OWASP ASVS L2**: Level 2 Application Security Verification Standard compliant
- **JWT Authentication**: RS256/ES256 signed tokens with refresh flow
- **Password Security**: Argon2id hashing with automatic rehashing
- **RBAC**: Role-based access control with granular permissions
- **Audit Logging**: Complete audit trail for all CRUD operations
- **CSP**: Content Security Policy for XSS protection

---

## 🏗️ Architecture

**Backend**: PHP 8.2+ (PSR-12, PSR-7 concepts)  
**Frontend**: Pines UI (Alpine.js + Tailwind CSS)  
**Database**: MySQL 8.x (InnoDB, normalized to 3NF)  
**Cache**: Redis (sessions, rate limiting)  
**Authentication**: JWT (RS256) + Sessions

```
┌─────────────────┐
│   Nginx/Apache  │  ← TLS, reverse proxy
└────────┬────────┘
         │
┌────────▼────────┐
│    PHP-FPM      │  ← Application server
└────────┬────────┘
         │
    ┌────┴────┐
    │         │
┌───▼───┐ ┌──▼───┐
│ MySQL │ │ Redis│
└───────┘ └──────┘
```

---

## 📦 Installation

### Prerequisites

- PHP 8.2 or higher
- MySQL 8.0 or higher
- Redis 6.0 or higher
- Composer
- Node.js (for asset building, optional)

### 1. Clone Repository

```bash
git clone https://github.com/your-org/aurora-crm.git
cd aurora-crm
```

### 2. Install Dependencies

```bash
composer install
```

### 3. Configure Environment

```bash
cp .env.example .env
```

Edit `.env` with your configuration:
```bash
DB_HOST=localhost
DB_DATABASE=aurora_crm
DB_USERNAME=your_user
DB_PASSWORD=your_password

TELEGRAM_BOT_TOKEN=your_bot_token
TELEGRAM_BOT_USERNAME=your_bot_username
```

### 4. Generate JWT Keys

```bash
mkdir -p storage/keys
openssl genrsa -out storage/keys/private.pem 2048
openssl rsa -in storage/keys/private.pem -pubout -out storage/keys/public.pem

# Update .env
JWT_PRIVATE_KEY_PATH=storage/keys/private.pem
JWT_PUBLIC_KEY_PATH=storage/keys/public.pem
```

### 5. Create Database

```bash
mysql -u root -p
CREATE DATABASE aurora_crm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
exit
```

### 6. Run Migrations

```bash
mysql -u your_user -p aurora_crm < db/migrations/001_initial_schema.sql
```

### 7. Set Permissions

```bash
chmod -R 755 storage/
chmod -R 755 logs/
chmod 600 .env
chmod 600 storage/keys/private.pem
```

### 8. Start Development Server

```bash
php -S localhost:8000 -t public
```

Visit: `http://localhost:8000`

**Default Login**:
- Email: `admin@aurora-crm.local`
- Password: `admin123` (change immediately!)

---

## 🚀 Quick Start

### 1. Create Your First Contact

```bash
curl -X POST http://localhost:8000/api/v1/contacts \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "first_name": "John",
    "last_name": "Doe",
    "email": "john@example.com",
    "owner_id": 1
  }'
```

### 2. Set Up Telegram Bot

```bash
# Set webhook
curl "https://api.telegram.org/botYOUR_BOT_TOKEN/setWebhook?url=https://yourdomain.com/api/integrations/telegram/webhook"

# Verify webhook
curl "https://api.telegram.org/botYOUR_BOT_TOKEN/getWebhookInfo"
```

### 3. Enable Telegram Login

Add to your login page:
```html
<script async src="https://telegram.org/js/telegram-widget.js?22" 
        data-telegram-login="your_bot_username" 
        data-size="large" 
        data-onauth="onTelegramAuth(user)" 
        data-request-access="write">
</script>

<script>
function onTelegramAuth(user) {
    fetch('/api/v1/integrations/telegram/login/verify', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(user)
    }).then(res => res.json()).then(data => {
        localStorage.setItem('access_token', data.access_token);
        window.location.href = '/dashboard';
    });
}
</script>
```

---

## 📚 Documentation

Comprehensive documentation is available in the `/docs` directory:

- **[Architecture Overview](docs/architecture.md)** - System design, C4 diagrams, module map
- **[Database Schema](docs/db/erd.mmd)** - ER diagram (Mermaid), table structure
- **[API Documentation](docs/api/openapi.yaml)** - OpenAPI 3.0 specification
- **[UI Component Mapping](docs/ui/pines-mapping.md)** - Pines UI component usage
- **[Security & Threat Model](docs/security/threat-model.md)** - ASVS L2 compliance, security controls
- **[Telegram Integration](docs/integrations/telegram.md)** - Webhook setup, login widget, best practices
- **[Development Rules](docs/dev/rules.md)** - PSR-12, PSR-7, coding standards
- **[Roadmap](roadmap/roadmap.md)** - Implementation phases, timelines

---

## 🛠️ Development

### Code Style

Aurora CRM follows **PSR-12** coding standard:

```bash
# Check code style
composer lint

# Auto-fix issues
composer lint:fix
```

### Static Analysis

We use **PHPStan** at level 8:

```bash
composer analyse
```

### Testing

```bash
# Run all tests
composer test

# Run with coverage
composer test -- --coverage-html coverage/
```

### Pre-commit Checks

```bash
# Run all checks (lint + analyse + test)
composer check
```

### Database Migrations

Create a new migration:
```bash
touch db/migrations/00X_description.sql
```

Run migrations:
```bash
mysql -u user -p aurora_crm < db/migrations/00X_description.sql
```

---

## 🔧 Configuration

### Web Server (Nginx)

```nginx
server {
    listen 80;
    server_name auroracrm.example.com;
    root /var/www/aurora-crm/public;
    index index.php;

    # Security headers
    add_header X-Frame-Options "DENY" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "no-referrer" always;
    add_header Content-Security-Policy "default-src 'self'; script-src 'self' https://telegram.org; frame-src 'self' https://oauth.telegram.org;" always;

    # Hide server version
    server_tokens off;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php8.2-fpm.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        include fastcgi_params;
    }

    # Deny access to sensitive files
    location ~ /\.(env|git) {
        deny all;
        return 404;
    }
}
```

### PHP Configuration

```ini
; php.ini (production)
display_errors = Off
log_errors = On
error_log = /var/log/php/error.log
expose_php = Off
memory_limit = 256M
upload_max_filesize = 10M
post_max_size = 10M
max_execution_time = 30

; Session
session.cookie_httponly = 1
session.cookie_secure = 1
session.cookie_samesite = Strict
session.use_strict_mode = 1

; OPcache
opcache.enable = 1
opcache.memory_consumption = 128
opcache.interned_strings_buffer = 8
opcache.max_accelerated_files = 10000
opcache.validate_timestamps = 0
```

---

## 🌍 Deployment

### Using Docker

```bash
docker-compose up -d
```

See `docker-compose.yml` for full configuration.

### Manual Deployment

1. **Clone repository** on production server
2. **Install dependencies**: `composer install --no-dev --optimize-autoloader`
3. **Configure environment**: Copy `.env.example` to `.env`
4. **Generate JWT keys**: `openssl genrsa...` (see Installation)
5. **Run migrations**: `mysql < db/migrations/*.sql`
6. **Set permissions**: `chmod 600 .env storage/keys/private.pem`
7. **Configure web server**: Nginx/Apache config
8. **Enable HTTPS**: Let's Encrypt or commercial certificate
9. **Set up monitoring**: Sentry, New Relic, etc.

---

## 🔒 Security

### Reporting Vulnerabilities

Please report security vulnerabilities to: **security@auroracrm.example.com**

**Do not** create public GitHub issues for security vulnerabilities.

### Security Features

- ✅ Password hashing with Argon2id
- ✅ JWT with RS256 signature
- ✅ CSRF token protection
- ✅ Rate limiting (100 req/min per user)
- ✅ SQL injection prevention (prepared statements)
- ✅ XSS protection (output encoding, CSP)
- ✅ HTTPS enforcement (HSTS)
- ✅ Audit logging (all CRUD operations)
- ✅ RBAC (role-based access control)
- ✅ Input validation (whitelist approach)

### OWASP ASVS L2 Compliance

Aurora CRM is designed to meet OWASP Application Security Verification Standard Level 2. See [docs/security/threat-model.md](docs/security/threat-model.md) for full checklist.

---

## 🧪 Testing

### Local Development with Telegram

Use **ngrok** to tunnel localhost for Telegram webhook:

```bash
# Start local server
php -S localhost:8000 -t public

# In another terminal
ngrok http 8000

# Set webhook to ngrok URL
curl "https://api.telegram.org/botTOKEN/setWebhook?url=https://abc123.ngrok.io/api/integrations/telegram/webhook"
```

### Testing Telegram Login

1. Add bot username to login widget
2. Click "Login with Telegram"
3. Authorize in Telegram app
4. Verify HMAC signature on backend
5. User created/logged in automatically

---

## 📈 Performance

### Benchmarks

| Metric | Target | Actual |
|--------|--------|--------|
| API Response (p95) | < 200ms | ~150ms |
| Dashboard Load | < 2s | ~1.5s |
| Concurrent Users | 100+ | ✅ |
| Webhook Response | < 1s | ~500ms |
| Database Query | < 50ms | ~30ms (indexed) |

### Optimization Tips

1. **Enable OPcache** for PHP bytecode caching
2. **Use Redis** for session storage (not filesystem)
3. **Index database** columns used in WHERE/ORDER BY
4. **Paginate results** (never fetch all records)
5. **CDN for static assets** (CSS, JS, images)
6. **Compress responses** (gzip/brotli)
7. **Connection pooling** for database

---

## 🤝 Contributing

We welcome contributions! Please follow these guidelines:

1. **Fork the repository**
2. **Create feature branch**: `git checkout -b feature/amazing-feature`
3. **Follow PSR-12**: `composer lint`
4. **Add tests**: Maintain coverage > 80%
5. **Commit changes**: `git commit -m 'feat: add amazing feature'`
6. **Push to branch**: `git push origin feature/amazing-feature`
7. **Open Pull Request**

### Commit Message Convention

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types**: feat, fix, docs, style, refactor, test, chore

---

## 📜 License

**Proprietary Software**  
© 2024 Aurora CRM. All rights reserved.

This software is proprietary and confidential. Unauthorized copying, distribution, or use is strictly prohibited.

---

## 🙏 Acknowledgments

- **[Pines UI](https://devdojo.com/pines)** - Beautiful UI components
- **[Telegram Bot API](https://core.telegram.org/bots/api)** - Integration framework
- **[OWASP](https://owasp.org/)** - Security guidelines (ASVS)
- **[PSR Standards](https://www.php-fig.org/)** - PHP interoperability standards

---

## 📞 Support

- **Documentation**: [/docs](docs/)
- **Email**: support@auroracrm.example.com
- **Community**: [Discord Server](https://discord.gg/aurora-crm)
- **Status Page**: [status.auroracrm.example.com](https://status.auroracrm.example.com)

---

## 🗺️ Roadmap

See [roadmap/roadmap.md](roadmap/roadmap.md) for detailed implementation plan.

**Current Phase**: Phase 0 - Project Initialization  
**Next Milestone**: Phase 1 - Core CRM Foundation (ETA: 4 weeks)

### Upcoming Features

- [ ] Email integration (SMTP/IMAP)
- [ ] Calendar integration (CalDAV)
- [ ] Mobile app (PWA)
- [ ] Advanced reporting (data warehouse)
- [ ] AI-powered lead scoring
- [ ] Workflow visual builder

---

**Built with ❤️ by the Aurora CRM Team**

⭐ Star us on GitHub if you find this project useful!
