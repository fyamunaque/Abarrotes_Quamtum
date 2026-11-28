import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/inventory/receipt.dart';
import '../../../admin/inventory/receipt_file.dart';
import '../../../admin/inventory/spreadsheet_picker.dart';
import '../../shared/error_message.dart';
import '../shared/admin_form.dart';

/// Importar una entrada de mercadería desde un Excel: elegir el archivo, la
/// vista previa del servidor (qué producto es cada código y cómo queda su
/// stock, con los problemas primero) y cargarla, toda o nada. Se cierra con
/// lo que se cargó.
class ReceiptImportForm extends ConsumerStatefulWidget {
  const ReceiptImportForm({
    super.key,
    required this.onPreview,
    required this.onReceive,
  });

  final Future<ReceiptPreview> Function(List<ReceiptItem> items) onPreview;
  final Future<ReceiptPreview> Function(
    List<ReceiptItem> items, {
    String? reference,
  })
  onReceive;

  @override
  ConsumerState<ReceiptImportForm> createState() => _ReceiptImportFormState();
}

class _ReceiptImportFormState extends ConsumerState<ReceiptImportForm> {
  final _reference = TextEditingController();

  /// El archivo elegido y lo que se leyó de él.
  String? _fileName;
  ReceiptParse? _parse;

  /// Lo que dijo el servidor (la vista previa, o los problemas de la carga).
  ReceiptPreview? _preview;

  /// Por qué no se pudo leer el archivo.
  String? _fileError;

  /// Un error de la conexión o del servidor.
  String? _error;

  bool _busy = false;

  /// La carga va en camino: el formulario no se cierra (ni con la X, ni con
  /// Atrás, ni tocando fuera) hasta saber si se cargó, para que nadie la
  /// vuelva a cargar creyendo que no llegó.
  bool _loading = false;

  static const _maxReference = 80;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  List<ReceiptItem> get _items => [
    for (final row in _parse?.rows ?? const <ReceiptRow>[])
      (sku: row.sku, quantity: row.quantity),
  ];

  /// Las filas del Excel de cada código.
  Map<String, List<int>> get _rowsOf => {
    for (final row in _parse?.rows ?? const <ReceiptRow>[]) row.sku: row.rows,
  };

  /// Los problemas del archivo y los del servidor, cada uno con su fila, en
  /// el orden del archivo.
  List<({int row, String text})> get _problems {
    final rowsOf = _rowsOf;
    return [
      for (final problem in _parse?.problems ?? const <RowProblem>[])
        (
          row: problem.row,
          text: '${rowsLabel([problem.row])}: ${problem.message}',
        ),
      for (final problem in _preview?.problems ?? const <ReceiptProblem>[])
        switch (rowsOf[problem.sku]) {
          final rows? => (
            row: rows.first,
            text: '${rowsLabel(rows)}: ${problem.message}',
          ),
          null => (row: 0, text: problem.message),
        },
    ]..sort((a, b) => a.row.compareTo(b.row));
  }

  bool get _canLoad =>
      !_busy &&
      _preview != null &&
      _preview!.lines.isNotEmpty &&
      _problems.isEmpty;

  Future<void> _pick() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final file = await ref.read(spreadsheetPickerProvider).pick();
      if (file == null || !mounted) return;
      setState(() {
        _fileName = file.name;
        _parse = null;
        _preview = null;
        _fileError = null;
        _error = null;
      });
      final ReceiptParse parse;
      try {
        parse = ref
            .read(receiptFileReaderProvider)
            .read(file.bytes, fileName: file.name);
      } on ReceiptFileError catch (error) {
        setState(() => _fileError = error.message);
        return;
      }
      setState(() => _parse = parse);
      final preview = parse.rows.isEmpty
          ? const ReceiptPreview(lines: [], problems: [])
          : await widget.onPreview(_items);
      if (mounted) setState(() => _preview = preview);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = errorMessage(error, 'No se pudo revisar la entrada.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load() async {
    // Un segundo toque mientras carga no vuelve a cargar.
    if (!_canLoad) return;
    setState(() {
      _busy = true;
      _loading = true;
      _error = null;
    });
    try {
      final reference = _reference.text.trim();
      final loaded = await widget.onReceive(
        _items,
        reference: reference.isEmpty ? null : reference,
      );
      if (mounted) Navigator.of(context).pop(loaded);
    } on ReceiptRejected catch (rejected) {
      // Algo cambió desde la vista previa: no se cargó nada.
      final skus = {for (final problem in rejected.problems) problem.sku};
      if (mounted) {
        setState(
          () => _preview = ReceiptPreview(
            lines: [
              for (final line in _preview!.lines)
                if (!skus.contains(line.sku)) line,
            ],
            problems: rejected.problems,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = errorMessage(error, 'No se pudo cargar la entrada.'),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = _preview;
    final problems = _problems;
    return PopScope(
      canPop: !_loading,
      child: _content(theme, preview, problems),
    );
  }

  Widget _content(
    ThemeData theme,
    ReceiptPreview? preview,
    List<({int row, String text})> problems,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Sube el Excel de la guía o la factura del proveedor: una columna '
          'Código (el SKU) y una Cantidad.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.upload_file),
            label: Text(
              _fileName == null
                  ? 'Elegir archivo (.xlsx)'
                  : 'Elegir otro archivo',
            ),
          ),
        ),
        if (_fileName case final name?) ...[
          const SizedBox(height: 8),
          Text(name, style: theme.textTheme.bodySmall),
        ],
        if (_fileError case final error?) ...[
          const SizedBox(height: 12),
          FormError(error),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _reference,
          enabled: !_busy,
          decoration: const InputDecoration(
            labelText: 'Referencia (opcional)',
            hintText: 'Guía 001-2345',
          ),
          inputFormatters: [LengthLimitingTextInputFormatter(_maxReference)],
          textCapitalization: TextCapitalization.sentences,
        ),
        if (preview != null) ...[
          const SizedBox(height: 20),
          if (preview.lines.isNotEmpty)
            Text(
              '${productsLabel(preview.lines.length)} · '
              '${unitsLabel(preview.units)}',
              style: theme.textTheme.titleMedium,
            ),
          if (problems.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final problem in problems)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: FormError(problem.text),
              ),
            const SizedBox(height: 4),
            Text(
              'Corrige el archivo y vuelve a elegirlo',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          for (final line in preview.lines)
            _ReceiptLineTile(line, rows: _rowsOf[line.sku] ?? const []),
        ],
        const SizedBox(height: 24),
        if (_error case final error?) ...[
          FormError(error),
          const SizedBox(height: 16),
        ],
        FormActions(
          submitLabel: 'Cargar entrada',
          onSubmit: _canLoad ? _load : null,
          busy: _busy,
        ),
      ],
    );
  }
}

/// Un producto de la vista previa: su nombre y código, cuánto llega y cómo
/// queda el stock.
class _ReceiptLineTile extends StatelessWidget {
  const _ReceiptLineTile(this.line, {required this.rows});

  final ReceiptPreviewLine line;

  /// Las filas del Excel de este código: si son varias (se sumaron), se
  /// dicen junto al código.
  final List<int> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: theme.textTheme.bodyMedium),
                Text(
                  rows.length > 1
                      ? '${line.sku} · ${rowsLabel(rows)}'
                      : line.sku,
                  style: muted,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${line.quantity}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text('${line.currentStock} → ${line.newStock}', style: muted),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Fila 7", "Filas 3 y 8", "Filas 3, 7 y 9".
String rowsLabel(List<int> rows) => switch (rows) {
  [final row] => 'Fila $row',
  [...final rest, final last] => 'Filas ${rest.join(', ')} y $last',
  [] => '',
};

/// "1 producto", "42 productos".
String productsLabel(int count) => '$count producto${count == 1 ? '' : 's'}';

/// "1 unidad", "380 unidades".
String unitsLabel(int count) => '$count unidad${count == 1 ? '' : 'es'}';
