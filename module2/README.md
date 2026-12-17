# Модульний контроль 2: Flutter Advanced

Застосунок демонструє роботу з локальними налаштуваннями, файлами, HTTP API та тестуванням у Flutter. Практична частина об'єднана в одному застосунку з трьома екранами: історія пошуку, нотатки та список користувачів.

## Мета роботи

Закріпити навички збереження даних на пристрої, серіалізації JSON, роботи з REST API, обробки мережевих помилок, кешування та автоматизованого тестування Flutter-застосунків.

## Реалізовані завдання

### 1. Історія пошуку

SearchHistoryService зберігає запити через SharedPreferences. Метод add() обрізає пробіли, ігнорує порожній рядок, переносить повторний запит на початок списку та залишає не більше десяти елементів. Реалізовані getAll(), remove() і clear(). Екран відображає історію, дозволяє видаляти окремі елементи й очищати список.

### 2. Нотатки у JSON-файлі

Модель Note має поля id, title, body та updatedAt, а також методи toJson() і fromJson(). NotesRepository читає та зберігає список у notes.json у директорії документів застосунку. save() створює нотатку або оновлює її за ідентифікатором, delete() видаляє її. Відсутній файл означає порожній список. Пошкоджений JSON повертає зрозуміле повідомлення через NotesFileException; екран показує помилку й кнопку повторного завантаження.

### 3. Мережа та офлайн-режим

UsersRepository отримує дані з https://jsonplaceholder.typicode.com/users за допомогою http.Client. Запит має таймаут п'ять секунд і приймає лише HTTP 200. Модель User містить вкладену адресу UserAddress. Успішна відповідь кешується в SharedPreferences. Якщо мережевий запит завершується помилкою, застосунок показує останній збережений список; якщо кешу немає — стан помилки з кнопкою «Повторити». Також реалізовані стани завантаження та порожньої відповіді.

### 4. Автоматизовані тести

- п'ять unit-тестів класу Cart, включно з перевіркою помилки для кількості 0 і від'ємного значення;
- чотири тести SearchHistoryService для порожнього запиту, дублікатів, ліміту та видалення;
- widget-тест, який вводить запит і перевіряє його появу в історії;
- чотири тести NotesRepository для відсутнього файлу, створення й оновлення, видалення та пошкодженого JSON;
- три тести UsersRepository з MockClient: успішна відповідь, HTTP 500 і використання кешу без мережі.

## Технології

- Dart 3.13.2 — мова програмування.
- Flutter 3.51.0-1.0.pre-64 — фреймворк інтерфейсу.
- Material 3 — компоненти інтерфейсу.
- shared_preferences — історія пошуку та кеш користувачів.
- path_provider — отримання директорії документів.
- dart:convert — перетворення JSON.
- http — HTTP-запит і MockClient у тестах.
- flutter_test — unit- і widget-тести.

## Архітектура

Екрани викликають окремі сервіси та репозиторії. Це відокремлює інтерфейс від зберігання даних і дозволяє підставляти тестові залежності.

```mermaid
flowchart LR
  SearchScreen --> SearchHistoryService --> SharedPreferences
  NotesScreen --> NotesRepository --> NotesJson[notes.json]
  NotesRepository --> Documents[Директорія документів]
  UsersScreen --> UsersRepository --> JsonPlaceholder[JSONPlaceholder API]
  UsersRepository --> UserCache --> SharedPreferences
```

Для мережевого тестування UsersRepository приймає http.Client через конструктор. У production використовується звичайний клієнт, а тести передають MockClient, тому тестові запити не залежать від доступності зовнішнього сервера.

## Структура проєкту

```text
module2/
├── android/             # Конфігурація Android-застосунку
├── ios/                 # Конфігурація iOS-застосунку
├── linux/               # Конфігурація Linux desktop-застосунку
├── macos/               # Конфігурація macOS-застосунку
├── web/                 # Файли запуску вебверсії
├── windows/             # Конфігурація Windows-застосунку
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── cart.dart
│   │   ├── note.dart
│   │   └── user.dart
│   ├── repositories/
│   │   ├── notes_repository.dart
│   │   └── users_repository.dart
│   ├── screens/
│   │   ├── notes_screen.dart
│   │   ├── search_history_screen.dart
│   │   └── users_screen.dart
│   └── services/
│       ├── search_history_service.dart
│       └── user_cache.dart
├── test/
│   ├── cart_test.dart
│   ├── notes_repository_test.dart
│   ├── search_history_service_test.dart
│   ├── search_history_widget_test.dart
│   └── users_repository_test.dart
├── ai_usage.md
├── analysis_options.yaml
├── module_control_answers.md
├── module_control_answers.docx
├── pubspec.yaml
├── pubspec.lock
├── README.md
└── video_script.md
```

## Запуск і перевірка

Потрібні Flutter SDK і доступний пристрій, емулятор або настільна ціль Flutter. З кореневої папки проєкту виконайте:

```bash
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <device-id>
```

Замість <device-id> підставте ідентифікатор пристрою з flutter devices. Для macOS також можна запустити:

```bash
flutter run -d macos
```

Для першого завантаження списку користувачів потрібне підключення до інтернету. Після успішної відповіді список зберігається локально та доступний у разі наступної мережевої помилки.

### Результат перевірки

У цьому проєкті flutter analyze завершився без зауважень. flutter test успішно виконав 17 автоматизованих тестів.

## Висновок

У роботі реалізовано збереження невеликих налаштувань у SharedPreferences, файлове сховище нотаток у JSON, отримання та кешування даних REST API, а також ізольоване тестування логіки й інтерфейсу. Ін'єкція HTTP-клієнта дає змогу перевіряти успішні та помилкові відповіді без реального запиту до сервера.

## Використання ШІ

Під час роботи ChatGPT допомагав із документацією. Детальний опис напрямків допомоги наведено у файлі [ai_usage.md](ai_usage.md).
