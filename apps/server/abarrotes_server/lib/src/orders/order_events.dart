import 'package:serverpod/serverpod.dart';

/// Una línea de un pedido, con lo que las recompensas necesitan para
/// calcular sus puntos: de qué producto y categoría es, cuánto se llevó, lo
/// que se cobró por ella y si es un regalo (los regalos no dan puntos).
typedef PointsLine = ({
  UuidValue productId,
  UuidValue categoryId,
  int quantity,
  int lineTotalCents,
  bool isGift,
});
