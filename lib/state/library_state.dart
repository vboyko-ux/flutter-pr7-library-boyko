import 'package:flutter/widgets.dart';

import '../models/reservation.dart';

/// Читач бібліотеки: ім'я та номер читацького квитка.
@immutable
class Reader {
  const Reader({required this.name, required this.ticket});

  final String name;
  final String ticket;
}

/// Стан застосунку: хто увійшов і які книги заброньовано.
/// Є refreshListenable для GoRouter: після входу/виходу redirect перераховується.
class LibraryState extends ChangeNotifier {
  Reader? _reader;
  final Map<String, Reservation> _reservations = {};

  Reader? get reader => _reader;
  bool get loggedIn => _reader != null;
  List<Reservation> get reservations => _reservations.values.toList()
    ..sort((a, b) => a.returnBy.compareTo(b.returnBy));
  Reservation? reservationFor(String bookId) => _reservations[bookId];

  /// Вхід або оновлення профілю. Номер квитка — 6 цифр.
  void signIn(String name, String ticket) {
    _reader = Reader(name: name.trim(), ticket: ticket.trim());
    notifyListeners();
  }

  void signOut() {
    _reader = null;
    notifyListeners();
  }

  void reserve(Reservation r) {
    _reservations[r.bookId] = r;
    notifyListeners();
  }

  void cancel(String bookId) {
    if (_reservations.remove(bookId) != null) notifyListeners();
  }

  static String? validateName(String? v) =>
      (v == null || v.trim().length < 2) ? 'Вкажіть ім\'я (мінімум 2 літери)' : null;

  static String? validateTicket(String? v) =>
      RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '')
          ? null
          : 'Номер квитка — 6 цифр, напр. 430017';
}

/// Надає [LibraryState] дереву віджетів.
class LibraryScope extends InheritedNotifier<LibraryState> {
  const LibraryScope({super.key, required LibraryState state, required super.child})
      : super(notifier: state);

  /// З підпискою: віджет перебудується після змін.
  static LibraryState of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LibraryScope>()!
      .notifier!;

  /// Без підписки: для колбеків кнопок.
  static LibraryState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LibraryScope>()!.notifier!;
}
