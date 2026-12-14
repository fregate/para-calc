import 'package:flutter_test/flutter_test.dart';
import 'package:para_calc/dose.dart';
import 'package:para_calc/numbers.dart';

void main() {
  const para = Drug.paracetamol;
  const ibu = Drug.ibuprofen;

  test('presets use the agreed mg/kg and exact label ratios', () {
    final p = calculate(drug: para, weight: '16') as Dose;
    expect(p.amount, 24000);
    expect(p.result, '10 мл');
    final i = calculate(drug: ibu, weight: '16') as Dose;
    expect(i.amount, 16000);
    expect(i.result, '4 мл');
  });

  test('both separators, fractional labels and no premature rounding', () {
    for (final w in ['12.5', '12,50']) {
      final result = calculate(
        drug: para,
        weight: w,
        customMg: '60.0',
        customMl: '2,5',
      ) as Dose;
      expect(result.result, '≈ 7,81 мл');
      expect(decimal(result.amount), '187,5');
    }
    expect(
      (calculate(
        drug: ibu,
        weight: '17.4',
        customMg: '100',
        customMl: '5',
      ) as Dose).result,
      '8,7 мл',
    );
  });

  test(
    'reject missing drug, incomplete, negative, zero and non-finite fields',
    () {
      expect(calculate(drug: null, weight: '20'), isA<Prompt>());
      for (final text in [
        '',
        ' ',
        '0',
        '-2',
        '1e2',
        'NaN',
        'Infinity',
        '12,',
        '12.345',
        '12 5',
        '2,3.4',
      ]) {
        expect(parseHundredths(text), isNull);
        expect(
          calculate(drug: para, weight: '16', customMg: text, customMl: '5'),
          isA<Prompt>(),
        );
        expect(
          calculate(drug: ibu, weight: '16', customMg: '100', customMl: text),
          isA<Prompt>(),
        );
      }
    },
  );

  test('weight and volume guardrails apply to equivalent concentrations', () {
    expect(calculate(drug: para, weight: '5.99'), isA<Prompt>());
    expect(calculate(drug: para, weight: '6'), isA<Dose>());
    expect(calculate(drug: para, weight: '32'), isA<Dose>());
    expect(calculate(drug: para, weight: '32.01'), isA<Prompt>());
    expect(calculate(drug: ibu, weight: '10'), isA<Prompt>());
    expect(
      calculate(drug: ibu, weight: '10', customMg: '200', customMl: '5'),
      isA<Prompt>(),
    );
    expect(calculate(drug: ibu, weight: '10.01'), isA<Dose>());
    expect(calculate(drug: ibu, weight: '40'), isA<Dose>());
    expect(calculate(drug: ibu, weight: '40.01'), isA<Prompt>());
    expect(
      calculate(drug: para, weight: '18', customMg: '5', customMl: '120'),
      isA<Prompt>(),
    );
    expect(
      calculate(drug: ibu, weight: '18', customMg: '999999', customMl: '0.01'),
      isA<Prompt>(),
    );
  });

  test('for every weight in scope, displayed volume never exceeds the calculated dose', () {
    for (final drug in Drug.values) {
      final paraDose = drug == para;
      for (var w = paraDose ? 600 : 1001; w <= (paraDose ? 3200 : 4000); w++) {
        final dose = calculate(drug: drug, weight: decimal(w)) as Dose;
        final excess =
            w * (paraDose ? 15 : 10) - dose.volume * (paraDose ? 24 : 40);
        expect(excess, inInclusiveRange(0, paraDose ? 23 : 39));
        expect(dose.approximate, excess != 0);
      }
    }
  });
}
