import 'package:flutter/material.dart';

import '../../addresses/address.dart';
import '../../theme/palette.dart';

/// El ícono de cada tipo de dirección.
IconData addressKindIcon(AddressKind kind) => switch (kind) {
  AddressKind.home => Icons.home_outlined,
  AddressKind.work => Icons.work_outline,
  AddressKind.other => Icons.place_outlined,
};

/// Una dirección guardada: su ícono, su nombre ("Casa") con "Principal" si
/// lo es, la dirección con su detalle, la referencia y si tiene ubicación.
/// [trailing] va a la derecha (p. ej. las acciones de Mis direcciones).
class AddressTile extends StatelessWidget {
  const AddressTile(this.address, {super.key, this.trailing});

  final CustomerAddress address;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: palette.inkMuted);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(addressKindIcon(address.kind), color: palette.brandText),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(address.label, style: text.titleSmall),
                  if (address.isDefault) const _DefaultTag(),
                ],
              ),
              const SizedBox(height: 2),
              Text(address.summary, style: text.bodyMedium),
              if (address.reference case final reference?)
                Text(reference, style: muted),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    address.hasLocation
                        ? Icons.my_location
                        : Icons.location_disabled_outlined,
                    size: 16,
                    color: address.hasLocation
                        ? palette.positive
                        : palette.inkMuted,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      address.hasLocation
                          ? 'Ubicación guardada'
                          : 'Sin ubicación',
                      style: text.bodySmall?.copyWith(color: palette.inkMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// "Principal".
class _DefaultTag extends StatelessWidget {
  const _DefaultTag();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: palette.brandTint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Principal',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: palette.brandText, fontWeight: FontWeight.w700),
      ),
    );
  }
}
