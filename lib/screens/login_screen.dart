import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../state/library_state.dart';
import 'reader_form.dart';

/// Вхід читача. Після входу redirect (через refreshListenable) сам поверне
/// користувача на адресу з `?from=`.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.from});

  final String? from;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Вхід читача'),
        leading: IconButton(
          tooltip: 'До каталогу',
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/catalog'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.lock_outline, size: 48),
          const SizedBox(height: 8),
          Text(
            'Бронювання доступне лише читачам бібліотеки.\nУвійдіть, і ми повернемо вас назад.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (from != null) ...[
            const SizedBox(height: 4),
            Text('Після входу: $from',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 16),
          ReaderForm(
            submitLabel: 'Увійти',
            onSubmit: (name, ticket) => LibraryScope.read(context).signIn(name, ticket),
          ),
        ],
      ),
    );
  }
}
