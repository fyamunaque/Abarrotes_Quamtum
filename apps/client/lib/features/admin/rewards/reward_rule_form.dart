import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../catalog/product.dart';
import '../../../common/money.dart';
import '../../shared/date_format.dart';
import '../../shared/error_message.dart';
import '../shared/admin_form.dart';
import '../shared/admin_page.dart';
import '../shared/category_filter.dart';
import '../shared/product_picker.dart';
import 'admin_reward_rules_screen.dart';

/// Crear o editar una regla de puntos. El tipo se elige al crearla y los
/// campos cambian con él; editando, también apagarla o borrarla (si nunca
/// dio puntos). Sin [canManage], los datos solo para leer.
class RewardRuleForm extends ConsumerStatefulWidget {
  const RewardRuleForm({super.key, this.rule, required this.canManage});

  /// La regla a editar; sin ella, una nueva.
  final AdminRewardRule? rule;
  final bool canManage;

  @override
  ConsumerState<RewardRuleForm> createState() => _RewardRuleFormState();
}

class _RewardRuleFormState extends ConsumerState<RewardRuleForm> {
  final _formKey = GlobalKey<FormState>();
  late final AdminRewardRule? _rule = widget.rule;
  late RewardRuleType _type = _rule?.type ?? RewardRuleType.purchase;
  late bool _active = _rule?.active ?? true;
  late DateTime? _from = _parseDay(_rule?.startDate);
  late DateTime? _to = _parseDay(_rule?.endDate);
  late final _name = TextEditingController(text: _rule?.name);
  late final _points = TextEditingController(
    text: (_rule?.pointsPerStep ?? _rule?.points)?.toString(),
  );
  late final _step = TextEditingController(
    text: _rule?.stepCents == null ? null : formatSolesInput(_rule!.stepCents!),
  );
  late final _minPurchase = TextEditingController(
    text: _rule?.minPurchaseCents == null
        ? null
        : formatSolesInput(_rule!.minPurchaseCents!),
  );
  late final _perUnit = TextEditingController(
    text: _rule?.pointsPerUnit?.toString(),
  );
  late final _multiplier = TextEditingController(
    text: _rule?.multiplierPercent?.toString(),
  );
  late final _inviter = TextEditingController(
    text: _rule?.inviterPoints?.toString(),
  );
  late final _invitee = TextEditingController(
    text: _rule?.inviteePoints?.toString(),
  );

  /// Los extras: por unidad (true) o por monto.
  late bool _byUnit = _rule?.pointsPerUnit != null || _rule == null;
  late RewardMilestone _milestone =
      _rule?.milestone ?? RewardMilestone.firstOrder;
  late Product? _product = switch (_rule) {
    AdminRewardRule(productId: final id?, :final productName) => Product(
      id: id,
      sku: '',
      name: productName ?? '',
      priceCents: 0,
      stock: 0,
    ),
    _ => null,
  };
  late String? _categoryId = _rule?.categoryId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _points,
      _step,
      _minPurchase,
      _perUnit,
      _multiplier,
      _inviter,
      _invitee,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _editable => widget.canManage && !_busy;

  /// La regla como quedó en el formulario.
  AdminRewardRule _built() {
    int? count(TextEditingController c) => int.tryParse(c.text.trim());
    int? cents(TextEditingController c) =>
        c.text.trim().isEmpty ? null : parseSolesInput(c.text);
    final bonus =
        _type == RewardRuleType.productBonus ||
        _type == RewardRuleType.categoryBonus;
    final byAmount = _type == RewardRuleType.purchase || (bonus && !_byUnit);
    return AdminRewardRule(
      id: _rule?.id,
      name: _name.text.trim(),
      type: _type,
      active: _active,
      startDate: _from == null ? null : _day(_from!),
      endDate: _to == null ? null : _day(_to!),
      pointsPerStep: byAmount ? count(_points) : null,
      stepCents: byAmount ? cents(_step) : null,
      minPurchaseCents: _type == RewardRuleType.purchase
          ? cents(_minPurchase)
          : null,
      productId: _type == RewardRuleType.productBonus ? _product?.id : null,
      categoryId: _type == RewardRuleType.categoryBonus ? _categoryId : null,
      pointsPerUnit: bonus && _byUnit ? count(_perUnit) : null,
      multiplierPercent: _type == RewardRuleType.campaign
          ? count(_multiplier)
          : null,
      milestone: _type == RewardRuleType.milestone ? _milestone : null,
      points: _type == RewardRuleType.milestone ? count(_points) : null,
      inviterPoints: _type == RewardRuleType.referral ? count(_inviter) : null,
      inviteePoints: _type == RewardRuleType.referral ? count(_invitee) : null,
    );
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    if (_type == RewardRuleType.campaign && (_from == null || _to == null)) {
      setState(() => _error = 'Elige las fechas de la campaña.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(adminRewardRulesProvider.notifier).save(_built());
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(error, 'No se pudo guardar la regla.');
        });
      }
    }
  }

  Future<void> _delete() async {
    final rule = _rule!;
    final confirmed = await confirmAction(
      context,
      title: '¿Borrar la regla?',
      message: 'Se borra "${rule.name}". Solo se puede si nunca dio puntos.',
      confirmLabel: 'Borrar',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(adminRewardRulesProvider.notifier).delete(rule.id!);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(error, 'No se pudo borrar la regla.');
        });
      }
    }
  }

  Widget _countField(
    TextEditingController controller,
    String label, {
    int min = 1,
    int max = 100000,
    bool required = true,
  }) => TextFormField(
    controller: controller,
    enabled: _editable,
    decoration: InputDecoration(labelText: label),
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty && !required) return null;
      final number = int.tryParse(text);
      if (number == null) return 'Escribe un número entero.';
      if (number < min || number > max) return 'Entre $min y $max.';
      return null;
    },
  );

  Widget _amountField(
    TextEditingController controller,
    String label, {
    bool required = true,
    int minCents = 100,
  }) => TextFormField(
    controller: controller,
    enabled: _editable,
    decoration: InputDecoration(labelText: label),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return required ? 'Escribe un monto.' : null;
      final cents = parseSolesInput(text);
      if (cents == null) return 'Escribe un monto como 100 o 24.90.';
      if (cents < minCents) return 'Como mínimo ${formatSoles(minCents)}.';
      return null;
    },
  );

  List<Widget> _typeFields() => switch (_type) {
    RewardRuleType.purchase => [
      FieldPair(
        _countField(_points, 'Puntos'),
        _amountField(_step, 'Por cada (S/)'),
      ),
      _amountField(
        _minPurchase,
        'Compra mínima (S/, opcional)',
        required: false,
        minCents: 1,
      ),
    ],
    RewardRuleType.productBonus || RewardRuleType.categoryBonus => [
      if (_type == RewardRuleType.productBonus)
        ProductPicker(
          selected: _product,
          enabled: _editable,
          onChanged: (product) => setState(() => _product = product),
          validator: (product) => product == null ? 'Elige un producto.' : null,
        )
      else
        FormField<String>(
          initialValue: _categoryId,
          validator: (_) => _categoryId == null ? 'Elige una categoría.' : null,
          builder: (state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CategoryFilter(
                value: _categoryId,
                onChanged: (id) {
                  setState(() => _categoryId = id);
                  state.didChange(id);
                },
              ),
              if (state.errorText case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Por unidad')),
          ButtonSegment(value: false, label: Text('Por monto')),
        ],
        selected: {_byUnit},
        onSelectionChanged: _editable
            ? (selected) => setState(() => _byUnit = selected.single)
            : null,
      ),
      if (_byUnit)
        _countField(_perUnit, 'Puntos por unidad')
      else
        FieldPair(
          _countField(_points, 'Puntos'),
          _amountField(_step, 'Por cada (S/)'),
        ),
    ],
    RewardRuleType.campaign => [
      _countField(_multiplier, 'Multiplicador (%)', min: 101, max: 1000),
      const Text('Un 200 % da el doble de puntos de compra en esas fechas.'),
    ],
    RewardRuleType.milestone => [
      DropdownButtonFormField<RewardMilestone>(
        initialValue: _milestone,
        decoration: const InputDecoration(labelText: 'Hito'),
        items: [
          for (final milestone in RewardMilestone.values)
            DropdownMenuItem(
              value: milestone,
              child: Text(milestoneLabel(milestone)),
            ),
        ],
        onChanged: _editable
            ? (milestone) => setState(() => _milestone = milestone!)
            : null,
      ),
      _countField(_points, 'Puntos'),
    ],
    RewardRuleType.referral => [
      FieldPair(
        _countField(_inviter, 'Puntos para quien invita', min: 0),
        _countField(_invitee, 'Puntos para el invitado', min: 0),
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final creating = _rule == null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            enabled: _editable,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'Escribe el nombre.';
              if (text.length > 60) return 'Como máximo 60 caracteres.';
              return null;
            },
          ),
          const SizedBox(height: 16),
          if (creating)
            DropdownButtonFormField<RewardRuleType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: [
                for (final type in RewardRuleType.values)
                  DropdownMenuItem(
                    value: type,
                    child: Text(ruleTypeLabel(type)),
                  ),
              ],
              onChanged: _editable
                  ? (type) => setState(() => _type = type!)
                  : null,
            )
          else
            Text(
              'Tipo: ${ruleTypeLabel(_type)}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          const SizedBox(height: 16),
          for (final field in _typeFields()) ...[
            field,
            const SizedBox(height: 16),
          ],
          _RuleDates(
            from: _from,
            to: _to,
            label: _type == RewardRuleType.campaign
                ? 'Fechas de la campaña'
                : 'Vigencia (opcional)',
            onChanged: _editable
                ? (from, to) => setState(() {
                    _from = from;
                    _to = to;
                  })
                : null,
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Activa'),
            value: _active,
            contentPadding: EdgeInsets.zero,
            onChanged: _editable
                ? (active) => setState(() => _active = active)
                : null,
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 16),
            FormError(error),
          ],
          if (widget.canManage) ...[
            const SizedBox(height: 24),
            FormActions(
              submitLabel: creating ? 'Crear' : 'Guardar',
              onSubmit: _submit,
              busy: _busy,
              destructive: creating || _rule.used
                  ? null
                  : DestructiveButton(
                      label: 'Borrar regla',
                      onPressed: _busy ? null : _delete,
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "2026-12-01" → el día, sin zona horaria.
DateTime? _parseDay(String? day) => day == null
    ? null
    : DateTime.utc(
        int.parse(day.substring(0, 4)),
        int.parse(day.substring(5, 7)),
        int.parse(day.substring(8, 10)),
      );

/// El día de [date] como lo pide la API: "2026-12-01".
String _day(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Las fechas de una regla: un rango de días (también futuros, para una
/// campaña) o ninguno.
class _RuleDates extends StatelessWidget {
  const _RuleDates({
    required this.from,
    required this.to,
    required this.label,
    required this.onChanged,
  });

  final DateTime? from;
  final DateTime? to;
  final String label;

  /// Null: solo para leer.
  final void Function(DateTime? from, DateTime? to)? onChanged;

  Future<void> _pick(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: switch ((from, to)) {
        (final from?, final to?) => DateTimeRange(start: from, end: to),
        _ => null,
      },
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2, 12, 31),
      helpText: label,
      saveText: 'Listo',
    );
    if (picked != null) onChanged?.call(picked.start, picked.end);
  }

  @override
  Widget build(BuildContext context) {
    final range = switch ((from, to)) {
      (final from?, final to?) => formatStoreRange(context, from, to),
      _ => null,
    };
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        OutlinedButton.icon(
          onPressed: onChanged == null ? null : () => _pick(context),
          icon: const Icon(Icons.date_range_outlined),
          label: Text(range ?? 'Elegir fechas'),
        ),
        if (range != null && onChanged != null)
          IconButton(
            tooltip: 'Quitar las fechas',
            icon: const Icon(Icons.close),
            onPressed: () => onChanged!(null, null),
          ),
      ],
    );
  }
}
