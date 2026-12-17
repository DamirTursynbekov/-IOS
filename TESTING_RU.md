# Проверка StayGo

| Команда / проверка | Результат |
|---|---|
| flutter pub get --offline | Успешно, зависимости взяты из кеша |
| dart format . | Выполнено |
| flutter analyze --no-pub | No issues found |
| flutter test --no-pub | 32 теста прошли |
| flutter build web --no-pub --no-wasm-dry-run | Web-сборка прошла |
| Нативная сборка, физические разрешения, Keychain/Keystore | Требуют Mac с Xcode или Android SDK и устройства |
| Внешний API | Контракт, ошибки, тайм-аут и восстановление проверены с тестовым HTTP. Прямые запросы из прежней среды завершались тайм-аутом. Повторный прогон был изолирован от внешней сети |

test/booking_flow_test.dart проверяет поиск, переходы и закладки при 320×568 и 1024×768, открытие календаря, передачу выбранных дат, выбор гостей, итог и отмену. test/booking_test.dart проверяет условия расчёта, защищённую запись и восстановление кеша. test/progressive_rates_test.dart проверяет показ отелей до получения цен.

## Проверить на телефоне

1. Запустить с интернетом, загрузить каталог. Выбрать отель, добавить в Saved, оформить demo booking на две ночи для трёх гостей.
2. Переключить тему. Полностью завершить процесс и снова открыть приложение. На Android:

```bash
adb shell am force-stop com.example.final_project_android_hotelbooking
adb shell monkey -p com.example.final_project_android_hotelbooking 1
```

На iOS Simulator:

```bash
xcrun simctl terminate booted com.example.finalProjectAndroidHotelbooking
xcrun simctl launch booted com.example.finalProjectAndroidHotelbooking
```

3. Сверить тему, закладки и статус и сумму брони. Выключить интернет, обновить ранее открытый каталог и проверить сообщение о кеше. На чистой установке без кеша проверить ошибку и Retry. Вернуть интернет и нажать Retry.
4. Открыть ссылку после остановки приложения, повторить при работающем приложении. Затем проверить несуществующий ID. Подставить ID из Share hotel реального результата. У обоих приложений схема narxoz, поэтому для проверки на iOS устанавливать их по одному.

```bash
adb shell am start -W -a android.intent.action.VIEW -d 'narxoz://hotel/details/g293974-d107' com.example.final_project_android_hotelbooking
xcrun simctl openurl booted 'narxoz://hotel/details/g293974-d107'
```

5. Проверить иконку и заставку при запуске, доступность кнопок при открытой клавиатуре и возврат Back. Проверить отмену и сохранение статуса Cancelled после второго завершения процесса.
