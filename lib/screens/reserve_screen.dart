import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/catalog.dart';
import '../models/reservation.dart';
import '../state/library_state.dart';
import 'not_found_screen.dart';

/// Бронювання книги (захищений маршрут, відкривається поверх нижньої панелі).
/// Форма: дата повернення (окремий екран повертає її через pop) і коментар.
/// PopScope: вихід з незбереженими змінами — лише після підтвердження.
class ReserveScreen extends StatefulWidget {
  const ReserveScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends State<ReserveScreen> {
  final _comment = TextEditingController();
  late DateTime _initialDate;
  late DateTime _returnBy;
  bool _ready = false;

  bool get _dirty =>
      !DateUtils.isSameDay(_returnBy, _initialDate) || _comment.text.trim().isNotEmpty;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final existing = LibraryScope.read(context).reservationFor(widget.bookId);
    _initialDate = existing?.returnBy ??
        DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 14));
    _returnBy = _initialDate;
    _ready = true;
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = _returnBy.toIso8601String().substring(0, 10);
    // повернення результату: push<T> → pop(value)
    final picked = await context.push<DateTime>('/return-date?current=$date');
    if (picked != null && mounted) setState(() => _returnBy = picked);
  }

  void _save() {
    LibraryScope.read(context).reserve(Reservation(
      bookId: widget.bookId,
      reservedAt: DateTime.now(),
      returnBy: _returnBy,
      comment: _comment.text.trim(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Заброньовано до ${formatDate(_returnBy)}')),
    );
    context.go('/catalog/book/${widget.bookId}');
  }

  Future<bool> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Вийти без збереження?'),
        content: const Text('Обрана дата й коментар не збережуться.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Залишитися'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final book = findBook(widget.bookId);
    if (book == null) {
      return NotFoundScreen(location: '/catalog/book/${widget.bookId}/reserve', what: 'Книгу');
    }
    final reader = LibraryScope.of(context).reader;

    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmLeave()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Бронювання')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.menu_book, size: 36),
              title: Text(book.title),
              subtitle: Text(book.author),
            ),
            if (reader != null)
              Text('Читач: ${reader.name}, квиток № ${reader.ticket}'),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event),
                title: const Text('Повернути до'),
                subtitle: Text(formatDate(_returnBy),
                    style: Theme.of(context).textTheme.titleMedium),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Обрати дату'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _comment,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Коментар для бібліотекаря',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Підтвердити бронювання'),
            ),
          ],
        ),
      ),
    );
  }
}
