import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/company_identity/order_hold_settings.dart';
import 'package:symmetry_establishment/modules/establishment/presentation/screens/company_identity/widgets/ci_tab_widget/widget/order_hold_switches.dart';

const _proHealth = OrderHoldSettings(holdNewDisciplineFirstVisit: true);

Future<void> _pump(
  WidgetTester tester, {
  required Future<OrderHoldSettings> Function() load,
  Future<OrderHoldSettings> Function(OrderHoldSettings)? save,
}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: OrderHoldSwitches(
        load: (_) => load(),
        save: (_, s) => save == null ? Future.value(s) : save(s),
      ),
    ),
  ));
  await tester.pump();
}

void main() {
  testWidgets('shows the saved switches', (tester) async {
    await _pump(tester, load: () async => _proHealth);
    expect(find.text('Hold frequency visits: Off'), findsOneWidget);
    expect(find.text("Hold a new discipline's first visit: On"), findsOneWidget);
    expect(find.textContaining('Supplies and medication changes never wait'), findsOneWidget);
  });

  testWidgets('a switch saves both values at once', (tester) async {
    OrderHoldSettings? sent;
    await _pump(tester, load: () async => _proHealth, save: (s) async => sent = s);
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump();
    expect(sent!.toJson(), {'holdFrequencyVisits': true, 'holdNewDisciplineFirstVisit': true});
    expect(find.text('Hold frequency visits: On'), findsOneWidget);
    expect(find.text('Order hold setting saved.'), findsOneWidget);
  });

  testWidgets('a refused save turns the switch back and says why', (tester) async {
    await _pump(tester,
        load: () async => _proHealth,
        save: (_) async => throw 'Only an admin can change the order hold settings.');
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump();
    expect(find.text('Hold frequency visits: Off'), findsOneWidget);
    expect(find.text('Only an admin can change the order hold settings.'), findsOneWidget);
  });

  testWidgets('a failed load shows no switches until Try again works', (tester) async {
    var calls = 0;
    await _pump(tester, load: () async => ++calls == 1 ? throw Exception('offline') : _proHealth);
    expect(find.byType(Switch), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(Switch), findsNWidgets(2));
    expect(find.text("Hold a new discipline's first visit: On"), findsOneWidget);
  });
}
