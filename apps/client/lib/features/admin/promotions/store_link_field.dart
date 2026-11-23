import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../banners/store_link.dart';
import '../../../catalog/catalog_providers.dart';
import '../../../catalog/product.dart';
import '../shared/product_picker.dart';

/// "A dónde lleva": un lugar de la tienda, elegido de una lista (nunca un
/// enlace escrito a mano): una categoría, un producto (buscando por nombre o
/// código), las promociones, una búsqueda o el catálogo. Avisa con el
/// destino completo, o null mientras falta algo. Con [optional], también
/// "Sin destino". Lo usan los banners y el aviso de la tienda.
class StoreLinkField extends ConsumerStatefulWidget {
  const StoreLinkField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'A dónde lleva',
    this.optional = false,
    this.enabled = true,
  });

  final StoreLink? value;
  final ValueChanged<StoreLink?> onChanged;
  final String label;
  final bool optional;
  final bool enabled;

  static String labelOf(StoreLinkType type) => switch (type) {
    StoreLinkType.category => 'Una categoría',
    StoreLinkType.product => 'Un producto',
    StoreLinkType.promotions => 'Las promociones',
    StoreLinkType.search => 'Una búsqueda',
    StoreLinkType.catalog => 'El catálogo',
  };

  @override
  ConsumerState<StoreLinkField> createState() => _StoreLinkFieldState();
}

class _StoreLinkFieldState extends ConsumerState<StoreLinkField> {
  late StoreLinkType? _type = widget.value?.type;
  late String? _categoryId = widget.value?.type == StoreLinkType.category
      ? widget.value?.id
      : null;
  Product? _product;
  late final _search = TextEditingController(
    text: widget.value?.type == StoreLinkType.search
        ? widget.value?.search
        : null,
  );

  @override
  void initState() {
    super.initState();
    // El producto que ya tenía, para mostrar su nombre.
    if (widget.value case StoreLink(type: StoreLinkType.product, :final id?)) {
      ref.read(productProvider(id).future).then((product) {
        if (mounted && _product == null) setState(() => _product = product);
      }, onError: (Object _) {});
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _emit() {
    final text = _search.text.trim();
    widget.onChanged(switch (_type) {
      StoreLinkType.category when _categoryId != null => StoreLink(
        StoreLinkType.category,
        id: _categoryId,
      ),
      StoreLinkType.product when _product != null => StoreLink(
        StoreLinkType.product,
        id: _product!.id,
      ),
      StoreLinkType.search when text.isNotEmpty => StoreLink(
        StoreLinkType.search,
        search: text,
      ),
      final type?
          when type == StoreLinkType.promotions ||
              type == StoreLinkType.catalog =>
        StoreLink(type),
      _ => null,
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<StoreLinkType?>(
          initialValue: _type,
          decoration: InputDecoration(labelText: widget.label),
          items: [
            if (widget.optional)
              const DropdownMenuItem(value: null, child: Text('Sin destino')),
            for (final type in StoreLinkType.values)
              DropdownMenuItem(
                value: type,
                child: Text(StoreLinkField.labelOf(type)),
              ),
          ],
          onChanged: widget.enabled
              ? (type) {
                  setState(() => _type = type);
                  _emit();
                }
              : null,
          validator: (type) =>
              !widget.optional && type == null ? 'Elige a dónde lleva.' : null,
        ),
        if (_type == StoreLinkType.category) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: categories.any((c) => c.id == _categoryId)
                ? _categoryId
                : null,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: [
              for (final category in categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                ),
            ],
            onChanged: widget.enabled
                ? (id) {
                    setState(() => _categoryId = id);
                    _emit();
                  }
                : null,
            validator: (id) => id == null ? 'Elige una categoría.' : null,
          ),
        ],
        if (_type == StoreLinkType.product) ...[
          const SizedBox(height: 16),
          ProductPicker(
            selected: _product,
            enabled: widget.enabled,
            onChanged: (product) {
              setState(() => _product = product);
              _emit();
            },
            validator: (product) =>
                product == null ? 'Elige un producto de la lista.' : null,
          ),
        ],
        if (_type == StoreLinkType.search) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: _search,
            enabled: widget.enabled,
            decoration: const InputDecoration(
              labelText: 'Qué buscar',
              hintText: 'queso fresco',
            ),
            onChanged: (_) => _emit(),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'Escribe qué buscar.';
              return text.length > 100 ? 'Como máximo 100 caracteres.' : null;
            },
          ),
        ],
      ],
    );
  }
}
