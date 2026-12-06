import 'package:flutter/material.dart';

import '../state/library_state.dart';
import 'reader_form.dart';

/// Профіль: форма з ім'ям і номером читацького квитка.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final reader = state.reader;

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(reader == null ? Icons.person_off_outlined : Icons.badge_outlined),
              title: Text(reader?.name ?? 'Ви не увійшли'),
              subtitle: Text(reader == null
                  ? 'Заповніть форму, щоб бронювати книги'
                  : 'Читацький квиток № ${reader.ticket}'),
            ),
          ),
          const SizedBox(height: 16),
          ReaderForm(
            key: ValueKey(reader),
            initial: reader,
            submitLabel: reader == null ? 'Увійти' : 'Зберегти зміни',
            onSubmit: (name, ticket) {
              LibraryScope.read(context).signIn(name, ticket);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Профіль збережено')),
              );
            },
          ),
          if (reader != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => LibraryScope.read(context).signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Вийти'),
            ),
          ],
        ],
      ),
    );
  }
}
