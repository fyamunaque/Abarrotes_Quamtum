# Servidor Serverpod — Abarrotes

El servidor de la tienda, en Dart con [Serverpod 4](https://docs.serverpod.dev). Atiende a la app
Flutter de `apps/client` con rutas REST, verifica las cuentas de Firebase y guarda todo en la base
`abarrotes_server` de PostgreSQL. Usa una base propia: Serverpod borra las tablas que no reconoce.

## Estructura

```
apps/server/
  pubspec.yaml            -> workspace de Dart (server + client)
  abarrotes_server/       -> el servidor
    bin/main.dart
    config/               -> development / test / staging / production (+ passwords.yaml, no versionado)
    lib/server.dart       -> arma el pod
    lib/src/<dominio>/    -> modelos (.spy.yaml) y código de cada dominio
    lib/src/generated/    -> lo escribe `serverpod generate`: no se edita a mano
    migrations/           -> migraciones generadas, se versionan
    test/
  abarrotes_client/       -> cliente Dart generado (lo exige el generador; Android y web no lo usan)
```

Un dominio por carpeta (`users`, `categories`, `products`, `inventory`, `supplies`, `orders`,
`promotions`, `promo_codes`, `vip`): ningún dominio importa la lógica de otro. `auth`, `common` y `push` son
infraestructura compartida; lo que un dominio necesita de otro llega por constructor como interfaz
(p. ej. `PromotionPricing`, ver [Clientes VIP](#clientes-vip-y-audiencias-de-las-promociones), o
`CodeBenefits`, con la que `promo_codes` le dice a `promotions` qué códigos activó cada cliente).

## Requisitos

- **Dart SDK ≥ 3.12** (probado con 3.13.5). En Windows: descomprimir el zip oficial de
  [dart.dev](https://dart.dev/get-dart/archive) en `%LOCALAPPDATA%\dart-sdk` y agregar al `Path`
  del usuario `%LOCALAPPDATA%\dart-sdk\bin` y `%LOCALAPPDATA%\Pub\Cache\bin`.
- **CLI de Serverpod**, misma versión que el paquete:

  ```powershell
  dart pub global activate serverpod_cli 4.0.3
  ```

  La CLI exige Flutter salvo en CI. Este proyecto es solo de servidor y no lo necesita: antes de
  usar `serverpod` en una terminal, marca la sesión como CI.

  ```powershell
  $env:CI = 'true'
  ```

- **PostgreSQL** local (aquí se usa la 18), con un usuario `abarrotes` con permiso `CREATEDB`:
  los tests crean y borran bases temporales. También necesita `pg_signal_backend`:
  al borrar una base temporal, PostgreSQL a veces tiene que cortar un proceso de autovacuum que
  trabaja en ella. Sin ese permiso, algún grupo falla de vez en cuando en su `tearDownAll` y deja
  una base `sp_test_*`. Se otorga una vez, como superusuario:

  ```powershell
  & "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -U postgres -c "GRANT pg_signal_backend TO abarrotes"
  ```

## Primera vez

1. Crear el usuario y la base, como superusuario `postgres` (elige tu propia clave). Si el
   usuario `abarrotes` ya existe, basta con el segundo comando:

   ```powershell
   & "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -U postgres -c "CREATE ROLE abarrotes LOGIN CREATEDB PASSWORD 'tu-clave'"
   ```

   ```powershell
   & "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -U postgres -c "CREATE DATABASE abarrotes_server OWNER abarrotes"
   ```

2. Crear `abarrotes_server/config/passwords.yaml` (está en `.gitignore`):

   ```yaml
   shared:
     # Proyecto de Firebase cuyos ID tokens acepta el servidor (no es secreto).
     firebaseProjectId: '<project id de Firebase>'
   development:
     database: '<contraseña del usuario abarrotes>'
     serviceSecret: '<cadena aleatoria larga>'
   test:
     database: '<contraseña del usuario abarrotes>'
   ```

   En CI o en un servidor, las mismas claves llegan por variables de entorno:
   `SERVERPOD_PASSWORD_database`, `SERVERPOD_PASSWORD_serviceSecret`, etc. El project id
   también puede venir de `FIREBASE_PROJECT_ID`. Sin él, el servidor no arranca.

3. Dependencias y migraciones, desde `apps/server/abarrotes_server`:

   ```powershell
   dart pub get
   dart run bin/main.dart --role maintenance --apply-migrations
   ```

4. Opcional, para probar la app: datos de ejemplo. Solo corre en `development`.
   - **El catálogo:** 9 categorías y 25 productos. Uno tiene una promoción vigente por 30 días y
     otro está agotado. Completa lo que falta: agrega las categorías y los productos (por SKU)
     que no están, y nunca toca uno que ya existe, aunque se haya editado o dado de baja.
   - **Las fotos:** cada producto de ejemplo sin foto recibe la suya, de
     `assets/seed/products/<SKU>.jpg`. Son de Pexels, con su origen y licencia en `CREDITS.md`
     de esa carpeta. Nunca reemplaza una foto que alguien ya puso.
   - **Pedidos:** 40 pedidos de 1 a 3 productos, repartidos en los últimos 30 días, para que el
     panel tenga ventas, top 5 y pedidos por estado. Los dos más recientes esperan confirmación,
     dos están confirmados y dos en camino; los demás, entregados o cancelados.
     - Son de un cliente de ejemplo (`seed-cliente-demo`), que no es una cuenta de Firebase:
       no se puede ingresar con él.
     - No tocan el stock: son historia de ejemplo.
     - No hace nada si el cliente de ejemplo ya tiene pedidos. Los de otras cuentas no cuentan.
   - **Alertas:** el yogurt vence en 3 días y la leche en 10 (si no tenían fecha). El mínimo de
     la lejía sube a 20, así queda en stock bajo junto con el azúcar agotado.
   - **Direcciones:** el cliente de ejemplo tiene "Casa" (Av. Arequipa 1234, Lince; la principal) y
     "Trabajo" (Av. Javier Prado Este 2465, San Borja), con su ubicación, si todavía no tiene
     direcciones. La tienda recibe una ubicación de ejemplo (-12.0870, -77.0390) y una tarifa de
     delivery de ejemplo (S/ 3.00 + S/ 1.00 por km, 130 %, zona de 7 km, gratis desde S/ 100), lo
     que no tenga: nunca pisa una ubicación ni una tarifa ya puestas.
   - **Recompensas:** encendidas (vencen a los 12 meses sin actividad; los VIP ganan ×1,5), con
     tres reglas (10 puntos por cada S/ 100, 50 por el primer pedido y 100 a cada uno por un
     referido) y tres premios: S/ 10 menos por 100 puntos, el aceite de 1 L gratis por 150 y un
     mandil por 300, con 20 en stock. Nunca toca la configuración, una regla o un premio que ya
     existe (por nombre).

   ```powershell
   dart run bin/seed_dev.dart
   ```

   **Antes de una demo**, con `--reiniciar` los pedidos de ejemplo se vuelven a generar con
   fechas hasta hoy (borra solo los del cliente de ejemplo, con sus items) y los vencimientos del
   yogurt y la leche se fechan desde hoy. Si no, a los días el gráfico termina vacío, "ventas de
   hoy" queda en 0 y los vencimientos pasan. No toca los pedidos de otras cuentas, el resto de
   los productos ni el stock.

   ```powershell
   dart run bin/seed_dev.dart --reiniciar
   ```

## Día a día (desde `apps/server/abarrotes_server`)

| Qué | Comando |
|---|---|
| Levantar el servidor (API 8088, Insights 8081, web 8082) | `dart run bin/main.dart` |
| Regenerar código tras editar un `.spy.yaml` | `serverpod generate` |
| Crear la migración de ese cambio (se commitea) | `serverpod create-migration` |
| Aplicar migraciones pendientes | `dart run bin/main.dart --role maintenance --apply-migrations` |
| Análisis estático | `dart analyze` |
| Tests (unitarios + integración con PostgreSQL) | `dart test` |

## Autenticación con Firebase

Las cuentas viven en **Firebase Auth**: el servidor no guarda contraseñas. Cada petición
protegida trae el ID token de Firebase en `Authorization: Bearer <token>`, y el servidor:

- Verifica la firma RS256 con las llaves públicas de Google
  (`securetoken@system.gserviceaccount.com`). Las cachea según su `Cache-Control` y las vuelve a
  descargar si Google las rota.
- Exige `iss = https://securetoken.google.com/<project id>`, `aud = <project id>`, el token
  vigente y un `sub` (el uid) no vacío.
- Busca al usuario por `firebaseUid` en `users`, con sus datos de la tienda. Los permisos del
  personal no están ahí: salen de `staff_members` y su rol, por el correo (ver
  [Roles y permisos del personal](#roles-y-permisos-del-personal)).

Código en `lib/src/auth/`: `GooglePublicKeys` (llaves), `FirebaseTokenVerifier`,
`firebaseAuthMiddleware` (rutas REST) y `firebaseAuthenticationHandler`. Este último autentica
también la sesión de Serverpod con el uid, para los endpoints que se agreguen después.

No hay registro ni login propios: los hace Firebase. El "registro" en la tienda es la primera
llamada a `GET /users/me`, que crea la cuenta. Nada de lo que mande el cliente da permisos.

### Proteger una ruta por permiso

Cada dominio recibe un `Guards` (`auth/guards.dart`) y envuelve sus rutas:

- `guards.require(Permission.x, ruta)` (`RequirePermission`): 401 sin token o inválido, 503
  sin llaves de Google, 403 si la cuenta no existe o no tiene el permiso. Todo antes de que la
  ruta lea el body. Si deja pasar, la ruta tiene `request.currentUser`, `request.staffAccess`
  (el rol y los permisos) y `request.firebaseIdentity`.
- `guards.signedIn(ruta)` (`RequireAccount`): cualquier cuenta (p. ej. hacer un pedido).
- `guards.optionalAccess(session, request)`: para rutas públicas que muestran más al personal
  (p. ej. productos inactivos con `products.view`). Sin token o con uno inválido, nada.

Los guards dependen de la interfaz `AuthorizationService` (`auth/authorization.dart`), no de
dónde se guardan los permisos.

## CORS (la app web)

La app Flutter web corre en otro origen (p. ej. `http://localhost:5006`) y llama a las rutas
REST del 8082, así que el navegador primero manda un preflight `OPTIONS`. `corsMiddleware`
(`lib/src/common/cors.dart`) se registra en `/` y envuelve a los middlewares de cada dominio:
el preflight no trae token, y el de Firebase en `/users` lo rechazaría.

- Con un origen permitido, responde el preflight con 204 (métodos `GET, POST, PUT, PATCH, DELETE`)
  y agrega
  `Access-Control-Allow-Origin` a todas las respuestas, también a los errores (la app tiene que
  poder leer un 401).
- A un origen no permitido no le agrega nada: el navegador bloquea la respuesta. Sin `Origin`
  (curl, la app en Android) todo sigue igual.
- Orígenes permitidos: en `development`, cualquier `http://localhost:<puerto>`. En staging y
  producción, solo los de la variable `ALLOWED_ORIGINS`, separados por comas:

  ```powershell
  $env:ALLOWED_ORIGINS = 'https://tienda.pe,https://admin.tienda.pe'
  ```

## Cómo se arma un dominio

Cada dominio expone una lista de rutas `(path, ruta)` y su servicio (ver `lib/src/categories/`):

```dart
List<RouteEntry> categoriesRoutes(CategoriesService categories, Guards guards) => [
  ('/categories', ApiRoute(Method.get, (session, request) async => ...)),            // pública
  ('/categories', guards.require(Permission.categoriesManage, ApiRoute(Method.post, ...))),
];
```

- `ApiRoute` es una ruta de un solo método. Un `ApiException` que lance se convierte en
  `{statusCode, message, error}`.
- `addRoutes` registra la lista en `server.dart`. Serverpod admite **una sola ruta por path**, así
  que las que comparten path se juntan en una que despacha según el método (`mergeByPath`).
  Cada path responde además `OPTIONS`: sin eso, el router contesta 405 al preflight de CORS
  antes de correr cualquier middleware.
- `InputReader` valida el body o el query. Junta todos los errores en un 400 y rechaza las
  propiedades no permitidas.
- Montos en céntimos en la base y como texto en el JSON (`formatMoney`: 450 → `"4.5"`). Los días
  de la tienda (`AAAA-MM-DD`) se manejan en hora de Lima (`common/store_time.dart`).
- Tests de integración: `serveRoutes` (en `test/support/`) monta las rutas igual que Serverpod,
  con la sesión del test, y `TestClient` firma tokens de prueba por uid.

## Endpoints (servidor web, puerto 8082)

El JSON es el que lee la app Flutter (los `fromJson` de `apps/client/lib`): precios como texto
(`"4.5"`), listados `{data, meta}` con `?page=` y `?limit=` (1 a 100, por defecto 20) y fechas de
promoción como días de Lima. Lo único distinto: los enums van como en los modelos de Serverpod
(`customer`, `active`…).

| Método y ruta | Quién | Qué hace |
|---|---|---|
| `GET /users/me` | cualquiera con token | Devuelve el usuario del token; la primera vez lo crea con el email y el nombre de Firebase. Incluye `isVip` (si puede usar las promociones VIP), `staffRole {id, name}` y `permissions` (sus permisos efectivos, leídos ahora: vacíos si no es del personal o no verificó el correo) y un `role` derivado para la app: `admin` con `staff.manage`, `staff` con algún otro permiso, `customer` sin ninguno. Guarda si el correo está verificado. También `phone`, `dni`, `termsVersion`, `termsAcceptedAt` y `profileComplete` (tiene el celular y aceptó los términos vigentes: lo que pide un pedido además del correo confirmado). |
| `PATCH /users/me` | cualquiera con token | `{phone?, dni?, acceptTerms?}`: los datos de la cuenta propia que pide un pedido. `phone`: celular de 9 dígitos que empieza con 9 (admite espacios, guiones y `+51`; se guarda normalizado). `dni`: 8 dígitos, opcional y único (otra cuenta con ese DNI: 409); `null` lo borra. `acceptTerms`: la versión vigente de los términos y la política de privacidad (`currentTermsVersion` en `common/customer_requirements.dart`; otra: 400); guarda cuándo. Lo que no viene queda igual. Responde la cuenta como `GET /users/me`. |
| `PUT /users/me/devices` | cualquiera con token | `{token, platform?}` (`platform`: `android` o `web`): registra el token de FCM de un dispositivo para los avisos push. Repetirlo no lo duplica; si el token era de otra cuenta, pasa a esta. 204. |
| `DELETE /users/me/devices?token=…` | cualquiera con token | Lo quita (al cerrar sesión). Solo los tokens propios. 204. |
| `GET /users/me/addresses` | cualquiera con cuenta | Sus direcciones guardadas, la principal primero y después las más nuevas: `{id, kind, name, line, details, reference, latitude, longitude, isDefault}` (`kind`: `home`, `work` u `other`). La primera vez sin ninguna, la dirección del perfil (`User.address`) pasa a ser "Casa" y el perfil queda sin ella. |
| `POST /users/me/addresses` | cualquiera con cuenta | `{kind, name?, line, details?, reference?, latitude?, longitude?}`: `name` solo en `other` y obligatorio ahí (hasta 30); `line` hasta 120, `details` hasta 60, `reference` hasta 120; la ubicación, las dos juntas y en rango. La primera queda como principal. Hasta 10: la 11.ª es 409. Responde 201 con la dirección. |
| `PATCH /users/me/addresses/:id` | cualquiera con cuenta | Los mismos campos (lo que no viene queda igual; un opcional en null se borra) y `isDefault: true` para marcarla como principal (la anterior deja de serlo). 404 si no es suya. |
| `DELETE /users/me/addresses/:id` | cualquiera con cuenta | 204. Si era la principal, la marca pasa a la más nueva. 404 si no es suya. |
| `GET /customers` | `customers.view` | El listado de clientes del panel: las cuentas de la tienda, paginadas, por nombre, con `{id, name, email, phone, address, emailVerified, createdAt}`. Filtro: `search` (en el nombre o el correo). |
| `GET /store` | público | Los datos de la tienda que ve el cliente (p. ej. al elegir recojo): `{name, address, reference, phone, openingHours, pickupInstructions, latitude, longitude, deliveryBase, deliveryPerKm, deliveryRoadFactorPercent, deliveryZoneKm, freeDeliveryFrom, notice, updatedAt}` (los montos en texto, la zona en km; `notice` es el aviso de arriba de la tienda, `{text, target}` o null). Mientras nadie los cargó, el nombre de la tienda y lo demás vacío (`updatedAt` en null). |
| `PATCH /store` | `store.manage` | Campos parciales; `null` borra los opcionales. Nombre (hasta 100) y dirección (hasta 255) no pueden quedar vacíos: la primera vez, la dirección es obligatoria. Hay un solo registro (tabla `store_settings`, con un índice único que no deja crear otro). Con `latitude` y `longitude` (juntas y en rango; `null` las quita), la ubicación de la tienda: el origen de "Ver en Maps" en el panel. La tarifa del delivery, para el estimado del carrito y la sugerencia del trabajador: `deliveryBase` (de 0 a 100) y `deliveryPerKm` (de 0 a 50), en soles; `deliveryRoadFactorPercent` (el ajuste por calles, de 100 a 300; 130 por defecto: 1 km en línea recta cuenta como 1.3); `deliveryZoneKm` (la zona habitual, de 0.5 a 50 km; `null` la quita) y `freeDeliveryFrom` (desde ese monto el estimado es gratis; `null` lo quita). El aviso de arriba, `notice`: `{text (1–120), target?}`, con el destino como en los banners (`{type, id?, search?}`); `null` lo quita. |
| `GET /categories`, `GET /categories/:id` | público | Categorías por nombre: `{id, name, description, imageUrl}`. |
| `GET /categories/summary` | `categories.manage` | Para el panel: las categorías como `GET /categories`, cada una con `productCount` (todos sus productos, también los inactivos: los que impiden borrarla). Una sola consulta para los conteos. |
| `POST /categories`, `PATCH /categories/:id` | `categories.manage` | `{name, description, imageUrl}`. El nombre no se repite, sin distinguir mayúsculas (409). La descripción tiene hasta 80 caracteres; vacía o `null` en un PATCH la borra. `imageUrl`, como en los productos: una URL http(s) externa de hasta 2000 caracteres, o en un PATCH la foto subida que ya tiene (para reenviarla); `null` quita la foto, y una foto subida que se reemplaza o se quita se borra. Una ruta de foto subida al crear, u otra que no es la suya, es 400: las fotos se suben con `PUT /categories/:id/image`. |
| `PUT /categories/:id/image` | `categories.manage` | La foto tal cual (JPEG, PNG o WebP, hasta 8 MB): se guarda en JPEG de hasta 1200 px por lado y reemplaza a la anterior, que se borra. Devuelve la categoría. |
| `DELETE /categories/:id/image` | `categories.manage` | Le quita la foto (la tienda vuelve a mostrar su color con la inicial) y la borra si era una subida. Sin foto, no cambia nada. Devuelve la categoría. |
| `GET /images/categories/:categoryId/:file` | público | La foto subida, con caché para siempre (cada una tiene un nombre nuevo); 404 si no existe. |
| `DELETE /categories/:id` | `categories.manage` | 204 (y borra su foto, si era una subida), o 409 si todavía tiene productos (aunque estén inactivos). |
| `GET /products` | público | Paginado, por nombre. Filtros: `categoryId`, `search` (nombre o SKU), `onSale=true` (con una promoción vigente que quien pregunta puede usar) e `includeInactive=true` (solo surte efecto con `products.view`). Cada producto trae `unitPrice` (con el precio especial y los porcentajes que puede usar quien mira), `promotions` (las vigentes que puede usar, cada una con `type`, `label` y sus campos, para las insignias "2x1" o "+ regalo") y `promotion` (el precio especial más bajo, o null: lo leen las apps de antes). |
| `GET /products/:id` | público | Un inactivo es 404, salvo con `products.view`. |
| `GET /products/frequent` | cuenta | Frecuentes (la pestaña de la portada): `{items}` con hasta 20 productos de los pedidos no cancelados del cliente de los últimos 180 días, sin regalos ni dados de baja. Primero el que está en más pedidos; si empatan, el pedido más reciente. Con el precio de ese cliente, como `/products`. |
| `GET /products/suggested` | público | Sugeridos: `{items}` con hasta 20 de los más vendidos en unidades de los últimos 30 días (pedidos no cancelados), sin regalos, dados de baja ni agotados; a igual cantidad, por nombre. Con cuenta, sin los que ya salen en sus Frecuentes y con su precio. Si así no queda ninguno (una tienda sin ventas recientes), lo más nuevo con stock. Lo más vendido se recalcula cada 5 minutos (`ProductsService.suggestedTtl`); el stock y los Frecuentes se miran en cada pedido. |
| `POST /products` | `products.manage` | `{name, sku, price, categoryId, description?, imageUrl?, active?, currentStock?, minStock?, expirationDate?}`. SKU repetido 409, categoría inexistente 400. `currentStock` es solo el stock inicial. `imageUrl` es una URL `http(s)` externa; la foto propia se sube después. |
| `PATCH /products/:id` | `products.manage` | Campos parciales; `null` borra `description`, `imageUrl` y `expirationDate`. El stock no se edita aquí. `imageUrl` acepta una URL externa o la foto subida que el producto ya tiene (así el formulario lo reenvía sin cambios); otra ruta `/images/...` es 400. Si deja de usar una foto subida, se borra. |
| `DELETE /products/:id` | `products.manage` | Baja lógica (`active: false`); devuelve el producto. |
| `PUT /products/:id/image` | `products.manage` | El body es la foto tal cual (JPEG, PNG o WebP, hasta 8 MB; si pesa más, 413). La guarda procesada (ver "Fotos de los productos"), pone su ruta en `imageUrl`, borra la foto subida que tenía y devuelve el producto. Algo que no es una imagen, o de más de 40 megapíxeles, es 400. |
| `GET /images/products/:productId/:file` | público | La foto subida (`image/jpeg`), con `Cache-Control: public, max-age=31536000, immutable`: cada foto nueva tiene otro nombre. 404 si no existe. |
| `GET /promotions`, `GET /promotions/:id` | `promotions.manage` | Paginado, el inicio más reciente primero, cada una con `type`, `label` (cómo se nombra: "Precio especial S/ 19.90", "20 % menos", "2x1", "2.ª al 50 %", "Regalo: Sal 1 kg"), los campos de su tipo y `recipients: [{id, email}]` (los VIP elegidos, por correo; vacío si no es de clientes elegidos). Filtros: `productId`, `status` (`scheduled`, `active`, `expired`, `disabled`). |
| `POST /promotions` | `promotions.manage` | `{productId, type?, startDate, endDate, active?, audience?, title?, recipientIds?}` y los campos de su `type`: `specialPrice` (por defecto) lleva `promoPrice`; `percentOff`, `percent` (1–90); `buyXPayY` (NxM: 2x1, 3x2…), `buyQuantity` (2–10) y `payQuantity` (menor); `extraUnit` (cada N.ª unidad con un % menos), `buyQuantity` (2–10) y `percent` (1–100); `gift`, `buyQuantity` (cada cuántas, 1–10), `giftProductId` (otro producto, activo) y `giftQuantity` (1–10). Un campo de otro tipo es 400. Si se cruza con otras del producto, 409 con `overlaps` (ver las reglas abajo); `confirmOverlap: true` la crea igual. Días `AAAA-MM-DD` ambos incluidos. `audience`: `everyone` (por defecto), `vip`, `code` (la de un código: lleva `promoCodeId`, que existe; en otra audiencia, 400) o `selected` (solo los VIP de `recipientIds`, los ids de `/vip-customers`: de 1 a 100, cada uno un VIP activo; en otra audiencia, 400); `title`: hasta 100 caracteres. |
| `PATCH /promotions/:id` | `promotions.manage` | Cambia los campos de su tipo, fechas, `active`, `audience`, `title` (`null` lo borra) o `recipientIds` (los reemplaza; sin el campo quedan los mismos, y si pasa a otra audiencia, ninguno); el producto y el tipo no cambian. |
| `GET /promotions/active` | público (token opcional) | Paginado: las vigentes que quien pregunta puede usar (con `types=all`, de todos los tipos; sin él, solo los precios especiales, porque las apps de antes leen `promoPrice` en cada una; las de un código nunca), de productos activos, por producto y la más barata primero. Cada una con `title`, `audience`, `promoPrice`, fechas y `product {id, name, price, imageUrl, categoryId}`. Sin token, o sin ser VIP, solo salen las de `everyone`; las de `selected`, solo a sus elegidos. |
| `DELETE /promotions/:id` | `promotions.manage` | 204. La última promoción encendida de un código encendido no se borra, ni se apaga ni pasa a otra audiencia con `PATCH` (409: primero se apaga el código). |
| `GET /promo-codes`, `GET /promo-codes/:id` | `promotions.manage` | Paginado, los creados más recientemente primero. Cada uno con `code`, `active`, `status` (`active`, `scheduled`, `expired` o `paused`), `startDate`/`endDate` (días de la tienda), `benefitDays`, `maxRedemptions`, `usesPerCustomer`, `minPurchase` (texto o null), `newCustomersOnly`, `eligibility` (`everyone`, `vip` o `listed`), `allowedEmails`, `promotions` (como las de `/promotions`), `redemptions` (cuántos lo activaron) y `orders` (en cuántos pedidos no cancelados se usó). Filtros: `status` y `search` (en el texto). |
| `POST /promo-codes` | `promotions.manage` | `{code, startDate, endDate, active?, benefitDays?, maxRedemptions?, usesPerCustomer?, minPurchase?, newCustomersOnly?, eligibility?, allowedEmails?}`. `code` se guarda sin espacios en los extremos y en mayúsculas: de 3 a 20 letras, números o guiones, único (409 "Ya existe el código VERANO-10"). Los límites, desde 1 (null: sin límite). `listed` pide al menos un correo (válidos, se normalizan); en otra condición, `allowedEmails` es 400. Se crea apagado: encenderlo pide al menos una promoción encendida. Si dos personas guardan el mismo texto a la vez, la segunda recibe el mismo 409. |
| `PATCH /promo-codes/:id` | `promotions.manage` | Cambia cualquiera de esos campos (un límite en `null` lo quita). Si alguien ya lo activó, el texto no cambia (409). Pausarlo corta el beneficio de quienes lo activaron; bajar `maxRedemptions` por debajo de los canjes no les quita nada, solo cierra los nuevos. |
| `DELETE /promo-codes/:id` | `promotions.manage` | 204, con sus promociones. Si alguien ya lo activó, 409: se apaga en vez de borrarlo (la fila del código se bloquea antes de contar sus canjes, como al activarlo). Las promociones de un código se crean con `POST /promotions` y `audience: code` con `promoCodeId`. |
| `POST /promo-codes/redeem` | cuenta, con el correo confirmado (si no, 403) | `{code}`, escrito como sea. Uno que no existe, apagado o fuera de fechas da siempre 404 "El código no existe o ya no está vigente". 409 "Se acabaron los canjes de este código" (la fila del código se bloquea al activarlo) o "Ya activaste este código"; 403 con la condición que no cumple ("Este código es solo para clientes nuevos": sin pedidos no cancelados; "... solo para clientes VIP"; "... no está disponible para tu cuenta"). Responde `{code, expiresAt, usesLeft, minPurchase, promotions: [{label, product: {id, name}}]}`: el beneficio dura `benefitDays` desde que se activa, nunca más allá del fin del código. |
| `GET /promo-codes/mine` | cuenta | Los códigos activados que todavía sirven (encendidos, sin vencer y con usos), los que vencen antes primero, como los responde `redeem`. |
| `GET /banners` | `promotions.manage` | Los banners de la portada, `carousel` primero y cada lugar en su orden: `{data: [{id, name, placement, desktopImage, phoneImage, target: {type, id, search}, startDate, endDate, active, position, status, targetMissing}]}`. `status` sale del interruptor y de los días (`scheduled`, `active`, `expired`, `disabled`); `targetMissing`, si su categoría o producto ya no existe (entonces no sale en la tienda). |
| `POST /banners` | `promotions.manage` | `{name (1–60), placement (carousel o middle), target, startDate?, endDate?, desktopImage?, phoneImage?}`: nace apagado y al final de su lugar (201). `desktopImage` y `phoneImage` son URL `http(s)` externas de hasta 2000 caracteres: la imagen la sirve otro sitio (las subidas van por `PUT …/image/:variant`). `target` es `{type, id?, search?}`: `category` y `product` piden `id` (400 "Ese destino ya no existe" si no existe), `search` un texto de 1 a 100, y `promotions` y `catalog` ni uno ni otro. Los días son de la tienda, ambos incluidos; "hasta" antes de "desde" es 400. |
| `PATCH /banners/:id` | `promotions.manage` | Campos parciales; `null` borra una fecha. Cambiar `placement` lo deja último en el nuevo lugar. `desktopImage` y `phoneImage`, como al crear, reemplazan a la imagen que tenía (si era una subida, se borra); `null` es 400: quitar una imagen es `DELETE …/image/:variant`. `active: true` sin imagen de escritorio es 400 "Sube la imagen de escritorio" (vale la URL que llega en el mismo body). |
| `DELETE /banners/:id` | `promotions.manage` | 204, con sus imágenes. |
| `POST /banners/reorder` | `promotions.manage` | `{placement, ids}`: los banners de ese lugar en su orden nuevo, cada uno una vez (si no, 400 y nada cambia). Bloquea las filas de ese lugar. Responde `{data}` de ese lugar. |
| `PUT /banners/:id/image/:variant` | `promotions.manage` | La imagen `desktop` (marco 4:1, recomendada de 1920 × 480) o `phone` (4:3, 1080 × 810), tal cual (JPEG, PNG o WebP; lo demás es 400). Se guarda procesada como las fotos de productos, de hasta 1920 o 1080 px por su lado más largo, y reemplaza a la anterior (que se borra). No lo prende. Variante desconocida: 400 "variant es desktop o phone". |
| `DELETE /banners/:id/image/:variant` | `promotions.manage` | Le quita esa imagen y la borra. Sin la de escritorio, queda apagado. |
| `GET /banners/active` | público | Los que la tienda muestra hoy: prendidos, dentro de sus días, con imagen de escritorio y con un destino que existe (una categoría que no se borró o un producto activo: `CatalogLinkTargets`), el carrusel primero y cada lugar en su orden: `{data: [{id, name, placement, desktopImage, phoneImage, target}]}`. |
| `GET /images/banners/:bannerId/:file` | público | La imagen subida (JPEG), con caché para siempre: cada subida tiene un nombre nuevo. |
| `GET /vip-customers` | `vip.view` | Paginado, por correo. Cada uno con `email`, `active`, `createdAt`, `addedBy {id, name, email}` y `hasAccount` (si ese correo ya tiene cuenta). Filtros: `search` (en el correo) e `includeInactive=true` (también los dados de baja). |
| `POST /vip-customers` | `vip.manage` | `{emails: [...]}` (de 1 a 500). Normaliza (minúsculas, sin espacios), valida el formato e ignora los repetidos. Responde 200 con `{added, duplicates, invalid}`. Un correo dado de baja que vuelve se reactiva y cuenta en `added`. |
| `DELETE /vip-customers/:id` | `vip.manage` | Baja lógica (`active: false`): queda quién lo agregó y cuándo. Devuelve el VIP. |
| `GET /rewards/me` | cuenta | Las recompensas del cliente: `{enabled, pointsName, balance, expiresAt, referralCode, canSetReferrer, vipMultiplier}`. Crea su cuenta de puntos la primera vez (con su código para invitar), aplica el vencimiento y, si ya tiene celular y DNI, le da el hito de cuenta completa. |
| `GET /rewards/me/entries` | cuenta | Su historial paginado (`{data, meta}`), el más nuevo primero: `{id, points, kind, reason, orderNumber, createdAt}`. |
| `POST /rewards/me/referrer` | cuenta | `{code}`: quién lo invitó. Una sola vez, antes de su primer pedido; 400 con un código que no existe, el propio o un referido mutuo; 409 si ya tiene o si ya pidió. |
| `GET /rewards/catalog` | cuenta | Los premios que se pueden canjear hoy (encendidos y en fechas), el más barato primero: `{id, name, description, imageUrl, type, pointsCost, missingPoints, soldOut, vipOnly, available}`. `available`: le alcanza, quedan, no llegó a su límite y, si es solo VIP, lo es. Con el módulo apagado, `[]`. |
| `POST /rewards/catalog/:id/redeem` | cuenta | Canjea con el correo confirmado (si no, 403): 201 con el vale. Bloquea la cuenta y después el premio. 409 con el módulo apagado, agotado, al límite por cliente (cuentan sus vales vivos: disponibles o usados; los vencidos y los anulados no) o sin puntos ("No te alcanzan los puntos: te faltan 70"); 403 si es solo VIP; 400 fuera de fechas; 404 si no existe. |
| `GET /rewards/me/vouchers` | cuenta | Sus vales (`?status=` para uno), los disponibles primero, el que vence antes arriba: `{id, code, name, type, amount, percent, maxDiscount, minPurchase, productId, quantity, pointsSpent, status, createdAt, expiresAt, usedAt}`. Los que vencieron sin usarse se marcan `expired` al leerlos. |
| `GET /rewards/settings` | `rewards.view` | `{enabled, inactivityMonths, vipMultiplierPercent, pointsName}`. Sin guardar, la de por defecto: apagada y 12 meses. |
| `PATCH /rewards/settings` | `rewards.manage` | Lo que no viene queda igual. `inactivityMonths` de 1 a 60, o `null` (nunca vence); `vipMultiplierPercent` de 100 a 500; `pointsName` hasta 30 caracteres. Queda en la bitácora. |
| `GET /rewards/rules` | `rewards.view` | Las reglas, las más nuevas primero, con `used` (ya dieron puntos). Fechas como días de la tienda y montos (`step`, `minPurchase`) en soles. |
| `POST /rewards/rules` | `rewards.manage` | `type` y los campos de su tipo (ver "Recompensas"); un campo de otro tipo es 400. Los montos llegan como número. |
| `PATCH /rewards/rules/:id` | `rewards.manage` | Los campos de su tipo (el tipo no cambia); un campo opcional en `null` se borra. |
| `DELETE /rewards/rules/:id` | `rewards.manage` | 204; 409 si ya dio puntos (se apaga con `active: false`). |
| `GET /rewards/customers` | `rewards.view` | Paginado, por nombre, con `search` (nombre o correo): `{userId, name, email, balance, expiresAt}`. |
| `GET /rewards/customers/:userId` | `rewards.view` | Su cuenta (`balance`, `expiresAt`, `referralCode`), sus últimos 20 movimientos (`entries`) y sus últimos 20 vales (`vouchers`, los disponibles primero). |
| `POST /rewards/customers/:userId/adjustments` | `rewards.manage` | `{points, reason}`: dar o quitar puntos (de −100 000 a 100 000, sin 0) con un motivo de 5 a 200 caracteres. 409 si el saldo quedaría negativo. Queda en la bitácora. Responde como el GET del cliente. |
| `GET /rewards/summary` | `rewards.view` | Lo del mes de la tienda: `{earned, redeemed, expired, adjusted, refunded}` (`adjusted` es el neto; `refunded`, lo devuelto por vales anulados o vencidos en un pedido cancelado), los vales disponibles hoy (`availableVouchers`) y los 5 premios más canjeados de siempre, sin los anulados (`topItems: [{id, name, redeemed}]`). |
| `GET /rewards/items` | `rewards.view` | El catálogo, los más nuevos primero, con `redeemed` (vales dados, sin los anulados). Fechas como días de la tienda y montos (`amount`, `maxDiscount`, `minPurchase`) en soles. |
| `POST /rewards/items` | `rewards.manage` | `type` y los campos de su tipo (ver "Recompensas"); un campo de otro tipo es 400. `imageUrl`, como en las categorías: una URL http(s) (la foto se sube después). Queda en la bitácora. |
| `PATCH /rewards/items/:id` | `rewards.manage` | Los campos de su tipo (el tipo no cambia); un campo opcional en `null` se borra. `imageUrl`: una URL http(s), `null` o la foto subida que ya tiene. Los premios no se borran: se apagan con `active: false`. |
| `PUT /rewards/items/:id/image` | `rewards.manage` | La foto, tal cual (JPEG, PNG o WebP): se guarda de hasta 800 px y reemplaza a la que tenía. |
| `DELETE /rewards/items/:id/image` | `rewards.manage` | Le quita la foto (y la borra si era una subida). |
| `GET /images/rewards/:itemId/:file` | pública | La foto subida de un premio, con caché para siempre. |
| `GET /rewards/vouchers/by-code/:code` | `rewards.deliver` | El vale con ese código (sin importar espacios ni mayúsculas): el premio, el estado y el cliente (`customer`). 404 si no existe. |
| `POST /rewards/vouchers/:id/deliver` | `rewards.deliver` | Entrega un premio en tienda: queda `used`, con `deliveredByEmail` y `usedAt`, y en la bitácora. 400 si es un vale de pedido; 409 si ya se usó, se anuló o venció. |
| `POST /rewards/vouchers/:id/cancel` | `rewards.manage` | `{reason}` de 5 a 200 caracteres: lo anula y devuelve sus puntos (`refunded`, con quién lo hizo). Solo un vale disponible (409 si no). Queda en la bitácora. |
| `POST /inventory/movements` | `inventory.adjust` | `{productId, type, quantity, reason?}` con `type` igual a `incoming`, `outgoing` o `adjustment`. Actualiza `currentStock` y registra el movimiento a nombre de quien lo hace, en una sola transacción. Responde el movimiento con el stock nuevo. |
| `POST /inventory/receipts` | `inventory.adjust` | Una entrada de mercadería del proveedor (la que la app lee de un Excel): `{reference?, items: [{sku, quantity}], dryRun}`, de 1 a 500 ítems, cada SKU una vez (400 si se repite), `quantity` entera de 1 a 1000000 (el tope de un movimiento suelto) y `reference` de hasta 80 caracteres. Responde `{items: [{sku, productId, name, quantity, currentStock, newStock}], problems: [{sku, message}]}`; un problema es un SKU sin producto o un producto dado de baja. Con `dryRun: true` es la vista previa: 200 y no cambia nada. Con `dryRun: false`, todo o nada: sin problemas, en una transacción (productos bloqueados por id) registra un movimiento `incoming` por ítem con el motivo "Entrada de mercadería · <reference>" y responde 201; con alguno, 400 con `problems` y sin cambiar nada (la validación se repite al cargar). |
| `GET /inventory/movements` | `inventory.view` | Historial paginado, el más reciente primero, cada uno con el pedido que lo originó (`order: {id, number}`, o null si se registró a mano). Filtros, que se combinan: `productId` (404 si el producto no existe), `origin` (`orders`: la salida de un pedido o su devolución al cancelarlo; `manual`: los que se registran en el panel), `categoryId`, `search` (el nombre o el SKU del producto, sin importar mayúsculas, y si es un número, también el N.º del pedido), `from` y `to` (días de Lima `AAAA-MM-DD`, ambos incluidos; 400 si `from` es posterior). |
| `GET /inventory/alerts/low-stock` | `inventory.view` | `{data}`: productos activos con `currentStock <= minStock`, los más críticos primero, con `shortage` (lo que falta para el mínimo). |
| `GET /inventory/alerts/expiring?days=7` | `inventory.view` | `{days, until, data}`: productos activos con stock que vencen hasta hoy + `days` (1 a 365), incluidos los ya vencidos, con `daysLeft` (negativo = vencido). |
| `POST /orders` | cualquiera con cuenta | La cuenta tiene que tener el correo confirmado (`email_verified` del token), el celular y los términos vigentes aceptados: si falta algo, 403 con lo que falta ("Confirma tu correo para hacer pedidos…" o "Completa tu cuenta para hacer pedidos…"). `{fulfillmentType?, deliveryAddress?, items: [{productId, quantity, unitPrice?}]}` (de 1 a 100 líneas; cantidad de 1 a 999). `fulfillmentType`: `delivery` (por defecto) va a la dirección guardada `addressId` del cliente (sin ella, a su principal) y el pedido guarda una copia (`deliveryAddress`, `deliveryAddressLabel`, `deliveryDetails`, `deliveryReference` y la ubicación, que el personal ve en `deliveryLocation`); una dirección borrada o ajena es 400 "Esa dirección ya no existe" y, sin ninguna, 400 "Agrega una dirección de entrega". Con una dirección guardada, el envío queda por calcular (`deliveryFeeStatus: toQuote`) con el estimado de la tarifa de la tienda y la distancia guardados (`deliveryFeeEstimateCents`, `deliveryDistanceMeters`; ver "El estimado del envío"); el total todavía no lo suma. Una app anterior manda `deliveryAddress` en texto: entonces, y con recojo, sin envío (`notNeeded`). El servidor le genera su `deliveryCode`; `pickup` (recojo en tienda) no la lleva (400 si viene) y el servidor le genera su `pickupCode`. El servidor pone los precios y el total con el motor de promociones (ver [Cómo se cobra](#cómo-se-cobra-un-pedido)): las promociones vigentes que el cliente puede usar se acumulan, y los regalos van como líneas a S/ 0 que también descuentan stock (si no alcanza, se da lo que haya y el pedido trae `notices`). Cada ítem puede traer `lineTotal` (lo que mostraba el carrito para la línea) o, en las apps de antes, `unitPrice`: nunca se cobran, solo se comparan. El pedido queda a nombre de quien lo crea, en `pendingConfirmation`, y descuenta el stock. Producto dado de baja o inexistente: 400 (`Ya no están disponibles: ...`). Stock insuficiente: 409. En los dos casos no se guarda nada. Responde 201 con el pedido, `notices` y `priceChanges`: los productos que se cobraron distinto de lo que mostraba el carrito, `{productId, name, shownLineTotal, lineTotal}` (o `{…, shownUnitPrice, unitPrice}` si mandó el precio unitario); vacío si nada cambió. Con `voucherId`, un vale de recompensas del cliente, después de las promociones: un descuento resta del total (va en `discount` y en `rewardDiscount`, con `rewardVoucherName`) y un producto gratis entra como regalo (`isGift` y `fromReward`). El vale se bloquea después de los productos y queda `used`. Si no sirve, 400 con el porqué ("Este vale venció", "Compra mínima S/ 50", "Este vale no es de tu cuenta"); un producto gratis sin stock deja pedir sin el vale, que sigue disponible (va en `notices`). Al cancelarse el pedido, el vale vuelve a estar disponible o, si ya venció, devuelve sus puntos. |
| `POST /orders/quote` | público (token opcional) | `{items: [{productId, quantity}]}` (de 1 a 100). Cómo se cobraría ese carrito con las promociones que puede usar quien pregunta, sin guardar nada ni tocar el stock: `{lines, subtotal, discount, total, notices}`, con las líneas como las del pedido (regalos incluidos). Un producto de baja no entra y va en `notices`. Con cuenta, también `vouchers` (sus vales que sirven para ese carrito: `{id, name, type, amount, percent, maxDiscount, minPurchase, productId, quantity, expiresAt}`), `pointsEstimate` y, con `voucherId`, el aplicado en `voucher` (`{id, name, discount}`) y `rewardDiscount`; si no sirve, el porqué va en `notices`. Con cuenta, también `addressId` (opcional; sin él, la principal) y `delivery`: `{estimate, distanceKm, outsideZone}`, el estimado del envío a esa dirección (el monto en texto, la distancia en km con un decimal; null lo que no se sabe: sin cuenta, sin la ubicación de la tienda o de la dirección, sin tarifa, o con una dirección que ya no existe). No va en el total. |
| `GET /orders/mine` | cualquiera con cuenta | Los pedidos propios con sus líneas, paginados, los más recientes primero, con su `pickupCode` o su `deliveryCode`. Filtros, que se combinan: `search` (el N.º si es un número, o un producto del pedido por su nombre, sin importar mayúsculas), `state` (`active`: ni entregado ni cancelado; `delivered` o `cancelled`), `fulfillmentType`, `from` y `to` (días de Lima `AAAA-MM-DD`, ambos incluidos). |
| `GET /orders` | `orders.view` | Pedidos con sus líneas y su `pickupCode` (el `deliveryCode` nunca: el repartidor se lo pide al cliente), paginados (los datos de contacto del cliente, solo con `customers.view`; si no, `customer` va en null), los más recientes primero. Filtros: `status`, `fulfillmentType`, `number` (el número exacto; 400 si no es un entero), `from` y `to` (días de Lima `AAAA-MM-DD`, ambos incluidos). |
| `PATCH /orders/:id/status` | `orders.updateStatus` | `{status, pickupCode?, deliveryCode?, withoutCodeReason?}`. Valida la transición con el flujo del tipo de entrega y el estado actual: si no está permitida, 400 con el motivo. Recoger un pedido (de `readyForPickup` a `delivered`) pide el `pickupCode` que muestra el cliente, y entregar uno a domicilio (de `outForDelivery` a `delivered`), el `deliveryCode` que el cliente le da al repartidor (400 si falta o no coincide; los pedidos de antes, sin código, se entregan sin él). Sin el código, solo con `staff.manage` (si no, 403): `withoutCodeReason` (de 5 a 255 caracteres) dice por qué, queda en el pedido (`deliveredWithoutCodeReason`) y en la bitácora (`orderDeliveredWithoutCode`, con el correo del cliente y el N.º del pedido); en cualquier otro cambio, 400. El código de recojo va en la respuesta solo con `orders.view`; el de entrega, nunca. Al cancelar, `cancelReason` (opcional, de 5 a 200 caracteres: "El cliente no respondió") queda en el pedido y lo ve el cliente; con otro estado, 400. Confirmar un pedido a domicilio con el envío sin aceptar (`toQuote`, `waitingCustomer` o `customerCountered`) es 400 "El cliente todavía no aceptó el envío". |
| `POST /orders/:id/delivery-fee` | `orders.updateStatus` | `{amount}` (de 0 a 200, en soles): la tienda propone el costo del envío. Reemplaza a la propuesta anterior, el envío pasa a `waitingCustomer` y el cliente recibe el push "El envío de tu pedido N.º 1024 cuesta S/ 6.20: ábrelo para responder". 409 "Este pedido no lleva envío" (recojo o dirección en texto), "El envío ya está aceptado" o "Este pedido ya no está por confirmar". Responde el pedido como `GET /orders`. |
| `POST /orders/:id/delivery-fee/accept-counter` | `orders.updateStatus` | `{offerId}`: la tienda acepta la contrapropuesta del cliente. El envío queda `accepted` en ese monto, se suma al total y el cliente recibe "La tienda aceptó tu propuesta: el envío queda en S/ 5.00". 409 si el cliente no propuso otro monto o si `offerId` no es su última propuesta. |
| `POST /orders/:id/delivery-fee/accept` | el dueño del pedido | `{offerId}`: la última propuesta de la tienda. El envío queda `accepted`, se suma al total (`deliveryFeeCents`) y la tienda ya puede confirmar. |
| `POST /orders/:id/delivery-fee/counter` | el dueño del pedido | `{offerId, amount, comment?}`: un monto menor al de la tienda (si no, 400 "Propón un monto menor a S/ 6.20"), con un comentario de hasta 140 caracteres. El envío pasa a `customerCountered`. Hasta 3 por pedido (después, 409 "Ya usaste tus 3 propuestas: acepta, cancela o recoge en tienda"). |
| `POST /orders/:id/delivery-fee/reject` | el dueño del pedido | `{offerId, then}` (`offerId`: la última propuesta, de la tienda o la suya): con `then: "cancel"`, el pedido se cancela con el motivo "No aceptaste el envío" (vuelven el stock, el vale y los usos de los códigos, y avisa como cualquier cancelación); con `"pickup"`, pasa a recojo en tienda con su código de recojo, sin código de entrega, sin la copia de la dirección y sin envío (`notNeeded`); el total, el vale y los códigos quedan como estaban. |
| `GET /stats/overview` | `stats.view` | Ventas de hoy, de la semana (desde el lunes) y del mes, con total, pedidos y ticket promedio; los pedidos en cada estado (`ordersByStatus`, también `preparing` y `readyForPickup`) y por tipo de entrega (`ordersByFulfillment: {delivery, pickup}`), de cualquier fecha. |
| `GET /stats/sales?from=&to=` | `stats.view` | Resumen y un punto por día (los días sin ventas van en 0). Sin rango, los últimos 30 días; como máximo 366. |
| `GET /stats/top-products?from=&to=&limit=5` | `stats.view` | Los más vendidos por unidades (a igual cantidad, por facturación), `limit` de 1 a 50. |
| `GET /stats/low-stock`, `GET /stats/expiring?days=7` | `stats.view` | Las mismas alertas (y el mismo JSON) que `/inventory/alerts/*`. |
| `GET /staff/roles`, `GET /staff/roles/:id` | `staff.manage` | Los roles (el de sistema primero) con sus permisos efectivos y cuántas personas activas tienen. |
| `POST /staff/roles` | `staff.manage` | `{name, permissions}` con las claves del catálogo (al menos una). El nombre no se repite, sin distinguir mayúsculas (409). 201. |
| `PATCH /staff/roles/:id` | `staff.manage` | `{name?, permissions?, active?}`. Un rol inactivo no da permisos ni se asigna. El de sistema no se edita (409). |
| `DELETE /staff/roles/:id` | `staff.manage` | 204. No el de sistema ni uno con personal asignado, aunque esté dado de baja (409). |
| `GET /staff/members` | `staff.manage` | Paginado, por correo, con el rol, quién lo agregó y `hasAccount`. Filtros: `search` (en el correo) e `includeInactive=true`. |
| `POST /staff/members` | `staff.manage` | `{emails: [...], roleId}` (de 1 a 500). Responde `{added, duplicates, invalid}`; un correo dado de baja vuelve con ese rol. |
| `PATCH /staff/members/:id` | `staff.manage` | `{roleId}`: cambia el rol. |
| `DELETE /staff/members/:id` | `staff.manage` | Baja lógica: pierde sus permisos en la petición siguiente. |
| `GET /staff/audit` | `staff.manage` | La bitácora, paginada, lo más reciente primero: `{action, targetEmail, details, createdAt, actor}`. |

Cada pedido JSON lleva `subtotal` (a precio normal), `discount` y `total` (lo cobrado); cada línea, `listUnitPrice` (precio normal), `unitPrice` (con precio especial y porcentajes), `lineTotal` (lo cobrado), `isGift` y `promotions: [{label, saved}]` (una foto: no cambia si después se borra la promoción). Además, `number` (el número que se le dice al cliente, "Pedido N.º 1024": correlativo
desde 1001, lo pone el servidor al crearlo), `fulfillmentType`, `deliveryAddress` (null en recojo),
`pickupCode` (solo para su dueño y el personal con `orders.view`; si no, null), `deliveryCode`
(solo para su dueño), `hasDeliveryCode` (para todos: si entregarlo pide el código; los pedidos
de antes no lo tienen), `deliveredWithoutCodeReason` (si se entregó sin el código), `readyForPickupAt` y
`allowedNextStatuses`: los estados a los que puede pasar según su flujo. Las apps arman sus
botones con eso, sin las transiciones escritas a mano.

### El estimado del envío

Una función pura (`orders/delivery_estimate.dart`), con la tarifa de la tienda (`StoreDeliveryRates`, que `orders` recibe como `DeliveryRates`) y la ubicación de la dirección:

1. **La distancia:** en línea recta (haversine), por `deliveryRoadFactorPercent`, en metros enteros.
2. **El estimado:** la base más lo de cada km, redondeado hacia arriba a 10 céntimos (S/ 3.00 + S/ 1.00 por km a 3 049 m: S/ 6.10).
3. **Gratis** si lo que se paga por los productos (después de promociones y vale) llega a `freeDeliveryFrom`.
4. **Fuera de la zona** si la distancia pasa `deliveryZoneKm`.

Sin la ubicación de la tienda o de la dirección, o sin tarifa (base y por km en 0), no hay estimado. Los puntos de recompensas se calculan con el total menos el envío.

### El envío acordado

Un pedido a domicilio con una dirección guardada nace con el envío por calcular (`toQuote`) y sigue en `pendingConfirmation` hasta que el envío esté aceptado: la tienda no lo confirma antes. `DeliveryFeeService` (`orders/delivery_fee_service.dart`) lleva el ida y vuelta, con la fila del pedido bloqueada en cada acción:

1. **La tienda propone** un costo (`waitingCustomer`); otra propuesta reemplaza a la anterior.
2. **El cliente responde** la última propuesta: la acepta (`accepted`, se suma al total), propone un monto menor (`customerCountered`, hasta 3 veces), cancela o pasa a recojo. Mientras espera a la tienda, también puede cancelar o pasar a recojo.
3. **La tienda contesta** una contrapropuesta: la acepta o propone otro costo.

Cada propuesta queda en `DeliveryFeeOffer` (el historial). Responder algo que ya no es lo último es 409 "La tienda cambió el costo: revísalo" o "Ya respondiste esta propuesta"; en un pedido que ya no está por confirmar, 409 "El pedido ya no espera tu respuesta" (el dueño de otro pedido recibe 404). Los dos avisos van por push con `PushDeliveryFeeNotifier`.

El JSON del pedido suma `deliveryFeeStatus`, `deliveryFee` (el vigente: la última propuesta de la tienda o el aceptado), `deliveryFeeEstimate`, `deliveryFeeOffers` (`[{id, fromCustomer, amount, comment, createdAt}]`), `counterOffersLeft` y `cancelReason`; el del panel, además, `deliveryDistanceKm`.

### Cómo se cobra un pedido

`promotions/promotion_engine.dart` es una función pura (se prueba sin base de datos). La llaman el
pedido y la cotización a través de `PromotionPricing.price`, con las promociones vigentes que el
cliente puede usar. En cada línea, en este orden:

1. **Precio unitario:** el precio especial más bajo, o el normal.
2. **Porcentajes:** todos, en cadena (20 % y 10 % → 28 % menos), redondeando al céntimo en cada
   paso.
3. **Por cantidad**, sobre ese precio: primero los NxM y después la unidad extra. Cada unidad
   entra en una sola; entre dos que compiten gana la que más ahorra.
4. **Regalos:** `floor(cantidad / X) × Y` unidades del producto de regalo, en una línea a S/ 0,
   hasta donde alcance su stock (descontando lo que ya se compra de ese producto).

**Códigos** (`priceCartWithCodes`): las promociones de audiencia `code` valen solo para quien
activó su código y tiene el canje vigente (código encendido, sin vencer y con usos:
`DbCodeBenefits`, en `promo_codes/`). El motor cobra primero sin ellas; las de cada código cuyo
`minPurchase` alcanza ese total se suman a las demás y se cobra otra vez (se nombran "Código
VERANO-10: 2x1"). Si no alcanza, un aviso: "Con S/ 12.40 más se aplica tu código VERANO-10". Un
pedido gasta un uso (`OrderPromoCodeUse`) de cada código que le ahorró algo; cancelarlo lo
devuelve. Al pedir, los canjes del cliente se bloquean (después de los productos) antes de contar
sus usos, así dos pedidos a la vez no pasan `usesPerCustomer`. La cotización los aplica sin
gastarlos. El catálogo no muestra las promociones de los códigos: se ven en el carrito y en "Mis
códigos".

El pedido bloquea los productos comprados **y los de regalo** en orden por id antes de cobrar
(`giftProductIds`), así dos pedidos a la vez no se traban. El top 5 de las estadísticas suma
`lineTotalCents` (lo cobrado), así un 2x1 no infla las ventas.

### Fotos de los productos y de las categorías

Las fotos se suben desde el panel (`PUT /products/:id/image`, `PUT /categories/:id/image`), o se
pega la URL de una imagen externa en `imageUrl` (`POST` y `PATCH`, en los dos dominios). Lo
común está en `Photos` (`lib/src/common/photos.dart`): cada dominio lo compone con su carpeta y
su tamaño (`ProductImages`, 800 px; `CategoryImages`, 1200 px, porque se ven anchas), así
ninguno importa la lógica del otro. `Photos` las procesa con el paquete `image`:
- **Formato:** acepta JPEG, PNG y WebP, que reconoce por su contenido y no por el
  `Content-Type`.
- **Tamaño:** antes de decodificar lee el tamaño de la cabecera y rechaza las de más de
  40 megapíxeles, porque una imagen chica en bytes puede pedir cientos de MB al abrirse.
- **El resultado:**
  - derecha según su EXIF;
  - de hasta 800 px por lado (1200 las de categoría);
  - lo transparente queda blanco;
  - **sin metadatos** (ni la ubicación ni la cámara);
  - en JPEG de calidad 82, unos 60–90 KB.

Se guardan en el almacenamiento `public` de Serverpod (`session.storage`), que por defecto es
la propia base: la tabla `serverpod_cloud_storage`. No hacen falta servicios aparte.
- **En `imageUrl` va una ruta relativa,** `/images/products/<id>/<16 hex>.jpg`, sin el host.
  La app la completa con la dirección por la que ve al servidor (`localhost` en la web,
  `10.0.2.2` en el emulador).
- **Cada foto subida tiene un nombre nuevo,** por eso se sirve con caché "inmutable".
- **Una URL externa** (`https://…`) sigue valiendo y se muestra tal cual.

**Pasar a S3 o Google Cloud** si el catálogo crece: registrar ese almacenamiento con el id
`public` en `server.dart` (`pod.addCloudStorage(...)`, con los paquetes
`serverpod_cloud_storage_s3` o `serverpod_cloud_storage_gcp`). Las rutas no cambian. Las
fotos que ya están en la base se tendrían que copiar.

### Estados y tipos de entrega

Cada tipo de entrega es un flujo (patrón Strategy, `lib/src/orders/fulfillment/`):

| Tipo | Pasos |
|---|---|
| `delivery` (a domicilio, como todos los pedidos de antes) | `pendingConfirmation` → `confirmed` → `outForDelivery` → `delivered` |
| `pickup` (recojo en tienda) | `pendingConfirmation` → `confirmed` → `preparing` → `readyForPickup` → `delivered` ("recogido") |

En los dos se puede cancelar (`cancelled`) mientras no se haya entregado; `delivered` y
`cancelled` son finales. Un pedido de recojo nunca pasa a `outForDelivery`, ni uno a domicilio a
`preparing` o `readyForPickup`: 400 con el motivo.

Cada estado es una clase (patrón State, `lib/src/orders/states/`) que recibe por constructor el
flujo del pedido y le pregunta a dónde puede pasar. Además, cada estado suma lo suyo:
- `ReadyForPickupState`: al entrar guarda `readyForPickupAt`, y para salir a `delivered` pide el
  código del cliente (sin espacios y sin importar mayúsculas);
- `OutForDeliveryState`: para salir a `delivered` pide el código de entrega, igual que el de
  recojo, si el pedido lo tiene y no se entrega sin código;
- los handlers no hacen E/S: `OrdersService.changeStatus` los consulta en su transacción.

**Los códigos de recojo y de entrega** (`orders/pickup_code.dart`): 6 caracteres de
`23456789ABCDEFGHJKLMNPQRSTUVWXYZ` (sin 0/O/1/I), al azar con `Random.secure()`. El de recojo lo
muestra el cliente en caja; el de entrega lo ve solo el cliente, que se lo da al repartidor.
Cada uno es único en su columna (índices únicos `orders_pickup_code_idx` y
`orders_delivery_code_idx`): al crear el pedido se busca uno libre, y
si dos pedidos sacan el mismo a la vez, el índice deja pasar uno y el otro recibe 409 "vuelve a
intentarlo".

Reglas del cambio de estado:

- Cancelar devuelve al inventario lo que el pedido descontó: una entrada por línea, a nombre de
  quien cancela. Lo hace el servicio de inventory dentro de la misma transacción.
- La fila del pedido se bloquea durante el cambio. Si dos personas lo cambian a la vez, la segunda
  espera y se valida contra el estado ya cambiado (400 con el motivo), así el stock nunca se
  devuelve dos veces.

Al crear un pedido (`OrdersService.create`), todo pasa en una transacción:

- Los productos se bloquean (`FOR UPDATE`) al leerlos, en orden por id y antes de escribir nada.
  Así dos pedidos a la vez por las últimas unidades se ordenan ahí: uno pasa y el otro recibe
  409.
- Si el bloqueo se hiciera recién al descontar el stock, se trabarían. Cada uno ya tendría la
  fila tomada por la clave foránea de sus líneas (deadlock). El test de concurrencia lo cubre.
- El stock se descuenta con `InventoryService.record` (una salida por producto, a nombre del
  cliente, con el motivo `Pedido <id>`). Si no alcanza, su 409 deshace también el pedido.

Estadísticas (`lib/src/stats/`): cada reporte es una estrategia que extiende `ReportProvider`
(`SalesReportProvider`, `TopProductsReportProvider`, `OrderStatusReportProvider`,
`LowStockReportProvider`, `ExpiringProductsReportProvider`). Cada uno se inyecta por separado en
`statsRoutes` desde `server.dart`. Reglas:

- El overview no consulta la base: compone el reporte de ventas, el de pedidos por estado y el
  de pedidos por tipo de entrega, que recibe como abstracciones.
- Una venta cuenta cuando se completa: solo los pedidos `delivered` (entregados a domicilio o
  recogidos en tienda), por el día en que se hizo el pedido, agrupados por día de Lima en la
  base. Un pedido confirmado, en camino o en espera de recojo todavía no es venta (puede
  cancelarse). Lo mismo para los más vendidos.
- Stock bajo y por vencer reutilizan `StockAlerts` de inventory.

Reglas de los movimientos de inventario:

- Entrada y salida llevan `quantity` positiva. El ajuste lleva la corrección con signo (`-3` por
  merma, `+5` tras un conteo), distinta de 0, y `reason` es obligatorio. Así la suma del
  historial siempre da el stock.
- Si el stock quedaría negativo, 409 y no cambia nada.
- La fila del producto se bloquea (`FOR UPDATE`) durante la transacción: dos movimientos
  simultáneos no pueden pisarse.

Cada producto trae su categoría, `unitPrice` (el precio por unidad para quien pregunta, con el
precio especial más bajo y los %), `promotions` (las vigentes que puede usar, cada una con su
`type` y `label`) y `promotion`: el precio especial más bajo (con `title` y `audience`) o `null`,
para las apps de antes. Reglas de las promociones
(`lib/src/promotions/promotion_rules.dart`):

- El estado sale de la fecha y del interruptor `active`; no se guarda.
- `promoPrice` tiene que ser menor al precio normal (400).
- Las promociones de un producto **se acumulan**. Si una que se crea o se edita (encendida) se
  cruza con otras encendidas del mismo producto (fechas que se pisan, de cualquier audiencia y
  tipo), responde 409 "Se acumula con otras promociones del producto" con la lista en
  `overlaps: [{id, type, audience, label, startDate, endDate}]`; con `confirmOverlap: true`
  se guarda igual. El panel muestra esa lista y deja elegir.

### Clientes VIP y audiencias de las promociones

Cada promoción tiene una `audience`: `everyone` (todos, también sin cuenta), `vip` o `selected`
(solo los VIP elegidos: `PromotionRecipient`, tabla `promotion_recipients`). Quién
puede usar cada una lo deciden reglas que se inyectan, no condiciones repartidas por el código:

- `common/shopper.dart`: `Shopper` (quién mira o compra) y la interfaz `ShopperResolver`, que lo
  arma desde el token. La implementa `VipShopperResolver` (`vip/`).
- `promotions/audience/`: la interfaz `PromotionAudienceRule` (`audience` +
  `isEligible(shopper)`) y sus reglas, `EveryoneAudienceRule`, `VipAudienceRule` y
  `SelectedAudienceRule`. Esta última implementa además `PromotionRecipientsRule`, que elige
  entre las promociones de su audiencia las de cada cliente (`recipientsWhere`: las que tienen
  su correo entre los elegidos). Un elegido que deja de ser VIP deja de usarla solo, porque ya
  no cumple `isEligible`.
- `PromotionsService` recibe la lista de reglas por constructor y no conoce ninguna. Implementa
  `PromotionPricing` (las promociones que un cliente puede usar y la mejor), lo único que reciben
  `ProductsService` y `OrdersService`.
- `VipService` (`vip/`) da de alta, baja y consulta los VIP. No sabe nada de promociones.

**Es VIP** quien tiene el correo del token en `vip_customers` (activo) **y** `email_verified =
true` en Firebase. Sin esa verificación, cualquiera podría crear una cuenta con el correo de un
VIP. Las cuentas de correo y contraseña de Firebase empiezan sin verificar: hasta que la persona
confirma su correo, el servidor la trata como cliente común (`isVip: false`).

**Para sumar un segmento** (p. ej. mayoristas):

1. Un valor nuevo en `promotions/promotion_audience.spy.yaml`, y `serverpod generate`.
2. Una regla nueva en `promotions/audience/` que implemente `PromotionAudienceRule`. Si necesita
   saber algo más del cliente, se agrega a `Shopper` y lo completa el `ShopperResolver`.
3. Pasarla a `PromotionsService` en `server.dart`.

No hace falta tocar `PromotionsService`, ni products, ni orders. El test
`test/unit/promotions/promotion_audience_test.dart` lo muestra con una regla de prueba.

### Recompensas

El dominio `rewards` (`lib/src/rewards/`) da puntos y lleva su libro. Se conecta con los demás
solo por interfaces que llegan por constructor desde `server.dart`:

- `OrderEvents` (en `orders/`): al pasar un pedido a `delivered`, en la misma transacción,
  acredita los puntos de compra (que el pedido guarda en `pointsEarned`), el hito del primer pedido
  y el referido; ya guardado, avisa por push cuántos ganó. La cotización devuelve `pointsEstimate`.
- `AccountEvents` (en `users/`): crear la cuenta da el hito `signup`; tener celular y DNI,
  `profileComplete`.
- `VipStatus` (la implementa `VipService`): para el multiplicador VIP.

**El libro** (`RewardLedger`): la cuenta de cada cliente (`RewardAccount`: saldo, última actividad
y código para invitar, de 8 caracteres sin 0/O/1/I) se crea la primera vez que hace falta. Cada
movimiento (`RewardPointEntry`) mueve el saldo con la fila de la cuenta bloqueada; lo automático
lleva una `idempotencyKey` única (`order:<id>`, `milestone:<hito>:<cliente>`,
`referral:<invitado>:<rol>`), así un pedido o un hito no dan puntos dos veces. Con
`inactivityMonths`, el saldo entero vence pasados esos meses sin actividad: se revisa al leer o mover
el saldo, sin tareas programadas. Con el módulo apagado no se gana ni vence nada.

**Las reglas** (`RewardRule`), cada una con sus fechas opcionales (días de la tienda):

| `type` | Campos | Qué da |
|---|---|---|
| `purchase` | `pointsPerStep`, `step`, `minPurchase` | `pointsPerStep` por cada `step` soles de lo pagado |
| `productBonus` / `categoryBonus` | `productId` o `categoryId`, y `pointsPerUnit` o `pointsPerStep` + `step` | Extra por las líneas de ese producto o categoría (sin regalos) |
| `campaign` | `multiplierPercent` (101 a 1000), fechas obligatorias | Multiplica lo de compra; si hay varias, la más alta |
| `milestone` | `milestone` (`signup`, `profileComplete`, `firstOrder`), `points` | Una sola vez por cliente |
| `referral` | `inviterPoints`, `inviteePoints` | A los dos, al entregarse el primer pedido del invitado |

El multiplicador VIP se aplica al final y los puntos se redondean hacia abajo
(`rewards/points_calculator.dart`).

**El catálogo** (`RewardItem`): lo que se canjea, con su costo en puntos, sus fechas, el stock y el
límite por cliente opcionales, si es solo para VIP y los días que dura el vale.

| `type` | Campos | Qué da |
|---|---|---|
| `discountFixed` | `amount`, `minPurchase` | Un descuento fijo en un pedido, sin pasar del total |
| `discountPercent` | `percent` (1 a 100), `maxDiscount`, `minPurchase` | Un porcentaje del pedido, con su tope |
| `freeProduct` | `productId`, `quantity` (1 a 20) | El producto como regalo en un pedido, si alcanza el stock |
| `inStorePrize` | — | Un premio que se entrega en la tienda al mostrar el código |

**Canjear** (`RewardRedemptions`) bloquea la cuenta y después el premio, revisa el módulo, las
fechas, si es solo VIP, el stock, el límite y el saldo (con el vencimiento ya aplicado), y deja un
vale (`RewardVoucher`) con una copia del premio y su código de 8 caracteres. El movimiento
`redeemed` lleva el vale.

**El vale en el pedido**, por la interfaz `VoucherBenefits` (en `orders/`, la implementa
`DbVoucherBenefits`): la cotización ofrece los vales que sirven para el carrito y aplica el elegido
después de las promociones (`orders/voucher_discount.dart`); al pedir, el vale se bloquea después
de los productos y queda `used`. Al cancelarse el pedido, `OrderEvents.cancelled` lo devuelve a
`available` o, si ya venció, devuelve sus puntos. Los vales ya dados sirven aunque se apague el
módulo. Un vale vencido se marca `expired` al leerlo.

### Avisos push (FCM)

**Al cambiar el estado de un pedido**, el servidor avisa al dueño, a cada uno de sus
dispositivos, con un texto según el tipo de entrega y el estado
(`orders/push_order_status_notifier.dart`):

| Estado | A domicilio | Recojo en tienda |
|---|---|---|
| `confirmed` | "Confirmamos tu pedido" | "Confirmamos tu pedido" |
| `preparing` | — | "Estamos preparando tu pedido" |
| `readyForPickup` | — | "Tu pedido está listo para recoger en tienda, tu código es K7M2XQ." |
| `outForDelivery` | "Tu pedido está en camino" ("Dale este código al repartidor: P4R9TW.") | — |
| `delivered` | "Entregamos tu pedido" | "Recogiste tu pedido" |
| `cancelled` | "Cancelamos tu pedido" | "Cancelamos tu pedido" |

La dirección nunca va en el aviso (se ve en la pantalla bloqueada), y `data` lleva
`{type: order_status, orderId, status}` para que la app abra el pedido. `OrdersService` llama a
`OrderStatusNotifier.statusChanged` ya guardado el cambio, sin esperar: si el aviso falla, el
cambio de estado queda igual y el fallo va al log.

Al crear una promoción **VIP que ya rige** (encendida y con hoy dentro de su vigencia), el
servidor manda un push a cada dispositivo de los clientes VIP activos con el correo verificado
(si es de clientes elegidos, solo a los elegidos que siguen siendo VIP):
"Nueva oferta exclusiva", con el producto, el precio y hasta qué día rige, y en `data`
`{type: vip_promotion, promotionId, productId}` para que la app abra el producto.

- Usa la REST API de FCM (HTTP v1), **un mensaje por token**, nunca por topic: un topic lo puede
  suscribir cualquiera desde el cliente.
- Corre en segundo plano, con su propia sesión (`Serverpod.withSession`): la respuesta del
  `POST /promotions` no espera, y si el envío falla la promoción se crea igual. Todo queda en el
  log: el resumen (enviados, tokens inválidos borrados, fallidos) y cada fallo, con solo el
  final del token.
- Los tokens que FCM da por dados de baja (`UNREGISTERED`, o un 400 por `message.token`) se
  borran. Cualquier otro error no borra nada.
- Las piezas:
  - `push/`: `PushSender`, `FcmPushSender` y `GoogleAccessTokens`, que firma el JWT de
    la cuenta de servicio (RS256) y lo canjea por un access token de OAuth;
  - `promotions/promotion_announcer.dart`: `PromotionsService` llama a
    `PromotionAnnouncer.announce` con cada promoción que se crea y ya rige;
  - `vip/vip_promotion_announcer.dart`: decide a quién y manda;
  - `push/device_push.dart`: `pushToDevices`, el envío a una lista de dispositivos que usan
    los dos avisos (uno por token, borra los inválidos, deja los fallos en el log).
- Los tokens los registra la app con `PUT /users/me/devices` (tabla `device_tokens`, varios
  por cuenta). Si se aprueba un VIP con el correo verificado, lo sabe por `users.emailVerified`,
  que guarda `GET /users/me`.

**Configurarlo** (sin esto el servidor arranca igual y lo dice en el log: "Aviso push
desactivado"):

1. En Firebase: Configuración del proyecto → Cuentas de servicio → **Generar nueva clave
   privada**. Descarga un JSON: es un secreto.
2. Guardarlo fuera del repo, o en `config/` con un nombre que git ignora (p. ej.
   `config/firebase_service_account_key.json`, o el nombre que pone Firebase,
   `*-firebase-adminsdk-*.json`).
3. En `config/passwords.yaml`, en la sección del modo (p. ej. `development:`):
   `fcmServiceAccountFile: 'config/firebase_service_account_key.json'` (o la variable de
   entorno `FCM_SERVICE_ACCOUNT_FILE`).
4. Reiniciar el servidor. Si el proyecto de la cuenta no es el de `firebaseProjectId`, lo
   avisa al arrancar.

### Roles y permisos del personal

El acceso al panel sale del **personal** (`staff_members`, por correo) y su **rol**
(`staff_roles`), no de la cuenta. Todo en `lib/src/staff/`:

- **El catálogo de permisos** es el enum `Permission` (`staff/permission.spy.yaml`), la fuente
  de verdad. En la API viajan como `dominio.acción` (`products.view`, `orders.updateStatus`),
  con `permissionKey`:
  `products.view`, `products.manage`, `categories.manage`, `orders.view`,
  `orders.updateStatus`, `inventory.view`, `inventory.adjust`, `promotions.manage`,
  `vip.view`, `vip.manage`, `stats.view`, `customers.view`, `staff.manage` y `store.manage`.
- **Los roles:** "Administrador" es de sistema (tiene siempre todos los permisos, no se edita
  ni se borra). Las plantillas "Almacenero" (`products.view`, `inventory.view`,
  `inventory.adjust`, `stats.view`) y "Cajera" (`products.view`, `orders.view`,
  `orders.updateStatus`, `customers.view`) las edita un admin. La migración agregó "Solo
  lectura" (`products.view`, `orders.view`) para quienes eran `staff`.
- **Quién tiene permisos:** `DbAuthorizationService` busca el correo del token en el personal
  activo, con su rol activo, y exige `email_verified`. Se lee en cada petición, sin caché:
  quitar un acceso rige en la petición siguiente.
- **Reglas** (409 con el motivo): no se puede quitar ni degradar al último Administrador activo
  (se controla con sus filas bloqueadas, así dos cambios a la vez no lo saltean), nadie se
  cambia el rol ni se da de baja a sí mismo, no se asigna un rol inactivo.
- **La bitácora** (`audit_logs`): cada cambio de roles o personal, y cada pedido entregado sin
  su código, con quién lo hizo, en la misma transacción que el cambio.
- **El arranque** (`StaffBootstrap`): una base nueva no tiene roles (las bases nuevas se crean
  con `definition.sql`, sin la siembra de la migración); al arrancar se crean el
  Administrador y las plantillas.

**Sumar un permiso:** agregar el valor a `Permission`, `serverpod generate` y usarlo en su
ruta con `guards.require(Permission.nuevo, …)`. El guard no cambia y el Administrador lo tiene
solo. Para los demás roles, un admin lo agrega con `PATCH /staff/roles/:id`.

**Ninguna ruta queda protegida solo por "ser del personal":** cada una pide su permiso, una
cuenta (`RequireAccount`) o nada. `test/unit/auth/route_permissions_test.dart` arma las rutas
de todos los dominios y compara cada `MÉTODO path` con su protección: una ruta nueva hace
fallar el test hasta que se le pone su fila.

Usuarios: la respuesta es `{id, email, name, phone, role, address, createdAt}` (y `isVip`,
`staffRole` y `permissions` en `/users/me`). Errores comunes a
todas las rutas, siempre con la forma `{statusCode, message, error}`:

- 400: body o query inválidos (con la lista de errores), o token sin email en `/users/me`.
- 401: sin token o con uno inválido.
- 403: falta el permiso (o la cuenta todavía no existe).
- 404: no existe.
- 409: conflicto (duplicados, categoría con productos, promociones que se cruzan, stock
  insuficiente, las reglas de roles y personal).
- 503: no se pudieron obtener las llaves de Google.

### Primer admin

1. En `config/passwords.yaml`, en la sección del modo (p. ej. `development:`):
   `firstAdminEmail: 'correo@ejemplo.com'` (o la variable de entorno `FIRST_ADMIN_EMAIL`).
2. Arrancar el servidor: si ese correo todavía no está en el personal, lo agrega como
   Administrador y lo anota en la bitácora. Si ya está, aunque esté dado de baja, no lo toca.
3. La persona ingresa con ese correo **verificado** (la app manda el correo de verificación).
   Sin verificar, no tiene permisos de personal.

Los demás los agrega un admin con `POST /staff/members`.

### Probar con un token real

Desde la app o la web ya logueadas con Firebase, `await user.getIdToken()` entrega el token
(dura una hora). Con él:

```powershell
curl.exe -H "Authorization: Bearer <token>" http://localhost:8082/users/me
```
