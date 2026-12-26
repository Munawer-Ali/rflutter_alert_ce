import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rflutter_alert_ce/rflutter_alert.dart';

Widget _app({ThemeData? theme, required void Function(BuildContext) onTap}) =>
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => onTap(context),
            child: const Text('open'),
          ),
        ),
      ),
    );

void main() {
  testWidgets('shows title and description', (tester) async {
    await tester.pumpWidget(_app(
      onTap: (context) =>
          Alert(context: context, title: 'Hello', desc: 'World').show(),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('World'), findsOneWidget);
  });

  testWidgets('text is readable in dark mode', (tester) async {
    await tester.pumpWidget(_app(
      theme: ThemeData.dark(),
      onTap: (context) => Alert(context: context, title: 'Dark').show(),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final style = DefaultTextStyle.of(tester.element(find.text('Dark')))
        .style
        .merge(tester.widget<Text>(find.text('Dark')).style);
    expect(style.color, isNot(Colors.black));
  });

  testWidgets('routeSettings are passed to the dialog route', (tester) async {
    await tester.pumpWidget(_app(
      onTap: (context) => Alert(
        context: context,
        title: 'Named',
        routeSettings: const RouteSettings(name: '/alert'),
      ).show(),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(ModalRoute.of(tester.element(find.text('Named')))!.settings.name,
        '/alert');
  });

  testWidgets('onWillPopActive blocks back navigation', (tester) async {
    await tester.pumpWidget(_app(
      onTap: (context) =>
          Alert(context: context, title: 'Stay', onWillPopActive: true).show(),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Stay'), findsOneWidget);
  });

  testWidgets('showResult returns the value passed to dismiss', (tester) async {
    String? result;
    await tester.pumpWidget(_app(onTap: (context) {
      late Alert alert;
      alert = Alert(
        context: context,
        title: 'Upload failed',
        buttons: [
          DialogButton(
            onPressed: () => alert.dismiss('retry'),
            child: const Text('Try again'),
          ),
          DialogButton(
            onPressed: () => alert.dismiss('ignore'),
            child: const Text('Ignore'),
          ),
        ],
      );
      alert.showResult<String>().then((v) => result = v);
    }));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ignore'));
    await tester.pumpAndSettle();
    expect(result, 'ignore');
  });
}
