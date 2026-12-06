import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/reservation.dart';

/// Вибір дати повернення. Повертає [DateTime] через `context.pop(value)`.
class ReturnDateScreen extends StatefulWidget {
  const ReturnDateScreen({super.key, this.initial});

  final DateTime? initial;

  @override
  State<ReturnDateScreen> createState() => _ReturnDateScreenState();
}

class _ReturnDateScreenState extends State<ReturnDateScreen> {
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _selected;

  DateTime get _first => _today.add(const Duration(days: 1));
  DateTime get _last => _today.add(const Duration(days: 60));

  @override
  void initState() {
    super.initState();
    final init = widget.initial ?? _today.add(const Duration(days: 14));
    _selected = init.isBefore(_first) ? _first : (init.isAfter(_last) ? _last : init);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Дата повернення')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final days in const [7, 14, 21, 30])
                ActionChip(
                  label: Text('$days днів'),
                  onPressed: () =>
                      setState(() => _selected = _today.add(Duration(days: days))),
                ),
            ],
          ),
          CalendarDatePicker(
            key: ValueKey(_selected),
            initialDate: _selected,
            firstDate: _first,
            lastDate: _last,
            onDateChanged: (d) => setState(() => _selected = d),
          ),
          Text('Обрано: ${formatDate(_selected)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.pop(_selected),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }
}
