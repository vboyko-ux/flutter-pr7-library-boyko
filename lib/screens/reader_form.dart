import 'package:flutter/material.dart';

import '../state/library_state.dart';

/// Форма читача: ім'я і номер читацького квитка. Спільна для входу й профілю.
class ReaderForm extends StatefulWidget {
  const ReaderForm({
    super.key,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
  });

  final String submitLabel;
  final Reader? initial;
  final void Function(String name, String ticket) onSubmit;

  @override
  State<ReaderForm> createState() => _ReaderFormState();
}

class _ReaderFormState extends State<ReaderForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _ticket = TextEditingController(text: widget.initial?.ticket ?? '');

  @override
  void dispose() {
    _name.dispose();
    _ticket.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onSubmit(_name.text, _ticket.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Ім\'я та прізвище',
              border: OutlineInputBorder(),
            ),
            validator: LibraryState.validateName,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _ticket,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Номер читацького квитка',
              border: OutlineInputBorder(),
            ),
            validator: LibraryState.validateTicket,
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
        ],
      ),
    );
  }
}
