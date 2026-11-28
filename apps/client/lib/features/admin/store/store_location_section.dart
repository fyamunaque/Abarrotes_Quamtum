import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../location/location_providers.dart';
import '../../../location/location_repository.dart';
import '../../../theme/palette.dart';

/// Las coordenadas como las copia Google Maps ("-12.0853, -77.0346"). Null
/// si [text] está vacío; [FormatException] si está mal escrito o fuera de
/// rango.
GeoPoint? parseCoordinates(String text) {
  if (text.trim().isEmpty) return null;
  final match = RegExp(r'^\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*$')
      .firstMatch(text);
  final latitude = double.tryParse(match?.group(1) ?? '');
  final longitude = double.tryParse(match?.group(2) ?? '');
  if (latitude == null ||
      longitude == null ||
      latitude.abs() > 90 ||
      longitude.abs() > 180) {
    throw FormatException('No son coordenadas', text);
  }
  return (latitude: latitude, longitude: longitude);
}

/// "-12.087, -77.039": hasta 6 decimales (unos 10 cm), sin ceros de más.
String formatCoordinates(double latitude, double longitude) =>
    '${_trim(latitude)}, ${_trim(longitude)}';

String _trim(double value) =>
    value.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');

/// En Tienda, "Ubicación de la tienda": el origen de "Ver en Maps". Con
/// "Usar la ubicación de este dispositivo" (estando en la tienda) o pegando
/// las coordenadas en [controller]; vacío, sin ubicación. Se guarda con el
/// resto del formulario.
class StoreLocationSection extends ConsumerStatefulWidget {
  const StoreLocationSection({
    super.key,
    required this.controller,
    this.enabled = true,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  ConsumerState<StoreLocationSection> createState() =>
      _StoreLocationSectionState();
}

class _StoreLocationSectionState extends ConsumerState<StoreLocationSection> {
  bool _locating = false;
  String? _locationError;

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    try {
      final point = await ref.read(locationRepositoryProvider).current();
      // Si salió de Tienda mientras el GPS buscaba, el campo ya no existe.
      if (!mounted) return;
      widget.controller.text = formatCoordinates(
        point.latitude,
        point.longitude,
      );
    } on LocationUnavailable catch (error) {
      if (mounted) setState(() => _locationError = error.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: context.palette.inkMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ubicación de la tienda', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Es el punto de partida de "Ver en Maps" en los pedidos a '
          'domicilio.',
          style: muted,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: widget.enabled && !_locating ? _locate : null,
            icon: _locating
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: const Text('Usar la ubicación de este dispositivo'),
          ),
        ),
        if (_locationError case final error?) ...[
          const SizedBox(height: 4),
          Text(
            error,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 12),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          decoration: const InputDecoration(
            labelText: 'O pega las coordenadas',
            hintText: '-12.0853, -77.0346',
            helperText:
                'En Google Maps, mantén presionado el lugar de la tienda y '
                'copia los números.',
            helperMaxLines: 3,
          ),
          // El teclado de texto: el numérico no siempre tiene la coma.
          validator: (value) {
            try {
              parseCoordinates(value ?? '');
              return null;
            } on FormatException {
              return 'Pega las coordenadas como -12.0853, -77.0346';
            }
          },
        ),
      ],
    );
  }
}
