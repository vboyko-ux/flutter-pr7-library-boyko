import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/catalog.dart';
import '../models/reservation.dart';
import '../state/library_state.dart';
import 'not_found_screen.dart';

/// Картка книги. Працює без `extra`: книга шукається за [bookId] з адреси,
/// тому відкривається й через deep link.
class BookScreen extends StatelessWidget {
  const BookScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    final book = findBook(bookId);
    if (book == null) {
      return NotFoundScreen(location: '/catalog/book/$bookId', what: 'Книгу');
    }
    final state = LibraryScope.of(context);
    final reservation = state.reservationFor(book.id);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(book.title, style: text.headlineSmall),
          const SizedBox(height: 4),
          Text('${book.author}, ${book.year}', style: text.titleMedium),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            Chip(label: Text(book.genre.label)),
            Chip(label: Text('${book.pages} с.')),
            Chip(label: Text('Примірників: ${book.copies}')),
          ]),
          const SizedBox(height: 12),
          Text(book.description, style: text.bodyLarge),
          const SizedBox(height: 24),
          if (reservation != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.bookmark),
                title: const Text('Заброньовано'),
                subtitle: Text('Повернути до ${formatDate(reservation.returnBy)}'),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => context.go('/catalog/book/${book.id}/reserve'),
            icon: const Icon(Icons.event_available),
            label: Text(reservation == null ? 'Забронювати' : 'Змінити бронювання'),
          ),
        ],
      ),
    );
  }
}
