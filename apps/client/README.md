# Cliente Flutter — Neil's Food Services

App de la tienda para **Android y web**, hecha en Flutter: la tienda para los clientes y el panel
`/admin` para la tienda. Habla con el servidor Serverpod de `apps/server`.

- Paquete Android: `com.quamtum.neils` (el registrado en Firebase).
- Estado: [Riverpod](https://riverpod.dev). Rutas: [go_router](https://pub.dev/packages/go_router).
- Cuentas: [Firebase Auth](https://firebase.google.com/docs/auth) (email y contraseña). El rol
  lo da el servidor.

## Requisitos

- **Flutter 3.47.6** (trae Dart 3.13.5). En Windows: descomprimir el zip oficial en
  `%USERPROFILE%\develop\flutter` y agregar `%USERPROFILE%\develop\flutter\bin` al `Path` del
  usuario.
- Para Android, el SDK de Android Studio más el **NDK 30.0.16248370**: en Android Studio,
  SDK Manager → SDK Tools → NDK (Side by side). `android/build.gradle.kts` fija esa versión en
  todos los módulos. Flutter pide el 28.2 y, en Windows, su instalador automático falla.
- Para la web, Chrome o Edge.
- Para ingresar, el servidor de `apps/server` corriendo (ver su README).

## Comandos (desde `apps/client`)

| Qué | Comando |
|---|---|
| Dependencias | `flutter pub get` |
| Correr en Chrome | `flutter run -d chrome` |
| Correr en el emulador o teléfono | `flutter run -d <dispositivo>` (ver `flutter devices`) |
| Contra otro servidor | agregar `--dart-define=API_URL=https://api.ejemplo.com` |
| Análisis estático | `flutter analyze` |
| Tests | `flutter test` |
| Compilar la web | `flutter build web` (queda en `build/web`) |
| Servir la web compilada en release | `dart run tool/serve_web.dart` (http://localhost:5006; compila antes si el código cambió, o con `--compilar`). Es lo que usa la tarea "Tienda web" de VS Code (`docs/VSCODE.md`) |
| Compilar el APK | `flutter build apk --debug` |
| APK con versión para el teléfono | `dart run tool/build_apk.dart [--instalar]`: sube la versión de `pubspec.yaml` (`--minor`, `--major` o `--misma`), compila en release contra `localhost:8082` (por el cable) y deja `build/apk/neils-<versión>.apk`. Con `--wifi`, para instalarlo a mano en un teléfono en la misma Wi-Fi: en modo profile (como release, con HTTP hacia la red: `src/profile/res/xml/network_security_config.xml`) contra la IP de la computadora, en `neils-<versión>-wifi.apk`. La app muestra la versión (`APP_VERSION`, `config/app_version.dart`) al pie de Ingresar y en el menú de la cuenta. Ver `docs/VSCODE.md` |

## Firebase y el servidor

**Config de Firebase:** `lib/firebase_options.dart`, con el formato de `flutterfire configure`.
Se versiona: los valores identifican el proyecto, no son secretos. Lo que protege los datos es el
servidor, que verifica el ID token en cada petición.

- **Android** ya está: la Android app del proyecto, con el paquete `com.quamtum.neils`. Se
  inicializa desde Dart, sin `google-services.json` ni el plugin de Gradle de google-services.
- **Web** también: es la Web app del mismo proyecto (consola de Firebase → Configuración del
  proyecto → Tus apps). Si se registra otra plataforma, sus valores van en
  `DefaultFirebaseOptions` igual; sin config, la app arranca y el ingreso dice que no está
  disponible.
- Una sola vez, en la consola: **Authentication → Sign-in method → habilitar "Correo
  electrónico/contraseña"**. `localhost` ya viene en los dominios autorizados.
- **Contraseñas** (recomendado): la app pide al registrarse al menos 8 caracteres con letras
  y números, pero alguien podría crear una cuenta llamando a Firebase directo. Para que Firebase
  también lo exija: **Authentication → Settings → Password policy → Require enforcement**, con
  longitud mínima 8 y carácter numérico. La pantalla de Firebase para crear una contraseña nueva
  también lo aplica, y su error (`password-does-not-meet-requirements`) sale en español.

**Servidor:** la app llama a las rutas REST de `apps/server` (puerto 8082). La URL se elige al
compilar con `--dart-define=API_URL=...`. Por defecto:

| Dónde corre la app | Servidor |
|---|---|
| Web | `http://localhost:8082` |
| Emulador de Android | `http://10.0.2.2:8082` (así ve el emulador a la máquina) |
| Teléfono real | no hay valor por defecto: pasar la IP de la máquina en la red local, p. ej. `--dart-define=API_URL=http://192.168.1.20:8082` |

Desde la web, el servidor tiene que aceptar el origen (CORS). En `development` acepta cualquier
`http://localhost:<puerto>`; en staging y producción, los de `ALLOWED_ORIGINS` (ver el README del
servidor). En Android, el HTTP sin cifrar solo está permitido en los builds de debug.

## Estructura (`lib/`)

```
main.dart              URLs sin "#" en la web, fuentes empaquetadas, Firebase, ProviderScope
app.dart               MaterialApp.router: tema, router, español
firebase_options.dart  config de Firebase por plataforma
config/                URL del servidor (API_URL) y apiClientProvider
auth/                  AuthRepository (Firebase Auth) y los providers de los repositorios
users/                 UserRepository: el perfil, el rol y si es VIP, desde GET /users/me
session/               Session, sessionProvider (quién ingresó, con qué rol, si es VIP y si
                       confirmó su correo) e isVipProvider
catalog/               Product, Category, CatalogRepository y sus providers
offers/                Offer, OffersRepository (GET /promotions/active) y exclusiveOffersProvider
cart/                  Cart, cartProvider (también hace el pedido) y CartStorage (dónde se guarda)
orders/                Order (con priceChanges), OrderStatus, OrderRepository, myOrdersProvider
                       y placedOrderProvider
admin/                 los datos del panel, un dominio por carpeta (stats, orders, products,
                       inventory, promotions, vip) y PagedNotifier
common/                ApiClient y AuthedApi (las rutas REST y sus errores), PageList,
                       formatSoles, los días de la tienda (days.dart)
router/                rutas, guard y GoRouter
theme/                 tokens de marca y de estados (brand_colors.dart), la paleta clara y
                       la oscura (palette.dart), ThemeData (neils_theme.dart) y movimiento
                       (motion.dart)
appearance/            la preferencia de apariencia (Sistema, Claro u Oscuro), guardada en
                       el dispositivo
features/<sección>/    pantallas y componentes: home, auth, catalog, cart, orders, offers,
                       admin, showcase (la vitrina) y shared (logo, barra, franja diagonal,
                       PressScale, VipTag, el aviso de verificación, RefreshOnResume)
```

Las pantallas no hablan con Firebase ni con HTTP: usan providers, que usan los repositorios
(una interfaz y su implementación HTTP o Firebase). Los tests reemplazan los repositorios por
versiones en memoria (`test/fakes.dart`). Los errores del servidor llegan como `ApiFailure`, ya en
español: sin conexión, sesión vencida, 5xx, o el mensaje del servidor (p. ej. "Stock
insuficiente: Aceite tiene 2 unidades").

## Tema

**Claro u oscuro.** La app tiene un tema claro y uno oscuro, y cada persona elige "Sistema",
"Claro" u "Oscuro":
- en el teléfono, en la sección "Apariencia" del menú de la tienda (`AppearanceSelector`);
- en escritorio, con el botón "Apariencia" de la barra de la tienda y de la del panel
  (`AppearanceButton`).

"Sistema" (lo de fábrica) sigue al modo del teléfono o del navegador. La elección se guarda en el
dispositivo (`shared_preferences`, clave `neils.appearance`) y se lee antes del primer cuadro,
así la app arranca en su modo. En la web, `web/index.html` pinta el fondo del modo del sistema
antes de que cargue Flutter; en Android, `values-night/colors.xml` hace lo mismo con la pantalla
de arranque. Así no hay destello blanco al abrir en oscuro.

**La paleta** (`NeilsPalette`, en `theme/palette.dart`) son los colores por su rol, en una
versión clara y otra oscura. Va en el tema como `ThemeExtension`, y las pantallas la leen con
`context.palette`. Al cambiar de modo, toda la app cambia de una vez:

| Rol | Claro | Oscuro | Uso |
|---|---|---|---|
| background / surface / surfaceAlt / line | `#FAF8F5` / `#FFFFFF` / `#F0ECE6` / `#E3DCD4` | `#171513` / `#24201C` / `#302A25` / `#3A322C` | Fondo, tarjetas, paneles informativos y bordes. En oscuro, carbón cálido, no negro |
| ink / inkMuted | `#211B17` / `#655A52` | `#F4EEE7` / `#B9ADA3` | Texto y texto secundario |
| brandFill / brandFillDeep / onBrand | `#C8281E` / `#9E1B14` / `#FFFFFF` | los mismos | El rojo de botones, barras y cintas (y uno más hondo para la franja de promociones), con blanco encima |
| brandText | `#A61F18` | `#FF9A8F` | El rojo de textos, íconos, enlaces y precios en oferta: en oscuro, más claro, porque el rojo de relleno sobre el carbón no llega al contraste de un texto |
| brandTint | `#FBE3E0` | `#4A1E1A` | El fondo de lo seleccionado |
| money / moneyTint | `#205B38` / `#E1F2E7` | `#A9E2B8` / `#183B28` | La pastilla del total de una línea |
| positive / caution | `#3C7A5F` / `#B7791F` | `#8FD1AE` / `#E3B261` | Lo que está bien ("Activo", el aviso de pedido recibido) y lo que podría estar mejor |

Las constantes de `brand_colors.dart` (`NeilsColors`, `OrderStatusColors`, `StateColors`,
`PlaceholderColors`) solo arman las paletas dentro de `lib/theme/`. Fuera de ahí, una pantalla
que las use hace fallar `test/theme/no_loose_colors_test.dart`, que también falla con un color
suelto (`Colors.white`, `Color(0x…)`).

Los tokens de la marca (`NeilsColors`, en `theme/brand_colors.dart`), de donde sale la paleta
clara:

| Token | Color | Uso |
|---|---|---|
| primary | `#C8281E` | El rojo del logo: botones, barras y cintas de color lleno |
| primaryText | `#A61F18` | El rojo de los textos, enlaces y precios en oferta (7:1 sobre el fondo); es el `primary` del esquema claro |
| primaryDark | `#9E1B14` | Botón presionado y texto sobre `primaryTint` |
| primaryTint | `#FBE3E0` | Fondo de lo seleccionado (menú, chips, pestañas) |
| onPrimary / onPrimaryDivider | `#FFFFFF` / blanco al 54 % | Texto e íconos sobre el rojo y los colores llenos; las rayas divisorias sobre el rojo |
| background | `#FAF8F5` | Hueso casi blanco: el fondo de la app |
| surface | `#FFFFFF` | Tarjetas y bloques, sin sombra y con un borde fino (`line`) |
| ink | `#211B17` | Texto |
| money / moneyTint | `#205B38` / `#E1F2E7` | La pastilla del total de una línea |

El rojo alcanza el contraste de un texto sobre el fondo (5,2:1) y con texto blanco encima
(5,6:1), así que `primary` sirve para botones y para textos. Los contrastes de las dos paletas
los vigila `test/theme/theme_test.dart`.

**El logo y los íconos** salen del logo original del cliente (`brand/logo.jpg`, fuera de
`assets/`) con `flutter test tool/brand_assets_test.dart`, sin paquetes: el blanco pasa a
transparencia según el verde de cada píxel, así los bordes quedan suaves. Escribe el logo completo
en rojo y en blanco (`assets/images/neils_logo.png` y `neils_logo_white.png`, para
`NeilsLogo` y `NeilsLogo.white`) y los íconos: el tenedor y NEIL'S en blanco sobre el rojo, en
la web (favicon, normales y `maskable`) y en Android (los PNG de siempre y el ícono adaptable de
`mipmap-anydpi-v26`). Cuando llegue el original en SVG o PNG, se reemplaza `brand/logo.jpg` y
se vuelve a correr.

**Las fotos grandes** (la portada, la banda de promociones) son del cliente, con derecho de uso.
Mientras no lleguen, cada una es `null` en `BrandImages` (`theme/brand_images.dart`) y se ve el
bloque rojo con la franja diagonal y el logo en blanco. Para activar una: agregar el archivo a
`assets/images/` y poner su ruta en `BrandImages`.

La tipografía usa `google_fonts` con las fuentes **empaquetadas** en `assets/google_fonts`, así
que la app no descarga nada:
- **Poppins** (600/700/800) para títulos, botones y precios (`NeilsText.price`).
- **Inter** (400/500) para textos, etiquetas y tablas.

**Estados de pedido** (`orderStatusColor(context.palette, status)`, en
`features/orders/order_tracker.dart`):

| Estado | Claro | Oscuro |
|---|---|---|
| Pendiente de confirmación | `#C27A12` | `#E3B261` |
| Confirmado | `#4F5BB5` (índigo) | `#A9B1F0` |
| En camino | `#2E6F9E` | `#8CBDE6` |
| Preparando | `#7A5A9E` | `#C6A8E8` |
| En espera de recojo | `#2A8C82` | `#7FD3C8` |
| Entregado | `#3C7A5F` | `#8FD1AE` |
| Cancelado | `#8C3B33` | `#F0A49B` |

Son para puntos y líneas, con al menos 3:1 sobre las tarjetas en los dos modos. El estado va
siempre también en texto, en tinta. Como paleta para distinguir categorías no alcanzan: el índigo
de confirmado y el azul de en camino se parecen. Por eso el panel nunca usa solo el color (ver
`StatusBadge`). El violeta de "preparando" se queda: codifica un estado, no decora.

Lo que está bien y no es un pedido (las insignias "Activo", "Activa" y "Registrado", y el aviso
de pedido recibido) usa `palette.positive`.

**Fotos de los productos** (`ProductPhoto`, en `features/catalog/product_photo.dart`):
- **Las fotos subidas:** llegan del servidor como ruta relativa (`/images/products/…`) y se
  completan con `apiBaseUrl`. Una URL externa se pide tal cual.
- **Mientras carga, o si no hay foto o no carga:** se ve un marcador, la inicial del producto en
  Poppins sobre un fondo suave. La foto entra con un fundido de 200 ms, que no se anima si está
  activado "reducir animaciones".
- **El color del marcador** sale de la categoría (`context.palette.placeholderFor(id)`, 8
  pares fondo/texto con contraste de al menos 4.5:1, claros u oscuros según el modo). Una misma
  categoría tiene siempre el mismo par, en la web y en Android y en los dos modos, así el
  catálogo no se ve repetido aunque falten fotos.

**Las piezas del mostrador** (la tienda):
- `PromoTag` (`features/catalog/promo_tag.dart`): la etiqueta de mercado, recta, con borde punteado
  en el rojo de la marca y el texto en el rojo de los textos: "2x1", "3x2", "2.ª al 50 %", "+ regalo"
  o, en el carrito, "Regalo". En la fila y la tarjeta va en lugar de "Disponible"
  (`TagOrStock`); los avisos de stock ("Últimas 4", "Agotado") se ven igual al lado.
- `ProductRows` y `ProductTile` (la fila del teléfono) y `ProductCard` (la tarjeta de escritorio).
- `BannerCarousel` (`features/home/banner_carousel.dart`): los banners en su marco (4:1; en el
  teléfono 4:3 con su imagen o 4:1 con la de escritorio), completos sobre el color del marco, con
  flechas en escritorio, deslizar en el teléfono y puntitos. `BrandBanner`, en el mismo marco, es
  lo que sale sin banners. En la web, la imagen de un banner que es una URL de otro sitio sin
  permiso de descarga (CORS) se muestra en un `<img>` (`WebHtmlElementStrategy.fallback`, también
  en la miniatura y la vista previa del panel), que deja pasar los toques.
- `ProductShelf` (`features/home/product_shelf.dart`): la barra roja con el título y "Ver todo",
  y hasta 12 `ProductCard` en una fila (en escritorio, unas 5 a la vista con flechas y puntitos de
  página; en el teléfono, de 168 px con la siguiente asomando). Cargando, tarjetas grises.
- `CategoryCircles` (`features/home/category_circles.dart`): un círculo por categoría con su foto
  (sin foto, su color y la inicial) y el nombre debajo.
- `DiscountBadge` (en `product_card.dart`): el "-16%" sobre la foto de la tarjeta cuando el
  precio de promoción es menor (`Product.discountPercent`, redondeado, desde 1 %).
- `CartTicket` (`features/cart/cart_ticket.dart`): el resumen del carrito.
- `CartNotice` (`features/cart/cart_notice.dart`): el aviso al agregar al carrito o editar la
  cantidad. Una tarjeta flotante con borde fino: la foto, "Agregado al carrito" (o "Ahora llevas 3",
  o "Ya tienes todo el stock" con un ícono de aviso), el nombre y "Ver carrito". En el teléfono
  flota sobre la barra roja; se va sola a los 3 s (`cartNoticeDuration`) o al deslizarla hacia
  abajo. La muestran `addToCart` y `updateCartQuantity` (`features/cart/add_to_cart.dart`).

**El panel** (`neilsAdminTheme`, en `theme/neils_theme.dart`) usa una variante calmada del tema,
solo bajo `/admin`:
- fondo hueso y texto en tinta, y el menú lateral sobre el panel cálido (`surfaceAlt`);
- tarjetas blancas con un borde fino, sin sombra (como en la tienda); las cifras de las
  tarjetas de indicador, en tinta;
- lo elegido (la sección en la navegación, los chips, el segmento) en el tono de lo
  seleccionado (`brandTint`: rojo muy claro, o rojo hondo en oscuro), no en rojo;
- el `primary` solo en la acción principal de cada pantalla, en la sección activa y en la línea
  del gráfico de ventas.

## Movimiento

Poco, y con un motivo. Las duraciones están en `theme/motion.dart`. Todo respeta "reducir
animaciones" del sistema (Android: "Quitar animaciones"; web: `prefers-reduced-motion`): con eso
activo, cada animación salta a su estado final.

Nada rebota ni se pasa de su lugar: la curva es `NeilsMotion.ease` (`Cubic(.2, .8, .2, 1)`), y
nada aparece al hacer scroll.

- **"Agregar"** en la tarjeta de producto (`PressScale`): se achica a 0,985 en 90 ms mientras se
  presiona.
- **Los números que cambian** (el del carrito de la barra, la cantidad, la pastilla del total y
  el total de la barra roja): el de antes sale y el nuevo entra con un fundido de 160 ms
  (`ValueFade`). El que sale no se lee en voz alta.
- **La tarjeta de producto con el mouse** (escritorio): sube 2 px en 180 ms y la foto se acerca a
  1,03 dentro de su marco en 600 ms.
- **La foto de un producto viaja** de la fila o la tarjeta al detalle (`Hero`, con el tag
  `productHeroTag`). El detalle entra con un fundido de 300 ms (`productPage`, en
  `router/navigation.dart`) y muestra de entrada el producto de la lista (`openProduct`, con
  `extra`) mientras trae el actualizado. Las demás pantallas cambian sin transición: go_router 18
  busca el `MaterialApp` de `material_ui` y arma sus páginas sin animación. Si un producto está
  en dos estantes de la portada, viaja la foto del de más arriba (`ProductShelf.withoutHero`).
- **El carrusel de la portada** pasa al siguiente banner cada 6 s (300 ms de deslizamiento) y
  vuelve al primero después del último. Se detiene con el puntero encima o mientras el dedo lo
  toca; con "reducir animaciones" no avanza solo (las flechas y el dedo, sí).
- **El precio VIP** entra una vez, de 0,97 y transparente a su tamaño.
- **El seguimiento de pedido** (`OrderTracker`): los pasos del tipo de entrega del pedido
  (`FulfillmentType.steps`): a domicilio, Por confirmar → Confirmado → En camino →
  Entregado; con recojo, Por confirmar → Confirmado → Preparando → En espera de recojo →
  Recogido. Dibuja los pasos y el estado actual que manda el servidor: no sabe de
  transiciones. Cuando el estado avanza, la línea se llena hasta el paso nuevo en 500 ms, y el
  color pasa al del estado nuevo (preparando `#7A5A9E`, en espera de recojo `#2A8C82`; en
  oscuro, los de la paleta oscura). El color se lee del tema en cada cuadro: al cambiar de modo
  con el pedido abierto, cambia también. Al mostrarse no se anima. En un ancho angosto los nombres se achican
  todos por igual y cortan solo en los espacios, en dos líneas como máximo.
  Un pedido cancelado muestra los pasos apagados y el aviso: el servidor no guarda en qué paso
  se canceló.

## Vitrina (solo en debug)

`/vitrina` muestra los componentes con datos de ejemplo: las tarjetas de producto (con
promoción, sin stock, con un nombre largo) y el seguimiento, con un selector de estado para ver
la animación. Sirve para revisarlos antes de que tengan pantallas con datos reales. La ruta se
registra solo si `kDebugMode`: en los builds de release no existe, y el compilador la saca del
JavaScript y del APK.

```powershell
flutter run -d chrome   # y abrir /vitrina
```

## Sesión y rutas

| Ruta | Quién | Qué |
|---|---|---|
| `/` | Cualquiera | Portada para negocios, como las tiendas mayoristas (`HomeScreen`). Arriba, de borde a borde (`PublicScaffold.top`), el carrusel de banners (`BannerCarousel`, los de `GET /banners/active` con lugar `carousel`); sin banners, o si no cargan, el banner de la marca (`BrandBanner`: "Insumos para restaurantes y cafeterías", "Atendemos <horario>" de `GET /store` y "Ver catálogo"). Debajo, en el ancho del contenido: "Compra por categorías" (`CategoryCircles`, con "Ver todas") y los estantes (`ProductShelf`): "Tu reposición habitual" (`GET /products/frequent`, solo con cuenta), "Promociones de la semana" (`GET /products?onSale=true`, sin las ofertas exclusivas de un VIP; "Ver todas" lleva a Promociones), el banner intermedio (los de lugar `middle`; sin ninguno, nada), "Lo más pedido" (`GET /products/suggested`; "Ver catálogo") y uno por categoría (`categoryShelfProvider`: sus primeros 12; se piden al bajar, con `LazyReveal`). Un estante vacío o que falla no ocupa lugar. Luego las ofertas exclusivas de una cuenta VIP y, en escritorio, el pie (`StoreFooter`). En el teléfono: el buscador arriba del carrusel (que usa la imagen de teléfono de cada banner), los círculos y los estantes en filas que se deslizan con el dedo. Deslizar hacia abajo vuelve a pedir el perfil, los banners, las categorías, los estantes y las ofertas |
| `/login` | Cualquiera | Ingreso |
| `/registro` | Cualquiera | Crear una cuenta: nombre, correo, celular (9 dígitos que empiezan con 9), DNI opcional (con el mensaje de para qué sirve: confirmar quién recibe o recoge el pedido), una contraseña de al menos 8 caracteres con letras y números (con un indicador de seguridad: débil, media o fuerte) repetida, y aceptar los términos de uso y la política de privacidad (`legal/legal_texts.dart`, con su versión; se leen en un diálogo sin perder lo escrito). Crea la cuenta y después guarda celular, DNI y términos (`PATCH /users/me`). Si eso falla (p. ej. el DNI ya está en otra cuenta), la cuenta queda creada y lo escrito pasa a "Mi cuenta" con el error (`pendingProfileProvider`) |
| `/mi-cuenta?from=...` | Cualquier cuenta | El celular, el DNI y los términos (si falta aceptar la versión vigente, la casilla; si no, cuándo se aceptaron). Se llega desde el menú de la cuenta o tocando el nombre en la barra. Un cliente que ingresa con la cuenta incompleta (sin celular o sin los términos vigentes, `profileComplete`) pasa por aquí y, al guardar, sigue a donde iba (`from`, solo rutas de la app). El personal va al panel como siempre. Debajo, "Mis códigos" (`MyCodesSection`, con `myPromoCodesProvider` sobre `/promo-codes/mine` y `/promo-codes/redeem`): "Escribe tu código" (en mayúsculas al escribir) con "Activar" y el error del servidor debajo del campo ("El código no existe o ya no está vigente"), y cada código activo con lo que da ("2x1 en Arroz extra 5 kg"), la compra mínima si tiene, "Vence el 30 nov 2026" y "Te quedan 2 usos" (o "Sin límite de usos"). Activar uno vuelve a cotizar el carrito. Con `seccion=codigos` (desde el carrito), "Mis códigos" va arriba y, al activar, vuelve a `from` |
| `/catalogo?categoria=<id>&q=<texto>&promos=1` | Cualquiera | Productos página a página ("Ver más"): en el teléfono en filas dentro de un solo bloque (`ProductRows` con `ProductTile`: la foto de 64 px, el código y el nombre, la etiqueta de la promoción o el stock y el precio a la derecha), en escritorio en cuadrícula (`ProductCard`, con borde y sin sombra), con el encabezado de la categoría elegida (`CategoryHeader`, sobre el panel cálido, con su foto o su color en diagonal) arriba; las categorías, en el teléfono en una fila que se desliza y en escritorio en varias líneas; con búsqueda por nombre o código, filtro por categoría (cambiar de categoría conserva lo buscado) y el chip "En promoción" (`promos=1`, el `onSale` del servidor; elegir una categoría lo quita). Todo va en la URL, así un enlace abre el catálogo ya filtrado. "Promociones", en la barra y en el menú, es `Routes.promotions` (`/catalogo?promos=1`). |
| `/producto/:id` | Cualquiera | Detalle: en el teléfono, la foto a todo el ancho con "Volver" y el carrito flotando encima (sin la barra de la tienda: `PublicScaffold.phoneBar` en false); en escritorio, la ruta "Catálogo › <categoría>" y dos columnas. El código y el nombre, el precio, la etiqueta de la promoción (`PromoTag`) y el stock solo como aviso (`StockNote`: "Disponible", "Últimas N", "Agotado"), la explicación de las promociones en su recuadro, la descripción y la fila de cantidad (`ProductQuantityActions`): "Agregar", o "Editar" con la cantidad del carrito si ya está. Debajo, "Más de <categoría>": hasta 10 productos de la misma categoría, sin el que se ve (`relatedProductsProvider`), en una fila que se desliza (`ProductStrip`). Si no hay otros, no aparece |
| `/carrito` | Cualquiera; confirmar pide cuenta | Las líneas en filas dentro de un solo bloque, con el código y el nombre, la cantidad y su total en la pastilla verde (`LineTotalPill`); cada una con lo que ahorra ("2x1 −S/ 24.90"), los regalos en su fila ("1 × Sal 1 kg", la etiqueta "Regalo" y S/ 0.00), los avisos de la cotización ("Solo quedaba 1 de Sal 1 kg para regalo", "Con S/ 12.40 más se aplica tu código VERANO-10"; las promociones de un código dicen "Código VERANO-10: 2x1"), "¿Tienes un código?" (lleva a "Mis códigos" y vuelve), "Usar un vale" con cuenta y vales que sirvan para el carrito (`VoucherButton`: la lista de la cotización, `vouchers`; el elegido va en `cartVoucherProvider`, la cotización lo aplica y el pedido manda su `voucherId`, salvo que la cotización diga que ya no sirve) y el ticket (`CartTicket`, con el borde de arriba perforado: "Subtotal", "Descuentos" de las promociones si los hay, "Vale: S/ 10 menos" en su propia línea, "Total estimado" y la nota). A domicilio, el envío a la dirección del carrito (la cotización manda su `addressId`): "Envío estimado" con el monto (o "Gratis") y "Lo confirma la tienda.", sumado al total; sin estimado, "Envío: lo calcula la tienda al recibir tu pedido"; fuera de la zona habitual, "Estás fuera de nuestra zona habitual: la tienda te dirá si llega y cuánto cuesta" (sin sumarlo). Con recojo, nada del envío. Un vale de producto gratis agrega el regalo a las líneas, con "De tu vale: …". Desde 1100 px, las líneas a la izquierda y, al lado, la entrega, el ticket y "Confirmar pedido"; cómo recibirlo ("Entrega a domicilio" o "Recoger en tienda") y "Confirmar pedido". A domicilio, "Dirección de entrega" con una dirección guardada (`CartAddressPicker`, en `features/cart/address_picker.dart`): la elegida o, si no, la principal, con "Cambiar" ("¿A dónde lo llevamos?": las guardadas y "Agregar dirección", que queda elegida); sin ninguna, el formulario de Mis direcciones va en el carrito y la que se guarda queda elegida. La elegida vive en `cartAddressProvider` (`cart/cart_address_provider.dart`; se olvida al cambiar de cuenta y al pedir) y el pedido manda su `addressId`; con recojo la oculta y muestra la dirección, el teléfono, el horario y las instrucciones de la tienda (`GET /store`, `storeSettingsProvider`, `StoreDetails`). En un teléfono, las dos opciones van sin ícono para que cada una entre en una línea. Sin cuenta, "Ingresar para confirmar" lleva al ingreso y vuelve aquí. Como el servidor, pide para pedir el correo confirmado (el aviso para confirmarlo va aquí, no arriba) y la cuenta completa ("Completar mi cuenta" lleva a "Mi cuenta" y vuelve); sin eso, "Confirmar pedido" queda desactivado y la barra del teléfono dice qué falta. En un teléfono (menos de 720 px), "Confirmar pedido" va en la barra roja fija de abajo (`CartBar`, en `PublicScaffold.bottomBar`), con la cantidad de unidades y el total con su rótulo "Total estimado", y encima el error del pedido o lo que falta para pedir. Confirmar sin ninguna dirección guardada no llama al servidor: dice "Agrega una dirección de entrega" (en la barra, en el teléfono) y lleva la pantalla hasta el formulario. El formulario y la barra comparten el tipo de entrega, el envío y el error en `checkoutProvider` (`cart/checkout_provider.dart`). |
| `/mis-pedidos` | Cualquier cuenta | Cada pedido con su número ("Pedido N.º 1024", con la fecha debajo), su seguimiento y su entrega, en el mismo lugar y con el mismo formato (`InfoLine`): "Entrega a domicilio" con la dirección ("Casa · Av. Arequipa 1234, Lince, Dpto 402": el nombre de la guardada y su departamento, si los tiene) y su referencia y, mientras está en curso, el código de entrega en grande ("Dáselo al repartidor cuando recibas tu pedido") o, con recojo en tienda, los datos de la tienda y, desde que el pedido está confirmado, el código de recojo en grande para mostrar en caja (el lector de pantalla lo deletrea). En espera de recojo, un aviso destacado: "¡Tu pedido está listo para recoger!". A domicilio, el envío que se acuerda con la tienda (`DeliveryFeePanel`): "La tienda está calculando tu envío"; con su propuesta, "Envío: S/ 6.20 — responde para seguir" con **Aceptar**, **Negociar** (el monto, menor que el de la tienda, y un comentario opcional; "Te quedan 2 propuestas", hasta 3), **Recoger en tienda** y **Cancelar pedido** (estos dos piden confirmar); "Esperando a la tienda" mientras la tienda contesta (con Recoger y Cancelar); ya acordado, "Envío: S/ 5.00". Debajo, el historial (`DeliveryFeeHistory`: "Tienda: S/ 6.20", "Tú: S/ 5.00, “vivo a 5 cuadras”"). Mientras el envío no está acordado, el total dice "+ envío por confirmar"; un pedido cancelado muestra el motivo ("Motivo: No aceptaste el envío"). Debajo, lo que se cobró (`OrderLines`): cada línea con su total y las promociones que se le aplicaron ("2x1 −S/ 24.90"), los regalos en su línea con "Regalo", y al final "Subtotal" y "Descuentos" (si hubo) y el "Total". "Buscar por N.º o producto" (con una pausa al escribir), chips por estado (Todos, En curso, Entregados, Cancelados) y por entrega, y "Fechas"; todo va al servidor (`myOrdersProvider` es una familia por filtro) y, si nada coincide, "Quitar filtros". "Actualizar" recarga sin sacar la lista de pantalla, así el seguimiento anima un estado que avanzó. Recién hecho un pedido, el aviso dice su número ("Recibimos tu pedido N.º 1024"), el total que cobró la tienda, los precios que cambiaron desde el carrito y los avisos del cobro (p. ej. un regalo que se agotó al pedir). |
| `/mis-direcciones` | Cualquier cuenta | "Mis direcciones" (`MyAddressesScreen`, `features/addresses/`), desde la tarjeta de Mi cuenta: las guardadas (hasta 10), la principal primero con la etiqueta "Principal" (`AddressTile`: Casa, Trabajo o el nombre de una "Otra", la dirección con su departamento, la referencia y "Ubicación guardada" o "Sin ubicación"); editar, marcar como principal y borrar (con "¿Borrar Casa?"). "Agregar dirección" abre el formulario (`AddressForm`): Casa, Trabajo u Otra (con su nombre), la dirección, el departamento y la referencia opcionales y "Usar mi ubicación actual" (el GPS, por `LocationRepository`; sin permiso, lo dice y guarda igual). La dirección de texto del perfil, si había, entra una vez como Casa |
| `/recompensas` | Cualquier cuenta (con las recompensas encendidas) | "Mis recompensas" (`MyRewardsScreen`, `features/rewards/`): el saldo sobre el panel cálido (`RewardsBalanceCard`: "1 250 puntos", "Tus puntos vencen el 3 de marzo de 2027 si no compras ni canjeas antes" y, si es VIP, cuánto más gana); los **premios** (`RewardCatalog`: filas en el teléfono y tarjetas de a dos desde 520 px, con la foto, el nombre, el costo y "Canjear" o "Te faltan 120 puntos", y las etiquetas "Agotado" y "Solo VIP"; canjear pide confirmar, "Canjear Mandil Neil's por 300 puntos"); **Mis vales** (`MyVouchers`: los disponibles con su código grande y "Vence en 3 días" desde 3 días antes, o "Vence el 3 de marzo de 2027"; después los usados, vencidos y anulados); el historial de a 20 con "Ver más" (`RewardEntriesList`): cada movimiento con el pedido o su motivo, la fecha y los puntos con signo; y el código para invitar con "Copiar" (`ReferralCard`) y, mientras no haya pedido nada, el campo para escribir el de quien lo invitó. Se entra desde el menú del teléfono y desde "Mi cuenta" (con el saldo); con las recompensas apagadas, ninguna de las dos entradas se ve y la pantalla lo dice. El registro tiene "Código de invitación (opcional)": si no sirve, la cuenta igual se crea y un aviso lleva a Mis recompensas. El carrito dice "Con este pedido ganas unos 45 puntos al recibirlo" (`pointsEstimate` de la cotización) y Mis pedidos, "Ganaste 20 puntos" en un pedido entregado (`pointsEarned`). Los datos, en `lib/rewards/` (`rewardsMeProvider`, que también canjea; `rewardCatalogProvider`, `myVouchersProvider`, `rewardEntriesProvider`). |
| `/admin` y sus subrutas | El personal, cada sección con su permiso | El panel: inicio, `/admin/pedidos` (y `/admin/pedidos/recoger`), `/admin/productos`, `/admin/inventario`, `/admin/promociones` (y `/admin/promociones/codigos`), `/admin/clientes-vip`, `/admin/tienda`, `/admin/equipo` y `/admin/roles` (ver "El panel") |
| `/admin/sin-acceso?seccion=<ruta>` | El personal | "No tienes acceso a esta sección", adonde lleva el guard una sección sin su permiso |

**El aviso de arriba** (`NoticeStrip`, en `features/shared/notice_strip.dart`): si la tienda tiene uno (`GET /store` → `notice`), una franja de 32 px arriba de la barra en todas las pantallas de la tienda (no en el panel), oscura y con el texto en una línea; con destino, toda la franja lleva a él (`StoreLink.route`).

**La barra** (`PublicScaffold`, en `features/shared/brand.dart`): en escritorio (desde 840 px),
el logo, "Inicio", "Catálogo" y "Promociones" (la sección actual en rojo y subrayada), el buscador
(`StoreSearchField`, desde 1100 px y salvo en el catálogo, que tiene el suyo), la cuenta (hasta
1100 px, en su menú: con las secciones no entra entera) y el carrito. En el teléfono, el menú a la izquierda (`StoreMenu`, en `features/shared/store_menu.dart`:
el saludo, las secciones, Mis pedidos, Mi cuenta, el panel para el personal, e Ingresar o Salir),
el logo al centro y el carrito.

En el teléfono, mientras el carrito tenga algo, el resto de la tienda lleva abajo la misma barra roja con "Continuar", la cantidad y el total (`StoreCartBar`, en `features/shared/cart_bar.dart`), que lleva al carrito. No va en el ingreso, el registro ni Mi cuenta (`PublicScaffold(showCartBar: false)`).

**Carrito** (`cart/cart_provider.dart`): queda guardado en el dispositivo (`cart/cart_storage.dart`:
SharedPreferences en Android, `localStorage` en la web), así que sigue ahí al recargar o volver a
abrir la app. Se guarda lo necesario para mostrarlo; datos rotos o de otra versión dejan el
carrito vacío.
- La cantidad va de 1 al stock, y como mucho a 999, lo que el servidor acepta por línea.
- Los precios guardados son los del catálogo al agregar (los VIP, para una cuenta VIP). El total
  sale de la **cotización** (`cart/cart_quote_provider.dart`): `POST /orders/quote`, con el ID
  token si hay sesión, 400 ms después del último cambio (así no se pide una por cada "+"), y se
  usa solo si es la del carrito tal como está y de la misma cuenta (`quoteFor`, `shownQuote`: al
  ingresar o salir, o si la última falla, no queda la anterior). Mientras llega, el total es la
  **estimación** con los precios guardados; si falla, también, con el aviso "No pudimos calcular
  las promociones. El total final se confirma al pedir." (sin reintentar sola: se vuelve a pedir
  con el próximo cambio). El servidor cobra con las promociones del momento del pedido.
- `placeOrder` hace el pedido con el ID token y manda el precio que mostraba cada línea
  (`unitPrice`) y, con la cotización (la pasa el checkout: el carrito no puede leer un provider
  que depende de él), el total de la línea (`lineTotal`). El servidor solo los compara: si cobró
  otro, lo devuelve en `priceChanges` (el total de la línea o el precio por unidad) y el aviso
  de "Mis pedidos" lo muestra. Si sale bien, vacía el carrito y recarga "Mis
  pedidos" y el catálogo (cambió el stock).
- Si la cuenta deja de ser VIP (o se cierra la sesión), las líneas con precio VIP vuelven al
  precio normal: quien no es VIP no ve precios VIP, tampoco en el mismo dispositivo.
- Si el servidor lo rechaza (409 sin stock, 400 producto dado de baja), muestra su mensaje y el
  carrito queda igual.

**Sesión** (`session/session_provider.dart`): hay sesión cuando hay una cuenta de Firebase y el
servidor devolvió su perfil.
- Al arrancar es `SessionLoading`, hasta saber si quedó una cuenta abierta. Firebase la guarda de
  forma segura en cada plataforma y renueva el ID token solo.
- "¿Olvidaste tu contraseña?", en Ingresar, abre un diálogo con el correo ya escrito y manda
  el enlace de Firebase para crear una contraseña nueva (`sendPasswordResetEmail`, en español:
  el correo sale con la plantilla de Firebase, sin configurar nada). Diga lo que diga Firebase de
  un correo sin cuenta, el mensaje es el mismo ("Si hay una cuenta con ese correo, te enviamos
  un enlace…"): no revela qué correos tienen cuenta.
- En escritorio (desde 900 px), Ingresar y Crear una cuenta van a dos columnas: a la izquierda,
  el panel rojo de la marca (el logo en blanco, "Tu abastecimiento gastronómico, más fácil." y
  tres beneficios), y el formulario a la derecha. En el teléfono, una franja roja con el logo
  en blanco y debajo el formulario. Los campos llevan su ícono (persona, correo, candado,
  teléfono, documento).
- Registrarse crea la cuenta en Firebase con su nombre. Después, `GET /users/me` la crea en la
  tienda, siempre como `customer`, y `PATCH /users/me` le guarda el celular, el DNI y los
  términos (`SessionNotifier.updateProfile`). El perfil trae `phone`, `dni`, `termsVersion`,
  `termsAcceptedAt` y `profileComplete`. Al equipo lo agrega por correo quien tiene `staff.manage`
  (`/admin/equipo`).
- El perfil trae `permissions` (`SessionUser.permissions`, el catálogo en
  `session/staff_permission.dart`) y el nombre del rol (`staffRoleName`, que el panel muestra
  junto al nombre). La app solo muestra u oculta con ellos (`permissionsProvider`): el
  servidor revisa cada acción.
- Si el servidor no responde, la app cierra también la cuenta de Firebase y muestra el error: sin
  perfil no hay rol.
- `refreshProfile` vuelve a pedir el perfil sin cerrar la sesión: al abrir el catálogo, al
  volver la app a primer plano (`RefreshOnResume`, con `AppLifecycleListener`; en la web, al
  volver a la pestaña) y al deslizar hacia abajo en el inicio y el catálogo. Así un correo que un
  admin hizo VIP, o un rol que cambió, se ve sin volver a ingresar: el panel muestra las
  secciones nuevas y, si la abierta ya no le corresponde, el guard la cierra. Si falla, la
  sesión queda como estaba.
- **Correo sin verificar:** las pantallas de la tienda muestran "Verifica tu correo para
  completar tu cuenta", con "Enviar el correo" y "Ya lo verifiqué". Al registrarse se manda el
  correo una vez. Si se acaba de confirmar, `refreshProfile` renueva el ID token para que el
  servidor lo vea (`email_verified`).

**Clientes VIP** (`isVipProvider`): lo decide el servidor (VIP activo y correo verificado).
- El catálogo pide los productos con el ID token: el servidor da a cada cliente su precio por
  unidad (`unitPrice`, con el precio especial más bajo y los %) y las promociones que puede usar.
  Si la cuenta pasa a ser VIP (o deja de serlo), los productos se vuelven a pedir.
- Las promociones por cantidad y de regalo (`Product.offers`) van en insignias sobre la foto de la
  tarjeta (`OfferBadges`: "2x1", "2.ª al 50 %", "+ regalo", en `accent`; el lector de pantalla
  dice lo que da cada una), así las tarjetas de una fila siguen del mismo alto. El detalle explica
  cada una (`OfferDescriptions`: "2x1 en este producto", "Regalo: Sal 1 kg por cada 2").
- Un precio VIP va con el normal tachado y la insignia `VipTag` (`primary` sobre blanco). Entra en 300 ms (`NeilsMotion.reveal`) una sola vez, y aparece directo con "reducir
  animaciones".
- "Ofertas exclusivas" (`features/offers/`), en el inicio y arriba del catálogo completo: las
  promociones VIP de `/promotions/active` (también las de clientes elegidos, para ellos; un %
  lleva su precio y un NxM, una unidad extra o un regalo, su insignia junto al precio normal). Tocar
  una abre el producto. Va en la misma fila que
  se desliza de costado (`CardStrip`, en `features/shared/`, también con el mouse en la web)
  que "Más de" en el detalle.
- Para quien no es VIP no hay nada: ni la sección, ni la insignia, ni el pedido de ofertas.

**Después de ingresar** (`routeAfterSignIn` en `router/route_guard.dart`):
- si el ingreso lo pidió el carrito o "Mis pedidos" (`/login?from=...`), vuelve ahí, con
  cualquier cuenta;
- si no, un cliente va a `/catalogo`;
- el personal va a la ruta del panel que pidió el ingreso, si la puede ver, o a su sección
  principal (`panelHomeFor`): quien tiene `staff.manage`, al inicio; los demás, a la de su
  tarea, lo primero que pueden cambiar en este orden: pedidos, inventario, productos,
  promociones, clientes VIP. Así la Cajera llega a Pedidos y el Almacenero a Inventario. Si no
  pueden cambiar nada, a la primera sección que ven.

**El guard** protege `/mis-pedidos` y `/admin`:
- sin sesión, manda a `/login?from=...`;
- con una cuenta de cliente, `/admin` vuelve al inicio;
- cada sección del panel pide alguno de sus permisos (`Routes.permissionsFor`, los mismos que
  sus rutas en el servidor; ver "El panel"). Sin ellos, `/admin` lleva a la sección principal
  y cualquier otra a "No tienes acceso a esta sección" (`/admin/sin-acceso`), con el camino a
  la suya;
- mientras la sesión carga, la pantalla muestra un indicador.

Es solo experiencia de usuario: la seguridad la aplica el servidor en cada ruta.

Si la sesión cambia (p. ej. "Salir"), el router vuelve a evaluar la ruta actual.

**Título de la pestaña** (`PageTitle`): cada pantalla pone el suyo, p. ej. "Carrito · Neil's Food
Services", el nombre del producto en el detalle o "Pedidos · Panel · Neil's Food Services" en el
panel. En Android es el nombre en el selector de apps. `PublicScaffold` lo recibe en `title`.

## El panel (`/admin`)

`AdminShell` (`features/admin/admin_shell.dart`) es el layout de todas las secciones:
- la barra de arriba es blanca, con una sombra fina; desde 1200 px, la navegación es un menú
  lateral ancho, con el texto al lado del ícono (`AdminShell.extendedFrom`); entre 840 y 1200 px,
  el riel angosto con el texto abajo; más angosto, una barra abajo. La sección activa va en
  rojo oscuro sobre el rojo claro (en oscuro, rosado claro sobre rojo hondo);
- las secciones salen del enum `AdminSection` (ruta, nombre, ícono), y el router arma una ruta
  por cada una;
- la navegación muestra solo las que la sesión puede abrir (`AdminSection.visibleTo`). La
  barra del teléfono necesita al menos dos y una elegida: con una sola, o en "No tienes
  acceso", no se muestra. Muestra hasta cinco destinos (`AdminShell.barDestinations`): con
  más secciones, el quinto es "Más", que abre una hoja abajo con las que no entran (y queda
  elegido cuando se está en una de ellas);
- dos secciones tienen pestañas (`PanelTabs`), así no suman destinos a la barra: Pedidos,
  "Todos los pedidos" (`/admin/pedidos`) y "Para recoger" (`/admin/pedidos/recoger`), y
  Equipo, Personas (`/admin/equipo`) y Roles (`/admin/roles`). En un teléfono van sin
  ícono, así cada nombre entra en una línea.

| Sección | Para verla | Lo que pide además |
|---|---|---|
| Inicio (`/admin`) | `stats.view` | Sus enlaces a otras secciones salen si se pueden abrir |
| Pedidos (y "Para recoger") | `orders.view` | Avanzar o cancelar, `orders.updateStatus`; la columna y los datos del cliente (y buscar por nombre en "Para recoger"), `customers.view` |
| Productos | `products.view` o `products.manage` | Crear, editar y dar de baja, `products.manage` |
| Categorías | `categories.manage` | Crear, editar (nombre, descripción y foto) y borrar las que no tienen productos |
| Inventario | `inventory.view` | "Registrar movimiento" e "Importar entrada", `inventory.adjust` |
| Promociones | `promotions.manage` | — |
| Clientes VIP | `vip.view` | Agregar y quitar, `vip.manage` |
| Recompensas | Con `rewards.view` o `rewards.deliver` (`/admin/recompensas`), en pestañas que son rutas (`RewardsTabs`, `features/admin/rewards/`; cada persona ve las que puede abrir): **Resumen**, lo del mes de la tienda (puntos dados, canjeados, vencidos y el neto de los ajustes, en `KpiCard`), los vales disponibles y los premios más canjeados; **Reglas**, la tabla con el tipo, lo que da (`describeRule`) y si está activa, y el formulario (`RewardRuleForm`) cuyos campos cambian con el tipo: compra (puntos por cada S/ y compra mínima), extra por producto o categoría (por unidad o por monto), campaña (multiplicador y fechas), hito de la cuenta y referidos, con la vigencia, "Activa" y "Borrar regla" si nunca dio puntos; **Catálogo** (`/admin/recompensas/catalogo`), los premios con su tipo, su costo, el stock y los canjes, y el formulario (`RewardItemForm`) cuyos campos cambian con el tipo (descuento fijo con su compra mínima, porcentaje con su tope, producto gratis con cuántos, premio en tienda), con los días que dura el vale, el stock y el límite por cliente, solo VIP, la vigencia, "Activo" y la foto como en las categorías (subir, cámara en Android, URL o quitar); los premios no se borran, se apagan; **Clientes**, buscar por nombre o correo, el saldo y, al tocar uno, su código, sus vales (`CustomerVouchers`, con "Anular vale" y su motivo: los puntos vuelven), sus últimos movimientos y "Dar o quitar puntos" (`PointsAdjustForm`, con un motivo de al menos 5 caracteres); **Entregar vale** (`/admin/recompensas/entregar`, con `rewards.deliver`: quien solo tiene ese permiso entra directo ahí y no ve las demás), el código que muestra el cliente (sin importar espacios ni mayúsculas), el premio, el cliente, el estado y "Marcar entregado" en un premio en tienda disponible; **Configuración**, encenderlas, los meses sin actividad o "Los puntos no vencen", el multiplicador VIP y el nombre de los puntos. Cambiar pide `rewards.manage`: sin él, todo para leer. El detalle de un pedido dice qué vale usó ("Usó el vale S/ 10 menos (−S/ 10.00)") y, entregado, cuántos puntos dio. |
| Tienda | `store.manage` | — |
| Equipo (Personas y Roles) | `staff.manage` | — |

Sin un permiso, el botón no aparece y una nota dice qué puede hacer el rol (`PanelNote`, p. ej.
"Tu rol puede ver el inventario, pero no registrar movimientos.").

| Sección | Qué hace |
|---|---|
| Inicio | Arriba, "¡Buenos días, Ana!" (o tardes, o noches, según la hora de Lima: `greetingFor`) y la fecha de hoy (`PanelGreeting`). Ventas de hoy, la semana y el mes con el ticket promedio, en tarjetas de indicador (`KpiCard`: ícono en rojo, cifra en tinta y detalle) (una venta es un pedido entregado o recogido), pedidos por estado (con Preparando y En espera de recojo), pedidos por tipo de entrega (cuántos y qué parte a domicilio y con recojo), el gráfico de ventas de los últimos 30 días (`fl_chart`, con "Ver los datos" en tabla), stock bajo, por vencer en 7 días y el top 5. Cada tarjeta carga y falla por su lado, con "Reintentar". Las tarjetas de una misma fila tienen el mismo alto (`ResponsiveGrid`). Stock bajo y Por vencer van una sobre otra, con Más vendidos al lado y del mismo alto, así no quedan huecos; en el teléfono, las tres una debajo de otra. |
| Pedidos: Todos los pedidos | Todos los pedidos, con la columna "N.º" y "Buscar por N.º" (el número exacto, `?number=`, junto con los otros filtros), un menú "Estado" ("Todos" o uno, cada uno con su punto de color) y chips por entrega ("Entrega"; "Domicilio y recojo", "Domicilio", "Recojo"; los dos filtros van al servidor) y la columna "Entrega" con su insignia (`FulfillmentBadge`). Se actualiza solo cada 30 s, así los pedidos nuevos aparecen sin tocar nada. El detalle ("Pedido N.º 1024 de Ana Quispe") muestra el cliente, la entrega (la dirección con el nombre de la guardada, su detalle y su referencia, y **Ver en Maps**: la ruta desde la tienda en Google Maps, a la ubicación que guardó el cliente o, sin ella, a la dirección en texto, con "Ubicación guardada" o "Sin ubicación: Maps busca la dirección"; sin la ubicación de la tienda, la búsqueda del lugar (`orders/maps_link.dart`); o "Recojo en tienda" con el código), las líneas con sus promociones, regalos, subtotal, descuentos y total (`OrderLines`, el mismo de Mis pedidos) y el stepper: el seguimiento con la acción del paso siguiente y "Cancelar pedido", que pide confirmación con un "Motivo (opcional)" que ve el cliente. A domicilio, el envío que se acuerda con el cliente (`AdminDeliveryFeeSection`): en qué va, "A 3.2 km · sugerido S/ 6.20" si hay estimado, "Costo del envío (S/)" (de S/ 0 a S/ 200, empieza con la sugerencia) con "Enviar al cliente", ante una contrapropuesta "Aceptar S/ 5.00", y el historial (`DeliveryFeeHistory`, con "Cliente: …"). "Confirmar" queda desactivado con "Falta que el cliente acepte el envío" hasta que esté aceptado; sin `orders.updateStatus`, todo para leer. En la tabla, bajo la entrega, en qué va el envío ("Envío por calcular", "Esperando al cliente hace 25 min", "El cliente propone S/ 5.00", "Envío S/ 6.20"). Los botones salen de `allowedNextStatuses`, que calcula el servidor con el flujo del tipo de entrega (la app no escribe transiciones), y su texto, del estado al que llevan: a domicilio, "Confirmar", "Marcar en camino" y "Marcar entregado"; con recojo, "Confirmar", "Empezar a preparar", "Marcar listo para recoger" y "Marcar recogido". Marcar recogido, o entregado un pedido a domicilio con código (`hasDeliveryCode`; los de antes se entregan directo), abre `showOrderCodeDialog`: pide el código que da el cliente (el de recojo o el de entrega) y, si el servidor dice que no coincide, el motivo sale en el mismo diálogo para corregirlo. A domicilio, con `staff.manage`, "El cliente no tiene su código" pasa a "Entregar sin código", con el motivo (al menos 5 caracteres), que queda en el pedido y en la bitácora; el detalle lo muestra ("Entregado sin código: …"). Si el servidor lo rechaza porque otra persona ya lo cambió, muestra su mensaje y trae el pedido como está. |
| Pedidos: Para recoger | Pensada para caja: los pedidos de recojo en Preparando y En espera de recojo (hasta 100 de cada estado), primero los que esperan hace más. Cada uno con el código en grande (el lector de pantalla lo deletrea), el estado, cuánto hace que está listo ("Listo hace 12 min") o que se pidió, el número del pedido, el cliente y el total. Se busca por el código (sin importar espacios ni mayúsculas), por el número o por el nombre (sin tildes; la ñ cuenta como n), y se actualiza sola cada 30 s. Con `orders.updateStatus`, el botón del paso siguiente; entregar pide el código con el mismo diálogo. |
| Productos | Buscar por nombre o SKU, filtrar por categoría, crear, editar y dar de baja; cada fila con la foto en miniatura. El stock inicial solo se pone al crear; después se cambia en Inventario. Un SKU repetido (409) se marca en su campo. **La foto:**<br>• "Subir foto" elige un archivo o una foto de la galería, y "Tomar foto" usa la cámara (solo en el teléfono). La app la achica a 1600 px antes de subirla, y el servidor la deja en 800 px.<br>• También se puede pegar la URL de una imagen: escribirla descarta la foto elegida, y elegir una foto vacía la URL.<br>• La foto elegida se sube después de guardar el producto (`PUT /products/:id/image`). Si la subida falla, el producto ya quedó guardado: el formulario lo dice y "Reintentar la foto" sube solo la foto.<br>• `PhotoPicker` (`admin/products/photo_picker.dart`) es una interfaz con su implementación sobre `image_picker`, y los tests la reemplazan. |
| Categorías | Cada una con su foto, su descripción y cuántos productos tiene, también los dados de baja (`/admin/categorias`, `AdminCategoriesScreen`; una sola petición, `GET /categories/summary`). "Nueva categoría" y, tocando una fila, el formulario: nombre, descripción (hasta 80 caracteres, con contador) y la foto, como en productos: "Subir foto", "Tomar foto" (solo en la app de Android; `photoPickerProvider`) o "O pega la URL de una imagen" (`validateImageUrl`, en `features/admin/shared/image_url.dart`; pegar una URL reemplaza la foto elegida, y elegir una foto borra la URL), con "Quitar foto" si tiene una. Guardar manda la foto que queda en `imageUrl` (la URL pegada, la subida que ya tenía o `null`): el servidor borra la subida que sobra. Si la categoría se creó pero la foto no subió, reintentar guarda sobre la misma. "Borrar categoría" pide confirmar (`confirmAction`, como el resto del panel); si tiene productos, el aviso del servidor (409) queda en el formulario. Cada cambio vuelve a pedir las categorías de la tienda. En la tienda, `CategoryCard` y `CategoryHeader` muestran la foto y la descripción (`CategoryPhoto`: sin foto, o si no carga, el bloque de su color; en el panel, con la inicial) |
| Inventario | El historial de movimientos, con "Buscar producto, SKU o pedido" (el N.º del pedido), el filtro por categoría, "Fechas" (un período de días, con la "x" para quitarlo) y chips por origen ("Origen": Todos, Pedidos o Manuales; todo va al servidor y se combina). El motivo de un movimiento de pedido sale con su número ("Pedido N.º 1024" o "Cancelación del pedido N.º 1024"). "Registrar movimiento": entrada, salida o ajuste (con signo y motivo), con un buscador de producto y cómo queda el stock antes de registrarlo. **"Importar entrada"** carga la entrada de mercadería del proveedor desde un Excel (`.xlsx`, la primera hoja):<br>• La app lee el archivo (`ReceiptFileReader`, `admin/inventory/receipt_file.dart`, con el paquete `excel`): busca los títulos Código (o SKU) y Cantidad en las primeras 10 filas, suma los códigos repetidos, salta las filas vacías e ignora las demás columnas. Hasta 500 productos y 5 MB.<br>• La vista previa la arma el servidor (`POST /inventory/receipts` con `dryRun`): cada producto con "+12" y "30 → 42", el resumen ("42 productos · 380 unidades") y, primero, los problemas con su fila ("Fila 7: No hay un producto con el código 9999"). Con problemas, "Cargar entrada" queda apagado: se corrige el archivo y se vuelve a elegir.<br>• "Cargar entrada" carga todo o nada, con la referencia opcional del proveedor en el motivo de cada movimiento. Si algo cambió desde la vista previa (un producto dado de baja), muestra el problema y no carga nada.<br>• `SpreadsheetPicker` (`admin/inventory/spreadsheet_picker.dart`, con `file_picker`) elige el archivo; los tests lo reemplazan, igual que el lector. |
| Promociones | Chips por estado, crear, editar y eliminar. Al crear se elige el producto y el "Tipo de promoción" (`PromotionType`): "Precio especial" (menor que el normal), "% de descuento" (1 a 90), "NxM" (lleva 2 a 10, paga menos), "Unidad extra" (la N.ª unidad con un % menos) o "Regalo" (cada N unidades, otro producto de regalo, elegido con el mismo buscador). Cada tipo muestra solo sus campos (`PromotionTypeFields`), validados como en el servidor, con un resumen ("Lleva 3, paga 2: una de cada 3 gratis"); al editar, el producto, el tipo y el regalo no cambian. La vigencia son días de la tienda (los dos incluidos). Cada una tiene un título opcional y una audiencia: "Todos", "Solo clientes VIP" o "Clientes elegidos" (en un teléfono, uno debajo del otro). Con "Clientes elegidos", "Buscar cliente VIP" busca por correo (`vipSearchProvider`, sobre `/vip-customers?search=`) y cada elegido queda en un chip con su "x"; hace falta al menos uno. Si se cruza con otras promociones del producto (de cualquier audiencia), el servidor responde 409 con la lista (`PromotionOverlap`) y "Se cruza con otras promociones" la muestra: "Crear igual" la guarda con `confirmOverlap` (se acumulan) y "Volver" deja el formulario abierto. La lista muestra cada una como se nombra ("2x1", "15 % menos", "Regalo: Sal 1 kg"); las exclusivas llevan la insignia VIP, y las de clientes elegidos, "Elegidos (3)". En la pestaña **Banners** (`AdminBannersScreen`), los banners de la portada en dos grupos, "Carrusel" e "Intermedio", cada uno en su orden: la miniatura (`BannerThumbnail`; sin imagen, "Sin imagen"), el nombre, a dónde lleva ("Categoría: Embutidos", "Producto: …", "Las promociones", "Búsqueda: queso", "El catálogo"), sus días ("23 – 30 nov 2026", "Desde el …", "Sin fechas") y su estado ("Activo", "Programado", "Terminado", "Apagado"); "Su destino ya no existe" en rojo si su categoría o producto ya no está. "Subir" y "Bajar" cambian el orden; "Borrar" pide confirmación. "Nuevo banner" y "Editar" abren el formulario (`BannerForm`): "Nombre", "Dónde va" (Carrusel o Intermedio), "A dónde lleva" (`StoreLinkField`: una categoría de la lista, un producto con el buscador, las promociones, una búsqueda o el catálogo), "Desde" y "Hasta" (opcionales; al revés, "La fecha Hasta no puede ser antes de Desde."), "Activo" (desactivado hasta tener la imagen de escritorio, subida o pegada) y las dos imágenes con su vista previa en su marco: la de escritorio (4:1, "Recomendado: 1920 × 480 px") y la de teléfono (4:3, 1080 × 810, opcional: sin ella, "En el teléfono se verá la de escritorio, más chica."), con "Subir", "Tomar foto" y "Quitar", y debajo "O pega la URL de la imagen de escritorio (opcional)" (o de teléfono): una URL `https://` que sirve otro sitio, así el servidor no la guarda ni la manda (`validateImageUrl`). Pegar una URL reemplaza la imagen elegida y elegir una vacía la URL; vaciarla quita la imagen; si el enlace no carga, el marco dice "No se pudo cargar la imagen". Las imágenes se suben al guardar, y las URL van con el banner. |
| Promociones: Códigos | La pestaña "Promociones | Códigos" (`/admin/promociones/codigos`, el mismo permiso). La tabla: el código (con lo que da: "2x1 en Arroz extra 5 kg"), el estado (Activo, Programado, Vencido o Pausado), la vigencia, "Activado por 47 de 100" (o "Sin límite") y en cuántos pedidos se usó; chips por estado y "Buscar código". El formulario: el texto (en mayúsculas y sin espacios al escribir; si alguien ya lo activó, no cambia), la vigencia, "Días de beneficio" (desde que cada cliente lo activa), "Límite de clientes" y "Usos por cliente" (vacío: sin límite) y, al editar, "Encendido" (un código nuevo empieza apagado: se enciende cuando tiene promociones). "Condiciones": "Compra mínima" con su monto, "Solo clientes nuevos" y "¿Quién puede activarlo?" (Todos, Solo VIP o Lista de correos, que se escriben o se pegan y quedan en chips). "Promociones que da": la lista y "Agregar promoción", que abre el formulario de promociones sin la audiencia (es la del código, `PromotionForm.promoCodeId`). En la lista de Promociones, las de un código dicen "Código VERANO-10". |
| Clientes VIP | Los correos VIP, con búsqueda y paginación: si ya tienen cuenta ("Registrado" / "Aún sin cuenta") y la fecha de alta. Con `vip.manage` agrega (un correo, validado, o varios pegados separados por coma o salto de línea, con el resumen del servidor: agregados, ya estaban y no válidos) y quita, con confirmación; sin él, la lista en modo lectura. Un VIP ve sus promociones cuando ingresa con ese correo verificado. |
| Tienda | Solo con `store.manage`. El formulario con los datos que ven los clientes al elegir recojo: nombre y dirección (obligatorios), referencia, teléfono, horario de atención e instrucciones de recojo; y la **Ubicación de la tienda** (`StoreLocationSection`), el origen de "Ver en Maps": "Usar la ubicación de este dispositivo" (estando en la tienda) u "O pega las coordenadas" como las copia Google Maps (`-12.0853, -77.0346`; mal escritas o fuera de rango: "Pega las coordenadas como -12.0853, -77.0346"; vacías, sin ubicación); y **Delivery** (`DeliveryRatesSection`), la tarifa con la que el carrito estima el envío y el trabajador ve su sugerencia: "Tarifa base (S/)" (de 0 a 100), "Por km (S/)" (de 0 a 50), "Ajuste por calles (%)" (de 100 a 300; 130 cuenta 1 km en línea recta como 1.3), "Zona habitual (km, opcional)" (de 0.5 a 50) y "Gratis desde (S/, opcional)", con la vista previa de lo escrito ("A 3 km: S/ 6.90", con `previewDeliveryCents` de `store/delivery_estimate.dart`; base y por km en 0: "Sin tarifa: el carrito dice que la tienda calcula el envío."). Y el **Aviso de arriba** (`StoreNoticeSection`): "Texto del aviso (opcional)" (hasta 120) y "A dónde lleva (opcional)" (`StoreLinkField`, como los banners); vacío, se quita. Todo se guarda con "Guardar cambios". Un campo opcional vacío se borra. Guarda con `PATCH /store` y muestra el motivo si el servidor lo rechaza. |
| Equipo: Personas | Solo con `staff.manage`. El equipo por correo, con búsqueda: el rol y el estado ("Activo", "Pendiente de registro" si todavía no creó su cuenta, "Desactivado"). Agregar uno o varios correos con un mismo rol, con el mismo formulario y resumen que los VIP (un desactivado vuelve con ese rol). "Cambiar rol" y "Desactivar" (con confirmación) en cada fila, menos en la propia. Si el servidor lo rechaza (el último Administrador), el motivo sale en un aviso o en el formulario. |
| Equipo: Roles | Solo con `staff.manage`. Los roles con cuántos permisos tienen, cuántas personas activas y si están activos. El editor es un checklist por área (Productos, Pedidos, Inventario, Promociones, Clientes VIP, Estadísticas, Tienda, Equipo) con lo que permite cada permiso; marcar uno que necesita otro (cambiar el estado de los pedidos necesita verlos) marca los dos. El rol del sistema (Administrador) se abre bloqueado. Crear, editar, desactivar y borrar; un nombre repetido o un rol con personal asignado muestran el motivo del servidor. |

Las piezas compartidas están en `features/admin/shared/`:
- `AdminTable<T>`:
  - la tabla de cada sección: columnas (`AdminColumn`), paginación ("1–20 de 54"), cargando,
    error con "Reintentar" y vacío;
  - desde 720 px de ancho es una tabla; más angosto, cada fila es una tarjeta con
    `etiqueta: valor`;
  - cada fila es un botón con su descripción para el lector de pantalla;
  - con `rowActions` (`AdminRowAction`), cada fila tiene además sus botones (p. ej.
    "Cambiar rol" y "Desactivar"), fuera de la descripción de la fila: al final en la tabla y
    abajo en las tarjetas. Con `showFor`, una acción sale solo en las filas que la tienen.
- `EmailsAddForm`: agregar uno o varios correos pegados, con el resumen del servidor
  (agregados, ya estaban, no válidos). Lo usan los clientes VIP y el equipo (con el rol como
  campo extra).
- `showAdminForm`: un formulario en un diálogo en pantallas anchas y a pantalla completa en el
  teléfono. Con `admin_form.dart` (campos de a dos, el error del servidor y los botones) y
  `ProductPicker` (el buscador de productos con autocompletado). `showRejected`: el motivo
  de una acción rechazada por el servidor, en un aviso.
- `RefreshButton`: el "Actualizar" de cada tabla; vuelve a pedir la página que se ve y, si falla,
  lo avisa sin vaciar la tabla.
- `PanelSearchField`: el buscador de cada sección (lupa y "x" para borrar). Mide 320 px y queda
  a la izquierda; en un teléfono ocupa todo el ancho.
- `FilterChips`: los chips de un filtro. En el teléfono se deslizan de lado; desde 600 px bajan
  a otra línea si no entran, porque con el mouse no se desliza de lado.
- `StatusBadge` (punto de color más texto), `VipBadge` (la insignia de lo que es solo para
  clientes VIP), `FulfillmentBadge` ("Domicilio" o "Recojo" con su ícono), `PanelTabs` (las
  pestañas de una sección, cada una con su ruta) y `confirmAction`.

Los datos van por sección en `lib/admin/<dominio>/` (modelo, repositorio HTTP con el ID token
y providers). Las tablas usan `PagedNotifier<T>`, con los filtros como argumento del provider
(family). Crear, editar y borrar pasan por el notifier, que actualiza la página sin recargar
toda la pantalla.

## Probar de punta a punta

Para presentar la app (levantar todo en modo release y un guion de demo), ver
[`docs/DEMO.md`](../../docs/DEMO.md).

Con el servidor corriendo y la config de Firebase de la plataforma. La primera vez, correr
`dart run bin/seed_dev.dart` (ver el README del servidor): deja productos, 40 pedidos de ejemplo
de los últimos 30 días (así el inicio del panel tiene ventas) y productos en las alertas.

1. `flutter run -d chrome` (o en el emulador). Crear una cuenta en **Crear una cuenta**: termina
   en `/catalogo`, con el nombre en la barra.
2. Agregar productos, abrir el carrito y confirmar el pedido: termina en `/mis-pedidos`, con el
   aviso y el pedido en "Pendiente".
3. Hacer admin a esa cuenta: en el servidor, `firstAdminEmail` en `config/passwords.yaml` con
   su correo y reiniciarlo (ver "Primer admin" en el README del servidor). El correo tiene que
   estar verificado: el aviso "Verifica tu correo" de la app manda el correo.

4. **Salir** e ingresar de nuevo: termina en `/admin`, con las ventas de los pedidos de ejemplo.
5. En **Pedidos**, abrir el pedido y avanzarlo ("Confirmar", "Marcar en camino"…). En "Mis
   pedidos", **Actualizar** anima el seguimiento hasta el estado nuevo.
6. Probar las otras secciones: crear un producto, registrar una entrada de stock y crear una
   promoción. La promoción se ve en el catálogo.

## Tests

- `test/router/route_guard_test.dart`: el guard y `routeAfterSignIn` son funciones puras; prueba
  cada ruta con cada tipo de sesión.
- `test/router/router_test.dart`: la app completa con una sesión simulada (`TestSession`), que se
  puede cambiar en medio del test.
- `test/session/session_provider_test.dart`: la sesión real con Firebase y el servidor en memoria
  (`test/fakes.dart`). El Firebase falso avisa de la cuenta nueva antes de guardar el nombre,
  como el real: así se prueba que el registro no crea la cuenta sin nombre en el servidor.
- `test/features/auth_screens_test.dart`: ingreso, registro, validación, errores, carga y salir,
  con la app completa.
- `test/users/http_user_repository_test.dart`, `test/catalog/http_catalog_repository_test.dart`,
  `test/orders/http_order_repository_test.dart` y `test/store/http_store_repository_test.dart`: cada ruta REST con un cliente HTTP simulado
  (`MockClient`): la URL, el query, el token, el body y cómo se lee la respuesta.
- `test/common/api_client_test.dart`: los errores (sin conexión, sin respuesta, 401, 5xx, el
  mensaje del servidor o su lista).
- `test/catalog/product_list_test.dart`: el catálogo página a página, por categoría, y "Ver más"
  cuando falla.
- `test/cart/`: el carrito (sumar, límites, total) y `placeOrder` (vacía el carrito solo si el
  pedido sale bien).
- `test/features/catalog_screen_test.dart`, `cart_screen_test.dart` y `checkout_test.dart`: el
  flujo de compra con la app completa:
  - filtro y URL, "Ver más", errores, detalle;
  - carrito, cantidades y quitar;
  - sin cuenta: ingresar, volver al carrito y pedir;
  - el 409, la dirección vacía;
  - recoger en tienda: los datos de la tienda (con su teléfono), el código y las opciones sin
    ícono en un teléfono;
  - `/mis-pedidos` con la entrega de cada pedido y "Actualizar" animando el seguimiento.
- `test/auth/auth_error_message_test.dart`: los mensajes de cada error de Firebase.
- `test/features/account_bar_test.dart`: la barra entra sin desbordes de 320 a 1280 px: en el
  teléfono, el menú, el logo y el carrito; en escritorio, las secciones (la actual en rojo), el
  buscador (desde 1100 px, que lleva a `/catalogo?q=`), la cuenta y el carrito.
- `test/features/store_menu_test.dart`: el menú del teléfono, con y sin cuenta, y el panel para
  el personal.
- `test/features/brand_hero_test.dart`: el titular con su parte en rojo, la franja diagonal (con
  el logo en blanco mientras no haya foto, arriba en el teléfono) y los tres sellos.
- `test/features/product_card_test.dart`: precio, promoción, el precio VIP (insignia, entrada
  de 300 ms una sola vez), "Agotado", tarjetas de igual alto y el achique de "Agregar" (que no
  ocurre con "reducir animaciones").
- `test/features/exclusive_offers_test.dart`: las ofertas de una cuenta VIP en el inicio y el
  catálogo, y que un visitante o un cliente que no es VIP no ven nada VIP (ni se piden).
- `test/features/verify_email_test.dart`: el aviso para confirmar el correo y el refresco del
  perfil al volver a la app.
- `test/features/order_tracker_test.dart`: cuánto se llena cada tramo por estado, la animación al
  avanzar (a mitad de camino y al final), cancelado y el estado como texto.
- `test/theme/theme_test.dart`: colores, contraste y fuentes del tema, también los pares del
  marcador sin foto.
- `test/features/product_photo_test.dart`: la foto subida se pide al servidor de la app y una
  URL externa tal cual; sin foto, la inicial sobre el color de su categoría, el mismo siempre.
- `test/admin/`: el panel, con repositorios en memoria y una sesión de staff, del rol que se
  pida o con justo los permisos que se pidan (`pumpPanel` en `panel_support.dart`; las
  plantillas Almacenero y Cajera en `test/support.dart`):
  - `admin_access_test.dart`: el menú y las rutas de cada rol, "No tienes acceso", los botones
    según el permiso, a dónde llega cada uno al ingresar y un rol que cambia al volver a la app;
  - `admin_repositories_test.dart`: cada repositorio del panel con `MockClient`, también la
    subida de la foto (PUT con los bytes, su tipo y el token);
  - `admin_table_test.dart` y `admin_shell_test.dart`: tabla o tarjetas según el ancho,
    paginación, estados, y la navegación (riel o barra);
  - `admin_home_test.dart`: los KPI, los pedidos por estado (con los de recojo) y por tipo de
    entrega, el gráfico (30 puntos, la tabla de datos), las alertas, el top 5 y una tarjeta que
    falla sola;
  - `admin_pickup_test.dart`: "Para recoger": el orden, el tiempo de espera, la búsqueda,
    marcar listo y entregar con el código (el error en el diálogo), los permisos y el teléfono;
  - `admin_store_test.dart`: el formulario de la tienda (lo que manda, lo obligatorio, el
    rechazo del servidor) y que solo se ve con `store.manage`;
  - `admin_orders_test.dart`, `admin_products_test.dart`, `admin_inventory_test.dart`,
    `admin_promotions_test.dart`, `admin_vip_test.dart`, `admin_team_test.dart` y
    `admin_roles_test.dart`: filtros, formularios (validación y lo que se manda), los errores
    del servidor (400, 403 y 409: el último Administrador, un rol con personal), las
    confirmaciones, lo que ve staff y lo que ve admin, y que no se desborde en 320 y 375 px;
  - `emails_test.dart`: separar los correos pegados y validarlos como el servidor.

Los tests de movimiento usan `MediaQueryData(disableAnimations: true)` para "reducir
animaciones" y `tester.hasRunningAnimations` para saber si quedó algo animándose. Flutter da por
terminada una animación en el frame siguiente a su duración: por eso avanzan un milisegundo más.

Los tests que usan el tema llaman a `useBundledFonts()` (`test/support.dart`): fuentes desde los
assets, sin red.

En Windows, además, `flutter_tester` a veces se cae solo: el archivo de tests termina con "did
not complete" y sin ningún assert fallido. En el registro de eventos de Windows figura como
access violation (0xC0000005) dentro de `flutter_tester.exe`. Pasa con cualquier archivo que use
el tema, también corriendo de a uno (`--concurrency=1`), y más con poca RAM libre o con
`flutter run` abierto.
- Es un fallo del motor de pruebas de Flutter 3.47 en Windows, no de los tests. Probé cargar las
  fuentes de a una y usar un solo archivo de fuente, y ninguna de las dos cosas lo evita.
- Si pasa, vuelve a correr ese archivo.
- En CI (Linux) no ocurre.
