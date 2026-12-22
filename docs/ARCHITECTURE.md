# Устройство SmartClicker

Код программы — `SmartClicker/lib/`. Три слоя, зависимости идут только сверху вниз:

```
app/       приложение: экраны, состояние, службы, тексты справки   (Flutter)
  ↓
core/      логика без интерфейса: язык, движок, зрение, блоки…      (чистый Dart)
  ↓
platform/  доступ к ОС за общим интерфейсом: Windows, заглушка      (dart:ffi)
```

`core/` и `platform/` не знают про Flutter: их можно проверять обычными тестами и запускать в изоляте скрипта.

## Карта папок

```
lib/
  main.dart                    вход: одна копия программы, журнал сбоев, окно
  core/
    lang/        язык ClickScript: lexer → parser (ast) → interpreter;
                 checker (проверка до запуска), completions (подсказки команд),
                 picture_refs (где скрипт упоминает картинку, переименование),
                 ask_scan (вопросы ask до запуска); walkNode в ast.dart — обход дерева;
                 script_refs (run_script: поиск скрипта по имени, переименование),
                 line_diff (построчные различия), file_refs (какие файлы читает и пишет скрипт),
                 script_search (поиск по всем скриптам)
    engine/      runtime.dart — среда работающего скрипта (пауза, стоп, лимиты); runtime_use — use("…") (функции другого скрипта); runtime_show — show() и закреплённые переменные (мини-панель);
                 runtime_args / runtime_input — разбор аргументов, ввод;
                 runtime_safety — защита от самоуничтожения внутри движка;
                 runtime_profile — профилировщик (время строк и функций);
                 runtime_reactions — реакции on_key / every / on_image;
                 builtins/ — встроенные функции по темам (mouse, keyboard, time,
                 screen, windows, system, files — JSON-файлы для других программ, util); runner — изолят; human — «как человек»
    vision/      bitmap, png (свой кодек), image_search (поиск картинки; image_search_all — все места, find_images),
                 paddle_ocr, ocr (выбор способа распознавания), frame_diff (изменение области),
                 text_match (нестрогое сравнение текста: similar, errors:)
    blocks/      конструктор блоков: blocks (код ↔ блоки), expr, catalog (подписи-фразы; «как код» строится в app/ui/blocks/render — codePieces, say)
    recorder/    запись действий в код
    storage/     app_paths, data_location (где папка с данными, перенос), settings (+ language — язык интерфейса),
                 script_store, schedule_task, example_scripts, check_scripts, zip,
                 backup (резервная копия всего, восстановление, сброс),
                 share_pack («Поделиться»: архив скрипта, импорт, опасные команды),
                 clip_history (история буфера обмена и корзина), trash (корзина
                 удалённых скриптов/папок/картинок), auto_backup (ежедневная копия),
                 script_versions (прошлые версии скрипта: откладываются в ScriptStore.write)
    automation/  автозапуск по программе (autorun), по изменению файла (file_watch), сторож игры (game_guard)
    reports/     отчёты об ошибках, журнал сбоев программы
    system/      «Доступы»: что работает на этом компьютере и что мешает;
                 startup — запуск вместе с Windows (команда, разбор записи);
                 safety — безопасный режим (safe.txt, reset.txt, петля падений) и
                 правила защиты от самоуничтожения (выключение, процессы, запись)
  platform/
    backend.dart          интерфейс к ОС (ввод, экран, окна, процессы, система)
    stub_backend.dart     заглушка для тестов и неподдержанных ОС
    keys.dart             имена клавиш ↔ коды
    windows/              реализация для Windows: windows_backend (ввод, экран),
                          system_windows (окна, процессы, система), program_window
                          (трей, маркер, рамка, мини-панель), win32_bindings,
                          ocr (Windows.Media.Ocr), tray (+ tray_icon — точка
                          состояния на значке), single_instance,
                          folder_dialog (выбор папки), com (вызовы COM),
                          key_hook (горячие клавиши не доходят до других программ;
                          мышь человека / скрипта для «мышь в угол»; призрак записи),
                          startup_entry (запуск вместе с Windows, реестр HKCU\Run),
                          clipboard_windows (буфер: файлы, картинки, пометки паролей)
    onnx/ort.dart         ONNX Runtime для PaddleOCR
  app/
    state/        AppController: app_controller.dart (поля, создание) +
                  controller_*.dart — действия по темам (scripts, settings, debug,
                  notify, run, autorun, window, files, reports, record, hotkeys, ask, batch,
                  backup, safety — безопасный режим и задержка автоматики, language — язык интерфейса, watch — скрипты,
                  изменённые снаружи, requests — --run / --stop и state.json…); edit_history.dart — Ctrl+Z / Ctrl+Y своего скрипта;
                  script_stats.dart — статистика скриптов по истории запусков;
                  history_filter.dart — фильтры и сортировка истории запусков
    services/     ocr_install (загрузка моделей по кнопке)
    l10n/         тексты интерфейса по ключам: l10n.dart (tr('ключ', {'имя': …}), текущий язык),
                  catalog.dart + catalog_*.dart + messages_*.dart (по файлу на область: русский, английский и
                  «где используется» для переводчика), translation_file.dart (английский
                  JSON-образец «Выгрузить перевод», проверка «Загрузить перевод»)
    help/         русские руководства и guides_en.dart, справочник языка, help_texts.dart
    (ui/vision/picture_actions.dart — окна «где используется», переименование, удаление картинки)
    templates/    шаблоны окна «Новый скрипт»
    ui/           экраны, по папке на экран:
                  home/ (+ safety_banner — полоса безопасного режима, external_change_banner —
                  скрипт изменён снаружи) scripts/ editor/ blocks/ (+ render/) help/ settings/
                  autorun/ history/ tools/ vision/ notes/ new_script/ mini_panel/
                  widgets/ — общие части (заголовок страницы, диалоги, SplitView…)
test/   тесты (flutter test)
tool/   проверки на Windows (dart run tool/smoke*.dart), check_windows_bundle.ps1,
        снимки README (flutter test tool/readme_test.dart на Windows)
.github/workflows/  check.yml — анализ и тесты на GitHub при каждом push; release.yml — ZIP по тегу v*
```

## Правила

- **Один файл — одна задача.** Ориентир — до 400–500 строк; больше — делить по смыслу. Но то, что тесно связано (модель блоков, интерпретатор), лучше держать вместе, чем резать ради цифры.
- В начале каждого файла 1–3 строки комментария: что он делает и с чем связан.
- Имена файлов — латиницей и по смыслу (`settings_screen.dart`, `script_store.dart`).
- Новый экран, раздел настроек, формат файла, служба — отдельный файл. Новый экран — своя папка в `app/ui/`.
- Новая реализация ОС — файл/папка в `platform/`, реализующая `PlatformBackend`; новый способ распознавания текста — в `core/vision/` и одна строка выбора в `ocr.dart`.
- Не копировать код: общее — в одну функцию (`app/ui/widgets/`, `core/…`).
- Большой класс делится на части библиотеки (`part` / `part of`):
  - методы — в расширения (`extension … on Класс`), поля и `@override` остаются в основном файле
    (так устроены `AppController`, `ScriptRuntime`, конструктор блоков, редактор кода);
  - если класс реализует интерфейс (`WindowsBackend`), части — примеси (`mixin … implements PlatformBackend`);
  - в расширении статические члены класса пишутся с именем класса (`ScriptRuntime.hex(…)`),
    а методы с именем, как у функций из импортов, — через `this.` (`this.sleep(…)`);
  - `setState` / `notifyListeners` из расширений вызываются через обёртки `_setState` / `_changed`.
- Никаких Flutter-плагинов с нативным кодом: Windows вызывается через `dart:ffi`.
- Тексты интерфейса — через `tr('область.ключ')` из `app/l10n/`. Ключи стабильные: не переименовывать без нужды
  (на них ссылаются загруженные переводы пользователей). Подстановки — `{имя}`, одинаковые в русском и английском.
  Не переводятся: синтаксис ClickScript и имена его функций, ключи JSON настроек, форматы файлов, код,
  который генерируют шаблоны. Для встроенных фрагментов скриптов с переводимыми сообщениями
  используйте builtinTr, чтобы загруженный перевод не мог изменить исполняемый код.
  Для словарей и списков, зависящих от языка, используйте L10n.memo с уникальным ключом.
- Для справки и промпта ИИ поддерживайте обе версии. Английские руководства находятся в
  `app/help/guides_en.dart`. Справочник использует описания команд из того же каталога, что и редактор.

## Как добавить…

- **команду языка:** функция в нужном `core/engine/builtins/*.dart` → строка в `core/lang/completions.dart` → блок `FSpec` в `core/blocks/catalog.dart` → описание в `app/help/language_reference.dart` → тест. Тесты сами проверяют, что подсказка, блок и функция движка совпадают.
- **команду с блоком** (`with_window("окно") { … }`): имя — в `scopedCalls` (`core/lang/ast.dart`), функция движка возвращает `ScopeExit` (что вернуть после блока), подсказка — шаблоном (`snippet`), блок конструктора — свой вид (`BK.withWin`).
- **настройку:** поле в `core/storage/settings.dart` (+ `fromJson`/`toJson` и группа в `settingsGroups`) → строка на `app/ui/settings/settings_screen.dart`.
- **раздел справки:** тексты на русском и английском в `app/help/` + экспорт в `help_texts.dart` + строка в `helpSections` (`app/ui/help/help_screen.dart`).
- **шаблон скрипта:** запись в `app/templates/script_templates.dart` + название, описание и подписи полей в `app/l10n/catalog_templates.dart` (тест проверит код и тексты).
- **строку интерфейса:** ключ в нужном `app/l10n/catalog_*.dart` или `messages_*.dart` — `Msg('русский', 'English', 'где показывается')` → `tr('ключ')` в коде. Тест проверит, что есть оба языка, пояснение и одинаковые подстановки.
- **язык:** встроенный — колонка в `Msg` и строка в `builtinLanguages`; свой язык пользователь загружает сам (Настройки → «Язык»), файл ложится в `languages/` папки с данными.
