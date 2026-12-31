// lib/prototype_main.dart
//
// Standalone entry point for trying the Markdown editor prototype on desktop:
//   flutter run -t lib/prototype_main.dart -d linux
//
// It does not open the database or any note.

import 'package:flutter/material.dart';

import 'ui/widgets/markdown_editor_prototype.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          surface: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ),
      ),
      home: const Scaffold(
        body: SafeArea(
          child: MarkdownEditorPrototype(
            initialMarkdown:
                '# Título da nota\n\n'
                'Texto com **negrito**, *itálico* e `código`.\n\n'
                '- primeiro item\n'
                '- segundo item\n\n'
                '- [ ] tarefa por fazer\n'
                '- [x] tarefa feita\n\n'
                'Uma [ligação de exemplo](https://example.com).',
          ),
        ),
      ),
    ),
  );
}
