import 'package:flutter/material.dart';

import '../../../banners/store_link.dart';
import '../../../theme/palette.dart';
import '../promotions/store_link_field.dart';

/// En Tienda, "Aviso de arriba": un texto opcional (hasta 120) que la tienda
/// muestra arriba de la barra, y a dónde lleva (opcional, como los banners).
/// Se guarda con el resto del formulario; vacío, se quita.
class StoreNoticeSection extends StatelessWidget {
  const StoreNoticeSection({
    super.key,
    required this.text,
    required this.target,
    required this.onTargetChanged,
    this.enabled = true,
  });

  final TextEditingController text;
  final StoreLink? target;
  final ValueChanged<StoreLink?> onTargetChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Aviso de arriba', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Una línea arriba de la barra de la tienda, p. ej. un código de '
          'descuento. Vacío, no aparece.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: context.palette.inkMuted,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: text,
          enabled: enabled,
          decoration: const InputDecoration(
            labelText: 'Texto del aviso (opcional)',
            hintText: 'Usa el código VERANO-10 y ahorra 10%',
          ),
          validator: (value) => (value?.trim().length ?? 0) > 120
              ? 'Como máximo 120 caracteres.'
              : null,
        ),
        const SizedBox(height: 16),
        StoreLinkField(
          value: target,
          onChanged: onTargetChanged,
          label: 'A dónde lleva (opcional)',
          optional: true,
          enabled: enabled,
        ),
      ],
    );
  }
}
