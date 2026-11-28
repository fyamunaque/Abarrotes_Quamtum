import 'package:flutter/material.dart';

import '../../shared/date_format.dart';

/// Un día opcional: se elige con el calendario y se puede quitar
/// ("Quitar la fecha").
class OptionalDayField extends StatelessWidget {
  const OptionalDayField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      helpText: label,
      initialDate: value ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 5, 12, 31),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final day = value;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: enabled ? () => _pick(context) : null,
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          isEmpty: day == null,
          decoration: InputDecoration(
            labelText: label,
            enabled: enabled,
            suffixIcon: day == null
                ? const Icon(Icons.event_outlined)
                : IconButton(
                    tooltip: 'Quitar la fecha',
                    icon: const Icon(Icons.close),
                    onPressed: enabled ? () => onChanged(null) : null,
                  ),
          ),
          child: Text(day == null ? '' : formatStoreDay(context, day)),
        ),
      ),
    );
  }
}
