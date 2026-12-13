# FinPulse v1 (Проект — 1 версия / MVP)

**Автор:** Тигиев Сослан  
**Тема:** Мобильное приложение учёта личных финансов и бюджета (Flutter)

## Функциональность v1 (MVP)
- Карточка текущего баланса с разделением на доходы и расходы.
- Список финансовых операций с категориями, иконками и датами.
- Добавление новой операции (доход/расход, сумма, комментарий, выбор категории).
- Фильтрация списка: «Все», «Доходы», «Расходы».
- Удаление операции свайпом с возможностью отмены (`Undo`).
- Unit-тесты логики расчёта баланса и фильтрации (`test/finance_controller_test.dart`).

## Запуск локально
```sh
flutter create --platforms=android,ios,web --project-name finpulse_v1 .
flutter pub get
flutter run -d chrome
```

## Тесты
```sh
flutter analyze
flutter test test/finance_controller_test.dart
```

## Запуск без установки Flutter (DartPad)
Откройте `https://dartpad.dev`, скопируйте содержимое файла `dartpad_single_file.dart` и нажмите **Run**.
