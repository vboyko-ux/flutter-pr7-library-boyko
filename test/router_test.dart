import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:library_boyko/main.dart';

Future<void> signIn(WidgetTester tester) async {
  await tester.enterText(
      find.widgetWithText(TextFormField, 'Ім\'я та прізвище'), 'Вадим Бойко');
  await tester.enterText(
      find.widgetWithText(TextFormField, 'Номер читацького квитка'), '430017');
  await tester.tap(find.widgetWithText(FilledButton, 'Увійти'));
  await tester.pumpAndSettle();
}

Future<void> openBook(WidgetTester tester, String title) async {
  final list = find.descendant(
    of: find.byKey(const PageStorageKey('catalog-list')),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(find.text(title), 200, scrollable: list.first);
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('каталог фільтрується параметром запиту ?genre=', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LibraryApp(initialLocation: '/catalog?genre=fantasy'));
    await tester.pumpAndSettle();
    expect(find.text('Знайдено книг: 2'), findsOneWidget);
    expect(find.text('Гобіт'), findsOneWidget);

    await tester.tap(find.text('Усі'));
    await tester.pumpAndSettle();
    expect(find.text('Знайдено книг: 18'), findsOneWidget);
  });

  testWidgets('deep link /catalog/book/10: картка без extra, «Назад» — у каталог',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LibraryApp(initialLocation: '/catalog/book/10'));
    await tester.pumpAndSettle();
    expect(find.text('Роберт Мартін, 2008'), findsOneWidget);

    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Каталог'), findsWidgets);
    expect(find.text('Знайдено книг: 18'), findsOneWidget);
  });

  testWidgets('невідома адреса й неіснуюча книга — екран помилки', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LibraryApp(initialLocation: '/nowhere'));
    await tester.pumpAndSettle();
    expect(find.text('Сторінку не знайдено'), findsOneWidget);

    await tester.pumpWidget(const LibraryApp(
        key: ValueKey('second'), initialLocation: '/catalog/book/999'));
    await tester.pumpAndSettle();
    expect(find.text('Книгу не знайдено'), findsOneWidget);
  });

  testWidgets('guard: бронювання без входу → вхід → повернення до бронювання',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LibraryApp(initialLocation: '/catalog/book/4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Забронювати'));
    await tester.pumpAndSettle();
    expect(find.text('Вхід читача'), findsOneWidget);
    expect(find.text('Після входу: /catalog/book/4/reserve'), findsOneWidget);

    await signIn(tester);
    expect(find.text('Бронювання'), findsOneWidget);
    expect(find.text('Лісова пісня'), findsOneWidget);
    expect(find.text('Читач: Вадим Бойко, квиток № 430017'), findsOneWidget);
  });

  testWidgets('дата повертається з екрана вибору, бронювання видно в «Мої книги»',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LibraryApp(initialLocation: '/profile'));
    await tester.pumpAndSettle();
    await signIn(tester);
    expect(find.text('Читацький квиток № 430017'), findsOneWidget);

    await tester.tap(find.text('Каталог'));
    await tester.pumpAndSettle();
    await openBook(tester, 'Гобіт');
    await tester.tap(find.text('Забронювати'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Обрати дату'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 днів'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();

    final in7 = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 7));
    final s = '${in7.day.toString().padLeft(2, '0')}.${in7.month.toString().padLeft(2, '0')}.${in7.year}';
    expect(find.text(s), findsOneWidget, reason: 'дату повернуто через pop');

    await tester.tap(find.text('Підтвердити бронювання'));
    await tester.pumpAndSettle();
    expect(find.text('Повернути до $s'), findsOneWidget);

    await tester.tap(find.text('Мої книги'));
    await tester.pumpAndSettle();
    expect(find.text('Гобіт'), findsOneWidget);
  });

  testWidgets('PopScope: вихід з незбереженим бронюванням просить підтвердження',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LibraryApp(initialLocation: '/profile'));
    await tester.pumpAndSettle();
    await signIn(tester);
    await tester.tap(find.text('Каталог'));
    await tester.pumpAndSettle();
    await openBook(tester, 'Гобіт');
    await tester.tap(find.text('Забронювати'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Коментар для бібліотекаря'), 'Заберу в п\'ятницю');
    await tester.pump(); // setState з onChanged → canPop: false
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Вийти без збереження?'), findsOneWidget);

    await tester.tap(find.text('Залишитися'));
    await tester.pumpAndSettle();
    expect(find.text('Бронювання'), findsOneWidget);

    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вийти'));
    await tester.pumpAndSettle();
    expect(find.text('Бронювання'), findsNothing);
    expect(find.text('Дж. Р. Р. Толкін, 1937'), findsOneWidget);
  });

  testWidgets('стан вкладки зберігається: книга на місці після «Профілю»',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();
    await openBook(tester, 'Космос');
    expect(find.text('Карл Саган, 1980'), findsOneWidget);

    await tester.tap(find.text('Профіль'));
    await tester.pumpAndSettle();
    expect(find.text('Ви не увійшли'), findsOneWidget);

    await tester.tap(find.text('Каталог'));
    await tester.pumpAndSettle();
    expect(find.text('Карл Саган, 1980'), findsOneWidget);
  });
}
