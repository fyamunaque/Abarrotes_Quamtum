import 'package:flutter/material.dart';

import '../../shared/date_format.dart';

/// "2026-12-01" → el día, sin zona horaria.
DateTime? parseApiDay(String? day) => day == null
    ? null
    : DateTime.utc(
        int.parse(day.substring(0, 4)),
        int.parse(day.substring(5, 7)),
        int.parse(day.substring(8, 10)),
      );

/// El día de [date] como lo pide la API: "2026-12-01".
String apiDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Las fechas de una regla o de un premio: un rango de días (también
/// futuros, para una campaña) o ninguno.
class RewardDatesField extends StatelessWidget {
  const RewardDatesField({
    super.key,
    required this.from,
    required this.to,
    required this.label,
    required this.onChanged,
  });

  final DateTime? from;
  final DateTime? to;
  final String label;

  /// Null: solo para leer.
  final void Function(DateTime? from, DateTime? to)? onChanged;

  Future<void> _pick(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: switch ((from, to)) {
        (final from?, final to?) => DateTimeRange(start: from, end: to),
        _ => null,
      },
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2, 12, 31),
      helpText: label,
      saveText: 'Listo',
    );
    if (picked != null) onChanged?.call(picked.start, picked.end);
  }

  @override
  Widget build(BuildContext context) {
    final range = switch ((from, to)) {
      (final from?, final to?) => formatStoreRange(context, from, to),
      _ => null,
    };
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        OutlinedButton.icon(
          onPressed: onChanged == null ? null : () => _pick(context),
          icon: const Icon(Icons.date_range_outlined),
          label: Text(range ?? 'Elegir fechas'),
        ),
        if (range != null && onChanged != null)
          IconButton(
            tooltip: 'Quitar las fechas',
            icon: const Icon(Icons.close),
            onPressed: () => onChanged!(null, null),
          ),
      ],
    );
  }
}
