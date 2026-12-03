# Кототиндер

## Описание приложения

Кототиндер - Flutter-приложение для Android в духе Tinder, только вместо людей коты. На главном экране карточка случайного кота из [TheCatAPI](https://docs.thecatapi.com/) с породой: свайп вправо или сердце - лайк, свайп влево или крестик - пропуск. Тап по фото открывает подробности о породе этого же кота. На второй вкладке - каталог всех пород с описанием и характеристиками.

## Выполненный функционал

- Случайный кот с породой: `GET /images/search?limit=1&has_breeds=1&include_breeds=1`, ключ в заголовке `x-api-key`.
- Лайк и пропуск кнопками и свайпом. Кнопка и жест запускают одну и ту же анимацию и одно и то же действие, по ходу свайпа на карточке проступает штамп "ЛАЙК" или "НЕТ".
- Счётчик лайков в шапке, растёт только от лайка. Быстрые повторные нажатия, пока грузится следующий кот, игнорируются.
- Детали кота: то же фото (Hero-переход), порода, характер, описание. Back возвращает к тому же коту, счётчик не меняется. Детали не делают новых запросов.
- Каталог пород (`GET /breeds`): миниатюра, страна и срок жизни в списке; в деталях описание и характеристики - родина, продолжительность жизни, шерсть, вес, характер.
- Ошибки: нет сети на старте и посреди работы, таймаут 10 с, HTTP 401/403/429/5xx, пустой ответ, кот без породы (3 попытки), битая картинка, нет ключа в сборке. На каждую - текст для человека и кнопка "Повторить". Счётчик и загруженный список пород при ошибке не теряются.
- Ключ и адрес API только через `--dart-define`, ключа нет в истории git.
- Метки для проверки (Key и Semantics identifier): `cat_card`, `cat_breed_name`, `like_button`, `dislike_button`, `like_counter`, `breeds_tab`, `retry_button`.
- Своя иконка, шрифт Onest с кириллицей (OFL, лежит в `assets/fonts`), вёрстка проверена на ширине 320.
- Дополнительно: скелетон и анимация загрузки, подсказка про свайп до первого действия, лёгкая вибрация при свайпе, mock-сервер `tool/mock_cat_api.py` для повторяемой проверки ошибок.

## Невыполненный функционал и известные проблемы

- Лайки не сохраняются между запусками - в задании этого нет, в спецификации вынесено за рамки.
- Описания и названия пород на английском, так их отдаёт TheCatAPI.
- В деталях кота с главного экрана нет веса: в ответе `/images/search` порода приходит без него. В каталоге пород вес есть.
- В web-версии (не сдаётся, использовалась для проверок), если домен картинки не отвечает совсем, карточка остаётся серой без надписи "Фото не загрузилось". В APK заглушка показывается.
- Release подписан debug-ключом: для учебной сдачи этого достаточно, в магазин такой APK не загрузить.

## Скриншоты

Release APK на эмуляторе Pixel 7 (Android 16), живой API.

| Колода | Детали кота | Породы | Детали породы | Нет сети |
|---|---|---|---|---|
| <img src="docs/screenshots/deck.png" width="160"> | <img src="docs/screenshots/cat-details.png" width="160"> | <img src="docs/screenshots/breeds.png" width="160"> | <img src="docs/screenshots/breed-details.png" width="160"> | <img src="docs/screenshots/error-offline.png" width="160"> |

## APK

[Скачать app-release.apk (v1.0.0)](https://github.com/Ariabochkina/catsTinder/releases/download/v1.0.0/app-release.apk) - [страница релиза](https://github.com/Ariabochkina/catsTinder/releases/tag/v1.0.0).

## Запуск и проверки

Flutter 3.47.6 (stable), Dart 3.13.5.

```bash
cp config.example.json config.json   # и вписать свой ключ TheCatAPI
flutter pub get
flutter run --dart-define-from-file=config.json
flutter build apk --release --dart-define-from-file=config.json
```

То же без файла: `flutter build apk --release --dart-define=CAT_API_KEY=your_key_here`. Адрес по умолчанию `https://api.thecatapi.com/v1`, поменять можно через `--dart-define=CAT_API_BASE_URL=...`.

Выполненные проверки (подробно, с commit и результатом - в [журнале quality gates](docs/quality-gates.md)):

- `dart format --set-exit-if-changed .` - 0 изменений;
- `flutter analyze` - "No issues found!";
- `flutter build apk --release --dart-define-from-file=config.json` - APK собран, установлен и запущен на эмуляторе;
- сценарии S1-S8 и ошибки E1-E10 из [спецификации](docs/spec.md): на эмуляторе с живым API и в Chrome с mock-сервером (`python tool/mock_cat_api.py --mode ok|empty|no_breed|slow|http500|bad_image|forbidden`);
- узкий экран 320 px и иконка на лаунчере.

## Устройство приложения

_Раздел пишет автор своими словами._

## Траектория и использование ИИ

Траектория: с агентом. Агент - Cursor (модели Claude). Агент писал код, черновики документов, mock-сервер, иконку и прогонял проверки. Я ставила задачу, принимала спецификацию до кода, выбирала решения, давала ключ API и проверяла результат.

- Спецификация: [docs/spec.md](docs/spec.md) (закоммичена раньше кода, `b910751`)
- Решения и их изменения: [docs/decisions.md](docs/decisions.md)
- Quality gates и журнал: [docs/quality-gates.md](docs/quality-gates.md)
- Ревью результата агента: [docs/review.md](docs/review.md)
