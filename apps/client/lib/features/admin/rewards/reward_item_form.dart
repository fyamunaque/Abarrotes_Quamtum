import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/products/photo_picker.dart';
import '../../../admin/rewards/admin_rewards.dart';
import '../../../admin/rewards/admin_rewards_providers.dart';
import '../../../catalog/product.dart';
import '../../../common/money.dart';
import '../../../rewards/rewards.dart';
import '../../catalog/product_photo.dart';
import '../../shared/error_message.dart';
import '../shared/admin_form.dart';
import '../shared/image_url.dart';
import '../shared/product_picker.dart';
import 'admin_reward_items_screen.dart';
import 'reward_dates.dart';

/// Crear o editar un premio del catálogo. El tipo se elige al crearlo y los
/// campos cambian con él: el monto, el porcentaje y su tope, la compra
/// mínima o el producto gratis. Siempre: el costo en puntos, los días que
/// dura el vale, el stock y el límite por cliente (opcionales), solo VIP,
/// la vigencia, si está activo y la foto, como en las categorías: se sube,
/// se toma con la cámara (en la app de Android) o se pega la URL. Sin
/// [canManage], los datos solo para leer.
class RewardItemForm extends ConsumerStatefulWidget {
  const RewardItemForm({super.key, this.item, required this.canManage});

  /// El premio a editar; sin él, uno nuevo.
  final AdminRewardItem? item;
  final bool canManage;

  /// Los días que dura un vale, si no se dice otra cosa.
  static const defaultValidityDays = 30;

  @override
  ConsumerState<RewardItemForm> createState() => _RewardItemFormState();
}

class _RewardItemFormState extends ConsumerState<RewardItemForm> {
  final _formKey = GlobalKey<FormState>();
  late final AdminRewardItem? _item = widget.item;
  late RewardItemType _type = _item?.type ?? RewardItemType.discountFixed;
  late bool _active = _item?.active ?? true;
  late bool _vipOnly = _item?.vipOnly ?? false;
  late DateTime? _from = parseApiDay(_item?.startDate);
  late DateTime? _to = parseApiDay(_item?.endDate);
  late final _name = TextEditingController(text: _item?.name);
  late final _description = TextEditingController(text: _item?.description);
  late final _cost = TextEditingController(text: _item?.pointsCost.toString());
  late final _amount = _soles(_item?.amountCents);
  late final _percent = TextEditingController(text: _item?.percent?.toString());
  late final _maxDiscount = _soles(_item?.maxDiscountCents);
  late final _minPurchase = _soles(_item?.minPurchaseCents);
  late final _quantity = TextEditingController(
    text: (_item?.quantity ?? 1).toString(),
  );
  late final _days = TextEditingController(
    text: (_item?.voucherValidityDays ?? RewardItemForm.defaultValidityDays)
        .toString(),
  );
  late final _stock = TextEditingController(text: _item?.stock?.toString());
  late final _limit = TextEditingController(
    text: _item?.perCustomerLimit?.toString(),
  );
  late Product? _product = switch (_item) {
    AdminRewardItem(productId: final id?, :final productName) => Product(
      id: id,
      sku: '',
      name: productName ?? '',
      priceCents: 0,
      stock: 0,
    ),
    _ => null,
  };

  /// La URL pegada. Una foto subida no se muestra aquí: se ve en la vista
  /// previa y queda mientras no se cambie ([_keepStoredPhoto]).
  late final _imageUrl = TextEditingController(
    text: _isStored(_item?.imageUrl) ? null : _item?.imageUrl,
  );
  late bool _keepStoredPhoto = _isStored(_item?.imageUrl);
  PickedPhoto? _photo;

  /// El premio ya guardado en este formulario: si después falla la foto,
  /// reintentar guarda sobre él en vez de crearlo otra vez.
  AdminRewardItem? _saved;
  bool _busy = false;
  String? _error;

  static TextEditingController _soles(int? cents) => TextEditingController(
    text: cents == null ? null : formatSolesInput(cents),
  );

  static bool _isStored(String? url) =>
      url != null && url.startsWith('/images/rewards/');

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _cost,
      _amount,
      _percent,
      _maxDiscount,
      _minPurchase,
      _quantity,
      _days,
      _stock,
      _limit,
      _imageUrl,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _editable => widget.canManage && !_busy;

  String? get _typedUrl =>
      _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim();

  /// Lo que va en `imageUrl` al guardar sobre [existing]: la URL pegada; con
  /// una foto elegida, la que tenía (la nueva la reemplaza al subirse); si
  /// no, la subida que sigue en pie, o null.
  String? _imageUrlToSave(AdminRewardItem? existing) {
    if (_typedUrl case final typed?) return typed;
    if (existing != null && (_photo != null || _keepStoredPhoto)) {
      return existing.imageUrl;
    }
    return null;
  }

  /// El premio como quedó en el formulario, sobre [existing] (si ya
  /// existe).
  AdminRewardItem _built(AdminRewardItem? existing) {
    int? count(TextEditingController c) => int.tryParse(c.text.trim());
    int? cents(TextEditingController c) =>
        c.text.trim().isEmpty ? null : parseSolesInput(c.text);
    final discount =
        _type == RewardItemType.discountFixed ||
        _type == RewardItemType.discountPercent;
    final description = _description.text.trim();
    return AdminRewardItem(
      id: existing?.id,
      name: _name.text.trim(),
      type: _type,
      pointsCost: count(_cost) ?? 1,
      voucherValidityDays: count(_days) ?? RewardItemForm.defaultValidityDays,
      description: description.isEmpty ? null : description,
      imageUrl: _imageUrlToSave(existing),
      active: _active,
      startDate: _from == null ? null : apiDay(_from!),
      endDate: _to == null ? null : apiDay(_to!),
      amountCents: _type == RewardItemType.discountFixed
          ? cents(_amount)
          : null,
      percent: _type == RewardItemType.discountPercent ? count(_percent) : null,
      maxDiscountCents: _type == RewardItemType.discountPercent
          ? cents(_maxDiscount)
          : null,
      minPurchaseCents: discount ? cents(_minPurchase) : null,
      productId: _type == RewardItemType.freeProduct ? _product?.id : null,
      productName: _type == RewardItemType.freeProduct ? _product?.name : null,
      quantity: _type == RewardItemType.freeProduct ? count(_quantity) : null,
      stock: count(_stock),
      perCustomerLimit: count(_limit),
      vipOnly: _vipOnly,
      redeemed: existing?.redeemed ?? 0,
    );
  }

  Future<void> _pick(PhotoSource source) async {
    try {
      final photo = await ref.read(photoPickerProvider).pick(source);
      if (photo != null && mounted) {
        setState(() {
          _photo = photo;
          _imageUrl.clear();
          _keepStoredPhoto = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = errorMessage(error, 'No se pudo abrir la foto.'),
        );
      }
    }
  }

  void _removePhoto() => setState(() {
    _photo = null;
    _imageUrl.clear();
    _keepStoredPhoto = false;
  });

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final notifier = ref.read(adminRewardItemsProvider.notifier);
    try {
      var saved = await notifier.save(_built(_saved ?? _item));
      _saved = saved;
      if (_photo case final photo?) {
        saved = await notifier.uploadImage(
          saved.id!,
          photo.bytes,
          contentType: photo.contentType,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(error, 'No se pudo guardar el premio.');
        });
      }
    }
  }

  Widget _countField(
    TextEditingController controller,
    String label, {
    int min = 1,
    int max = 1000000,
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
    int minCents = 10,
  }) => TextFormField(
    controller: controller,
    enabled: _editable,
    decoration: InputDecoration(labelText: label),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return required ? 'Escribe un monto.' : null;
      final cents = parseSolesInput(text);
      if (cents == null) return 'Escribe un monto como 10 o 24.90.';
      if (cents < minCents) return 'Como mínimo ${formatSoles(minCents)}.';
      return null;
    },
  );

  List<Widget> _typeFields() => switch (_type) {
    RewardItemType.discountFixed => [
      FieldPair(
        _amountField(_amount, 'Descuento (S/)'),
        _amountField(
          _minPurchase,
          'Compra mínima (S/, opcional)',
          required: false,
          minCents: 0,
        ),
      ),
    ],
    RewardItemType.discountPercent => [
      FieldPair(
        _countField(_percent, 'Porcentaje', max: 100),
        _amountField(_maxDiscount, 'Tope (S/, opcional)', required: false),
      ),
      _amountField(
        _minPurchase,
        'Compra mínima (S/, opcional)',
        required: false,
        minCents: 0,
      ),
    ],
    RewardItemType.freeProduct => [
      ProductPicker(
        selected: _product,
        enabled: _editable,
        onChanged: (product) => setState(() => _product = product),
        validator: (product) => product == null ? 'Elige un producto.' : null,
      ),
      _countField(_quantity, 'Cuántos', max: 20),
    ],
    RewardItemType.inStorePrize => const [],
  };

  @override
  Widget build(BuildContext context) {
    final creating = _item == null;
    final theme = Theme.of(context);
    final picker = ref.watch(photoPickerProvider);
    // Una URL escrita se ve recién cuando es válida.
    final previewUrl = switch (_typedUrl) {
      null => _keepStoredPhoto ? _item?.imageUrl : null,
      final typed => validateImageUrl(typed) == null ? typed : null,
    };
    final hasPhoto = _photo != null || previewUrl != null;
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
          TextFormField(
            controller: _description,
            enabled: _editable,
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
            ),
            maxLength: 200,
            maxLengthEnforcement: MaxLengthEnforcement.none,
            validator: (value) => (value?.trim().length ?? 0) > 200
                ? 'Como máximo 200 caracteres.'
                : null,
          ),
          const SizedBox(height: 16),
          if (creating)
            DropdownButtonFormField<RewardItemType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: [
                for (final type in RewardItemType.values)
                  DropdownMenuItem(
                    value: type,
                    child: Text(itemTypeLabel(type)),
                  ),
              ],
              onChanged: _editable
                  ? (type) => setState(() => _type = type!)
                  : null,
            )
          else
            Text(
              'Tipo: ${itemTypeLabel(_type)}',
              style: theme.textTheme.titleSmall,
            ),
          const SizedBox(height: 16),
          FieldPair(
            _countField(_cost, 'Puntos que cuesta'),
            _countField(_days, 'Días que dura el vale', max: 365),
          ),
          const SizedBox(height: 16),
          for (final field in _typeFields()) ...[
            field,
            const SizedBox(height: 16),
          ],
          FieldPair(
            _countField(_stock, 'Stock (opcional)', min: 0, required: false),
            _countField(
              _limit,
              'Límite por cliente (opcional)',
              max: 1000,
              required: false,
            ),
          ),
          const SizedBox(height: 16),
          RewardDatesField(
            from: _from,
            to: _to,
            label: 'Vigencia (opcional)',
            onChanged: _editable
                ? (from, to) => setState(() {
                    _from = from;
                    _to = to;
                  })
                : null,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: switch (_photo) {
                    final photo? => Image.memory(
                      photo.bytes,
                      fit: BoxFit.cover,
                      semanticLabel: 'La foto elegida',
                    ),
                    null => ProductPhoto(
                      previewUrl,
                      name: _name.text.isEmpty ? '?' : _name.text,
                      colorKey: _item?.id,
                      initialSize: 34,
                    ),
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Foto', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      _photo != null
                          ? 'Se sube al guardar.'
                          : 'JPEG, PNG o WebP. Se achica sola.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (widget.canManage) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () => _pick(PhotoSource.gallery),
                            icon: const Icon(Icons.upload_outlined),
                            label: Text(
                              hasPhoto ? 'Cambiar foto' : 'Subir foto',
                            ),
                          ),
                          if (picker.canUseCamera)
                            OutlinedButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () => _pick(PhotoSource.camera),
                              icon: const Icon(Icons.photo_camera_outlined),
                              label: const Text('Tomar foto'),
                            ),
                          if (hasPhoto)
                            TextButton.icon(
                              onPressed: _busy ? null : _removePhoto,
                              icon: const Icon(Icons.hide_image_outlined),
                              label: const Text('Quitar foto'),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _imageUrl,
            enabled: _editable,
            decoration: const InputDecoration(
              labelText: 'O pega la URL de una imagen (opcional)',
              hintText: 'https://…',
            ),
            keyboardType: TextInputType.url,
            autocorrect: false,
            validator: validateImageUrl,
            // Una URL escrita reemplaza a la foto elegida y a la subida.
            onChanged: (text) => setState(() {
              if (text.trim().isNotEmpty) {
                _photo = null;
                _keepStoredPhoto = false;
              }
            }),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Solo clientes VIP'),
            value: _vipOnly,
            contentPadding: EdgeInsets.zero,
            onChanged: _editable
                ? (vipOnly) => setState(() => _vipOnly = vipOnly)
                : null,
          ),
          SwitchListTile(
            title: const Text('Activo'),
            subtitle: const Text('Apagado, no se puede canjear.'),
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
            ),
          ],
        ],
      ),
    );
  }
}
