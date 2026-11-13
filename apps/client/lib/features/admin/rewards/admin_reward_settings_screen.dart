import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../router/routes.dart';
import '../../../session/session_provider.dart';
import '../../../session/staff_permission.dart';
import '../../shared/error_message.dart';
import '../shared/admin_form.dart';
import '../shared/admin_page.dart';
import '../shared/panel_note.dart';
import '../shared/panel_tabs.dart';
import 'rewards_tabs.dart';

/// Recompensas › Configuración: encenderlas, cuándo vence el saldo, el
/// multiplicador de los VIP y cómo se llaman los puntos. Cambiarla pide
/// `rewards.manage`.
class AdminRewardSettingsScreen extends ConsumerWidget {
  const AdminRewardSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = ref
        .watch(permissionsProvider)
        .contains(StaffPermission.rewardsManage);
    final settings = ref.watch(adminRewardSettingsProvider);
    return AdminPage(
      title: 'Recompensas',
      children: [
        const PanelTabs(tabs: rewardsTabs, current: Routes.adminRewardSettings),
        const SizedBox(height: 16),
        if (!canManage) ...[
          const PanelNote(
            'Tu rol puede ver la configuración, pero no cambiarla.',
          ),
          const SizedBox(height: 16),
        ],
        switch (settings) {
          AsyncData(:final value) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _SettingsForm(value, canManage: canManage),
          ),
          AsyncError(:final error) => Text(
            errorMessage(error, 'No se pudo cargar la configuración.'),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm(this.settings, {required this.canManage});

  final AdminRewardSettings settings;
  final bool canManage;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late bool _enabled = widget.settings.enabled;
  late bool _never = widget.settings.inactivityMonths == null;
  late final _months = TextEditingController(
    text: '${widget.settings.inactivityMonths ?? 12}',
  );
  late final _vip = TextEditingController(
    text: '${widget.settings.vipMultiplierPercent}',
  );
  late final _name = TextEditingController(text: widget.settings.pointsName);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _months.dispose();
    _vip.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _editable => widget.canManage && !_busy;

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(adminRewardSettingsProvider.notifier)
          .save(
            AdminRewardSettings(
              enabled: _enabled,
              inactivityMonths: _never ? null : int.parse(_months.text.trim()),
              vipMultiplierPercent: int.parse(_vip.text.trim()),
              pointsName: _name.text.trim(),
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Guardaste la configuración.')),
          );
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = errorMessage(error, 'No se pudo guardar.'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? Function(String?) _range(int min, int max) => (value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) return 'Escribe un número entero.';
    if (number < min || number > max) return 'Entre $min y $max.';
    return null;
  };

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: const Text('Recompensas encendidas'),
            subtitle: const Text(
              'Apagadas, la tienda no las muestra y no se ganan ni canjean '
              'puntos. Los saldos se conservan.',
            ),
            value: _enabled,
            contentPadding: EdgeInsets.zero,
            onChanged: _editable
                ? (enabled) => setState(() => _enabled = enabled)
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _months,
            enabled: _editable && !_never,
            decoration: const InputDecoration(
              labelText: 'Meses sin actividad',
              helperText:
                  'Si un cliente no gana ni canjea en ese tiempo, se le '
                  'vence todo el saldo.',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) => _never ? null : _range(1, 60)(value),
          ),
          CheckboxListTile(
            title: const Text('Los puntos no vencen'),
            value: _never,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: _editable
                ? (never) => setState(() => _never = never ?? false)
                : null,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _vip,
            enabled: _editable,
            decoration: const InputDecoration(
              labelText: 'Multiplicador VIP (%)',
              helperText: '100 es igual que todos; 150 da ×1,5.',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: _range(100, 500),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            enabled: _editable,
            decoration: const InputDecoration(
              labelText: 'Nombre de los puntos',
              helperText:
                  'Como los ve el cliente, en plural: "puntos Neil\'s".',
            ),
            maxLength: 30,
            validator: (value) =>
                (value?.trim().isEmpty ?? true) ? 'Escribe el nombre.' : null,
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 16),
            FormError(error),
          ],
          if (widget.canManage) ...[
            const SizedBox(height: 24),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: _busy ? null : _save,
                child: const Text('Guardar'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
