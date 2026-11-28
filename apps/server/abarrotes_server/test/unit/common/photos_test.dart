import 'dart:typed_data';

import 'package:abarrotes_server/src/common/http_json.dart';
import 'package:abarrotes_server/src/common/photos.dart';
import 'package:test/test.dart';

/// Lo que no es una foto siempre es 400, nunca un error del servidor.
void main() {
  Matcher badRequest(String message) => throwsA(
    isA<ApiException>()
        .having((e) => e.statusCode, 'statusCode', 400)
        .having((e) => e.message, 'message', message),
  );

  test('un archivo de pocos bytes es 400, no un error', () {
    for (final bytes in [
      <int>[1, 2, 3, 4],
      <int>[0x38, 0x42, 0x50, 0x53], // empieza como un PSD
      <int>[],
    ]) {
      expect(
        () => Photos.processPhoto(Uint8List.fromList(bytes), maxSide: 100),
        badRequest('La foto tiene que ser una imagen JPEG, PNG o WebP'),
        reason: '$bytes',
      );
    }
  });
}
