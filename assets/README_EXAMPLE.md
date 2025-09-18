# 🚁 DronAssistService — цифровой ассистент сборки БПЛА

<div align="center">

![FastAPI](https://img.shields.io/badge/FastAPI-0.112-009688?style=for-the-badge&logo=fastapi&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.11-3776AB?style=for-the-badge&logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-ready-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Telegram](https://img.shields.io/badge/Telegram-Bot-26A5E4?style=for-the-badge&logo=telegram&logoColor=white)
[![OpenAPI](https://img.shields.io/badge/API-Swagger%20UI-85EA2D?style=for-the-badge&logo=swagger&logoColor=black)](#-api-обзор)

</div>

> Полнофункциональный цифровой ассистент для сборочных операций БПЛА: **Telegram бот** + **REST API** для управления деталями и инструкциями. Сканируйте QR/штрих‑коды/классификаторы → мгновенно получайте параметрические и графические сведения из БД производителя.

---

## 📋 Содержание
- [🎯 Назначение и соответствие ТЗ](#-назначение-и-соответствие-тз)
- [✨ Возможности](#-возможности)
- [🤖 Telegram Бот](#-telegram-бот)
- [🏗 Архитектура и стек](#-архитектура-и-стек)
- [🚀 Быстрый старт](#-быстрый-старт)
- [⚙️ Переменные окружения](#️-переменные-окружения)
- [🗄 Миграции БД](#-миграции-бд)
- [🖼 Медиафайлы](#-медиафайлы)
- [🧩 API обзор](#-api-обзор)
- [🧪 Примеры запросов](#-примеры-запросов)
- [📦 Скрипты и начальные данные](#-скрипты-и-начальные-данные)
- [❓ FAQ](#-faq)

---

## 🎯 Назначение и соответствие ТЗ
- **Цель**: ускорить сборку БПЛА и облегчить ТО, предоставляя оперативный доступ к параметрическим и графическим данным деталей.
- **Критерии приёмки**: 100% корректности выдачи по предоставленному идентификатору, удобство интерфейса (UI/UX на стороне клиента), стабильные эндпоинты и медиа.

> Проект обеспечивает серверную логику: CRUD деталей и инструкций, поиск, связки, шаги, загрузку медиа и агрегированные представления данных для мобильного клиента.

---

## ✨ Возможности

### 🔧 API (Backend)
- 🔎 **Детали**: CRUD, поиск по названию/описанию/ID, сортировка по алфавиту
- 📘 **Инструкции**: CRUD, поиск, курсорная пагинация, теги/фото/связи с деталями
- 🪜 **Шаги инструкций**: CRUD, защита уникальности `step_number` внутри инструкции
- 🖼 **Файлы**: загрузка/обновление/список/удаление, автоматическая раздача через `/media`
- 🩺 **Health-check**: `/health`
- 📚 **Автодокументация**: Swagger UI `/docs`, ReDoc `/redoc`

### 🤖 Telegram Бот
- 📱 **Интуитивный интерфейс**: многоязычная поддержка (русский/английский)
- 🔍 **Умный поиск деталей**: по названию, описанию, QR/штрих-коду, classifier ID
- 📋 **Управление деталями**: создание, просмотр, редактирование, удаление
- 🖼 **Визуализация**: автоматические коллажи деталей с кэшированием
- ⚡ **Быстрая навигация**: пагинация, состояния FSM, временные сообщения
- 🎨 **Современный UI**: inline-клавиатуры, изображения загрузки, эмодзи

---

## 🤖 Telegram Бот

### 🎯 Основные функции
- **📋 Управление деталями**: полный CRUD цикл с валидацией
- **🔍 Поиск**: интеллектуальный поиск по всем полям с поддержкой подстрок
- **🖼 Визуализация**: автоматические коллажи с кэшированием и изображениями загрузки
- **🌐 Локализация**: автоматическое определение языка пользователя
- **⚡ UX**: состояния FSM, временные сообщения, пагинация

### 🎮 Интерфейс
```
📱 Главное меню
├── 📄 Список деталей
│   ├── 🔍 Поиск (с умным текстом кнопки)
│   ├── 📋 Пагинация (8 деталей на страницу)
│   └── 🖼 Коллажи с кэшированием
├── ➕ Создать деталь
│   ├── 📝 Поля: название, описание, фото, QR, штрих-код, classifier ID
│   ├── ✅ Валидация уникальности (регистронезависимая)
│   └── 🖼 Загрузка фото через API
└── 📘 Инструкции (в разработке)
```

### 🔧 Технические особенности
- **FSM (Finite State Machine)**: управление состояниями пользователя
- **Кэширование**: коллажи и изображения загрузки
- **Валидация**: проверка уникальности полей на уровне API
- **Обработка ошибок**: graceful fallback на текстовые сообщения
- **Многоязычность**: JSON-файлы локализации с автоматическим определением

### 📁 Структура бота
```
bot/
├── core/
│   ├── config.py          # Настройки бота
│   ├── keyboards.py       # Inline-клавиатуры
│   ├── localization.py    # Система переводов
│   ├── message_manager.py # Управление сообщениями
│   └── states.py          # FSM состояния
├── handlers/
│   ├── start_handler.py   # Команда /start
│   ├── part_*.py          # Обработчики деталей
│   └── instruction_*.py   # Обработчики инструкций
├── services/
│   ├── api_service.py     # Клиент для API
│   ├── part_service.py    # Бизнес-логика деталей
│   ├── photo_service.py   # Создание коллажей
│   ├── image_service.py   # Генерация изображений
│   └── validation_service.py # Валидация данных
└── lang/
    ├── ru_ru.json         # Русские переводы
    └── en_us.json         # Английские переводы
```

---

## 🏗 Архитектура и стек

### 🔧 Backend (API)
- **FastAPI**, **uvicorn**
- **SQLAlchemy 2.x** (ORM), **Alembic** (миграции)
- **PostgreSQL 15** (Docker Compose)
- **pydantic v2**, **python-multipart** (загрузка файлов)

### 🤖 Frontend (Telegram Bot)
- **aiogram 3.x** (Telegram Bot API)
- **Pillow** (обработка изображений)
- **httpx** (HTTP клиент для API)
- **FSM** (управление состояниями)

Структура (сокр.):
```
app/
  main.py                  # точка входа FastAPI (монтирует /media)
  core/
    config.py              # ENV настройки (database_url)
    db.py                  # engine/session
  api/
    __init__.py            # сборка роутов
    health.py              # /health
    routes.py              # include v1
    v1/
      parts.py             # детали
      instructions.py      # инструкции, шаги, выдача downloadable JSON
      files.py             # загрузка/управление файлами
  models/
    db.py                  # ORM (parts, instructions, steps, tags, photos, file_uploads)
    item.py                # Pydantic схемы деталей
    instruction.py         # Pydantic схемы инструкций/шагов
    file.py                # Pydantic схемы файлов
  repositories/
    item_repository.py
    instruction_repository.py
  services/
    file_service.py        # сохранение, обновление, удаление файлов

alembic/      # миграции
media/        # статика (монтируется в контейнер)
docker/       # Dockerfile
scripts/      # сидеры/утилиты
```

Мини‑диаграмма данных:
```
Instruction ───< InstructionStep
      │  \ 
      │   └──< InstructionPhoto
      └───<>── InstructionTag (через instruction_tag_links)
      └───<>── Part (через instruction_parts)

FileUpload привязан к entity_type/entity_id/field_name и хранит путь к файлу
```

---

## 🚀 Быстрый старт

### Вариант A — Docker Compose (рекомендуется)
1. Создайте `.env` (см. пример ниже).
2. Запустите:
```bash
docker compose up -d --build
```
3. Откройте:
- API: `http://localhost:8000`
- Swagger: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`
- Медиа: `http://localhost:8000/media/...`
4. **Telegram бот**: найдите бота по токену и отправьте `/start`

### Вариант B — Локально (Python 3.11+)
```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# Настройте ENV (см. ниже), затем примените миграции:
alembic upgrade head

# Запуск сервера
uvicorn app.main:app --reload
```

---

## ⚙️ Переменные окружения
Читаются через `pydantic-settings` из ENV/`.env` (см. `app/core/config.py` и `bot/core/config.py`).

### 🔧 API (Backend)
- `database_url` — DSN PostgreSQL. По умолчанию: `postgresql://postgres:postgres@db:5432/postgres`.
- `CLOUDPUB_TOKEN` — опционально, для сервиса `cloudpub` в `docker-compose.yml`.

### 🤖 Telegram Bot
- `BOT_TOKEN` — токен бота от @BotFather
- `API_BASE_URL` — базовый URL API (по умолчанию: `http://api:8000`)

Пример `.env`:
```dotenv
# Database
database_url=postgresql://postgres:postgres@localhost:5432/postgres
POSTGRES_PASSWORD=postgres
POSTGRES_USER=postgres
POSTGRES_DB=postgres

# API
CLOUDPUB_TOKEN=your_token_here

# Telegram Bot
BOT_TOKEN=1234567890:ABCdefGHIjklMNOpqrsTUVwxyz
API_BASE_URL=http://localhost:8000
```

> Примечание: при запуске через Compose сервис `db` использует переменные из `.env`; локально укажите собственный DSN.

---

## 🗄 Миграции БД
- Создать ревизию: `alembic revision -m "init" --autogenerate`
- Применить: `alembic upgrade head`
- Откатить: `alembic downgrade -1`

ORM‑модели: `app/models/db.py` (таблицы: `parts`, `instructions`, `instruction_steps`, `instruction_tags`, `instruction_tag_links`, `instruction_parts`, `instruction_photos`, `file_uploads`).

---

## 🖼 Медиафайлы
- Статика монтируется и раздаётся с префиксом `/media` (см. `app/main.py`).
- Загрузки пишутся в `media/uploads/{entity_type}/{entity_id}/...`.
- Публичные URL строятся как `/media/uploads/...`.

---

## 🧩 API обзор
База URL: `/` (основные ресурсы под `/v1`). Документация: `/docs`, `/redoc`.

- 🩺 `GET /health` — статус.

- 🔧 Parts
  - `POST /v1/parts` — создать
  - `GET /v1/parts?q=&limit=` — список с поиском по названию/описанию/ID
  - `GET /v1/parts/lookup?qr_code=&barcode=&classifier_id=` — поиск по идентификатору (нужен хотя бы один)
  - `GET /v1/parts/{id}` — получить
  - `PUT /v1/parts/{id}` — обновить
  - `DELETE /v1/parts/{id}` — удалить

- 📘 Instructions
  - `POST /v1/instructions` — создать
  - `GET /v1/instructions` — список / поиск (`?q=&limit=`)
  - `GET /v1/instructions/paged` — курсорная пагинация (`?q=&limit=&cursor=`)
  - `GET /v1/instructions/by-code?qr_code=|barcode=` — по коду
  - `GET /v1/instructions/{id}` — детально
  - `PUT /v1/instructions/{id}` — обновить поля + `parts[]`, `tags[]`, `photos[]`
  - `DELETE /v1/instructions/{id}` — удалить

- 🪜 Steps
  - `POST /v1/instructions/{instruction_id}/steps` — создать (уникальный `step_number`)
  - `GET /v1/instructions/{instruction_id}/steps` — список
  - `PUT /v1/instructions/steps/{step_id}` — обновить
  - `DELETE /v1/instructions/steps/{step_id}` — удалить

- 🖼 Files
  - `POST /v1/upload/{entity_type}/{entity_id}/{field_name}` — загрузить
  - `PUT /v1/files/{file_id}` — обновить
  - `GET /v1/files/{entity_type}/{entity_id}` — список по сущности
  - `DELETE /v1/files/{file_id}` — удалить

---

## 🧪 Примеры запросов
Создание детали:
```bash
curl -X POST http://localhost:8000/v1/parts \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Мотор X200",
    "description": "Бесколлекторный двигатель",
    "qr_code": "QR-123",
    "barcode": "BC-123",
    "classifier_id": "CL-123"
  }'
```

Поиск детали по QR:
```bash
curl "http://localhost:8000/v1/parts/lookup?qr_code=QR-123"
```

Обновление инструкции с привязками:
```bash
curl -X PUT http://localhost:8000/v1/instructions/1 \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Сборка узла ротора",
    "parts": [1, 2, 3],
    "tags": ["ротор", "механика"],
    "photos": ["/media/uploads/instruction/1/photo1.jpg"]
  }'
```

Загрузка изображения:
```bash
curl -X POST "http://localhost:8000/v1/upload/instruction/1/thumbnail" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@/path/to/image.jpg"
```

Получение агрегированного JSON инструкции:
```bash
curl "http://localhost:8000/v1/instructions/1/downloadable"
```

### 🤖 Примеры использования Telegram бота

**Поиск деталей:**
1. Отправьте `/start` боту
2. Нажмите "📄 Список деталей"
3. Нажмите "🔍 Поиск"
4. Введите название, описание или ID детали
5. Получите результаты с коллажем

**Создание детали:**
1. Нажмите "➕ Создать деталь"
2. Заполните поля: название, описание, фото, QR, штрих-код, classifier ID
3. Нажмите "Создать"
4. Деталь сохранится в базе данных

**Управление деталями:**
- Просмотр: нажмите на деталь в списке
- Редактирование: измените поля в режиме просмотра
- Удаление: нажмите "🗑️ Удалить" и подтвердите

---

## 📦 Скрипты и начальные данные
Каталог `scripts/` содержит утилиты:
- `seed_parts.py` — сидинг деталей
- `seed_instructions.py`, `seed_instruction_steps.py` — создание инструкций и шагов
- `update_instructions.py` — массовые обновления

Запуск (после настройки ENV и миграций):
```bash
python scripts/seed_parts.py
python scripts/seed_instructions.py
python scripts/seed_instruction_steps.py
```

---

## ❓ FAQ

### 🔧 API
- **Какой формат идентификаторов поддерживается?**
  QR‑код, штрих‑код, а также произвольный `classifier_id` (например, из ML‑классификатора).
- **Можно ли хранить 3D‑модели?**
  Да, храните ссылки (`model3d_url`) и отдавайте через `/media` или внешнее хранилище/CDN.
- **Есть ли ограничения по типам загружаемых файлов?**
  Разрешены: `image/jpeg`, `image/png`, `image/gif`, `image/webp` (см. `FileService`).

### 🤖 Telegram Bot
- **Как работает поиск деталей?**
  Поиск работает по подстрокам и не зависит от регистра. Ищет по названию, описанию, QR-коду, штрих-коду и classifier ID.
- **Поддерживается ли многоязычность?**
  Да, бот автоматически определяет язык пользователя и поддерживает русский и английский языки.
- **Как работает кэширование коллажей?**
  Коллажи автоматически кэшируются по хешу URL изображений для ускорения повторных запросов.
- **Что происходит при ошибках?**
  Бот gracefully обрабатывает ошибки, показывая понятные сообщения пользователю и fallback на текстовые сообщения.
