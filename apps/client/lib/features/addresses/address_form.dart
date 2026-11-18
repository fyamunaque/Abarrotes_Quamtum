import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../addresses/address.dart';
import '../../addresses/address_providers.dart';
import '../../location/location_providers.dart';
import '../../location/location_repository.dart';
import '../../theme/palette.dart';
import '../shared/error_message.dart';
import 'address_tile.dart';

/// El formulario de una dirección en un diálogo; devuelve la guardada, o
/// null si se cerró sin guardar.
Future<CustomerAddress?> showAddressForm(
  BuildContext context, {
  CustomerAddress? address,
}) => showDialog<CustomerAddress>(
  context: context,
  builder: (context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              address == null ? 'Agregar dirección' : 'Editar dirección',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            AddressForm(
              address: address,
              onSaved: (saved) => Navigator.of(context).pop(saved),
            ),
          ],
        ),
      ),
    ),
  ),
);

/// Agregar o editar una dirección guardada: el tipo (Casa, Trabajo u Otra
/// con su nombre), la dirección, el detalle, la referencia y "Usar mi
/// ubicación actual". La guarda ella misma ([MyAddressesNotifier.save]) y
/// avisa con la guardada en [onSaved]. Sirve en Mis direcciones y en el
/// carrito.
class AddressForm extends ConsumerStatefulWidget {
  const AddressForm({super.key, this.address, required this.onSaved});

  /// La dirección a editar; sin ella, una nueva.
  final CustomerAddress? address;
  final ValueChanged<CustomerAddress> onSaved;

  @override
  ConsumerState<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends ConsumerState<AddressForm> {
  final _formKey = GlobalKey<FormState>();
  late AddressKind _kind = widget.address?.kind ?? AddressKind.home;
  late final _name = TextEditingController(text: widget.address?.name);
  late final _line = TextEditingController(text: widget.address?.line);
  late final _details = TextEditingController(text: widget.address?.details);
  late final _reference = TextEditingController(
    text: widget.address?.reference,
  );
  late GeoPoint? _point = switch (widget.address) {
    CustomerAddress(:final latitude?, :final longitude?) => (
      latitude: latitude,
      longitude: longitude,
    ),
    _ => null,
  };
  bool _locating = false;
  bool _busy = false;
  String? _locationError;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_name, _line, _details, _reference]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    try {
      final point = await ref.read(locationRepositoryProvider).current();
      if (mounted) setState(() => _point = point);
    } on LocationUnavailable catch (error) {
      if (mounted) setState(() => _locationError = error.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  String? _optional(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await ref
          .read(myAddressesProvider.notifier)
          .save(
            CustomerAddress(
              id: widget.address?.id,
              kind: _kind,
              name: _kind == AddressKind.other ? _name.text.trim() : null,
              line: _line.text.trim(),
              details: _optional(_details),
              reference: _optional(_reference),
              latitude: _point?.latitude,
              longitude: _point?.longitude,
              isDefault: widget.address?.isDefault ?? false,
            ),
          );
      if (mounted) widget.onSaved(saved);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(error, 'No se pudo guardar la dirección.');
        });
      }
    }
  }

  String? Function(String?) _maxLength(int max, {String? required}) => (value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return required;
    return text.length > max ? 'Como máximo $max caracteres.' : null;
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => SegmentedButton<AddressKind>(
              segments: [
                for (final (kind, label) in const [
                  (AddressKind.home, 'Casa'),
                  (AddressKind.work, 'Trabajo'),
                  (AddressKind.other, 'Otra'),
                ])
                  ButtonSegment(
                    value: kind,
                    label: Text(label),
                    // En un teléfono angosto, sin ícono: cada nombre en una
                    // línea.
                    icon: constraints.maxWidth >= 360
                        ? Icon(addressKindIcon(kind))
                        : null,
                  ),
              ],
              selected: {_kind},
              showSelectedIcon: false,
              onSelectionChanged: _busy
                  ? null
                  : (selected) => setState(() => _kind = selected.single),
            ),
          ),
          const SizedBox(height: 16),
          if (_kind == AddressKind.other) ...[
            TextFormField(
              controller: _name,
              enabled: !_busy,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Casa de mamá',
              ),
              validator: _maxLength(
                30,
                required: 'Escribe un nombre para esta dirección.',
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _line,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Dirección',
              helperText: 'Calle, número y distrito',
            ),
            validator: _maxLength(120, required: 'Escribe la dirección.'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _details,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Departamento, piso o interior (opcional)',
            ),
            validator: _maxLength(60),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _reference,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Referencia (opcional)',
              hintText: 'Portón verde, frente al parque',
            ),
            validator: _maxLength(120),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _point == null
                        ? Icons.location_disabled_outlined
                        : Icons.my_location,
                    size: 18,
                    color: _point == null ? palette.inkMuted : palette.positive,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _point == null ? 'Sin ubicación' : 'Ubicación guardada',
                    style: text.bodyMedium,
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: _busy || _locating ? null : _locate,
                icon: _locating
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.gps_fixed),
                label: const Text('Usar mi ubicación actual'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _locationError ??
                'Úsala estando en esta dirección: así la tienda sabe qué tan '
                    'lejos queda.',
            style: text.bodySmall?.copyWith(
              color: _locationError == null
                  ? palette.inkMuted
                  : Theme.of(context).colorScheme.error,
            ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 12),
            Text(
              error,
              style: text.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              child: const Text('Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}
