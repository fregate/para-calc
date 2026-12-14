import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'dose.dart';
import 'result.dart';
import 'weight_store.dart';

void main() {
  runApp(CalculatorApp(store: WeightStore()));
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key, required this.store});
  final WeightStore store;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: line),
    );
    return MaterialApp(
      title: 'Разовая доза',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          primary: brand,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xfff5f8f7),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: Colors.white,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: brand, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
      home: Calculator(store: store),
    );
  }
}

class Calculator extends StatefulWidget {
  const Calculator({super.key, required this.store});
  final WeightStore store;

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  final weight = TextEditingController();
  final mg = TextEditingController();
  final ml = TextEditingController();
  final resultKey = GlobalKey();
  Drug? drug;
  bool custom = false;
  bool changed = false;
  bool storageError = false;
  bool restored = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final saved = await widget.store.load();
      if (!mounted || changed || saved.isEmpty) return;
      setState(() {
        weight.text = saved;
        restored = true;
      });
    } catch (_) {
      if (mounted) setState(() => storageError = true);
    }
  }

  Future<void> _save(String text) async {
    setState(() {
      changed = true;
      restored = false;
    });
    try {
      await widget.store.save(text);
    } catch (_) {
      if (mounted) setState(() => storageError = true);
    }
  }

  @override
  void dispose() {
    weight.dispose();
    mg.dispose();
    ml.dispose();
    super.dispose();
  }

  void _select(Drug? choice) {
    FocusScope.of(context).unfocus();
    if (choice == null && custom) return;
    setState(() {
      custom = choice == null;
      drug = choice;
      mg.clear();
      ml.clear();
    });
  }

  void _showResult() {
    if (drug == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final panel = resultKey.currentContext;
      if (panel == null) return;
      Scrollable.ensureVisible(
        panel,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final value = !custom && drug == null && weight.text.isNotEmpty
        ? const Prompt('Выберите препарат')
        : calculate(
            drug: drug,
            weight: weight.text,
            customMg: custom ? mg.text : null,
            customMl: custom ? ml.text : null,
          );
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
                        color: brand,
                        size: 30,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Разовая доза',
                          style: TextStyle(
                            fontSize: 25,
                            letterSpacing: -.6,
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Как считается объём',
                        icon: const Icon(
                          Icons.help_outline_rounded,
                          color: muted,
                        ),
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          showHelp(context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 17),
                  NumberField(
                    key: const Key('weight'),
                    controller: weight,
                    unit: 'кг',
                    label: 'Вес ребёнка, кг',
                    weight: true,
                    onChanged: _save,
                    onDone: _showResult,
                  ),
                  if (storageError || restored) ...[
                    const SizedBox(height: 8),
                    Notice(
                      storageError
                          ? 'Хранилище недоступно. Проверьте вес при следующем запуске.'
                          : 'Подставлен прошлый вес. Проверьте его.',
                      warning: storageError,
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'Препарат',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  for (final item in Drug.values) ...[
                    const SizedBox(height: 9),
                    ChoiceRow(
                      title: item.title,
                      subtitle: item.label,
                      selected: !custom && drug == item,
                      icon: Icons.medication_liquid_outlined,
                      accent: item == Drug.paracetamol
                          ? brand
                          : const Color(0xff805427),
                      onTap: () => _select(item),
                    ),
                  ],
                  const SizedBox(height: 9),
                  ChoiceRow(
                    title: 'Своя концентрация',
                    selected: custom,
                    icon: Icons.tune_rounded,
                    accent: const Color(0xff515483),
                    onTap: () => _select(null),
                  ),
                  if (custom) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Действующее вещество',
                      style: TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final item in Drug.values)
                          ChoiceChip(
                            label: Text(item.name),
                            selected: drug == item,
                            selectedColor: mint,
                            onSelected: (_) {
                              setState(() => drug = item);
                              if (mg.text.isNotEmpty && ml.text.isNotEmpty) {
                                FocusScope.of(context).unfocus();
                                _showResult();
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: NumberField(
                            key: const Key('mg'),
                            controller: mg,
                            unit: 'мг',
                            label: 'Масса, мг',
                            next: true,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text('в'),
                        ),
                        Expanded(
                          child: NumberField(
                            key: const Key('ml'),
                            controller: ml,
                            unit: 'мл',
                            label: 'Объём, мл',
                            onDone: _showResult,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Перепишите соотношение с этикетки, например 100 мг в 5 мл.',
                      style: TextStyle(color: muted),
                    ),
                  ],
                  const SizedBox(height: 18),
                  DosePanel(value, key: resultKey, custom: custom),
                  if (value is Prompt) ...[
                    const SizedBox(height: 14),
                    const Notice(
                      'Для приёма внутрь. Сверьте дозу с назначением врача и инструкцией к вашему препарату.',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
