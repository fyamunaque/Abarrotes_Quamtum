# Sistema Integral de Ventas y Distribución — Arquitectura y hoja de ruta

Guía técnica para el equipo. Complementa `CLAUDE.md` (que vive en la raíz del repo y es lo que lee Claude Code automáticamente). Para correr y presentar la demo: `docs/DEMO.md`.

## 1. Resumen del proyecto

Plataforma de ecommerce para una tienda de abarrotes (Neil's Food Services), con dos caras sobre un mismo servidor:

- **Tienda** — catálogo, carrito, pedidos y seguimiento para el cliente, en Android y en el navegador.
- **Panel** — gestión de pedidos, productos, inventario, estadísticas, promociones y clientes VIP para la tienda.

Las dos están en **una sola app Flutter** (`apps/client`), contra un servidor **Serverpod** en Dart (`apps/server`) con una **base de datos central**, así la tienda y el panel muestran siempre la misma información (stock, precios, estado de pedidos).

## 2. Stack y por qué

| Componente | Tecnología | Por qué |
|---|---|---|
| App (Android + web) | **Flutter** + Riverpod + go_router | Pedido del cliente: una sola base de código para Android y la web, para la tienda y el panel. |
| Servidor | **Serverpod 4** (Dart) | Pedido del cliente: el mismo lenguaje que la app, con modelos y migraciones generados. |
| Base de datos | **PostgreSQL** | Relacional, con transacciones ACID: un pedido descuenta stock y registra el movimiento a la vez. |
| Cuentas | **Firebase Auth** | Registro, ingreso y contraseñas los maneja Firebase. El servidor verifica el ID token en cada petición; los permisos del personal (roles con permisos, asignados por correo) viven en Postgres. |

## 3. Estructura del repo

```
/apps
  /server         -> Serverpod: abarrotes_server (el servidor) + abarrotes_client (generado)
  /client         -> Flutter: tienda y panel, para Android y web
/docs
  ARQUITECTURA_Y_ROADMAP.md
  DEMO.md
/.githooks        -> pre-push: bloquea el push directo a main y develop
/.github          -> CI
CLAUDE.md
```

**El servidor:** cada dominio tiene su carpeta en `apps/server/abarrotes_server/lib/src/<dominio>/`, con sus modelos `.spy.yaml`, servicio y rutas. Las rutas REST corren en el servidor web de Serverpod (puerto 8082):

- `users`: `GET /users/me` devuelve el usuario del Firebase ID token (con `isVip`, su rol de personal y sus permisos) y la primera vez lo crea. `PATCH /users/me` guarda el celular, el DNI (opcional, único) y la aceptación de los términos y la política de privacidad (qué versión y cuándo). Para pedir (`POST /orders`) la cuenta necesita el correo confirmado, el celular y los términos vigentes (`common/customer_requirements.dart`, compartido con `orders`). `GET /customers` (`customers.view`): el listado de clientes para el panel. La **libreta de direcciones** (`CustomerAddress`) también vive en `users`: `GET`/`POST /users/me/addresses` y `PATCH`/`DELETE /users/me/addresses/:id` (con la cuenta), hasta 10 por cliente, cada una Casa, Trabajo u Otra (con su nombre), con el departamento, la referencia y la ubicación del GPS opcionales, y exactamente una principal si hay alguna; la dirección de texto del perfil, si había, entra una vez como Casa. `orders` la lee por una interfaz (`DeliveryAddresses`), sin importar el dominio.
- `staff`: roles y permisos del personal. Un catálogo de permisos (`Permission`), roles editables más el Administrador de sistema, el personal por correo (con el correo verificado) y una bitácora. Cada ruta del panel pide su permiso (`guards.require`), nunca solo "ser del personal": un test compara cada ruta con su permiso. `/staff/*` (`staff.manage`) los administra.
- `categories` y `products`: lectura pública; escritura con `categories.manage` y `products.manage`. Cada producto trae su precio por unidad para quien mira (`unitPrice`, con el precio especial y los %) y las promociones vigentes que puede usar (`promotions`; las de un código no: se ven en el carrito y en "Mis códigos"). La foto de un producto se sube (`PUT /products/:id/image`), se guarda procesada (800 px, JPEG, sin metadatos) en el almacenamiento de Serverpod, que por defecto es la propia base, y se sirve en `/images/products/...`; también vale una URL externa.
- `promotions`: CRUD con `promotions.manage`, con el estado según la fecha y la audiencia (`everyone`, `vip` o `selected`: solo los VIP elegidos); `GET /promotions/active`, pública, con las vigentes que el cliente puede usar. Cinco tipos (`type`): precio especial, % de descuento, NxM (2x1, 3x2…), unidad extra con descuento y regalo de otro producto. Las de un producto se acumulan (si una nueva se cruza con otras, 409 con la lista y `confirmOverlap` para crearla igual), y el motor de cobro por línea (`promotion_engine.dart`) las aplica en un orden fijo. Lo usan `POST /orders`, el catálogo y `POST /orders/quote` (la cotización del carrito, sin guardar nada).
- `promo_codes`: los códigos promocionales con el texto que elige el administrador (`/promo-codes`, con `promotions.manage`): vigencia, días de beneficio desde que cada cliente lo activa, límite de clientes y de pedidos por cliente, y condiciones opcionales (compra mínima, solo clientes nuevos, solo VIP o una lista de correos). Sus promociones son las de audiencia `code`. Los clientes los activan (`POST /promo-codes/redeem`, con el correo confirmado) y ven los suyos (`GET /promo-codes/mine`). Le dice a `promotions` qué códigos activó cada cliente por la interfaz `CodeBenefits`; el pedido anota un uso de cada código que le ahorró algo (cancelarlo lo devuelve).
- `vip`: la lista de clientes VIP por correo (`/vip-customers`): se ve con `vip.view` y se modifica con `vip.manage`. Es VIP quien tiene su correo en la lista **y** verificado en Firebase. Las reglas de audiencia se inyectan, así un segmento nuevo (p. ej. mayoristas) no toca el resto del código: ver `apps/server/README.md`. Al crear una promoción VIP que ya rige, avisa por push (FCM HTTP v1, token por token) a los VIP con el correo verificado, sin bloquear la creación.
- `store`: los datos de la tienda (nombre, dirección, referencia, teléfono, horario e instrucciones de recojo, y su ubicación: el origen de "Ver en Maps") y la tarifa del delivery (base, por km, el ajuste por calles, la zona habitual y desde cuánto es gratis), un solo registro. `GET /store` es público; editarlos pide `store.manage`.
- `rewards`: las recompensas. Puntos por compras (con extras por producto o categoría, campañas y el multiplicador VIP), hitos de la cuenta (crearla, completarla, el primer pedido), referidos y ajustes del personal, con vencimiento por inactividad. Lleva su libro de movimientos (`RewardPointEntry`) y el saldo de cada cliente (`RewardAccount`). Se entera de los pedidos entregados por `OrderEvents` y de las cuentas por `AccountEvents`; los clientes ven lo suyo en `/rewards/me`, y el panel configura todo con `rewards.view` y `rewards.manage`.
- `push` (infraestructura): el envío con FCM. Los dispositivos se registran en `PUT /users/me/devices`. Lo usan los avisos de promociones VIP y los de cambio de estado de cada pedido (al dueño, con un texto según el tipo de entrega: "Tu pedido está listo para recoger en tienda, tu código es …"), sin bloquear el cambio si el envío falla.
- `inventory`: movimientos de stock (registrarlos pide `inventory.adjust`; verlos y las alertas, `inventory.view`) (entrada, salida y ajuste con signo) que actualizan `currentStock` en una transacción con la fila bloqueada, su historial (cada movimiento de un pedido, vinculado a él; se filtra por origen, categoría, fechas y se busca por producto, SKU o N.º de pedido), y alertas de stock bajo y de productos por vencer.
- `orders`: del lado del cliente, `POST /orders` (cobra con el motor de promociones, también las de los códigos que activó el cliente, nunca el precio que manda la app, y avisa en `priceChanges` si el total de una línea difiere del de la cotización), `POST /orders/quote` (la cotización del carrito, sin guardar ni gastar usos) y `GET /orders/mine` (con búsqueda por N.º o producto y filtros por estado, tipo de entrega y fechas); para el panel, `GET /orders` (`orders.view`) con filtros (también por tipo de entrega) y `PATCH /orders/:id/status` (`orders.updateStatus`) con el patrón State (una clase por estado en `lib/src/orders/states/`) y el flujo de cada tipo de entrega como Strategy (`lib/src/orders/fulfillment/`). A domicilio o con recojo en tienda: recoger en caja pide el código del cliente, y entregar a domicilio, el código de entrega que el cliente le da al repartidor (sin él, solo quien administra la tienda, con el motivo en la bitácora). A domicilio, `POST /orders` recibe `addressId` (sin él, la principal; sin ninguna, 400 "Agrega una dirección de entrega") y el pedido guarda una copia de la dirección (el texto, el nombre de su tipo, el detalle, la referencia y la ubicación): editarla o borrarla después no cambia los pedidos hechos. Una app anterior que manda `deliveryAddress` en texto sigue funcionando. **El envío acordado** (`delivery_fee_service.dart` y `delivery_fee_routes.dart`): `POST /orders/quote` devuelve `delivery` (el estimado a la dirección, con la distancia por calles, gratis desde cierto monto, y si queda fuera de la zona). Un pedido a domicilio con una dirección guardada nace con el envío `toQuote`; el personal propone el costo (`POST /orders/:id/delivery-fee`, de S/ 0 a S/ 200) y el cliente acepta, propone otro monto con un comentario (hasta 3 veces), o cancela o pasa a recojo (`/delivery-fee/accept|counter|reject`); el personal puede aceptar su propuesta (`/delivery-fee/accept-counter`). Aceptado, se suma al total; confirmar un pedido a domicilio pide el envío aceptado. Cada propuesta queda en `DeliveryFeeOffer`, y los avisos van por push. Cancelar acepta un motivo (`cancelReason`) que ve el cliente.
- `stats` (`stats.view`): resumen (con pedidos por estado y por tipo de entrega), ventas por día, más vendidos, stock bajo y por vencer. Una venta cuenta al completarse: pedidos entregados o recogidos (`delivered`). Cada reporte es una estrategia (`ReportProvider`).

El ID token se verifica en `lib/src/auth/`: firma RS256 con las llaves públicas de Google (cacheadas), `iss`, `aud` y vigencia. Arranque, `passwords.yaml` y primer admin: `apps/server/README.md`.

**Regla de stock de pedidos:** `POST /orders` descuenta el stock al crear el pedido (en `pendingConfirmation`) y registra un movimiento `outgoing`; pasar el pedido a `cancelled` lo devuelve con un movimiento `incoming`. Todo dentro de una transacción, con los productos bloqueados en orden: dos pedidos simultáneos por la última unidad no se pisan ni se traban.

**La app:** una carpeta por sección en `apps/client/lib/features/`, los datos detrás de repositorios con Riverpod, y rutas con go_router. Detalle (tema, rutas, panel, tests): `apps/client/README.md`.

**La marca:** el logo del tenedor ("NEIL'S / FOOD SERVICE'S"), el rojo `#C8281E` sobre fondo hueso, Poppins en títulos e Inter en el texto, y una tienda que le habla a negocios (restaurantes, fast foods, cocinas). Los colores y las fuentes salen solo de `lib/theme/`; el logo y los íconos de la app, de `apps/client/brand/logo.jpg` con `flutter test tool/brand_assets_test.dart`. Las piezas de la marca (la franja diagonal, el producto en lista y en tarjeta, la barra fija del carrito, el menú de la tienda) se ven juntas en `/vitrina`. Especificación: `docs/superpowers/specs/2026-11-05-nueva-marca-design.md`.

## 4. Modelo de datos

Los `.spy.yaml` del servidor son la fuente de verdad: `User` (con `firebaseUid`, el celular, el DNI opcional y la versión de los términos que aceptó), `Role`, `StaffMember` y `AuditLog` (los permisos del personal, con el enum `Permission`), `Category` (con su descripción y su foto), `Product` (con stock actual, stock mínimo y vencimiento), `InventoryMovement` (con el pedido que lo originó, si viene de uno), `Supply` (insumos generales), `Order` con su `OrderStatus` (y su subtotal, descuento y total), `OrderItem` (con su precio normal, lo cobrado, si es un regalo y la foto de las promociones aplicadas), `Promotion` (con su `PromotionType` y los campos de cada tipo, su `PromotionAudience`, un título opcional y, si es de clientes elegidos, sus `PromotionRecipient`; si es de un código, su `PromoCode`), `AppliedPromotion` (la foto de una promoción aplicada a una línea, guardada en el ítem), `PromoCode` (el texto, la vigencia, los días de beneficio, los límites y las condiciones, con sus `PromoCodeAllowedEmail`), `PromoCodeRedemption` (un código activado por un cliente) y `OrderPromoCodeUse` (un pedido que usó un canje), `VipCustomer` (correo único normalizado, activo o dado de baja, y quién lo agregó) y `StoreSettings` (los datos de la tienda y la tarifa del delivery: un solo registro), `DeliveryFeeOffer` (las propuestas del envío de un pedido).

- **Estados de pedido y tipos de entrega:** cada pedido es a domicilio (`delivery`, por defecto) o de recojo en tienda (`pickup`, con un `pickupCode` de 6 caracteres sin 0/O/1/I, único). Los pedidos a domicilio llevan un `deliveryCode` del mismo tipo, que ve solo el cliente (los de antes no tienen y se entregan sin él), y `deliveredWithoutCodeReason` si se entregaron sin el código. A domicilio: `pendingConfirmation → confirmed → outForDelivery → delivered`; con recojo: `pendingConfirmation → confirmed → preparing → readyForPickup → delivered` ("recogido", con el código del cliente). En los dos, `cancelled` es la ruta alterna hasta antes de entregar. El flujo de cada tipo es un Strategy (`FulfillmentFlow`) que consultan los estados (State); el JSON trae `allowedNextStatuses`. Cada pedido lleva además su `number`, el que se le dice al cliente ("Pedido N.º 1024"): correlativo desde 1001, lo pone el servidor al crearlo con un bloqueo de Postgres en la transacción (`nextOrderNumber`), y el índice único queda de respaldo.
- **Montos en céntimos enteros** (`priceCents`, `totalCents`, `unitPriceCents`, `promoPriceCents`), porque Serverpod no tiene tipo decimal. En el JSON viajan como texto (`"4.5"`).
- Enums en camelCase. Movimientos: `incoming`, `outgoing`, `adjustment` (`in` es palabra reservada de Dart).
- Ids UUID v7, tablas en plural (`users`, `orders`, …) y claves foráneas `ON DELETE RESTRICT ON UPDATE CASCADE`.

Lo normal es que el modelo crezca (por ejemplo, el historial de precios). Para cambiarlo: editar el `.spy.yaml`, correr `serverpod generate` y `serverpod create-migration`, y commitear la migración. Nunca editar la base a mano.

## 5. Hoja de ruta

**Hecho:**

- **Fundamentos:** el repo, el CI, PostgreSQL, el servidor Serverpod con el modelo completo y su migración inicial, y la verificación del Firebase ID token con los guards por permiso.
- **Tienda (cliente):**
  - registro e ingreso con Firebase, y "¿Olvidaste tu contraseña?" (el enlace de Firebase para crear una nueva); crear una cuenta pide una contraseña fuerte, el celular, el DNI (opcional) y aceptar los términos y la política de privacidad, y para pedir hace falta el correo confirmado ("Mi cuenta" completa lo que falte);
  - catálogo con búsqueda y categorías (con su foto y su descripción), y detalle de producto;
  - en la portada, las pestañas Frecuentes (lo que más pide la cuenta, `GET /products/frequent`), Sugeridos (lo más vendido, `GET /products/suggested`; sin ventas recientes, lo más nuevo) y Promos;
  - carrito guardado en el dispositivo; a domicilio, el ticket con el envío estimado a la dirección elegida ("lo confirma la tienda"), "lo calcula la tienda" o, fuera de la zona, el aviso;
  - en "Mis pedidos", el envío que se acuerda con la tienda: aceptar, negociar (hasta 3 veces, con un comentario), cancelar o pasar a recojo, con el historial; mientras no está acordado, el total dice "+ envío por confirmar";
  - "Mis direcciones" (`/mis-direcciones`, desde Mi cuenta): Casa, Trabajo u otras con su nombre, con el departamento, la referencia y "Usar mi ubicación actual"; la principal primero. En el carrito, a domicilio, la tarjeta con la elegida o la principal y "Cambiar"; sin ninguna, el formulario en el carrito;
  - pedido a domicilio o para recoger en tienda (con la dirección, el horario y las instrucciones de la tienda), y "Mis pedidos" con el seguimiento de cada uno según su tipo, la búsqueda (N.º o producto) y los filtros por estado, entrega y fechas; con recojo, el código en grande para mostrar en caja y el aviso de "listo para recoger", y a domicilio, el código de entrega para dárselo al repartidor.
- **Panel:**
  - inicio con ventas de hoy, la semana y el mes (lo entregado o recogido), ticket promedio, pedidos por estado y por tipo de entrega, gráfico de 30 días, stock bajo, por vencer y top 5;
  - pedidos con el stepper de estado, actualización automática y el filtro y la columna "Entrega" (domicilio o recojo); los botones salen de `allowedNextStatuses`, y marcar recogido o entregado pide el código del cliente (a domicilio, quien administra la tienda puede entregar sin él, con el motivo);
  - "Para recoger", pensada para caja: los pedidos de recojo en preparación o en espera, con el código en grande, cuánto hace que están listos y la búsqueda por código o nombre;
  - tienda (solo con `store.manage`): los datos que ven los clientes al elegir recojo, la ubicación de la tienda (con el GPS del dispositivo o pegando las coordenadas de Google Maps) y la tarifa del delivery, con la vista previa del costo;
  - el envío de cada pedido a domicilio: en la lista, en qué va ("Envío por calcular", "Esperando al cliente hace 25 min", "El cliente propone S/ 5.00"); en el detalle, "A 3.2 km · sugerido S/ 6.20", el costo con "Enviar al cliente", "Aceptar S/ 5.00" ante una contrapropuesta y el historial; "Confirmar" espera al envío aceptado y cancelar pide un motivo opcional;
  - en el detalle de un pedido a domicilio, la dirección con su detalle y su referencia, y "Ver en Maps": la ruta desde la tienda a la ubicación del cliente o, sin ella, a su dirección;
  - categorías (con `categories.manage`): crear, editar el nombre, la descripción y la foto (se sube, se toma con la cámara del teléfono o se pega una URL; o se quita), y borrar las que no tienen productos;
  - productos (con su foto: se sube desde el panel, o se toma con la cámara del teléfono, o se pega una URL), inventario (entradas, salidas y ajustes, y el historial con búsqueda por producto, SKU o N.º de pedido y filtros por origen, categoría y fechas) y promociones;
  - clientes VIP: la lista con búsqueda; admin agrega (uno o varios pegados) y quita, staff solo la ve;
  - equipo (solo con `staff.manage`): las personas por correo con su rol y estado (agregar uno o varios con un rol, cambiar el rol, desactivar) y los roles con un checklist de permisos por área; el Administrador se ve bloqueado;
  - cada sección y cada botón según los `permissions` de `/users/me` (lo demás, "No tienes acceso a esta sección"), y al ingresar cada uno llega a su sección: la Cajera a Pedidos, el Almacenero a Inventario. Un rol que cambió rige al volver a la app, sin cerrar sesión.
- **Roles y permisos del personal:** en el servidor, permisos por rol, el Administrador de sistema, las plantillas Almacenero y Cajera, el personal por correo, la bitácora y las reglas para no quedarse sin administrador; en el panel, las pestañas Personas y Roles de la sección Equipo, solo con `staff.manage`.
- **Clientes VIP:** en el servidor, la lista de VIPs, promociones para todos o solo VIP, el catálogo y los pedidos con el precio de cada cliente; en el panel, la sección `/admin/clientes-vip` y la audiencia (todos, VIP o clientes VIP elegidos, con un buscador por correo) y el título en el formulario de promociones; en la tienda, el precio VIP en el catálogo, las "Ofertas exclusivas", el carrito como estimación con el precio final al pedir, el refresco del perfil sin cerrar sesión y el aviso para verificar el correo.
- **Promociones por tipo:** en el servidor, los cinco tipos, el motor de cobro por línea, el aviso de cruce y la cotización del carrito (`POST /orders/quote`); en el panel, el formulario con el tipo y sus campos y el aviso "Se cruza con otras promociones" ("Crear igual"); en la tienda, las insignias del catálogo ("2x1", "+ regalo") y su explicación en el detalle, el carrito con la cotización (lo que ahorra cada línea, los regalos, los avisos y "Subtotal" y "Descuentos", 400 ms después del último cambio, con la estimación si falla) y el detalle del cobro en "Mis pedidos" y en el panel.
- **Nueva marca:** el logo, el rojo, Poppins y el mensaje para negocios en toda la tienda y el panel: portada con el titular, los sellos, las categorías y la banda de promociones; producto en lista (teléfono) y en tarjeta (escritorio) con el código, la cinta de la promoción, el stock solo como aviso, la cantidad, el total en una pastilla y "Agregar" o "Editar"; la barra fija del carrito en el teléfono; "Promociones" (el catálogo en promoción); el menú de la tienda en el teléfono; el ingreso con el panel rojo; en el panel, el menú ancho, el saludo y las tarjetas de indicador.
- **Modo oscuro:** "Sistema", "Claro" u "Oscuro", a elección de cada persona, en la tienda y en el panel (en el teléfono, en el menú de la tienda; en escritorio, el botón "Apariencia" de la barra). La elección se guarda en el dispositivo y la app arranca en su modo, sin destello blanco en la web ni en Android. Los colores salen de una paleta por rol (`NeilsPalette`, clara y oscura), y un test impide que una pantalla use las constantes de la marca. Especificación: `docs/superpowers/specs/2026-11-08-modo-oscuro-y-mostrador-design.md`.
- **Mostrador de abasto (el rediseño de la tienda):** el claro casi blanco con tarjetas de borde fino, el rojo de los textos más hondo y movimiento sin rebotes; los productos en filas en el teléfono y en tarjetas que responden al mouse en escritorio, con la etiqueta de mercado en lugar de la cinta; la foto que viaja al detalle; la portada con el titular para restaurantes y cafeterías, el horario de la tienda, la franja de la campaña del día y el pie; el detalle con la foto a todo el ancho en el teléfono; el carrito con su ticket; Mis pedidos con la lista y el pedido lado a lado desde 1100 px. El panel toma los mismos tokens, con el menú sobre el panel cálido. Especificación: `docs/superpowers/specs/2026-11-08-modo-oscuro-y-mostrador-design.md`.
- **Recompensas, los puntos:** en el servidor, el dominio `rewards` (las reglas de compra, extras por producto o categoría, campañas, hitos de la cuenta y referidos; el libro de movimientos, el vencimiento por inactividad y el multiplicador VIP), los puntos al entregarse un pedido (y su estimación en la cotización) y los ajustes del personal con motivo y en la bitácora; en la tienda, "Mis recompensas" (el saldo, el historial y el código para invitar), el código de invitación al registrarse y los puntos en el carrito y en Mis pedidos; en el panel, la sección Recompensas con el resumen, las reglas, los clientes y la configuración. En el servidor, además, los canjes: el catálogo de premios (descuento fijo o por porcentaje, producto gratis y premio en tienda, con foto, stock, límite por cliente y solo VIP), canjear con la cuenta y el premio bloqueados, el vale en la cotización y en el pedido (después de las promociones, con su devolución si se cancela el pedido) y entregar premios en tienda por código y anular vales con su devolución de puntos. En la tienda, los premios y "Mis vales" en Mis recompensas, y "Usar un vale" en el carrito, con el descuento en su propia línea del ticket o el regalo entre las líneas; en el panel, las pestañas Catálogo (con la foto como en categorías) y Entregar vale (con `rewards.deliver`, que abre solo esa pestaña), los vales en la ficha del cliente con "Anular vale" y el vale en el detalle del pedido. Especificación: `docs/superpowers/specs/2026-11-13-recompensas-design.md`.
- **Códigos promocionales:** en el servidor, el dominio `promo_codes` (el texto que elige el administrador, la vigencia, los días de beneficio, los límites de clientes y de usos, y las condiciones: compra mínima, solo clientes nuevos, solo VIP o una lista de correos), la activación con el mismo 404 para cualquier código que no sirve, los usos por pedido (cancelarlo los devuelve) y las promociones del código en el cobro, que se aplican solo si bajan el total; en el panel, la pestaña "Códigos" de Promociones, con sus promociones; en la tienda, "Mis códigos" en Mi cuenta y "¿Tienes un código?" en el carrito.
- **Direcciones y envío acordado:** la libreta de direcciones del cliente (Casa, Trabajo u otras, con el GPS), el pedido con la copia de la dirección, "Ver en Maps" desde la tienda, la tarifa del delivery con su estimado y el envío que acuerdan la tienda y el cliente (propuesta, contrapropuesta, aceptar, cancelar o pasar a recojo), con sus avisos push. Especificación: `docs/superpowers/specs/2026-11-18-direcciones-y-envio-design.md`.
- **Para la demo:**
  - datos de ejemplo (`dart run bin/seed_dev.dart`, con `--reiniciar` para fechas hasta hoy);
  - la app web en release;
  - un teléfono Android por cable USB (ver `docs/DEMO.md`).

**Pendiente:**

1. **Del cliente, para la marca:** el logo original en SVG o PNG transparente (se reemplaza `brand/logo.jpg` y se vuelve a correr el generador) y las fotos grandes con derecho de uso (portada, banda de promociones; se activan en `BrandImages`).
2. **Probar la app en teléfonos Android reales**, de varias marcas y gamas.
3. **Avisos push en la app** (el servidor ya los manda): `firebase_messaging`, pedir el permiso
   de notificaciones, registrar el token con `PUT /users/me/devices` (y quitarlo al salir), en la
   web la clave VAPID y el service worker, y abrir el producto al tocar el aviso. Para que salgan,
   configurar la cuenta de servicio en el servidor (`apps/server/README.md`, "Avisos push").
4. **Publicar:** servidor y PostgreSQL en Railway o Render, la web en Vercel y la app en Google Play.
5. **Negocio real:**
   - pasarela de pago;
   - notificaciones (push o email) de cambio de estado.

   Si formalizan el negocio en Perú y superan los umbrales de SUNAT, van a necesitar emitir comprobantes electrónicos: eso se integra vía un proveedor como Nubefact, no se construye desde cero.
6. **Más gestión en el panel:**
   - el listado de clientes (el servidor ya tiene `GET /customers`);
   - categorías;
   - insumos;
   - exportar a CSV;
   - gráficos por rango de fechas.

**Historia:** el proyecto empezó con una app Kotlin, una web Next.js (tienda y panel) y una API NestJS con Prisma. Por pedido del cliente se pasó todo a Dart y Flutter. Lo que la web tenía y Flutter no (la búsqueda, el carrito guardado, las 9 categorías, los títulos de pestaña) se pasó antes de retirarla. Ese código sigue en el historial de git y en las ramas viejas de GitHub.

## 6. Flujo de trabajo con el equipo y con Claude Code

- **Git**: `main` estable, `develop` como rama de integración, una rama `feature/<nombre>` por tarea. Pull request antes de mergear a `develop`, aunque sea entre ustedes mismos — obliga a revisar el diff.
  - El repo es privado en el plan gratuito de GitHub, que no permite proteger ramas. En su lugar, el hook `.githooks/pre-push` bloquea en cada clon el push directo a `main` y `develop`. Se activa una vez por clon con `git config core.hooksPath .githooks`. Es una barrera contra descuidos, no una restricción real: `git push --no-verify` la salta. Si pasan a GitHub Pro, configuren además la protección de ramas con PR y CI obligatorios.
- **Tareas**: con un equipo tan chico, GitHub Projects (gratis, ligado directo a los issues del repo) alcanza — no hace falta Jira/Trello aparte.
- **Cada quien con Claude Code en su propia rama**, para no pisarse cambios en el mismo archivo a la vez.
- Empiecen cada sesión de Claude Code en la carpeta raíz del repo (para que cargue `CLAUDE.md`), y usen `/clear` al pasar de una tarea a otra sin relación.
- Para algo grande (nueva entidad, integración de pagos, cambio de arquitectura), pídanle a Claude Code que primero les muestre el plan antes de escribir código.
- Revisen el diff antes de aceptar — sobre todo en los `.spy.yaml` y las migraciones, porque un cambio ahí afecta a la tienda y al panel a la vez.

## 7. Herramientas complementarias

- **Probar el servidor mientras se desarrolla**: Insomnia o Postman, o `curl` (ver los ejemplos de `apps/server/README.md`).
- **CI**: GitHub Actions en cada pull request y push a `develop` y `main` (`.github/workflows/ci.yml`), con dos jobs en paralelo:
  - Serverpod, con PostgreSQL efímero: formato, análisis, tests, migraciones y arranque del servidor con un chequeo de 401.
  - App Flutter: formato, análisis, tests y build web.
- **Hosting**: servidor + PostgreSQL en Railway o Render (planes gratuitos o baratos alcanzan para empezar), la web de Flutter en Vercel, app en Google Play Console (pago único de $25).
- **Pagos** (para negocio real en Perú): Culqi o Izipay son las opciones locales más simples de integrar (tarjetas, y Culqi soporta Yape); Mercado Pago es la alternativa regional.
- **Diseño de pantallas** (opcional): si quieren mockups antes de programar, Figma tiene plan gratuito suficiente para un equipo de 2-3.
