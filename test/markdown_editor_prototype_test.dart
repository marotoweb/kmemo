// test/markdown_editor_prototype_test.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/ui/widgets/markdown_editor_controller.dart';
import 'package:kmemo/ui/widgets/markdown_editor_prototype.dart';

void main() {
  group('Markdown document controller', () {
    test('hides markers and renders headings, lists, tasks and links', () {
      final controller = MarkdownEditorController(
        initialMarkdown:
            '# Título\n'
            '- item **forte**\n'
            '- [x] feito\n'
            '[ligação](https://example.com)',
      );
      addTearDown(controller.dispose);

      expect(controller.visibleText, 'Título\n• item forte\n☑ feito\nligação');
      expect(
        controller.markdown,
        '# Título\n- item **forte**\n- [x] feito\n'
        '[ligação](https://example.com)',
      );
    });

    test('bold applies to a styled selection and shares undo and redo', () {
      final controller = MarkdownEditorController(initialMarkdown: 'olá mundo');
      addTearDown(controller.dispose);
      controller.styledController.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 3,
      );

      controller.applyFormat(MarkdownFormat.bold);

      expect(controller.markdown, '**olá** mundo');
      expect(controller.visibleText, 'olá mundo');
      expect(controller.canUndo, isTrue);

      controller.undo();
      expect(controller.markdown, 'olá mundo');
      expect(controller.visibleText, 'olá mundo');
      expect(controller.canRedo, isTrue);

      controller.redo();
      expect(controller.markdown, '**olá** mundo');
    });

    test('a styled edit updates the Markdown source', () {
      final controller = MarkdownEditorController(
        initialMarkdown: '**olá** mundo',
      );
      addTearDown(controller.dispose);

      controller.handleStyledChanged(
        'olá mundo!',
        const TextSelection.collapsed(offset: 10),
      );

      expect(controller.markdown, '**olá** mundo!');
      expect(controller.visibleText, 'olá mundo!');
    });

    test('a raw edit updates the styled view', () {
      final controller = MarkdownEditorController(initialMarkdown: 'olá mundo');
      addTearDown(controller.dispose);

      controller.handleRawChanged(
        '**olá** mundo!',
        const TextSelection.collapsed(offset: 15),
      );

      expect(controller.visibleText, 'olá mundo!');
      expect(controller.markdown, '**olá** mundo!');
    });

    test('deleting all formatted text removes its markers', () {
      final controller = MarkdownEditorController(
        initialMarkdown: '**olá** mundo',
      );
      addTearDown(controller.dispose);

      controller.handleStyledChanged(
        ' mundo',
        const TextSelection.collapsed(offset: 0),
      );

      expect(controller.markdown, ' mundo');
      expect(controller.visibleText, ' mundo');
    });

    test('task list button toggles the prefix on selected lines', () {
      final controller = MarkdownEditorController(
        initialMarkdown: 'comprar pão',
      );
      addTearDown(controller.dispose);
      controller.styledController.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 11,
      );

      controller.applyFormat(MarkdownFormat.taskList);
      expect(controller.markdown, '- [ ] comprar pão');
      expect(controller.visibleText, '☐ comprar pão');

      controller.applyFormat(MarkdownFormat.taskList);
      expect(controller.markdown, 'comprar pão');
      expect(controller.visibleText, 'comprar pão');
    });

    test('heading and lists round-trip through the styled view', () {
      final controller = MarkdownEditorController(initialMarkdown: 'título');
      addTearDown(controller.dispose);
      controller.styledController.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 6,
      );

      controller.applyFormat(MarkdownFormat.heading1);
      expect(controller.markdown, '# título');
      expect(controller.visibleText, 'título');

      controller.applyFormat(MarkdownFormat.bulletList);
      expect(controller.markdown, '- título');
      expect(controller.visibleText, '• título');
    });

    test('link stores label and URL, or only the URL without a label', () {
      final controller = MarkdownEditorController(initialMarkdown: 'veja isto');
      addTearDown(controller.dispose);
      controller.styledController.selection = const TextSelection(
        baseOffset: 5,
        extentOffset: 9,
      );

      controller.insertLink(label: 'site', url: 'https://example.com');
      expect(controller.markdown, 'veja [site](https://example.com)');
      expect(controller.visibleText, 'veja site');

      controller.insertLink(label: '', url: 'https://example.org');
      expect(
        controller.markdown,
        'veja [site](https://example.com)https://example.org',
      );
      expect(controller.visibleText, 'veja sitehttps://example.org');
    });
  });

  group('Markdown editor prototype widget', () {
    testWidgets('wide window shows two editable panes over one document', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MarkdownEditorPrototype(initialMarkdown: 'olá mundo'),
          ),
        ),
      );

      final rawFinder = find.byKey(const ValueKey('prototype-raw-field'));
      final styledFinder = find.byKey(const ValueKey('prototype-styled-field'));
      expect(rawFinder, findsOneWidget);
      expect(styledFinder, findsOneWidget);

      await tester.tap(rawFinder);
      await tester.enterText(rawFinder, '**olá** mundo!');
      await tester.pump();
      expect(
        tester.widget<TextField>(styledFinder).controller!.text,
        'olá mundo!',
      );

      await tester.tap(styledFinder);
      await tester.enterText(styledFinder, 'olá mundo!!');
      await tester.pump();
      expect(
        tester.widget<TextField>(rawFinder).controller!.text,
        '**olá** mundo!!',
      );
    });

    testWidgets('both panes share one undo history', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MarkdownEditorPrototype(initialMarkdown: 'olá mundo'),
          ),
        ),
      );

      final rawFinder = find.byKey(const ValueKey('prototype-raw-field'));
      final styledFinder = find.byKey(const ValueKey('prototype-styled-field'));

      await tester.tap(rawFinder);
      await tester.enterText(rawFinder, '**olá** mundo');
      await tester.pump();

      await tester.tap(styledFinder);
      await tester.enterText(styledFinder, 'olá mundo!');
      await tester.pump();

      expect(
        tester.widget<TextField>(rawFinder).controller!.text,
        '**olá** mundo!',
      );

      await tester.tap(find.byKey(const ValueKey('prototype-undo')));
      await tester.pump();
      expect(
        tester.widget<TextField>(rawFinder).controller!.text,
        '**olá** mundo',
      );
      expect(
        tester.widget<TextField>(styledFinder).controller!.text,
        'olá mundo',
      );

      await tester.tap(find.byKey(const ValueKey('prototype-undo')));
      await tester.pump();
      expect(tester.widget<TextField>(rawFinder).controller!.text, 'olá mundo');
    });

    testWidgets('narrow window toggles views and keeps text and selection', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MarkdownEditorPrototype(initialMarkdown: 'olá mundo'),
          ),
        ),
      );

      final styledFinder = find.byKey(const ValueKey('prototype-styled-field'));
      final rawFinder = find.byKey(const ValueKey('prototype-raw-field'));
      expect(styledFinder, findsOneWidget);
      expect(rawFinder, findsNothing);

      final styledField = tester.widget<TextField>(styledFinder);
      styledField.controller!.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 3,
      );
      await tester.tap(find.byKey(const ValueKey('prototype-bold')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('prototype-mode-markdown')));
      await tester.pump();
      expect(rawFinder, findsOneWidget);
      final rawField = tester.widget<TextField>(rawFinder);
      expect(rawField.controller!.text, '**olá** mundo');
      expect(
        rawField.controller!.selection,
        const TextSelection(baseOffset: 2, extentOffset: 5),
      );

      await tester.tap(find.byKey(const ValueKey('prototype-mode-styled')));
      await tester.pump();
      expect(styledFinder, findsOneWidget);
      expect(
        tester.widget<TextField>(styledFinder).controller!.text,
        'olá mundo',
      );
    });

    testWidgets('keyboard undo uses the shared history', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MarkdownEditorPrototype(initialMarkdown: 'olá mundo'),
          ),
        ),
      );

      final styledFinder = find.byKey(const ValueKey('prototype-styled-field'));
      await tester.tap(styledFinder);
      await tester.enterText(styledFinder, 'olá mundo!');
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();

      expect(
        tester.widget<TextField>(styledFinder).controller!.text,
        'olá mundo',
      );
    });
  });
}
