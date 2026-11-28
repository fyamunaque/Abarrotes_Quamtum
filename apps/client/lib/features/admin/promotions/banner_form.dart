import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/banners/admin_banner_providers.dart';
import '../../../admin/products/photo_picker.dart';
import '../../../banners/store_banner.dart';
import '../../../banners/store_link.dart';
import '../../../common/days.dart';
import '../../../theme/palette.dart';
import '../../catalog/product_photo.dart';
import '../../shared/error_message.dart';
import '../shared/admin_form.dart';
import '../shared/admin_page.dart';
import '../shared/optional_day_field.dart';
import 'banner_thumbnail.dart';
import 'store_link_field.dart';

/// Abre el formulario de [banner] (o de uno nuevo). Devuelve el aviso para
/// mostrar ("Guardaste el banner."), o null si se cerró sin guardar.
Future<String?> showBannerForm(BuildContext context, {StoreBanner? banner}) =>
    showAdminForm<String>(
      context,
      title: banner == null ? 'Nuevo banner' : 'Editar banner',
      builder: (_) => BannerForm(banner: banner),
    );

/// Un banner: su nombre, dónde va, a dónde lleva, sus días, si está activo
/// y sus dos imágenes (la de escritorio, que hace falta para activarlo, y la
/// de teléfono, opcional). Las imágenes se suben al guardar.
class BannerForm extends ConsumerStatefulWidget {
  const BannerForm({super.key, this.banner});

  final StoreBanner? banner;

  @override
  ConsumerState<BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends ConsumerState<BannerForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.banner?.name);
  late BannerPlacement _placement =
      widget.banner?.placement ?? BannerPlacement.carousel;
  late StoreLink? _target = widget.banner?.target;
  late DateTime? _start = _dayOf(widget.banner?.startDay);
  late DateTime? _end = _dayOf(widget.banner?.endDay);
  late bool _active = widget.banner?.active ?? false;

  /// Las imágenes elegidas que se suben al guardar.
  final _pending = <BannerVariant, PickedPhoto>{};

  /// Las que tenía y se quitan al guardar.
  final _removed = <BannerVariant>{};

  /// El que se creó en un intento anterior que falló después (al subir una
  /// imagen): guardar otra vez sigue con ese, sin crear otro.
  String? _createdId;

  bool _busy = false;
  String? _error;
  String? _datesError;

  static DateTime? _dayOf(String? day) => day == null ? null : parseDay(day);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Si va a tener la imagen [variant] al guardar.
  bool _has(BannerVariant variant) =>
      _pending.containsKey(variant) ||
      (!_removed.contains(variant) && widget.banner?.imageOf(variant) != null);

  Future<void> _pick(BannerVariant variant, PhotoSource source) async {
    try {
      final photo = await ref.read(photoPickerProvider).pick(source);
      if (photo != null && mounted) {
        setState(() {
          _pending[variant] = photo;
          _removed.remove(variant);
        });
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = errorMessage(error, 'No se pudo abrir la imagen.'),
        );
      }
    }
  }

  void _remove(BannerVariant variant) => setState(() {
    _pending.remove(variant);
    if (widget.banner?.imageOf(variant) != null) _removed.add(variant);
    if (variant == BannerVariant.desktop) _active = false;
  });

  Future<void> _submit() async {
    if (_busy) return;
    final start = _start;
    final end = _end;
    final datesError = start != null && end != null && end.isBefore(start)
        ? 'La fecha Hasta no puede ser antes de Desde.'
        : null;
    final valid = _formKey.currentState!.validate();
    setState(() => _datesError = datesError);
    if (!valid || datesError != null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final draft = (
      name: _name.text.trim(),
      placement: _placement,
      target: _target!,
      startDay: start == null ? null : formatDay(start),
      endDay: end == null ? null : formatDay(end),
    );
    final banners = ref.read(adminBannersProvider.notifier);
    try {
      final existing = widget.banner?.id ?? _createdId;
      final id = existing ?? (await banners.create(draft)).id;
      if (widget.banner == null) _createdId = id;
      for (final variant in _removed) {
        await banners.removeImage(id, variant);
      }
      for (final MapEntry(key: variant, value: photo) in _pending.entries) {
        await banners.uploadImage(
          id,
          variant,
          photo.bytes,
          contentType: photo.contentType,
        );
      }
      // Uno recién creado ya tiene lo del formulario; falta prenderlo. Uno
      // que ya existía (o que se creó en un intento anterior) guarda todo.
      if (existing != null || _active) {
        await banners.save(
          id,
          draft: draft,
          active: _active && _has(BannerVariant.desktop),
        );
      }
      if (mounted) Navigator.of(context).pop('Guardaste el banner.');
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(error, 'No se pudo guardar el banner.');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: context.palette.inkMuted,
    );
    final canActivate = _has(BannerVariant.desktop);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              hintText: 'Semana del embutido',
              helperText: 'Para el panel y para lectores de pantalla.',
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'Escribe un nombre.';
              return text.length > 60 ? 'Como máximo 60 caracteres.' : null;
            },
          ),
          const SizedBox(height: 16),
          Text('Dónde va', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<BannerPlacement>(
            segments: const [
              ButtonSegment(
                value: BannerPlacement.carousel,
                label: Text('Carrusel'),
              ),
              ButtonSegment(
                value: BannerPlacement.middle,
                label: Text('Intermedio'),
              ),
            ],
            selected: {_placement},
            showSelectedIcon: false,
            onSelectionChanged: _busy
                ? null
                : (selected) => setState(() => _placement = selected.single),
          ),
          const SizedBox(height: 16),
          StoreLinkField(
            value: _target,
            enabled: !_busy,
            onChanged: (target) => _target = target,
          ),
          const SizedBox(height: 16),
          FieldPair(
            OptionalDayField(
              label: 'Desde',
              value: _start,
              enabled: !_busy,
              onChanged: (day) => setState(() => _start = day),
            ),
            OptionalDayField(
              label: 'Hasta',
              value: _end,
              enabled: !_busy,
              onChanged: (day) => setState(() => _end = day),
            ),
          ),
          if (_datesError case final error?) ...[
            const SizedBox(height: 4),
            Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ] else ...[
            const SizedBox(height: 4),
            Text('Sin fechas, sale siempre que esté activo.', style: muted),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Activo'),
            subtitle: canActivate
                ? null
                : const Text('Sube la imagen de escritorio para activarlo'),
            value: _active && canActivate,
            onChanged: _busy || !canActivate
                ? null
                : (active) => setState(() => _active = active),
          ),
          const Divider(height: 32),
          _ImageSlot(
            title: 'Imagen de escritorio',
            variant: BannerVariant.desktop,
            recommended: 'Recomendado: 1920 × 480 px',
            pending: _pending[BannerVariant.desktop],
            stored: _removed.contains(BannerVariant.desktop)
                ? null
                : widget.banner?.desktopImageUrl,
            enabled: !_busy,
            onPick: (source) => _pick(BannerVariant.desktop, source),
            onRemove: () => _remove(BannerVariant.desktop),
          ),
          const SizedBox(height: 20),
          _ImageSlot(
            title: 'Imagen de teléfono (opcional)',
            variant: BannerVariant.phone,
            recommended: 'Recomendado: 1080 × 810 px',
            pending: _pending[BannerVariant.phone],
            stored: _removed.contains(BannerVariant.phone)
                ? null
                : widget.banner?.phoneImageUrl,
            enabled: !_busy,
            onPick: (source) => _pick(BannerVariant.phone, source),
            onRemove: () => _remove(BannerVariant.phone),
            emptyNote: 'En el teléfono se verá la de escritorio, más chica.',
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 16),
            FormError(error),
          ],
          const SizedBox(height: 24),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una de las dos imágenes: su vista previa en su marco (la elegida, la que
/// tenía o "Sin imagen"), el tamaño recomendado y "Subir", "Tomar foto" y
/// "Quitar".
class _ImageSlot extends ConsumerWidget {
  const _ImageSlot({
    required this.title,
    required this.variant,
    required this.recommended,
    required this.pending,
    required this.stored,
    required this.enabled,
    required this.onPick,
    required this.onRemove,
    this.emptyNote,
  });

  final String title;
  final BannerVariant variant;
  final String recommended;
  final PickedPhoto? pending;
  final String? stored;
  final bool enabled;
  final void Function(PhotoSource source) onPick;
  final VoidCallback onRemove;

  /// Qué decir sin imagen (p. ej. que el teléfono usa la de escritorio).
  final String? emptyNote;

  String get _what => switch (variant) {
    BannerVariant.desktop => 'la imagen de escritorio',
    BannerVariant.phone => 'la imagen de teléfono',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final muted = theme.textTheme.bodySmall?.copyWith(color: palette.inkMuted);
    final picker = ref.watch(photoPickerProvider);
    final storedUrl = ProductPhoto.resolve(stored);
    final has = pending != null || storedUrl != null;
    final Widget preview = switch ((pending, storedUrl)) {
      (final photo?, _) => Image.memory(photo.bytes, fit: BoxFit.contain),
      (null, final url?) => Image.network(
        url.toString(),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const SizedBox.expand(),
      ),
      _ => Center(child: Text('Sin imagen', style: muted)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: 2),
        Text(recommended, style: muted),
        Text('JPEG, PNG o WebP. Se achica sola.', style: muted),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: bannerAspectOf(variant),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              border: Border.all(color: palette.line),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: preview,
            ),
          ),
        ),
        if (!has && emptyNote != null) ...[
          const SizedBox(height: 4),
          Text(emptyNote!, style: muted),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Tooltip(
              message: 'Subir $_what',
              child: OutlinedButton.icon(
                onPressed: enabled ? () => onPick(PhotoSource.gallery) : null,
                icon: const Icon(Icons.upload_outlined),
                label: Text(has ? 'Cambiar' : 'Subir'),
              ),
            ),
            if (picker.canUseCamera)
              OutlinedButton.icon(
                onPressed: enabled ? () => onPick(PhotoSource.camera) : null,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Tomar foto'),
              ),
            if (has)
              Tooltip(
                message: 'Quitar $_what',
                child: TextButton.icon(
                  onPressed: enabled ? onRemove : null,
                  icon: const Icon(Icons.hide_image_outlined),
                  label: const Text('Quitar'),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
