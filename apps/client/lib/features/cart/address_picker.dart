import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../addresses/address.dart';
import '../../addresses/address_providers.dart';
import '../../cart/cart_address_provider.dart';
import '../../theme/palette.dart';
import '../addresses/address_form.dart';
import '../addresses/address_tile.dart';
import '../shared/error_message.dart';

/// En el carrito, a domicilio: "Dirección de entrega" con la elegida (o la
/// principal, [cartAddressOf]) y "Cambiar", que abre la lista con "Agregar
/// dirección". Sin direcciones guardadas, el formulario en el carrito: la
/// que se guarda queda elegida.
class CartAddressPicker extends ConsumerWidget {
  const CartAddressPicker({super.key, this.enabled = true});

  /// Sin esto (mientras se envía el pedido), "Cambiar" no responde.
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final addresses = ref.watch(myAddressesProvider);
    final chosen = ref.watch(cartAddressProvider);
    void choose(CustomerAddress address) =>
        ref.read(cartAddressProvider.notifier).choose(address.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Dirección de entrega', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        _Box(
          child: switch (addresses) {
            AsyncData(:final value) => switch (cartAddressOf(value, chosen)) {
              final address? => AddressTile(
                address,
                trailing: TextButton(
                  onPressed: enabled
                      ? () => _change(context, ref, value, address)
                      : null,
                  child: const Text('Cambiar'),
                ),
              ),
              null => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Guarda a dónde llevamos tus pedidos. La próxima vez ya '
                    'estará aquí.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.palette.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AddressForm(onSaved: choose),
                ],
              ),
            },
            AsyncError(:final error) => Row(
              children: [
                Expanded(
                  child: Text(
                    errorMessage(
                      error,
                      'No se pudieron cargar tus direcciones.',
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(myAddressesProvider),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
            _ => const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          },
        ),
      ],
    );
  }

  /// La lista para elegir otra, con "Agregar dirección" (la nueva queda
  /// elegida).
  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    List<CustomerAddress> addresses,
    CustomerAddress shown,
  ) async {
    final notifier = ref.read(cartAddressProvider.notifier);
    final picked = await showDialog<_Pick>(
      context: context,
      builder: (context) => _AddressChooser(addresses, shownId: shown.id),
    );
    switch (picked) {
      case _Chosen(:final address):
        notifier.choose(address.id);
      case _AddNew() when context.mounted:
        if (await showAddressForm(context) case final saved?) {
          notifier.choose(saved.id);
        }
      case _AddNew() || null:
    }
  }
}

/// El recuadro de la dirección, como el de la tienda con recojo.
class _Box extends StatelessWidget {
  const _Box({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }
}

/// Lo que se eligió en la lista.
sealed class _Pick {
  const _Pick();
}

class _Chosen extends _Pick {
  const _Chosen(this.address);

  final CustomerAddress address;
}

class _AddNew extends _Pick {
  const _AddNew();
}

/// "¿A dónde lo llevamos?": las guardadas (la que se muestra, marcada) y
/// "Agregar dirección".
class _AddressChooser extends StatelessWidget {
  const _AddressChooser(this.addresses, {required this.shownId});

  final List<CustomerAddress> addresses;
  final String? shownId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '¿A dónde lo llevamos?',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              for (final address in addresses)
                Semantics(
                  selected: address.id == shownId,
                  button: true,
                  child: InkWell(
                    onTap: () => Navigator.pop(context, _Chosen(address)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                      child: AddressTile(
                        address,
                        trailing: address.id == shownId
                            ? Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.check_circle,
                                  color: context.palette.brandText,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => Navigator.pop(context, const _AddNew()),
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text('Agregar dirección'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
