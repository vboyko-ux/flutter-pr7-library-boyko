import 'package:flutter_test/flutter_test.dart';

import 'package:library_boyko/models/book.dart';
import 'package:library_boyko/models/catalog.dart';
import 'package:library_boyko/state/library_state.dart';

void main() {
  test('каталог: 15–20 книг, унікальні id, усі жанри представлені', () {
    expect(catalog.length, inInclusiveRange(15, 20));
    expect(catalog.map((b) => b.id).toSet().length, catalog.length);
    for (final g in Genre.values) {
      expect(catalog.any((b) => b.genre == g), isTrue, reason: g.label);
    }
  });

  test('findBook і Genre.fromSlug', () {
    expect(findBook('17')?.title, 'Гобіт');
    expect(findBook('999'), isNull);
    expect(Genre.fromSlug('science'), Genre.science);
    expect(Genre.fromSlug('bad'), isNull);
  });

  test('валідація форми читача', () {
    expect(LibraryState.validateName('В'), isNotNull);
    expect(LibraryState.validateName('Вадим'), isNull);
    expect(LibraryState.validateTicket('12345'), isNotNull);
    expect(LibraryState.validateTicket('43001a'), isNotNull);
    expect(LibraryState.validateTicket('430017'), isNull);
  });

  test('вхід і вихід сповіщають router (refreshListenable)', () {
    final s = LibraryState();
    var n = 0;
    s.addListener(() => n++);
    s.signIn(' Вадим ', '430017');
    expect(s.loggedIn, isTrue);
    expect(s.reader!.name, 'Вадим');
    s.signOut();
    expect(s.loggedIn, isFalse);
    expect(n, 2);
    s.dispose();
  });
}
