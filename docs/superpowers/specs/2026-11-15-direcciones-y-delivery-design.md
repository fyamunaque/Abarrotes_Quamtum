# Direcciones guardadas y costo del delivery: especificación

## Qué se busca

Hoy el delivery no cobra nada y la dirección es un texto que se escribe en cada pedido. Se busca:

- **Que el cliente guarde sus direcciones,** como en las apps de entregas de comida (Rappi,
  PedidosYa, Uber Eats): Casa, Trabajo y otras, con su detalle, su referencia y su ubicación, y
  elegir una al pedir.
- **Que la tienda cobre el delivery según la distancia,** con una fórmula que el administrador edita
  en el panel: una tarifa base, un precio por kilómetro, un límite de kilómetros y un monto desde
  el que el envío es gratis.
- **Que el cliente vea lo que paga antes de pedir:** el envío en el ticket del carrito, en el total
  y en el pedido.

## Decisiones

| Tema | Decisión |
|---|---|
| Direcciones | Una libreta por cliente (hasta 10), con tipo (Casa, Trabajo u Otra con nombre), dirección, detalle, referencia, ubicación opcional y una principal |
| Cómo se mide la distancia | Con la ubicación GPS guardada en la dirección ("Usar mi ubicación actual" estando ahí), en línea recta desde la tienda y multiplicada por un ajuste por calles. Sin mapas ni servicios de pago |
| La fórmula | Tarifa base + S/ por km, redondeada hacia arriba a 10 céntimos; un máximo de km (más lejos no se entrega) y gratis desde un monto opcional |
| Sin ubicación | Se cobra la tarifa máxima: la del límite de km |
| Notificar al cliente | Verlo antes de pedir: el envío en el ticket y el total; si cambia entre la cotización y el pedido, el pedido lo avisa |
| Arquitectura | Las direcciones en el dominio `users`; la configuración del delivery en `store`; el cobro en `orders`, que recibe las dos por interfaces |
| Entrega | Dos PR encadenados sobre `feature/recompensas-canjes`: primero las direcciones, después el costo del delivery |

## Las direcciones guardadas

### Qué guarda cada una

`CustomerAddress`:

| Campo | Qué es |
|---|---|
| `kind` | `home` (Casa), `work` (Trabajo) u `other` (Otra) |
| `name` | Solo en `other`: un nombre propio, hasta 30 caracteres ("Casa de mamá") |
| `line` | La calle y el número, hasta 120 caracteres. Obligatoria |
| `details` | Departamento, piso o interior, hasta 60 caracteres. Opcional |
| `reference` | Cómo encontrarla, hasta 120 caracteres ("Portón verde, frente al parque"). Opcional |
| `latitude`, `longitude` | La ubicación, opcional. Las dos juntas o ninguna |
| `isDefault` | La principal: la que el carrito elige primero. Siempre hay exactamente una si hay alguna |
| `createdAt`, `updatedAt` | — |

- **Hasta 10 por cliente.** La 11.ª es 409 "Ya tienes 10 direcciones: borra una para agregar otra".
- **La primera** queda como principal. Marcar otra como principal desmarca la anterior.
- **Borrar la principal** pasa la marca a la más nueva de las que quedan.
- **La ubicación** se guarda con "Usar mi ubicación actual" en el formulario, estando en ese lugar.
  Se puede agregar o actualizar después.

### La dirección de antes

`User.address` (un texto que hoy solo llena el seed y que el carrito propone) pasa a la libreta: la
primera vez que el cliente abre sus direcciones sin tener ninguna, si tiene `User.address`, se crea
"Casa" con ese texto, sin ubicación y como principal, y `User.address` queda en null para no
volver a crearla.

### Dónde se usan

- **Mi cuenta › Mis direcciones** (`/mis-direcciones`): la lista con el ícono de su tipo, la
  dirección, el detalle y si tiene ubicación ("Ubicación guardada" o "Sin ubicación: se cobra la
  tarifa máxima"). "Agregar dirección", y en cada una "Editar", "Borrar" y "Marcar como principal".
- **El formulario:** el tipo (Casa, Trabajo, Otra), el nombre si es Otra, la dirección, el detalle,
  la referencia y "Usar mi ubicación actual". El botón pide el permiso de ubicación; si no se da o
  el GPS no responde, lo dice y la dirección se puede guardar igual, sin ubicación.
- **En el carrito, con "Entrega a domicilio":** en lugar del campo de texto, una tarjeta con la
  dirección elegida ("Casa · Av. Arequipa 123, dpto 402") y **Cambiar**, que abre la lista con
  "Agregar dirección". Se elige primero la principal. Sin direcciones, el formulario aparece ahí
  mismo y la dirección queda guardada.
- **El pedido guarda una copia:** la dirección, el detalle, la referencia, el nombre de su tipo y la
  ubicación. Editarla o borrarla después no cambia los pedidos hechos.

## El costo del delivery

### Lo que edita el administrador

En el panel, en **Tienda** (`store.manage`), una sección "Delivery". Se guarda en `StoreSettings`:

| Campo | Qué es |
|---|---|
| `latitude`, `longitude` | La ubicación de la tienda: "Usar la ubicación de este dispositivo" (estando en la tienda) o pegar las coordenadas que da Google Maps (`-12.0853, -77.0346`) |
| `deliveryBaseCents` | La tarifa base, de S/ 0 a S/ 100 |
| `deliveryPerKmCents` | Lo que suma cada km, de S/ 0 a S/ 50 |
| `deliveryMaxMeters` | El límite: más lejos no se entrega. De 0.5 a 50 km, en el panel en km con un decimal. Obligatorio si hay precio por km |
| `deliveryRoadFactorPercent` | El ajuste por calles: 130 por defecto (1 km en línea recta cuenta como 1.3), de 100 a 300 |
| `freeDeliveryFromCents` | Gratis desde este monto. Opcional |

La sección muestra una vista previa con la configuración que está en el formulario: "A 3 km: S/ 6.90
· en el límite (7 km): S/ 12.10".

### El cálculo

Solo en el servidor, en una función pura (`orders/delivery_fee.dart`):

1. **La distancia:** en línea recta entre la tienda y la ubicación de la dirección (fórmula del
   haversine), por `deliveryRoadFactorPercent`.
2. **Más lejos que el límite:** no se entrega.
3. **La tarifa:** `deliveryBaseCents` + km × `deliveryPerKmCents`, redondeada hacia arriba a 10
   céntimos.
4. **Sin la ubicación de la dirección:** se cobra la del límite de km, y el envío queda marcado como
   estimado.
5. **Gratis** si lo que se paga por los productos (después de las promociones y del vale) llega a
   `freeDeliveryFromCents`.

Casos de la configuración:

- **Sin tarifa base ni precio por km:** el delivery no cobra nada ni tiene límite, como hoy.
- **Sin la ubicación de la tienda:** se cobra solo la tarifa base, sin límite de km.
- **Con recojo en tienda:** no hay envío.

### En el pedido

- **El total** suma el envío: `totalCents` = lo de los productos + `deliveryFeeCents`.
- **Lo que no toca el envío:** los puntos de recompensas se calculan sin el envío, y los vales, los
  códigos y las promociones no lo descuentan.
- **Fuera de zona:** pedir a domicilio es 400 "Quedas a 9.2 km: llevamos hasta 7 km. Puedes recoger
  en tienda.".
- **Si la tarifa cambió** entre la cotización y el pedido (el carrito manda el envío que mostraba,
  `shownDeliveryFee`), se cobra la vigente y el pedido trae el aviso "El envío cambió: se cobró
  S/ 6.10 (mostraba S/ 5.60).".

### Lo que ve el cliente

- **El ticket del carrito:**
  - "Envío: S/ 6.20" en su propia línea, o "Envío gratis";
  - sin ubicación, "Envío: S/ 12.10" y la nota "Es la tarifa máxima: guarda la ubicación de tu
    dirección para pagar según la distancia";
  - con "gratis desde", "Te faltan S/ 12.40 para el envío gratis".
- **Fuera de zona:** el aviso, y "Confirmar pedido" desactivado para domicilio, con la sugerencia
  de recoger en tienda.
- **Mis pedidos:** el envío en el detalle del pedido.

### Lo que ve el personal

En el detalle de un pedido a domicilio: la dirección con su detalle y su referencia, el envío
cobrado y, para el repartidor, la distancia y la ubicación, seleccionable para pegarla en Google
Maps ("A 3.2 km · -12.0853, -77.0346").

## Arquitectura

### Por dominio

- **`users`:** el modelo `CustomerAddress` (con el enum `AddressKind`), `AddressBookService` y sus
  rutas.
- **`store`:** los campos de delivery de `StoreSettings`, su lectura y su validación en las rutas
  que ya existen.
- **`orders`:** dos interfaces, implementadas por los otros dominios e inyectadas en `server.dart`
  como los vales:
  - `DeliveryAddresses` (en `users`): la dirección de un cliente por id, con su dueño revisado;
  - `DeliveryRates` (en `store`): la configuración del delivery.

  El cálculo es la función pura `deliveryFeeCents` y va en `orders/delivery_fee.dart`.
- **`rewards`:** los puntos de un pedido se calculan con el total menos el envío.

### Modelos (`.spy.yaml`)

- `CustomerAddress` y `AddressKind`, nuevos.
- `StoreSettings`: `latitude`, `longitude`, `deliveryBaseCents` (0), `deliveryPerKmCents` (0),
  `deliveryMaxMeters`, `deliveryRoadFactorPercent` (130), `freeDeliveryFromCents`.
- `Order`: `deliveryFeeCents` (0 por defecto), `deliveryDetails`, `deliveryReference`,
  `deliveryAddressLabel`, `deliveryLatitude`, `deliveryLongitude`, `deliveryDistanceMeters`.
  `deliveryAddress` sigue siendo la dirección.

Una migración por PR.

### Rutas REST

**Las direcciones** (con cuenta):

- `GET /users/me/addresses`: la principal primero, después las más nuevas;
- `POST /users/me/addresses`;
- `PATCH /users/me/addresses/:id` (con `isDefault: true`, la marca como principal);
- `DELETE /users/me/addresses/:id`.

**Los pedidos:**

- `POST /orders/quote` recibe además `fulfillmentType` y `addressId` (opcionales) y devuelve
  `delivery`: `{fee, distanceKm, estimated, free, missingForFree, outOfRange, maxKm}`. Sin cuenta o
  sin dirección, con domicilio, el envío es la tarifa máxima, estimada.
- `POST /orders` recibe `addressId` en lugar de `deliveryAddress`, y `shownDeliveryFee`. Una app
  anterior que manda `deliveryAddress` en texto sigue funcionando: se cobra la tarifa máxima.
- El JSON del pedido suma `deliveryFee`, `deliveryDetails`, `deliveryReference`,
  `deliveryAddressLabel` y, para el personal, `deliveryLocation` y `deliveryDistanceKm`.

**La tienda:** `GET /store` y `PATCH /store` suman los campos de delivery (`deliveryBase`,
`deliveryPerKm` en soles, `deliveryMaxKm`, `deliveryRoadFactorPercent`, `freeDeliveryFrom`,
`latitude`, `longitude`).

### La app

- **La ubicación:** detrás de un repositorio (`LocationRepository`: interfaz e implementación con
  el paquete `geolocator`, que sirve en Android y en la web), con una versión falsa en los tests.
  En Android, los permisos `ACCESS_FINE_LOCATION` y `ACCESS_COARSE_LOCATION`.
- **Las direcciones:** `lib/addresses/` (modelo, repositorio HTTP, providers) y
  `lib/features/addresses/` (Mis direcciones, el formulario y el selector del carrito).
- **El envío:** el ticket, la cotización con el tipo de entrega y la dirección, y el formulario de
  la Tienda con su vista previa. La vista previa repite la fórmula en la app; el servidor es el que
  cobra.

## Errores y casos límite

- **La ubicación sin permiso o sin GPS:** "No pudimos leer tu ubicación: revisa el permiso de
  ubicación". La dirección se guarda igual, sin ubicación.
- **En la web,** el navegador solo da la ubicación en una página con HTTPS (o en `localhost`).
- **Una dirección de otro cliente** (`addressId` ajeno) es 400 "Esa dirección no es tuya", como no
  encontrada.
- **Borrar una dirección** no toca los pedidos que la usaron: guardan su copia.
- **Coordenadas fuera de rango** (latitud de −90 a 90, longitud de −180 a 180) son 400.
- **Precio por km sin límite de km** es 400 en la Tienda: "Pon hasta cuántos km llevan".

## Tests

- **Servidor, unitarios:** `deliveryFeeCents` con el redondeo, el ajuste por calles, el límite, sin
  ubicación (estimado), gratis desde, sin tienda ubicada (solo la base) y sin configuración (0).
- **Servidor, integración:**
  - las direcciones: crear, la primera es principal, marcar otra, borrar la principal, el máximo de
    10 y la de otro cliente;
  - "Casa" desde `User.address`, una sola vez;
  - la cotización y el pedido con envío; gratis desde; fuera de zona; recojo sin envío;
  - la tarifa que cambia entre la cotización y el pedido (el aviso);
  - una app anterior con la dirección en texto (tarifa máxima);
  - los puntos sin el envío;
  - la Tienda con la configuración de delivery y sus validaciones; los permisos de las rutas.
- **App:**
  - Mis direcciones: agregar, editar, borrar, principal, con la ubicación de un GPS falso y sin
    permiso;
  - el carrito: elegir la dirección, el envío en el ticket, gratis, estimado, fuera de zona;
  - el pedido manda `addressId` y `shownDeliveryFee`;
  - la Tienda en el panel con su vista previa;
  - el detalle del pedido para el personal;
  - en oscuro, a 320 px y con el texto al 130 %.

## Entrega

Dos PR encadenados sobre `feature/recompensas-canjes`:

1. **`feature/direcciones` — Mis direcciones:**
   - el modelo y las rutas;
   - "Casa" desde la dirección de antes;
   - las pantallas y el selector del carrito;
   - el pedido con `addressId` y la copia de la dirección;
   - la ubicación en el formulario.
2. **`feature/costo-delivery` — El costo del delivery:**
   - la configuración en la Tienda;
   - el cálculo;
   - el envío en la cotización, el pedido y el ticket;
   - fuera de zona;
   - el aviso si cambió;
   - los puntos sin el envío;
   - el detalle para el personal.

Cada PR con su migración, sus tests, la documentación (`docs/ARQUITECTURA_Y_ROADMAP.md`, los README
del servidor y de la app y `docs/DEMO.md`) y el seed: el cliente de ejemplo con "Casa" y "Trabajo"
con ubicación, y la tienda con una tarifa de ejemplo (S/ 3.00 + S/ 1.00 por km, hasta 7 km, gratis
desde S/ 100).

## Fuera de alcance

- **Un mapa** para marcar la dirección: necesita un proveedor de mapas.
- **La distancia por calles real:** necesita un servicio de rutas. El ajuste por calles la aproxima.
- **Las zonas por distrito.**
- **Un aviso push** cuando cambia la tarifa.
- **El envío gratis como premio de recompensas:** ahora es posible, pero va aparte.
- **Buscar la dirección escrita para ubicarla** (geocodificación).

## Riesgos

- **La precisión del GPS:** adentro de un edificio puede errar decenas de metros; para una tarifa
  por km alcanza.
- **La línea recta** subestima la distancia real; el ajuste por calles lo corrige en promedio, y el
  administrador lo afina.
- **La ubicación es un dato personal:** se guarda solo en las direcciones del cliente y en la copia
  del pedido, para la entrega, y la ve solo el personal con `orders.view`.
