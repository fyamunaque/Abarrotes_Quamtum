import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../shared/error_message.dart';
import '../shared/admin_form.dart';

/// Dar (o quitar, en negativo) puntos a un cliente, con un motivo de 5 a 200
/// caracteres: queda en su historial y en la bitácora. Si el saldo quedaría
/// negativo, el aviso del servidor queda en el formulario.
class PointsAdjustForm extends ConsumerStatefulWidget {
  const PointsAdjustForm({
    super.key,
    required this.userId,
    required this.onDone,
  });

  final String userId;

  /// Al guardar o cancelar.
  final VoidCallback onDone;

  @override
  ConsumerState<PointsAdjustForm> createState() => _PointsAdjustFormState();
}

class _PointsAdjustFormState extends ConsumerState<PointsAdjustForm> {
  final _formKey = GlobalKey<FormState>();
  final _points = TextEditingController();
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _points.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(adminRewardsRepositoryProvider)
          .adjust(
            widget.userId,
            points: int.parse(_points.text.trim()),
            reason: _reason.text.trim(),
          );
      ref.invalidate(adminRewardCustomerProvider(widget.userId));
      widget.onDone();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(error, 'No se pudieron mover los puntos.');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _points,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Puntos (negativos para quitar)',
            ),
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
            ],
            validator: (value) {
              final points = int.tryParse(value?.trim() ?? '');
              if (points == null || points == 0) {
                return 'Escribe cuántos puntos (no 0).';
              }
              if (points.abs() > 100000) return 'Hasta 100 000 por vez.';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _reason,
            enabled: !_busy,
            decoration: const InputDecoration(labelText: 'Motivo'),
            maxLength: 200,
            validator: (value) => (value?.trim().length ?? 0) < 5
                ? 'Escribe el motivo (al menos 5 caracteres).'
                : null,
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            FormError(error),
          ],
          const SizedBox(height: 12),
          FormActions(submitLabel: 'Guardar', onSubmit: _submit, busy: _busy),
        ],
      ),
    );
  }
}
