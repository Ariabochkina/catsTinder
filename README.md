# Kototinder

## Описание приложения

Kototinder - Flutter-приложение для Android: колода котов в духе Tinder, но спокойнее и «по-кошачьи». Интерфейс на английском - так приходят данные [TheCatAPI](https://docs.thecatapi.com/). На главном экране крупная карточка с породой: свайп вправо или сердце - лайк, влево или крестик - пропуск. Тап по фото открывает детали этой же породы. Вторая вкладка - каталог пород.

Визуально: тёплый ivory-фон, dusty mauve / rosewood акцент, шрифты Fraunces (заголовки) и Onest (текст), своя иконка.

## Выполненный функционал

- Случайный кот с породой: `GET /images/search?limit=1&has_breeds=1&include_breeds=1`, заголовок `x-api-key`.
- Лайк и пропуск кнопками и свайпом. Одна анимация и одно действие; на карточке штампы LIKE / NOPE.
- Счётчик лайков в шапке. Пока грузится следующий кот, повторные нажатия игнорируются.
- Детали кота: то же фото (Hero), Origin / Lives / Coat, Temperament, About the breed. Back возвращает к тому же коту и тому же счётчику. Новых запросов нет.
- Каталог пород (`GET /breeds`): миниатюра, страна и срок жизни; в деталях те же характеристики плюс вес, если API его отдал.
- Ошибки: нет сети на старте и посреди работы, таймаут 10 с, HTTP 401/403/429/5xx, пустой ответ, кот без породы (до 3 попыток), битая картинка, нет ключа в сборке. Текст для человека и кнопка Retry. Счётчик и загруженный список пород не сбрасываются.
- Ключ и база API только через `--dart-define` / `--dart-define-from-file`. `config.json` в `.gitignore`.
- Semantics / Key: `cat_card`, `cat_breed_name`, `like_button`, `dislike_button`, `like_counter`, `breeds_tab`, `retry_button`.
- Своя иконка, локальные шрифты (OFL), проверка на ширине ~320.
- Дополнительно: скелетон загрузки, подсказка про свайп до первого действия, вибрация при свайпе, mock `tool/mock_cat_api.py` для повторяемых ошибок.

## Невыполненный функционал и известные проблемы

- Лайки не сохраняются между запусками - в задании этого нет, в спецификации вынесено за рамки.
- В ответе `/images/search` отдельных кличек не нашла - на карточке порода.
- В деталях кота с главного экрана нет веса: в `/images/search` порода приходит без него. В каталоге пород вес есть.
- На web (только для проверок, не сдаётся): если домен картинки совсем не отвечает, карточка может остаться серой без текста. В APK заглушка есть.
- Release подписан debug-ключом: для учебной сдачи достаточно, в магазин такой APK не загрузить.

## Скриншоты

Финальная версия, эмулятор Pixel 7 (Android 16). Основные экраны - живой API; loading и часть ошибок - локальный mock.

| Deck | Swipe like | Swipe nope | Loading |
|---|---|---|---|
| <img src="docs/screenshots/deck.png" width="140"> | <img src="docs/screenshots/swipe-like.png" width="140"> | <img src="docs/screenshots/swipe-nope.png" width="140"> | <img src="docs/screenshots/loading.png" width="140"> |

| Cat details | About (scrolled) | Breeds | Breed details | About breed |
|---|---|---|---|---|
| <img src="docs/screenshots/cat-details.png" width="140"> | <img src="docs/screenshots/cat-details-about.png" width="140"> | <img src="docs/screenshots/breeds.png" width="140"> | <img src="docs/screenshots/breed-details.png" width="140"> | <img src="docs/screenshots/breed-details-about.png" width="140"> |

| Offline | Timeout | HTTP 500 | Photo failed |
|---|---|---|---|
| <img src="docs/screenshots/error-offline.png" width="140"> | <img src="docs/screenshots/error-timeout.png" width="140"> | <img src="docs/screenshots/error-server.png" width="140"> | <img src="docs/screenshots/error-photo.png" width="140"> |

У части пород в TheCatAPI нет картинки - в списке буква вместо фото, это не «не успело прогрузиться».

## APK

[Скачать app-release.apk (v1.0.0)](https://github.com/Ariabochkina/catsTinder/releases/download/v1.0.0/app-release.apk) - [страница релиза](https://github.com/Ariabochkina/catsTinder/releases/tag/v1.0.0).

APK нужно собрать с того же commit, что сдаётся, командой из раздела ниже, и выложить в Release с тегом `v1.0.0`.

## Запуск и проверки

Flutter 3.47.6 (stable), Dart 3.13.5.

```bash
cp config.example.json config.json   # вписать свой ключ TheCatAPI
flutter pub get
flutter run --dart-define-from-file=config.json
flutter build apk --release --dart-define-from-file=config.json
```

Без файла: `flutter build apk --release --dart-define=CAT_API_KEY=your_key_here`. База по умолчанию `https://api.thecatapi.com/v1`.

Выполненные проверки (подробно, с commit и результатом - в [журнале quality gates](docs/quality-gates.md)):

- `dart format --set-exit-if-changed .` - 0 изменений;
- `flutter analyze` - "No issues found!";
- `flutter build apk --release --dart-define-from-file=config.json` - APK собран и проверен на эмуляторе;
- сценарии S1-S8 и ошибки E1-E10 из [спецификации](docs/spec.md) - эмулятор + живой API и Chrome + mock;
- узкий экран ~320 px и иконка на лаунчере;
- ревью автора - чеклист в [docs/review.md](docs/review.md) пройден.

## Устройство приложения

Состояние я вынесла выше вкладок, в HomeShell. Там два объекта: CatSession (текущий кот, число лайков, статус колоды) и BreedCatalog (список пород). Сделала так специально, чтобы смена вкладки ничего не сбрасывала - ушла на Breeds, вернулась, а кот и счётчик как были. Сами экраны состояние почти не хранят, они его слушают и перерисовываются.

С лайком путь такой. Жмёшь сердце или свайпаешь вправо - сначала отрабатывает анимация улёта (та же, что у жеста, чтобы кнопка и свайп ощущались одинаково). Уже после этого вызывается CatSession.like(). Он смотрит, что колода в статусе ready, то есть кот реально на экране, иначе просто выходит: так отсекаются быстрые повторные тапы, пока грузится следующий. Если можно действовать - плюсует счётчик, ставит загрузку и идёт за новым котом. Пропуск устроен так же, только счётчик не трогает.

Сеть у меня в одном классе, CatApi. Пакет http, таймаут десять секунд, ключ только из --dart-define, чтобы он не оказался в репозитории. JSON разбираю в моделях без принудительных !, а сбои превращаю в свои типы ошибок с нормальным текстом: нет сети, долго нет ответа, 401/500, пустой ответ, кот без породы и так далее. UI показывает этот текст и кнопку Retry. Retry только повторяет запрос - лайки и уже загруженные породы не обнуляет. На экран деталей кота отдельный запрос не хожу: туда передаётся та же модель и тот же url фото, поэтому Back возвращает ровно к тому же состоянию.

## Траектория и использование ИИ

Траектория: с агентом. Агент - Cursor. Агент писал код, документы процесса, mock-сервер, иконку и помогал с проверками. Я ставила задачу, принимала спецификацию до кода, выбирала решения (язык UI, палитра, характеристики пород), давала ключ API и проверяла результат по чеклисту ревью.

- Спецификация: [docs/spec.md](docs/spec.md) (раньше кода, `b910751`)
- Решения: [docs/decisions.md](docs/decisions.md)
- Quality gates и журнал: [docs/quality-gates.md](docs/quality-gates.md)
- Ревью: [docs/review.md](docs/review.md)
