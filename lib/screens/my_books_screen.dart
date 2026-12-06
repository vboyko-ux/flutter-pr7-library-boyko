import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/catalog.dart';
import '../models/reservation.dart';
import '../state/library_state.dart';

/// «Мої книги»: заброньовані книги з датою повернення.
class MyBooksScreen extends StatelessWidget {
  const MyBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final list = state.reservations;
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Мої книги')),
      body: list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.loggedIn
                      ? 'Ви ще нічого не бронювали.'
                      : 'Увійдіть у «Профілі», щоб бронювати книги.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            )
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final r = list[i];
                final book = findBook(r.bookId);
                final left = r.daysLeft(today);
                return ListTile(
                  leading: const Icon(Icons.bookmark),
                  title: Text(book?.title ?? 'Книга №${r.bookId}'),
                  subtitle: Text('Повернути до ${formatDate(r.returnBy)} · залишилось $left дн.'),
                  trailing: IconButton(
                    tooltip: 'Скасувати бронювання',
                    icon: const Icon(Icons.close),
                    onPressed: () => LibraryScope.read(context).cancel(r.bookId),
                  ),
                  // перехід в іншу гілку: стек «Каталог → Книга»
                  onTap: () => context.go('/catalog/book/${r.bookId}'),
                );
              },
            ),
    );
  }
}
