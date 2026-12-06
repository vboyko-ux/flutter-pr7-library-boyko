# Бібліотека коледжу — роутинг і навігація на go_router

**Практична робота 7.** Роутинг і навігація в Flutter · «Програмування для мобільних платформ»
**Варіант 1:** Бібліотека коледжу
**Виконав:** Бойко Вадим, група АЛК-43

Застосунок для пошуку й бронювання книг: каталог із 18 книг і фільтром за жанром, картка книги,
бронювання з вибором дати повернення (лише для читача, що увійшов), «Мої книги» та профіль
з ім'ям і номером читацького квитка. Уся навігація — `go_router 17.0.0`, без `Navigator.push`
(єдиний виняток — `showDialog` підтвердження виходу). Дані тестові, у пам'яті.

## Запуск

```bash
flutter pub get
flutter run -d chrome     # основна ціль на ноутбуці (Android SDK не встановлено)
flutter test              # 11 тестів: модель, guard, deep link, push/pop, PopScope, стан вкладок
flutter analyze           # No issues found!
```

## Карта маршрутів

| Шлях | Екран | Захист | Навігатор |
|---|---|---|---|
| `/catalog?genre=...` | `CatalogScreen` | — | вкладка 1 |
| `/catalog/book/:bookId` | `BookScreen` | — | вкладка 1 |
| `/catalog/book/:bookId/reserve` | `ReserveScreen` | **потрібен вхід** | кореневий (`parentNavigatorKey`) — поверх нижньої панелі |
| `/my-books` | `MyBooksScreen` | — | вкладка 2 |
| `/profile` | `ProfileScreen` | — | вкладка 3 |
| `/login?from=...` | `LoginScreen` | — | кореневий |
| `/return-date?current=yyyy-mm-dd` | `ReturnDateScreen` → `pop(DateTime)` | — | кореневий |
| будь-яка інша | `NotFoundScreen` (`errorBuilder`) | — | — |

Значення `genre`: `classic`, `modern`, `programming`, `science`, `fantasy`.

## Як виконано обов'язкові механізми

| Механізм | Де в коді |
|---|---|
| `StatefulShellRoute.indexedStack`, 3 вкладки, стан зберігається | `lib/router.dart`, `screens/scaffold_with_nav.dart` (`goBranch`) |
| Параметр шляху `:bookId` і параметр запиту `?genre=` | `router.dart`; `CatalogScreen(genreSlug)`, `BookScreen(bookId)` |
| Guard: `redirect` + `refreshListenable` з поверненням на початкову адресу | `router.dart`: без входу `/…/reserve` → `/login?from=<адреса>`; після `signIn()` `LibraryState` сповіщає router, redirect повертає на `from` |
| Повернення результату `context.push<DateTime>` → `context.pop(date)` | `reserve_screen.dart` (`_pickDate`), `return_date_screen.dart` |
| `PopScope` на формі бронювання | `reserve_screen.dart`: `canPop: !_dirty`, діалог «Вийти без збереження?» |
| `errorBuilder` | `router.dart` → `NotFoundScreen`; неіснуючий `bookId` теж дає цей екран |
| Картка працює без `extra` | `BookScreen` шукає книгу `findBook(bookId)` з адреси |
| Стек після `go` | `/catalog/book/10` будує стек «Каталог → Книга», тому «Назад» веде в каталог |
| Deep link `library://app/catalog/book/<id>` | `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |

## Deep link

**Android** — `AndroidManifest.xml`: `meta-data flutter_deeplinking_enabled = true` і `intent-filter`
з `<data android:scheme="library" android:host="app" />`.
**iOS** — `Info.plist`: `FlutterDeepLinkingEnabled = true` і `CFBundleURLTypes` зі схемою `library`.

Команди перевірки:

```bash
# Android (емулятор або телефон з увімкненим налагодженням)
adb shell am start -a android.intent.action.VIEW \
  -c android.intent.category.BROWSABLE \
  -d "library://app/catalog/book/14" ua.istu.boyko.library_boyko

# iOS Simulator
xcrun simctl openurl booted "library://app/catalog/book/14"

# Web (те саме дерево маршрутів, адреса в рядку браузера)
http://localhost:<порт>/#/catalog/book/14
```

На навчальному ноутбуці немає Android SDK і macOS, тому відкриття демонструється у web: адреса
`/#/catalog/book/14` відкриває «Коротку історію часу» одразу, а «Назад» веде до каталогу
(скриншоти 13–14). Те саме перевіряє тест `deep link /catalog/book/10 …` у `test/router_test.dart`.

## Що показати — скриншоти (`docs/`)

| | | |
|---|---|---|
| ![](docs/01_catalog.png) | ![](docs/02_filter_genre.png) | ![](docs/03_book_opened.png) |
| 1. Каталог, 18 книг | 2. `?genre=programming` | 3. Відкрито книгу |
| ![](docs/04_profile_tab.png) | ![](docs/05_back_book_kept.png) | ![](docs/06_guard_login.png) |
| 4. Перехід у «Профіль» | 5. Назад у «Каталог» — **книга на місці** | 6. Бронювання без входу → вхід (`from=…/reserve`) |
| ![](docs/07_returned_to_reserve.png) | ![](docs/08_return_date_picker.png) | ![](docs/09_date_returned.png) |
| 7. Після входу — **автоматично назад до бронювання** | 8. Екран вибору дати | 9. Дата повернулась через `pop` |
| ![](docs/10_popscope_confirm.png) | ![](docs/11_reserved.png) | ![](docs/12_my_books.png) |
| 10. PopScope: незбережені зміни | 11. Бронювання збережено | 12. «Мої книги» |
| ![](docs/13_deeplink_book.png) | ![](docs/14_deeplink_back_catalog.png) | ![](docs/15_not_found.png) |
| 13. Deep link відкриває книгу | 14. «Назад» → каталог | 15. `errorBuilder` |

Сценарій зйомки: `tool/scenario.js` (headless Edge + playwright, реальний `flutter run -d web-server`).

## Труднощі та розв'язання

- **Бронювання поверх нижньої панелі.** Маршрут `reserve` вкладений у гілку каталогу (щоб адреса
  була `/catalog/book/:bookId/reserve`), а такі маршрути за замовчуванням відкриваються всередині
  вкладки. Тому задано `parentNavigatorKey: rootNavigatorKey`.
- **Повернення після входу.** Адресу, куди йшов користувач, передаю в `?from=` (через `Uri`, щоб
  символи `/` закодувалися). Екран входу нічого не навігує сам: `signIn()` викликає `notifyListeners()`,
  `refreshListenable` перезапускає `redirect`, і він повертає на `from`.
- **Тест PopScope спершу не бачив діалогу:** після `enterText` потрібен `pump()`, інакше `PopScope`
  ще має старе `canPop: true`. Також у дереві лишається форма вкладки «Профіль», тому поле
  коментаря шукаю за підписом, а не за типом.
- **Книги внизу списку в тестах** опинялися під `NavigationBar` — тести збільшують розмір вікна
  (`tester.view.physicalSize`) і прокручують список (`scrollUntilVisible`).
- Android-тека з `AndroidManifest.xml` додана вручну: на ноутбуці Flutter налаштовано без Android
  (`--no-enable-android`), тож `flutter create` її не генерував.
