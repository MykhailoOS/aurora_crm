# Aurora CRM - Architecture Overview

## Executive Summary

Aurora CRM is a modern, modular customer relationship management system built with PHP 8.2+, MySQL 8.x, and Pines UI (Alpine.js + Tailwind CSS). The system features native Telegram integration for unified communications and follows enterprise-grade security practices (ASVS L2).

## Architecture Style

- **Pattern**: Layered Architecture with Domain-Driven Design principles
- **API**: RESTful JSON API
- **Frontend**: Progressive enhancement with Alpine.js/Pines UI components
- **Database**: MySQL 8.x with InnoDB, normalized to 3NF

## C4 Model Diagrams

### Level 1: System Context

```mermaid
graph TB
    User[CRM Users<br/>Sales, Support, Managers]
    Admin[System Admin]
    Telegram[Telegram Platform]
    
    Aurora[Aurora CRM System]
    
    User -->|Manages contacts, deals, activities| Aurora
    Admin -->|Configures, monitors| Aurora
    Aurora <-->|Webhooks, Login Widget| Telegram
    Aurora -->|Stores data| DB[(MySQL Database)]
```

### Level 2: Container Diagram

```mermaid
graph TB
    subgraph "Aurora CRM System"
        Web[Web Application<br/>Pines UI + Alpine.js]
        API[API Server<br/>PHP 8.2]
        Auth[Auth Service<br/>JWT + Sessions]
        TG[Telegram Integration<br/>Webhook Handler]
        Worker[Background Workers<br/>Automations]
    end
    
    DB[(MySQL 8.x<br/>InnoDB)]
    Cache[(Redis<br/>Sessions/Cache)]
    Files[File Storage]
    
    User[Users] --> Web
    Web --> API
    API --> Auth
    API --> DB
    API --> Cache
    API --> Files
    
    Telegram[Telegram API] --> TG
    TG --> API
    Worker --> DB
    Worker --> Telegram
```

### Level 3: Component Diagram (API Layer)

```mermaid
graph TB
    subgraph "API Layer"
        Router[Router/Middleware]
        
        subgraph "Domain Modules"
            Users[Users Module]
            Accounts[Accounts Module]
            Contacts[Contacts Module]
            Deals[Deals Module]
            Activities[Activities Module]
            Messages[Messages Module]
            Reports[Reports Module]
        end
        
        subgraph "Cross-Cutting"
            AuthC[Auth Controller]
            RBAC[RBAC Service]
            Audit[Audit Logger]
            Validation[Validation]
        end
        
        subgraph "Data Layer"
            Repos[Repositories]
            Entities[Entities]
        end
    end
    
    Router --> Users
    Router --> Accounts
    Router --> Contacts
    Router --> Deals
    Router --> Activities
    Router --> Messages
    Router --> Reports
    Router --> AuthC
    
    Users --> RBAC
    Accounts --> RBAC
    Contacts --> RBAC
    Deals --> RBAC
    
    Users --> Audit
    Deals --> Audit
    
    Users --> Repos
    Accounts --> Repos
    Contacts --> Repos
    Deals --> Repos
    
    Repos --> Entities
```

## Module Map

### 1. Core Modules

#### 1.1 Users & Access Control
**Entities**: User, Role, Team, Permission
**Key Fields**:
- User: id, email, password_hash, first_name, last_name, telegram_id, status, created_at
- Role: id, name, permissions (JSON), level
- Team: id, name, leader_id, description

**Roles**:
- **Admin**: Full system access, user management, system configuration
- **Manager**: Team oversight, reports, deal approval, user creation (limited)
- **Sales**: Contact/deal CRUD, activities, own reports
- **Support**: Ticket/activity management, read-only contacts
- **ReadOnly**: View-only access to assigned records

**Top Scenarios**:
1. User registration with email/password or Telegram
2. Role-based access control (RBAC) enforcement
3. Team assignment and hierarchy
4. Password reset flow
5. Session management with JWT refresh
6. Audit trail of user actions
7. Multi-factor authentication (future)
8. User profile management
9. Permission delegation
10. Bulk user import

#### 1.2 Accounts (Organizations)
**Entities**: Account, AccountType, Industry
**Key Fields**:
- Account: id, name, type_id, industry_id, website, phone, email, address, owner_id, status, created_at

**Top Scenarios**:
1. Create/edit organization profiles
2. Link contacts to accounts
3. View account hierarchy (parent/child)
4. Track account health score
5. Account territory assignment
6. Merge duplicate accounts
7. Account activity timeline
8. Document management per account
9. Custom field management
10. Account segmentation

#### 1.3 Contacts
**Entities**: Contact, ContactSource
**Key Fields**:
- Contact: id, account_id, first_name, last_name, email, phone, mobile, position, telegram_username, source_id, owner_id, status, created_at

**Top Scenarios**:
1. Create/edit contact records
2. Link to accounts
3. Communication history view
4. Contact scoring/grading
5. Duplicate detection/merge
6. Contact segmentation
7. Quick add from Telegram
8. Email/phone validation
9. Contact import/export
10. Privacy/GDPR compliance (data removal)

#### 1.4 Deals (Opportunities)
**Entities**: Deal, Pipeline, PipelineStage, DealProduct
**Key Fields**:
- Deal: id, pipeline_id, stage_id, account_id, contact_id, title, amount, currency, probability, expected_close_date, owner_id, status, created_at
- Pipeline: id, name, is_default
- PipelineStage: id, pipeline_id, name, order, probability, type (open/won/lost)

**Top Scenarios**:
1. Create deal with contacts/account
2. Move through pipeline stages
3. Update deal amount/close date
4. Link products to deals
5. Deal probability calculation
6. Win/loss analysis
7. Deal collaboration (team notes)
8. Deal forecasting
9. Bulk stage updates
10. Deal rotation/assignment rules

#### 1.5 Leads
**Entities**: Lead, LeadSource, LeadStatus
**Key Fields**:
- Lead: id, first_name, last_name, email, phone, company, source_id, status_id, score, owner_id, converted_to_contact_id, created_at

**Top Scenarios**:
1. Capture leads from web forms
2. Lead scoring/qualification
3. Convert lead to contact/deal
4. Lead assignment rules (round-robin)
5. Lead nurturing campaigns
6. Duplicate lead detection
7. Lead import from Telegram
8. Lead response time tracking
9. Lead source ROI analysis
10. Bulk lead operations

### 2. Activity & Calendar

#### 2.1 Activities
**Entities**: Activity, ActivityType
**Key Fields**:
- Activity: id, type_id (call/meeting/task/email), subject, description, related_to_type, related_to_id, assigned_to, due_date, status, priority, created_at

**Top Scenarios**:
1. Schedule calls/meetings/tasks
2. Link to contacts/deals/accounts
3. Activity reminders
4. Activity completion tracking
5. Recurring activities
6. Team calendar view
7. Activity reports
8. Overdue activity alerts
9. Activity templates
10. Activity sync (iCal)

### 3. Communications

#### 3.1 Telegram Integration
**Entities**: TelegramAccount, TelegramChat, TelegramMessage
**Key Fields**:
- TelegramAccount: id, user_id, telegram_user_id, username, first_name, auth_date, hash, is_verified
- TelegramChat: id, telegram_chat_id, type (private/group), linked_contact_id, linked_account_id, title
- TelegramMessage: id, chat_id, telegram_message_id, from_user_id, text, message_type, created_at

**Top Scenarios**:
1. Login with Telegram widget
2. Receive messages via webhook
3. Send messages from CRM
4. Link chat to contact/account
5. Auto-create leads from messages
6. Message templates
7. Conversation history view
8. Search conversations
9. File handling (photos/documents)
10. Group chat management

#### 3.2 Email & Templates
**Entities**: EmailTemplate, EmailLog
**Top Scenarios**:
1. Send templated emails
2. Email tracking (opens/clicks)
3. Bulk email campaigns
4. Email-to-case creation
5. Template management

### 4. Sales & Products

#### 4.1 Products
**Entities**: Product, ProductCategory, PriceList
**Key Fields**:
- Product: id, name, sku, category_id, description, price, currency, cost, is_active

**Top Scenarios**:
1. Product catalog management
2. Price lists and tiers
3. Product bundling
4. Inventory tracking (basic)
5. Product performance reports

#### 4.2 Quotes & Invoices
**Entities**: Quote, QuoteItem, Invoice, InvoiceItem
**Top Scenarios**:
1. Generate quotes from deals
2. Quote approval workflow
3. Convert quote to invoice
4. Payment tracking
5. PDF generation

### 5. Automation

#### 5.1 Workflows & Triggers
**Entities**: Automation, AutomationRule, AutomationLog
**Key Fields**:
- Automation: id, name, entity_type, trigger_type, conditions (JSON), actions (JSON), is_active

**Top Scenarios**:
1. Field update automations
2. Email notifications on stage change
3. Lead assignment rules
4. SLA escalations
5. Webhook triggers to external systems
6. Scheduled automations
7. Multi-step workflows
8. Approval processes
9. Auto-task creation
10. Conditional logic execution

### 6. Analytics & Reports

#### 6.1 Dashboards
**Entities**: Dashboard, DashboardWidget, Report
**Top Scenarios**:
1. Sales pipeline dashboard
2. Activity reports
3. Lead conversion funnel
4. Revenue forecasting
5. Team performance metrics
6. Custom report builder
7. Scheduled report emails
8. Data export (CSV/Excel)
9. KPI tracking
10. Comparative analytics

### 7. System Configuration

#### 7.1 Settings & Admin
**Entities**: SystemSetting, CustomField, CustomFieldValue, AuditLog
**Top Scenarios**:
1. Custom field definitions
2. Integration management
3. System configuration
4. Import/export tools
5. Audit log review
6. Backup/restore
7. Email/notification settings
8. Localization settings
9. Business hours/timezone
10. Data retention policies

## Technology Stack Details

### Backend
- **Language**: PHP 8.2+ (strict types, typed properties, enums)
- **Standards**: PSR-12 (code style), PSR-7 concepts (HTTP messages)
- **Routing**: Custom lightweight router with middleware support
- **Validation**: Custom validation library with fluent interface
- **ORM**: Repository pattern with PDO (prepared statements)

### Frontend
- **UI Framework**: Pines UI (https://devdojo.com/pines)
- **JavaScript**: Alpine.js 3.x (reactive components)
- **CSS**: Tailwind CSS 3.x (utility-first)
- **Icons**: Heroicons or Lucide
- **Build**: No complex build required (CDN for Alpine/Tailwind or simple bundler)

### Database
- **RDBMS**: MySQL 8.x
- **Engine**: InnoDB (transactions, foreign keys)
- **Charset**: utf8mb4 (full Unicode support)
- **Indexing Strategy**: BTREE indexes on foreign keys, search columns, composite indexes for common queries
- **Optimization**: Query optimization, EXPLAIN analysis, connection pooling

### Security
- **Password Hashing**: `password_hash()` with PASSWORD_ARGON2ID (fallback: bcrypt)
- **JWT**: RS256 or ES256, short-lived access tokens (15min), long refresh tokens (7days)
- **Session**: Secure session cookies (httponly, secure, samesite)
- **CSRF**: Token-based protection
- **XSS**: Content Security Policy (CSP), output escaping
- **SQL Injection**: Prepared statements, parameterized queries
- **Rate Limiting**: Token bucket algorithm on API endpoints

### Telegram Integration
- **Webhook**: TLS 1.2+, ports 443/80/88/8443, IP whitelist
- **Login Widget**: HMAC-SHA256 signature verification
- **Bot API**: Telegram Bot API (sendMessage, getUpdates fallback)

## Data Flow

### Request Lifecycle
```
1. HTTP Request → public/index.php
2. Router → Middleware chain (Auth, RBAC, RateLimit, CORS, Logging)
3. Controller → Service layer (business logic)
4. Service → Repository (data access)
5. Repository → MySQL (prepared statements)
6. Response ← JSON formatted via PSR-7 concepts
7. HTTP Response → Client
```

### Telegram Webhook Flow
```
1. Telegram sends POST → /api/integrations/telegram/webhook
2. Verify source (IP/port check)
3. Parse update payload
4. Route by update type (message/callback/etc)
5. Process message → Link to contact → Create activity/lead
6. Store message in telegram_messages table
7. Trigger automations if configured
8. Return 200 OK to Telegram (< 10s response time)
```

### Authentication Flow
```
1. User submits credentials → /api/auth/login
2. Validate credentials (password_verify)
3. Generate JWT access token (15min) + refresh token (7days)
4. Store refresh token in database (encrypted)
5. Return tokens to client
6. Client stores in secure httponly cookie or localStorage (with caution)
7. Subsequent requests include Authorization: Bearer <token>
8. Middleware validates JWT signature, expiry, claims
9. Token refresh via /api/auth/refresh (exchange refresh for new access)
```

## Deployment Architecture

### Production Recommendations
```
┌─────────────┐
│   Nginx     │ ← TLS termination, static files
│  (Reverse   │
│   Proxy)    │
└──────┬──────┘
       │
┌──────▼──────┐
│  PHP-FPM    │ ← Application server (multiple workers)
│   Pool      │
└──────┬──────┘
       │
┌──────▼──────┐
│   MySQL     │ ← Primary database (InnoDB)
│  (Primary)  │
└─────────────┘
┌─────────────┐
│   Redis     │ ← Session store, cache
└─────────────┘
┌─────────────┐
│   File      │ ← Documents, attachments
│  Storage    │
└─────────────┘
```

### Scaling Considerations
- **Horizontal**: Multiple PHP-FPM instances behind load balancer
- **Database**: Read replicas for reports, write to primary
- **Sessions**: Redis cluster for shared session state
- **Files**: S3-compatible object storage
- **Cache**: Redis for query results, rendered views
- **Queue**: Background job processing for heavy operations (reports, imports)

## Security Architecture

### Defense in Depth

**Layer 1: Network**
- Firewall rules (allow only necessary ports)
- DDoS protection
- IP whitelist for Telegram webhooks

**Layer 2: Application**
- Input validation (whitelist approach)
- Output encoding (context-aware)
- CSRF tokens
- Rate limiting per user/IP
- Content Security Policy

**Layer 3: Authentication & Authorization**
- Strong password policy (min 12 chars, complexity)
- Password hashing (Argon2id)
- JWT with short expiry
- RBAC on every endpoint
- Audit logging

**Layer 4: Data**
- Database encryption at rest
- TLS for data in transit
- Sensitive data tokenization
- Regular backups (encrypted)
- Data retention policies

### ASVS L2 Compliance
- V1: Architecture, Design and Threat Modeling
- V2: Authentication
- V3: Session Management
- V4: Access Control
- V5: Validation, Sanitization and Encoding
- V7: Error Handling and Logging
- V8: Data Protection
- V9: Communication
- V13: API and Web Service

## Integration Points

### Telegram
- **Login Widget**: OAuth flow via telegram.org
- **Bot Webhook**: Incoming messages, commands
- **Send API**: Outgoing messages, notifications

### Future Integrations (Extensible)
- Email (SMTP/IMAP)
- Calendar (CalDAV/iCal)
- VoIP (SIP integration)
- Zapier/Webhooks
- Payment gateways
- Document signing (DocuSign)

## Performance Targets

- **API Response Time**: p95 < 200ms (simple queries), p95 < 1s (complex reports)
- **Database Queries**: < 50ms per query (indexed), connection pooling
- **Concurrent Users**: 100+ simultaneous users
- **Throughput**: 1000+ requests/minute
- **Availability**: 99.9% uptime

## Monitoring & Observability

- **Application Logs**: Structured logging (JSON), log levels
- **Error Tracking**: Exception logging with stack traces
- **Performance Monitoring**: Query performance, slow query log
- **Audit Trail**: All CRUD operations logged with user context
- **Health Checks**: /api/health endpoint (database connectivity, disk space)

## Development Workflow

1. **Local Development**: Docker Compose (PHP, MySQL, Redis)
2. **Version Control**: Git with feature branch workflow
3. **Code Review**: Pull requests with PSR-12 linting
4. **Testing**: PHPUnit for unit/integration tests
5. **CI/CD**: Automated linting, tests, deployment
6. **Database Migrations**: Version-controlled SQL files, up/down scripts

## Conclusion

Aurora CRM is designed to be:
- **Secure**: ASVS L2 compliant, modern auth practices
- **Scalable**: Layered architecture, database optimization
- **Maintainable**: PSR standards, clear separation of concerns
- **Extensible**: Module-based design, webhook/API integration
- **User-Friendly**: Pines UI components, intuitive workflows
