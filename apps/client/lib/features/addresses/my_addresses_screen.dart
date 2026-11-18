import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../addresses/address.dart';
import '../../addresses/address_providers.dart';
import '../../theme/palette.dart';
import '../shared/brand.dart';
import '../shared/error_message.dart';
import 'address_form.dart';
import 'address_tile.dart';

/// "Mis direcciones" (`/mis-direcciones`, con cuenta): las guardadas, la
/// principal primero; agregar, editar, marcar como principal y borrar.
class MyAddressesScreen extends ConsumerWidget {
  const MyAddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: context.palette.inkMuted);
    final addresses = ref.watch(myAddressesProvider);
    return PublicScaffold(
      title: 'Mis direcciones',
      maxWidth: 640,
      showCartBar: false,
      onRefresh: () async => ref.refresh(myAddressesProvider.future),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Mis direcciones', style: text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'La principal es la que el carrito elige primero.',
            style: muted,
          ),
          const SizedBox(height: 16),
          switch (addresses) {
            AsyncData(:final value) when value.isEmpty => Text(
              'Todavía no tienes direcciones guardadas.',
              style: muted,
            ),
            AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final address in value)
                  Card.outlined(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                      child: AddressTile(
                        address,
                        trailing: _AddressActions(address),
                      ),
                    ),
                  ),
              ],
            ),
            AsyncError(:final error) => Text(
              errorMessage(error, 'No se pudieron cargar tus direcciones.'),
              style: muted,
            ),
            _ => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
          },
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => showAddressForm(context),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Agregar dirección'),
            ),
          ),
        ],
      ),
    );
  }
}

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

/// Editar, marcar como principal y borrar (con confirmación).
class _AddressActions extends ConsumerWidget {
  const _AddressActions(this.address);

  final CustomerAddress address;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String fallback,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(errorMessage(error, fallback))),
      );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Borrar ${address.label}?'),
        content: const Text('Los pedidos que ya hiciste no cambian.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      context,
      () => ref.read(myAddressesProvider.notifier).delete(address.id!),
      'No se pudo borrar la dirección.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Editar ${address.label}',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => showAddressForm(context, address: address),
        ),
        if (!address.isDefault)
          IconButton(
            tooltip: 'Marcar ${address.label} como principal',
            icon: const Icon(Icons.star_outline),
            onPressed: () => _run(
              context,
              () => ref
                  .read(myAddressesProvider.notifier)
                  .makeDefault(address.id!),
              'No se pudo marcar como principal.',
            ),
          ),
        IconButton(
          tooltip: 'Borrar ${address.label}',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _delete(context, ref),
        ),
      ],
    );
  }
}
