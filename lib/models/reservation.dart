import 'package:flutter/foundation.dart';

/// Бронювання книги читачем.
@immutable
class Reservation {
  const Reservation({
    required this.bookId,
    required this.reservedAt,
    required this.returnBy,
    this.comment = '',
  });

  final String bookId;
  final DateTime reservedAt;
  final DateTime returnBy;
  final String comment;

  int daysLeft(DateTime today) =>
      dateOnly(returnBy).difference(dateOnly(today)).inDays;
}

/// Дата без часу (модель не залежить від material).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Дата у форматі 06.12.2026.
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
