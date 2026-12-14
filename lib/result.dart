import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'dose.dart';
import 'numbers.dart';

class DosePanel extends StatelessWidget {
  const DosePanel(this.calculation, {super.key, required this.custom});
  final Calculation calculation;
  final bool custom;

  @override
  Widget build(BuildContext context) {
    final value = calculation;
    if (value is Prompt) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: value.error
              ? const Color(0xfffff1de)
              : const Color(0xffe6eeed),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Notice(value.message, warning: value.error),
      );
    }
    final dose = value as Dose;
    final para = dose.drug == Drug.paracetamol;
    final name = custom ? dose.drug.name : dose.drug.title;
    final forte = !para && dose.mg == dose.ml * 40;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 17, 20, 19),
          decoration: BoxDecoration(
            color: brand,
            borderRadius: BorderRadius.circular(22),
          ),
          child: DefaultTextStyle(
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white,
              height: 1.35,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name · ${dose.concentration}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'На один приём, если врач назначил ${dose.rate} мг/кг',
                  style: const TextStyle(color: Color(0xffc2f6e5)),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    dose.result,
                    style: const TextStyle(
                      fontSize: 44,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${decimal(dose.kg)} кг × ${dose.rate} мг/кг = ${decimal(dose.amount)} мг',
                ),
                if (dose.approximate) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Объём округлён вниз до 0,01 мл.',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Notice(
          '${para
              ? "Только старше 3 месяцев. "
              : forte
              ? "Только с 1 года. "
              : ""}'
          'Расчёт по весу может превышать дозу в инструкции. '
          'Сверьте возраст, концентрацию и дозу с вкладышем. При расхождении обратитесь к врачу.',
          warning: true,
        ),
        const SizedBox(height: 12),
        Notice(
          custom
              ? 'Интервал и суточный предел проверьте по инструкции именно к вашему препарату.'
              : para
              ? 'Интервал 4–6 ч. За 24 ч не более 4 приёмов и 60 мг/кг. Учитывайте все средства с парацетамолом.'
              : 'Интервал 6–8 ч. За 24 ч не более 3 приёмов и 30 мг/кг. Соблюдайте и ограничения на упаковке.',
        ),
      ],
    );
  }
}

void showHelp(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Как считается объём',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            const Text(
              'Для детских суспензий с одним действующим веществом, которые принимают внутрь. '
              'Используйте расчёт, только если врач подтвердил дозу в мг/кг.',
            ),
            const SizedBox(height: 14),
            const Text(
              '1. Вес в кг умножаем на разовую дозу в мг/кг. Получаем количество вещества в мг.\n\n'
              '2. Делим мг с этикетки на указанный рядом объём в мл. Получаем концентрацию в мг/мл.\n\n'
              '3. Делим количество вещества на концентрацию. Получаем объём на один приём.',
            ),
            const SizedBox(height: 16),
            const Notice(
              'Вводите объём из записи «мг/мл», а не объём флакона. '
              'Взболтайте суспензию и используйте мерный шприц. Если деления не позволяют отмерить объём, уточните его у врача.',
            ),
            const SizedBox(height: 14),
            const Notice(
              'Приложение не проверяет возраст, противопоказания и предыдущие приёмы. '
              'При подозрении на передозировку немедленно обратитесь за медицинской помощью.',
              warning: true,
            ),
            const SizedBox(height: 14),
            const Text(
              'Ориентиры для готовых вариантов — инструкции «Фармстандарт» к препаратам «Парацетамол детский» и «Ибупрофен Форте». '
              'Дозы в их таблицах могут отличаться от расчёта по весу.',
            ),
            const SizedBox(height: 14),
            const Text(
              'На устройстве сохраняется только вес. Чтобы удалить его, нажмите × в поле веса.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      ),
    ),
  );
}
