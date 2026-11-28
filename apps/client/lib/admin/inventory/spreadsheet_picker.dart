import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Un archivo elegido: su nombre (con la extensión) y sus bytes.
typedef PickedSpreadsheet = ({String name, List<int> bytes});

/// Elige el Excel de una entrada de mercadería, de los archivos del
/// teléfono o de la computadora. Las pantallas lo usan por
/// [spreadsheetPickerProvider]; los tests lo reemplazan.
abstract interface class SpreadsheetPicker {
  /// El archivo elegido, o null si la persona canceló.
  Future<PickedSpreadsheet?> pick();
}

/// [SpreadsheetPicker] con el paquete `file_picker`: solo deja elegir
/// `.xlsx`.
class FilePickerSpreadsheetPicker implements SpreadsheetPicker {
  const FilePickerSpreadsheetPicker();

  @override
  Future<PickedSpreadsheet?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
    );
    if (file == null) return null;
    return (name: file.name, bytes: await file.readAsBytes());
  }
}

final spreadsheetPickerProvider = Provider<SpreadsheetPicker>(
  (ref) => const FilePickerSpreadsheetPicker(),
);
