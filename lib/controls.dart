import 'package:material_ui/material_ui.dart';

const ink = Color(0xff152f36);
const muted = Color(0xff49656b);
const brand = Color(0xff006A64);
const mint = Color(0xffe6f8f2);
const line = Color(0xffcfdddb);

class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.unit,
    required this.label,
    required this.onChanged,
    this.onDone,
    this.next = false,
    this.weight = false,
  });

  final TextEditingController controller;
  final String unit;
  final String label;
  final ValueChanged<String> onChanged;
  final VoidCallback? onDone;
  final bool next;
  final bool weight;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: next ? TextInputAction.next : TextInputAction.done,
      onSubmitted: (_) => onDone?.call(),
      autocorrect: false,
      enableSuggestions: false,
      style: TextStyle(
        color: ink,
        fontSize: weight ? 26 : 20,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 16,
          color: muted,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: const TextStyle(fontSize: 18, color: brand),
        prefixIcon: weight
            ? const Icon(Icons.monitor_weight_outlined, color: brand)
            : null,
        suffixText: unit,
        suffixStyle: const TextStyle(color: muted, fontSize: 17),
        suffixIcon: weight && controller.text.isNotEmpty
            ? IconButton(
                tooltip: 'Забыть вес',
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: const Icon(Icons.close, size: 20),
              )
            : null,
      ),
    );
  }
}

class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.title,
    required this.selected,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.accent = brand,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? mint : Colors.white,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: selected ? brand : line,
            width: selected ? 1.6 : 1,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(color: muted, fontSize: 14),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? brand : const Color(0xff829995),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, this.warning = false});
  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final color = warning ? const Color(0xff814000) : muted;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          warning ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
          size: 20,
          color: color,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, fontSize: 14, height: 1.4),
          ),
        ),
      ],
    );
  }
}
