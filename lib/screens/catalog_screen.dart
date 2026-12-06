import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/book.dart';
import '../models/catalog.dart';
import '../state/library_state.dart';

/// Каталог із фільтром за жанром (параметр запиту `?genre=`).
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, this.genreSlug});

  final String? genreSlug;

  @override
  Widget build(BuildContext context) {
    final genre = Genre.fromSlug(genreSlug);
    final books = genre == null
        ? catalog
        : catalog.where((b) => b.genre == genre).toList();
    final state = LibraryScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Каталог')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _GenreChip(label: 'Усі', selected: genre == null, location: '/catalog'),
                for (final g in Genre.values)
                  _GenreChip(
                    label: g.label,
                    selected: g == genre,
                    location: '/catalog?genre=${g.slug}',
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Знайдено книг: ${books.length}',
                  style: Theme.of(context).textTheme.labelLarge),
            ),
          ),
          Expanded(
            child: ListView.separated(
              key: const PageStorageKey('catalog-list'),
              itemCount: books.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final b = books[i];
                final reserved = state.reservationFor(b.id) != null;
                return ListTile(
                  leading: CircleAvatar(child: Text(b.title.characters.first)),
                  title: Text(b.title),
                  subtitle: Text('${b.author} · ${b.year}'),
                  trailing: reserved
                      ? const Icon(Icons.bookmark, semanticLabel: 'Заброньовано')
                      : const Icon(Icons.chevron_right),
                  onTap: () => context.go('/catalog/book/${b.id}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({required this.label, required this.selected, required this.location});

  final String label;
  final bool selected;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => context.go(location),
      ),
    );
  }
}
