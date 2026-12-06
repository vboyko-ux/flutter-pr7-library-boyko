import 'package:flutter/foundation.dart';

/// Жанри каталогу. [slug] — значення параметра запиту `?genre=`.
enum Genre {
  classic('classic', 'Українська класика'),
  modern('modern', 'Сучасна проза'),
  programming('programming', 'Програмування'),
  science('science', 'Наука'),
  fantasy('fantasy', 'Фентезі');

  const Genre(this.slug, this.label);

  final String slug;
  final String label;

  static Genre? fromSlug(String? slug) {
    for (final g in values) {
      if (g.slug == slug) return g;
    }
    return null;
  }
}

@immutable
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.genre,
    required this.pages,
    required this.description,
    this.copies = 1,
  });

  final String id;
  final String title;
  final String author;
  final int year;
  final Genre genre;
  final int pages;
  final String description;

  /// Скільки примірників має бібліотека.
  final int copies;
}
