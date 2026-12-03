# Кототиндер

Flutter-приложение: случайные коты (TheCatAPI), лайки/пропуски, детали кота и каталог пород.

Полный README из 8 разделов для сдачи будет собран после quality gates и ревью. Пока ориентиры:

- Спецификация: [docs/spec.md](docs/spec.md)
- Решения: [docs/decisions.md](docs/decisions.md)
- Quality gates: [docs/quality-gates.md](docs/quality-gates.md)
- Траектория: с агентом (Cursor)

## Быстрый запуск (локально)

1. Скопируйте `config.example.json` → `config.json`, подставьте ключ TheCatAPI.
2. `flutter run --dart-define-from-file=config.json`

Для mock-ошибок: `python tool/mock_cat_api.py --mode empty` и `CAT_API_BASE_URL=http://127.0.0.1:8765/v1`.
