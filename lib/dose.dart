import 'numbers.dart';

enum Drug {
  paracetamol('Парацетамол', 120, 5),
  ibuprofen('Ибупрофен', 40, 1);

  const Drug(this.name, this.mg, this.ml);
  final String name;
  final int mg;
  final int ml;

  String get title => this == ibuprofen ? 'Ибупрофен Форте' : name;
  int get rate => this == ibuprofen ? 10 : 15;
  String get label => '$mg мг / $ml мл';
}

sealed class Calculation {
  const Calculation();
}

class Prompt extends Calculation {
  const Prompt(this.message, {this.error = false});
  final String message;
  final bool error;
}

class Dose extends Calculation {
  const Dose({
    required this.drug,
    required this.kg,
    required this.mg,
    required this.ml,
    required this.volume,
    required this.approximate,
  });

  final Drug drug;
  int get rate => drug.rate;
  // The weight, label values and volume are in hundredths of their units.
  final int kg, mg, ml, volume;
  final bool approximate;
  int get amount => kg * rate;
  String get result => '${approximate ? "≈ " : ""}${decimal(volume)} мл';
  String get concentration => '${decimal(mg)} мг / ${decimal(ml)} мл';
}

Calculation calculate({
  required Drug? drug,
  required String weight,
  String? customMg,
  String? customMl,
}) {
  if (weight.isEmpty) return const Prompt('Введите вес ребёнка');
  final kg = parseHundredths(weight);
  if (kg == null) {
    return const Prompt(
      'Введите положительный вес в кг, до двух знаков после запятой.',
      error: true,
    );
  }
  if (drug == null) return const Prompt('Выберите действующее вещество');
  final custom = customMg != null || customMl != null;
  if (custom && ((customMg ?? '').isEmpty || (customMl ?? '').isEmpty)) {
    return const Prompt('Укажите мг и мл с этикетки');
  }
  final mg = custom ? parseHundredths(customMg!) : drug.mg * 100;
  final ml = custom ? parseHundredths(customMl!) : drug.ml * 100;
  if (mg == null || ml == null) {
    return const Prompt(
      'Проверьте мг и мл. Нужны положительные числа, до двух знаков после запятой.',
      error: true,
    );
  }

  final para = drug == Drug.paracetamol;
  final forte = !para && mg == 40 * ml;
  if (forte && kg <= 1000) {
    return const Prompt(
      'Для Ибупрофена Форте нужен вес более 10 кг и возраст от 1 года. Уточните дозу у врача.',
      error: true,
    );
  }
  // Scope of this calculator. Never silently cap a dose or round weight.
  if (kg < 600 || kg > (para ? 3200 : 4000)) {
    return Prompt(
      'Расчёт доступен для веса ${para
          ? "6–32"
          : forte
          ? "свыше 10 и до 40"
          : "6–40"} кг. Проверьте вес или уточните дозу у врача.',
      error: true,
    );
  }

  // (kg × mg/kg) × (ml on label / mg on label), truncated to 0.01 ml.
  final numerator = kg * drug.rate * ml;
  final volume = numerator ~/ mg;
  if (numerator > 3000 * mg || volume < 10) {
    return const Prompt(
      'Проверьте концентрацию. Объём выходит за пределы расчёта (0,1–30 мл). Уточните дозу у врача.',
      error: true,
    );
  }
  return Dose(
    drug: drug,
    kg: kg,
    mg: mg,
    ml: ml,
    volume: volume,
    approximate: numerator % mg != 0,
  );
}
