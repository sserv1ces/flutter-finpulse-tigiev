# Домашние задания и проект по мобильной разработке (Flutter)

**Студент:** Тигиев Сослан  
**Выбранная тема проекта:** *Мобильное приложение учёта личных финансов и бюджета «FinPulse»*

---

## Соответствие таблице курса

| Колонка в таблице | Что сдаётся | Ссылка в репозитории |
|---|---|---|
| **Тема** | Учёт личных финансов и бюджета (FinPulse) | — |
| **Кодлаб 1** | Экран загрузки `SplashPage` и переход на `MountsApp` | https://github.com/sserv1ces/flutter-finpulse-tigiev/blob/main/codelabs/CodeLab1.dart |
| **Кодлаб 2** | Главный экран `MountsApp` (AppBar, Drawer, AppHeader, AppSearch, списки и BottomBar) | https://github.com/sserv1ces/flutter-finpulse-tigiev/blob/main/codelabs/CodeLab2.dart |
| **Кодлаб 3** | Экран деталей `DetailsPage`, рейтинг и нижние действия | https://github.com/sserv1ces/flutter-finpulse-tigiev/blob/main/codelabs/CodeLab3.dart |
| **Кодлаб 4** | Интерактивный `MountsApp`: управление состоянием, поиск, категории, избранное и бронирование | https://github.com/sserv1ces/flutter-finpulse-tigiev/blob/main/codelabs/CodeLab4.dart |
| **Проект (1 версия)** | FinPulse v1 (MVP): баланс, доходы/расходы, категории, фильтры, добавление и свайп-удаление | https://github.com/sserv1ces/flutter-finpulse-tigiev/tree/main/project_v1 |
| **Проект (2 версия — на зачёт)** | FinPulse v2: 4 вкладки, графики `CustomPainter`, бюджеты с лимитами, поиск, редактирование, тёмная тема, `shared_preferences`, JSON бэкап, unit-тесты | https://github.com/sserv1ces/flutter-finpulse-tigiev/tree/main/project_v2 |

---

## Быстрый запуск в браузере (DartPad — без установки Flutter)

Любой из кодлабов можно целиком скопировать на [dartpad.dev](https://dartpad.dev) и сразу нажать **Run**:
- [codelabs/CodeLab1.dart](codelabs/CodeLab1.dart)
- [codelabs/CodeLab2.dart](codelabs/CodeLab2.dart)
- [codelabs/CodeLab3.dart](codelabs/CodeLab3.dart)
- [codelabs/CodeLab4.dart](codelabs/CodeLab4.dart)

## Локальный запуск проектов с Flutter SDK

В папке `project_v1` или `project_v2`:
```sh
flutter create --platforms=android,ios,web .
flutter pub get
flutter run -d chrome
```

Проверка кода и модульные тесты:
```sh
flutter analyze
flutter test
```
