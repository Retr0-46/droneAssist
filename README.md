# 🚁 DronAssistApp — мобильный ассистент сборки БПЛА

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-ready-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-ready-000000?style=for-the-badge&logo=apple&logoColor=white)
[![OpenAPI](https://img.shields.io/badge/API-DronAssistService-85EA2D?style=for-the-badge&logo=swagger&logoColor=black)](#-api)

</div>

> Полнофункциональное мобильное приложение для помощи в сборке БПЛА: поиск инструкций, офлайн‑кэш, пошаговая сборка, сканирование QR/штрих‑кодов и распознавание деталей на базе TensorFlow Lite.

---

## 📋 Содержание
- [🎯 Назначение](#-назначение)
- [✨ Возможности](#-возможности)
- [🖥 Скриншоты интерфейса](#-скриншоты-интерфейса)
- [🏗 Архитектура и стек](#-архитектура-и-стек)
- [🚀 Установка и запуск](#-установка-и-запуск)
- [⚙️ Конфигурация](#️-конфигурация)
- [🧩 API](#-api)
- [🧪 Тестирование](#-тестирование)
- [📦 Ассеты и ML‑модель](#-ассеты-и-ml-модель)
- [❓ FAQ](#-faq)

---

## 🎯 Назначение
DronAssistApp ускоряет и упрощает сборку БПЛА, предоставляя удобный интерфейс с инструкциями, списком деталей, пошаговой сборкой и встроенными инструментами поиска/сканирования.

- Подходит для сборщиков, инженеров и сервисных специалистов
- Поддерживает онлайн/офлайн сценарии (кэш инструкций)
- Совместим с Android, iOS, Web, Desktop (по возможностям Flutter)

---

## ✨ Возможности

### 🏠 Главная (Home)
- Поиск по инструкциям
- Карточки дронов с тегами и изображениями
- Курсорная пагинация: автоматическая подгрузка при прокрутке
- Кнопка камеры для QR/бар‑сканера

### 🔐 Вход (Login)
- Стеклянный (glassmorphism) UI, служит референсом по дизайну

### 📘 Инструкция (Assembly)
- Загрузка детальной инструкции по ID
- Экран подтверждения деталей с предпросмотром фотографий
- Пошаговая сборка: прогресс, изображения, подсказки
- Офлайн‑кэширование инструкции и повторная загрузка
- Кнопка «Не могу определить деталь» → экран распознавания

### 📷 Сканер (QR/Barcode)
- Поиск дрона по отсканированному артикулу или ручному вводу
- Диалог предварительного просмотра и переход к сборке

### 🤖 Распознавание деталей (TensorFlow Lite)
- Камера на базе `camera` и инференс через `flutter_tensorflow_lite`
- Отображение распознанной метки в реальном времени

---

## 🖥 Скриншоты интерфейса
> Добавьте свои скриншоты в `glassui/assets/images/` и вставьте здесь.

- Home: список инструкций, поиск, пагинация
- Assembly: подтверждение деталей, шаги, прогресс
- Scanner: камера с оверлеем и ручным вводом артикула
- Recognize: детекция деталей TFLite

---

## 🏗 Архитектура и стек

- Flutter, Dart
- Сетевой слой: `http`
- Кэш инструкций: `path_provider` + локальные JSON
- Камера: `camera`
- ML: `flutter_tensorflow_lite`
- Дизайн: стеклянные виджеты, анимации, `SliverAppBar`, `CustomScrollView`

Основные модули:
- `lib/screens/home_page.dart` — главная, поиск, пагинация, карточки
- `lib/screens/assembly_page.dart` — загрузка/кэш инструкций, шаги
- `lib/screens/scanner_page.dart` — сканирование QR/штрих‑кодов
- `lib/screens/recognize_page.dart` — распознавание TFLite
- `lib/services/api_service.dart` — работа с API DronAssistService
- `lib/services/instruction_cache_service.dart` — офлайн‑кэш
- `lib/models/*.dart` — модели `Drone`, `Instruction`

---

## 🚀 Установка и запуск

```bash
# 1) Установите зависимости
flutter pub get

# 2) Запуск на устройстве/эмуляторе
flutter run

# (опционально) чистка кеша сборки
flutter clean && flutter pub get
```

Для Android: проверьте разрешения камеры в `AndroidManifest.xml`.
Для iOS: добавьте `NSCameraUsageDescription` в `Info.plist`.

---

## ⚙️ Конфигурация

Переменные и параметры:
- Базовый URL API задаётся в `ApiService._baseUrl` (`https://dronassist.cloudpub.ru`)
- Лимиты и курсор пагинации управляются параметрами `getInstructions(q, limit, cursor)`
- Пути ассетов: `glassui/assets/*` (подключены в `pubspec.yaml`)

---

## 🧩 API
Приложение использует публичный API DronAssistService:

- `GET /v1/instructions/paged?q=&limit=&cursor=` — список инструкций с курсорной пагинацией
- `GET /v1/instructions/{id}` — детально (заголовок, фото, теги, parts)
- `GET /v1/parts/{id}` — получение детали
- `GET /v1/instructions/{id}/downloadable` — агрегированный JSON для сборки

Ответы отображаются в UI, поля маппятся в модели приложения (`Drone`, `Instruction`).

---

## 🧪 Тестирование

```bash
flutter test
```

Также предусмотрено ручное тестирование:
- Поиск по строке на главной — проверка дебаунса
- Прокрутка списка — проверка пагинации
- Оффлайн режим — проверка загрузки инструкций из кэша
- Камера — проверка сканера и распознавания

---

## 📦 Ассеты и ML‑модель

Ассеты подключены в `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/drones/
    - assets/images/
    - assets/labels.txt
    - assets/model.tflite
```

Файлы:
- `assets/model.tflite` — модель TensorFlow Lite
- `assets/labels.txt` — метки классов (пример: `board`, `wire`, `nothing`)

---

## ❓ FAQ

- Почему не грузятся новые карточки на главной? — Убедитесь, что включена курсорная пагинация и обрабатывается `next_cursor`.
- Почему не открывается камера? — Проверьте разрешения на платформе и инициализацию `CameraController`.
- Почему нет офлайн инструкции? — Инструкция кэшируется после первого успешного открытия; проверьте `InstructionCacheService`.
- Как распознаются детали? — Поток кадров из `camera`, периодический инференс через TFLite, результат показывается внизу экрана.

---
