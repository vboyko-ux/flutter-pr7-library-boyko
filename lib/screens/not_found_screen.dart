import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// errorBuilder: невідома адреса або неіснуюча книга.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location, this.what = 'Сторінку'});

  final String location;
  final String what;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Не знайдено')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 56),
              const SizedBox(height: 12),
              Text('$what не знайдено', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              SelectableText(location, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => context.go('/catalog'),
                icon: const Icon(Icons.menu_book),
                label: const Text('До каталогу'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
