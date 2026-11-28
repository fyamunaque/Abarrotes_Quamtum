import 'package:flutter/material.dart';

import '../../../common/money.dart';
import '../../../store/delivery_estimate.dart';
import '../../../store/store_settings.dart';
import '../../../theme/palette.dart';
import '../shared/admin_form.dart';

/// La tarifa leída del formulario de Tienda.
typedef DeliveryRatesInput = ({
  int baseCents,
  int perKmCents,
  int roadFactorPercent,
  double? zoneKm,
  int? freeFromCents,
});

/// Los campos de la tarifa del delivery, con lo guardado al abrir Tienda.
/// Los crea y los libera el formulario, que los guarda con el resto.
class DeliveryRatesControllers {
  DeliveryRatesControllers.of(StoreSettings store)
    : base = TextEditingController(
        text: formatSolesInput(store.deliveryBaseCents),
      ),
      perKm = TextEditingController(
        text: formatSolesInput(store.deliveryPerKmCents),
      ),
      roadFactor = TextEditingController(
        text: '${store.deliveryRoadFactorPercent}',
      ),
      zone = TextEditingController(
        text: switch (store.deliveryZoneKm) {
          final km? => _formatKm(km),
          null => '',
        },
      ),
      freeFrom = TextEditingController(
        text: switch (store.freeDeliveryFromCents) {
          final cents? => formatSolesInput(cents),
          null => '',
        },
      );

  final TextEditingController base;
  final TextEditingController perKm;
  final TextEditingController roadFactor;
  final TextEditingController zone;
  final TextEditingController freeFrom;

  List<TextEditingController> get all => [
    base,
    perKm,
    roadFactor,
    zone,
    freeFrom,
  ];

  void dispose() {
    for (final controller in all) {
      controller.dispose();
    }
  }

  /// La tarifa del formulario. Para después de validarlo: lo que no se lee
  /// queda en lo de por defecto.
  DeliveryRatesInput read() => (
    baseCents: parseSolesInput(base.text) ?? 0,
    perKmCents: parseSolesInput(perKm.text) ?? 0,
    roadFactorPercent: int.tryParse(roadFactor.text.trim()) ?? 130,
    zoneKm: _parseKm(zone.text),
    freeFromCents: freeFrom.text.trim().isEmpty
        ? null
        : parseSolesInput(freeFrom.text),
  );
}

/// "7" o "6.5": sin decimales de más.
String _formatKm(double km) =>
    km == km.roundToDouble() ? '${km.toInt()}' : '$km';

/// Km escritos con punto o coma; null si está vacío o no es un número.
double? _parseKm(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

/// En Tienda, "Delivery": la tarifa con la que el carrito estima el envío y
/// el trabajador ve su sugerencia (la base, lo de cada km, el ajuste por
/// calles, la zona habitual y desde cuánto es gratis), con una vista previa
/// de lo que está en el formulario ("A 3 km: S/ 6.90").
class DeliveryRatesSection extends StatelessWidget {
  const DeliveryRatesSection({
    super.key,
    required this.controllers,
    this.enabled = true,
  });

  final DeliveryRatesControllers controllers;
  final bool enabled;

  /// La distancia de la vista previa.
  static const previewKm = 3.0;

  static FormFieldValidator<String> _amount(int maxCents) => (value) {
    final cents = parseSolesInput(value ?? '');
    if (cents == null) return 'Escribe un monto como 3 o 3.50.';
    if (cents > maxCents) {
      return 'Entre ${formatSoles(0)} y ${formatSoles(maxCents)}.';
    }
    return null;
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: context.palette.inkMuted,
    );
    TextFormField field(
      TextEditingController controller,
      String label, {
      String? hint,
      required FormFieldValidator<String> validator,
    }) => TextFormField(
      controller: controller,
      enabled: enabled,
      decoration: InputDecoration(labelText: label, hintText: hint),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: validator,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Delivery', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'El carrito estima el envío con esta tarifa y la distancia por '
          'calles; tú confirmas el costo de cada pedido.',
          style: muted,
        ),
        const SizedBox(height: 12),
        FieldPair(
          field(
            controllers.base,
            'Tarifa base (S/)',
            validator: _amount(10000),
          ),
          field(controllers.perKm, 'Por km (S/)', validator: _amount(5000)),
        ),
        const SizedBox(height: 16),
        FieldPair(
          field(
            controllers.roadFactor,
            'Ajuste por calles (%)',
            hint: '130',
            validator: (value) {
              final percent = int.tryParse(value?.trim() ?? '');
              return percent == null || percent < 100 || percent > 300
                  ? 'Entre 100 y 300.'
                  : null;
            },
          ),
          field(
            controllers.zone,
            'Zona habitual (km, opcional)',
            hint: '7',
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              final km = _parseKm(value);
              return km == null || km < 0.5 || km > 50
                  ? 'Entre 0.5 y 50 km.'
                  : null;
            },
          ),
        ),
        const SizedBox(height: 16),
        field(
          controllers.freeFrom,
          'Gratis desde (S/, opcional)',
          hint: '100',
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            return parseSolesInput(value) == null
                ? 'Escribe un monto como 100 o 99.90.'
                : null;
          },
        ),
        const SizedBox(height: 12),
        // La vista previa, con lo que está escrito ahora.
        ListenableBuilder(
          listenable: Listenable.merge([controllers.base, controllers.perKm]),
          builder: (context, _) {
            final rates = controllers.read();
            final cents = previewDeliveryCents(
              StoreSettings(
                name: '',
                address: '',
                deliveryBaseCents: rates.baseCents,
                deliveryPerKmCents: rates.perKmCents,
              ),
              previewKm,
            );
            return Row(
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 18,
                  color: context.palette.inkMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cents == null
                        ? 'Sin tarifa: el carrito dice que la tienda calcula '
                              'el envío.'
                        : 'A ${_formatKm(previewKm)} km: ${formatSoles(cents)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
