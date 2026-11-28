import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rewards/rewards.dart';
import '../../rewards/rewards_providers.dart';
import '../../theme/palette.dart';
import '../shared/error_message.dart';

/// Invitar a un amigo: el código propio con "Copiar" y, mientras se pueda
/// (antes del primer pedido), el campo para escribir el de quien invitó.
class ReferralCard extends ConsumerStatefulWidget {
  const ReferralCard(this.me, {super.key});

  final RewardsMe me;

  @override
  ConsumerState<ReferralCard> createState() => _ReferralCardState();
}

class _ReferralCardState extends ConsumerState<ReferralCard> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  /// Se acaba de guardar quién invitó: lo dice en lugar del campo.
  bool _saved = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.me.referralCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Copiamos tu código')));
  }

  Future<void> _save() async {
    final code = _code.text.trim();
    if (code.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(rewardsMeProvider.notifier).setReferrer(code);
      if (mounted) setState(() => _saved = true);
    } catch (error) {
      if (mounted) {
        setState(() => _error = errorMessage(error, 'No se pudo guardar.'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: palette.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Invita a un amigo', style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Comparte tu código. Cuando tu invitado reciba su primer pedido, '
          'ganan los dos.',
          style: muted,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              label: 'Tu código para invitar',
              child: SelectableText(
                widget.me.referralCode,
                style: text.headlineSmall?.copyWith(
                  letterSpacing: 2,
                  color: palette.ink,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _copy,
              icon: const Icon(Icons.copy_outlined, size: 18),
              label: const Text('Copiar'),
            ),
          ],
        ),
        if (_saved) ...[
          const SizedBox(height: 16),
          Text('Guardamos quién te invitó.', style: muted),
        ] else if (widget.me.canSetReferrer) ...[
          const SizedBox(height: 20),
          Text('¿Te invitó alguien?', style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: TextField(
                  controller: _code,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: 'Código de quien te invitó',
                    errorText: _error,
                  ),
                  onSubmitted: (_) => _save(),
                ),
              ),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: const Text('Guardar'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
