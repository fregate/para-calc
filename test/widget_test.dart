import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:para_calc/main.dart';
import 'package:para_calc/weight_store.dart';

void main() {
  const channel = MethodChannel('para_calc/weight');
  final weight = find.byKey(const Key('weight'));
  String? saved;

  setUp(() {
    saved = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'load') return saved;
          expect(call.method, 'save');
          saved = call.arguments as String?;
          return null;
        });
  });

  Future<void> start(WidgetTester t) async {
    await t.pumpWidget(CalculatorApp(store: WeightStore()));
    await t.pumpAndSettle();
  }

  Future<void> select(WidgetTester t, String label) async {
    final widget = find.text(label).first;
    await t.ensureVisible(widget);
    await t.tap(widget);
    await t.pumpAndSettle();
  }

  testWidgets(
    'weight persists, drug is not restored and clear forgets weight',
    (t) async {
      await start(t);
      await t.enterText(weight, '12.8');
      await select(t, 'Парацетамол');
      expect(find.text('8 мл'), findsOneWidget);
      expect(saved, '12,8');
      await t.pumpWidget(const SizedBox());
      await start(t);
      expect(find.text('12,8'), findsOneWidget);
      expect(find.text('8 мл'), findsNothing);
      await select(t, 'Ибупрофен Форте');
      expect(find.text('3,2 мл'), findsOneWidget);
      await t.tap(find.byTooltip('Забыть вес'));
      await t.pumpAndSettle();
      expect(saved, isNull);
      expect(find.text('3,2 мл'), findsNothing);
    },
  );

  testWidgets(
    'custom concentration requires explicit drug and recalculates on change',
    (t) async {
      t.view.physicalSize = const Size(320, 600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await start(t);
      await t.enterText(weight, '16');
      await select(t, 'Парацетамол');
      expect(find.text('10 мл'), findsOneWidget);
      await select(t, 'Своя концентрация');
      await t.enterText(find.byKey(const Key('mg')), '100');
      await t.enterText(find.byKey(const Key('ml')), '5');
      await t.pump();
      expect(find.textContaining('На один приём'), findsNothing);
      await select(t, 'Ибупрофен');
      expect(find.text('8 мл'), findsOneWidget);
      final para = find.widgetWithText(ChoiceChip, 'Парацетамол');
      await t.ensureVisible(para);
      await t.tap(para);
      await t.pumpAndSettle();
      expect(find.text('12 мл'), findsOneWidget);
      await t.enterText(find.byKey(const Key('ml')), '4');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.text('9,6 мл').hitTestable(), findsOneWidget);
      await t.enterText(find.byKey(const Key('ml')), '0');
      await t.pump();
      expect(find.textContaining('На один приём'), findsNothing);
      await select(t, 'Ибупрофен Форте');
      expect(find.text('4 мл'), findsOneWidget);
    },
  );

  testWidgets('no stale dose while editing or outside supported range', (
    t,
  ) async {
    await start(t);
    await select(t, 'Парацетамол');
    await t.enterText(weight, '12,5');
    await t.pump();
    expect(find.text('≈ 7,81 мл'), findsOneWidget);
    for (final input in ['12,', '1e1', '0', '-16', '400', '']) {
      await t.enterText(weight, input);
      await t.pump();
      expect(find.textContaining('На один приём'), findsNothing);
    }
    await t.tap(find.byTooltip('Как считается объём'));
    await t.pumpAndSettle();
    expect(find.text('Как считается объём'), findsOneWidget);
  });
}
