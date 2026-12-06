import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'state/library_state.dart';

void main() => runApp(const LibraryApp());

class LibraryApp extends StatefulWidget {
  const LibraryApp({super.key, this.initialLocation = '/catalog'});

  /// Для тестів і демонстрації deep link.
  final String initialLocation;

  @override
  State<LibraryApp> createState() => _LibraryAppState();
}

class _LibraryAppState extends State<LibraryApp> {
  final LibraryState _state = LibraryState();
  late final GoRouter _router =
      buildRouter(_state, initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LibraryScope(
      state: _state,
      child: MaterialApp.router(
        title: 'Бібліотека коледжу',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF6D4C41),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
