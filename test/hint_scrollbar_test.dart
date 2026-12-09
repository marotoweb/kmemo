// test/hint_scrollbar_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/ui/widgets/hint_scrollbar.dart';

void main() {
  Widget app(Widget child) {
    return MaterialApp(
      scrollBehavior: const AppScrollBehavior(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('a scrollable page flashes the scrollbar and fades it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      app(
        ListView.builder(
          itemCount: 40,
          itemBuilder: (context, index) =>
              SizedBox(height: 80, child: Text('Item $index')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // The hint is shown when the list first lays out.
    final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
    expect(scrollbar.thumbVisibility, isTrue);
    // The content stays the way to scroll, not the thumb.
    expect(scrollbar.interactive, isFalse);

    // It fades away if the user does not scroll.
    await tester.pump(const Duration(milliseconds: 1600));
    expect(
      tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility,
      isFalse,
    );

    // The list still scrolls with the bar hidden.
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, greaterThan(0));
  });

  testWidgets('a short list does not flash a scrollbar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      app(ListView(children: const [SizedBox(height: 40, child: Text('One'))])),
    );
    await tester.pumpAndSettle();

    final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
    expect(scrollbar.thumbVisibility, isFalse);
  });

  testWidgets('the drawer keeps its own scrollbar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const AppScrollBehavior(),
        home: Scaffold(
          appBar: AppBar(),
          drawer: Drawer(
            child: ListView(
              children: [
                for (var i = 0; i < 40; i++) ListTile(title: Text('Item $i')),
              ],
            ),
          ),
          body: const Center(child: Text('Body')),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    // The AppDrawer adds its own scrollbar; the global behavior must not add
    // a second one inside the drawer.
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollbar),
      ),
      findsNothing,
    );
  });
}
