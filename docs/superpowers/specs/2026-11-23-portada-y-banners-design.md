# La portada nueva y los banners — diseño

Fecha: 2026-11-23. Rama: `feature/portada-banners` (sale de `feature/envio-acordado`, así las
migraciones siguen en orden; el envío acordado queda en pausa en su tarea 15). La segunda entrega va
en `feature/portada-nueva`, cortada de la primera (ver "Entrega").

## Qué se busca

Que la tienda **se vea más profesional**, con el formato de las tiendas mayoristas grandes
(makro.pe y su tienda en línea, makro.plazavea.com.pe) pero con **nuestra marca**: el rojo
`#C8281E`, Poppins en los títulos, Inter en el texto, el fondo hueso y nuestras tarjetas de producto.
Lo primero que se ve son **banners con imagen** que la tienda sube desde el panel, y debajo, los
productos en estantes.

Éxito: un cliente que entra ve de inmediato las campañas de la semana (banners), llega a una
categoría en un toque y recorre los productos por estantes, sin que la tienda tenga que armar nada
más que los banners.

## Decisiones (de la conversación)

- **El formato A, "como Makro":** el carrusel de banners de borde a borde y cada estante con su
  barra roja de título y "Ver todo".
- **Los banners están arriba**, en un carrusel; además hay un banner intermedio entre estantes.
- **Un banner lleva a un lugar de la tienda**, elegido de una lista en el panel (no se escriben
  enlaces): una categoría, un producto, las promociones o el catálogo con una búsqueda.
- **Los estantes son automáticos:** Tu reposición habitual (con cuenta), Promociones de la semana,
  Lo más pedido y uno por categoría. No hay estantes armados a mano.
- **Lo que se toma de la tienda en línea de Makro:** el aviso arriba de todo, las categorías en
  círculos justo debajo del carrusel, los estantes que se deslizan con flechas y el porcentaje de
  descuento en la tarjeta.
- **Lo que no se toma:** "¿Dónde quieres recibir tu pedido?" en la barra (la dirección ya va en el
  carrito) ni pedir el correo al tocar "Agregar" (se agrega directo, como hoy).
- **Cómo se construye:** los banners son un dominio nuevo del servidor; la portada arma sus
  estantes con las rutas que ya existen. No hay una ruta "portada" que lo junte todo.

Propuestas aceptadas en la conversación:

- Cada banner tiene una **imagen de escritorio** y, opcional, una **de teléfono**.
- **Fechas opcionales** (desde / hasta) y un interruptor **Activo**, como las promociones.
- **El orden** se cambia con flechas en el panel.
- **Lo maneja quien tiene `promotions.manage`**; no hay permiso nuevo.
- **Sin banners activos**, el carrusel muestra un banner de la marca hecho con el titular de hoy
  ("Insumos para restaurantes y cafeterías"), así la portada nunca queda vacía.
- **El aviso de arriba** es un texto opcional en Tienda que lleva a un lugar de la tienda, igual que
  los banners.
- **Cada estante** muestra hasta 12 productos; una categoría sin productos no muestra su estante.

## La portada

De arriba abajo, en escritorio:

```
[ Aviso (opcional): "Usa el código VERANO-10 y ahorra 10%…" → lleva a un lugar ]
[ Barra: logo · Inicio · Catálogo · Promociones · buscador · cuenta · carrito ]
[==== Carrusel de banners, de borde a borde, con flechas y puntitos ====]
  Compra por categorías                                   Ver todas ›
  (●) (●) (●) (●) (●) (●) (●)   ← círculos con la foto de cada categoría
[ ▌Tu reposición habitual                              Ver todo › ]  ← solo con cuenta
[ ▌Promociones de la semana                            Ver todas › ]
    ‹ [tarjeta][tarjeta][tarjeta][tarjeta][tarjeta][tarjeta] ›   · ·
[ Banner intermedio ]                                            ← si hay
[ ▌Lo más pedido                                       Ver catálogo › ]
[ ▌Embutidos                                           Ver todo › ]
[ ▌Lácteos                                             Ver todo › ]   … una por categoría
[ Ofertas exclusivas ]                                           ← solo VIP
[ Pie ]
```

En el teléfono: el aviso (una línea), la barra con el menú, el buscador, el carrusel con la
**imagen de teléfono**, las categorías en una fila de círculos que se desliza y los estantes, cada
uno en una fila que se desliza con el dedo (se ve una tarjeta cortada a la derecha para que se note
que sigue). El saludo ("Buenas tardes, Ana") deja su lugar al carrusel.

### El carrusel

- Va **de borde a borde** de la ventana, por fuera del ancho máximo del contenido (1120 px), como en
  Makro; lo demás de la portada sigue en ese ancho.
- Muestra los banners activos de **carrusel**, en su orden. Avanza solo cada 6 segundos; se detiene
  mientras el puntero está encima o el dedo lo toca, y no avanza solo con "reducir el movimiento"
  del sistema.
- **Escritorio:** flechas a los costados y puntitos abajo. **Teléfono:** se desliza con el dedo, con
  puntitos.
- La imagen ocupa un marco de proporción fija (ver "Las imágenes"); tocarla lleva a su destino.
  Para lectores de pantalla, el banner se anuncia con su nombre.
- **Sin banners:** un banner de la marca con el titular, el horario y "Ver catálogo" (lo que hoy hace
  `BrandHero`), con las mismas proporciones.
- Con un solo banner: sin flechas ni puntitos, y no avanza.

### El banner intermedio

Los banners activos de **intermedio** van entre "Promociones de la semana" y "Lo más pedido", en
el ancho del contenido. Si hay más de uno, se muestran en el mismo carrusel compacto. Sin ninguno,
no ocupa lugar (la franja roja "Promociones para tu negocio" de hoy se va).

### Compra por categorías

Un círculo por categoría con su foto (la que ya se sube en el panel) y su nombre debajo; sin foto,
su color con la inicial, como hoy. En escritorio, una fila con flechas si no entran; en el teléfono,
una fila que se desliza. Tocar uno abre el catálogo filtrado. "Ver todas" abre el catálogo.

### Los estantes

Una barra roja de borde redondeado con el título en blanco y, a la derecha, "Ver todo" (blanco),
que abre su lista. Debajo, las tarjetas de producto de siempre (`ProductCard`, con "Agregar" o la
cantidad), en una fila que se desliza:

- **Escritorio:** flechas a los costados y puntitos de página; caben de 5 a 6 tarjetas según el
  ancho, sin que se corten los textos ni el botón (*decisión de quien construye:* cuántas, con las
  capturas a la vista; ninguna más angosta que 168 px). **Teléfono:** se desliza con el dedo.
- **La tarjeta** suma el **porcentaje de descuento** ("-16%") en una esquina cuando el producto tiene
  precio de promoción menor al normal (redondeado al entero; las promociones 3×2, regalo, etc.
  siguen con su etiqueta).

| Estante | De dónde sale | "Ver todo" |
|---|---|---|
| Tu reposición habitual | `GET /products/frequent` (solo con cuenta) | el catálogo |
| Promociones de la semana | el catálogo con `onSale` | Promociones |
| Lo más pedido | `GET /products/suggested` | el catálogo |
| Uno por categoría | el catálogo con `categoryId`, 12 productos | el catálogo de esa categoría |

- Cada estante muestra **hasta 12 productos**. Mientras carga, su lugar con tarjetas grises; si falla
  o queda vacío, **no ocupa lugar** (sin mensajes de error en la portada).
- Los estantes de categoría van en el orden de las categorías y **se piden recién cuando están por
  verse** (al bajar), no todos al abrir.
- Deslizar hacia abajo desde arriba vuelve a pedir todo, como hoy.

### El aviso de arriba

Una franja angosta, oscura (`ink`) con el texto en blanco, arriba de la barra, en todas las
pantallas de la tienda (no en el panel). Si tiene destino, toda la franja es un enlace. Sin texto,
no aparece. Se edita en **Tienda** (con `store.manage`, el permiso de esa sección), no en Banners.

## Los banners en el panel

En **Promociones**, una pestaña nueva **Banners** (junto a Promociones y Códigos), con
`promotions.manage`.

```
Banners                                            [+ Nuevo banner]
  Carrusel
 ┌────────────┬──────────────────────────┬─────────────┬──────────┬────────┐
 │ [miniatura]│ Semana del embutido      │ 23 – 30 nov │ Activo   │ ↑ ↓ ✎ 🗑│
 │            │ → Promoción: 3x2 Jamon…  │             │          │        │
 └────────────┴──────────────────────────┴─────────────┴──────────┴────────┘
  Intermedio
  …
```

- La lista va agrupada por lugar (Carrusel, Intermedio), en su orden, con su miniatura, nombre,
  destino, fechas y estado: **Activo**, **Programado** (empieza más adelante), **Terminado** o
  **Apagado**. Un banner cuyo destino ya no existe (un producto dado de baja, una categoría
  borrada) dice **"Su destino ya no existe"** y no se muestra en la tienda.
- **↑ ↓** cambian el orden dentro de su lugar. **Borrar** pide confirmación y borra sus imágenes.
- **El formulario:**
  - **Nombre** (obligatorio, hasta 60): para el panel y para lectores de pantalla.
  - **Dónde va:** Carrusel o Intermedio.
  - **Imagen de escritorio** (obligatoria para que se muestre) e **imagen de teléfono** (opcional),
    con el tamaño recomendado a la vista y la vista previa en su marco. Se suben, se toman con la
    cámara del teléfono o se quitan, como las fotos de productos y categorías.
  - **A dónde lleva:** Una categoría (lista), Un producto (buscador), Las promociones, Una
    búsqueda (texto), El catálogo.
  - **Desde / Hasta** (opcionales, días de Lima) y **Activo**.
- Un banner recién creado queda **apagado** hasta tener su imagen de escritorio; el panel lo dice.

### Las imágenes

| Variante | Marco | Tamaño recomendado | Se guarda hasta |
|---|---|---|---|
| Escritorio | 4:1 | 1920 × 480 px | 1920 px de ancho |
| Teléfono | 4:3 | 1080 × 810 px | 1080 px de ancho |

- Se muestran **completas** en su marco (sin recortar el texto que traen); si la proporción no
  coincide, el marco se rellena con el color de fondo.
- **Sin imagen de teléfono**, el teléfono muestra la de escritorio en su marco de 4:1.
- Se guardan procesadas (JPEG) con el servicio de fotos que ya usan productos y categorías
  (`common/photos.dart`), en la carpeta `banners`, y se sirven por una ruta pública como las fotos
  de categorías. Cada imagen subida tiene un nombre nuevo y la anterior se borra.

## Arquitectura

### Servidor (Serverpod)

- **Dominio nuevo `banners`** (`lib/src/banners/`):
  - `Banner` (`table: banners`): `name`, `placement` (`BannerPlacement`: `carousel`, `middle`),
    `desktopImageUrl?`, `phoneImageUrl?`, el destino (`targetType` y `targetId?` o `targetSearch?`),
    `startDate?`, `endDate?` (días de Lima, como las promociones), `active` (false al crearlo),
    `position`, `createdAt`, `updatedAt`, `updatedByUserId?`.
  - **El destino** es un enum compartido `StoreLinkType` (`category`, `product`, `promotions`,
    `search`, `catalog`) en `common/`, porque también lo usa el aviso de la tienda.
  - `BannerImages` sobre `Photos` (como `CategoryImages`), con un tamaño máximo por variante.
  - **Para saber si un destino existe** (categoría o producto activo) sin importar esos dominios,
    una interfaz `StoreLinkTargets` en `banners/` que se inyecta en `server.dart` (como
    `DeliveryAddresses` en los pedidos). *Decisión de quien construye:* qué dominio la implementa
    (`products` ya conoce las categorías).
- **Rutas:**
  - Públicas: `GET /banners/active` → `[{id, name, placement, desktopImage, phoneImage, target}]`,
    solo los activos, dentro de sus fechas, con imagen de escritorio y con un destino que existe, en
    orden.
  - Con `promotions.manage`: `GET /banners` (todos, con su estado), `POST /banners`,
    `PATCH /banners/:id`, `DELETE /banners/:id`, `PUT` y `DELETE /banners/:id/image/:variant`
    (`desktop`, `phone`), y `POST /banners/reorder` (`{placement, ids}`).
  - Las imágenes, en `/images/banners/:bannerId/:file`, públicas.
  - Cada ruta con su fila en `route_permissions_test.dart`.
- **El aviso:** `StoreSettings` suma `noticeText?` (hasta 120) y su destino (`noticeTargetType?`,
  `noticeTargetId?`, `noticeTargetSearch?`); `GET /store` lo devuelve como `notice: {text, target}`
  y `PATCH /store` lo guarda.
- Una migración (`portada-banners`).

### App (Flutter)

- `lib/banners/`: el modelo, `BannerRepository` (HTTP) y sus providers; el destino como
  `StoreLink`, con una función que lo convierte en una ruta de go_router (las pantallas no arman
  rutas a mano).
- `lib/features/home/`: `BannerCarousel`, `MiddleBanner`, `CategoryCircles`, `ProductShelf`,
  `NoticeStrip` y la portada nueva; se van `ProductTabs`, `CampaignBand` y el titular como
  cabecera (el titular queda como el banner de la marca).
- El estante de categoría usa el repositorio del catálogo que ya existe (`categoryId`, límite 12).
- `ProductCard` suma el porcentaje de descuento.
- El panel: `lib/features/admin/promotions/` suma la pestaña Banners, su lista y su formulario,
  con el `PhotoPicker` que ya existe.
- El aviso: un campo más en Tienda (texto y destino), y la franja en `PublicScaffold`.
- Colores y tipografía solo desde `lib/theme/`; modo oscuro como el resto (la barra roja de los
  estantes usa `brandFill`).

## Errores y casos límite

- **Un destino que dejó de existir** (producto dado de baja, categoría borrada, búsqueda vacía): el
  banner no sale en la tienda y el panel lo marca. Nunca lleva a una pantalla vacía o rota.
- **Fechas:** "Hasta" antes de "Desde" es 400; un banner "Programado" no sale hasta su día.
- **Imagen:** mismo límite de tamaño y formatos que las fotos de productos (JPEG, PNG, WebP); un
  archivo que no es imagen es 400 con el motivo.
- **Sin imagen de escritorio**, no puede quedar activo (400 "Sube la imagen de escritorio").
- **Reordenar** con ids que no son de ese lugar es 400; dos personas reordenando a la vez: gana la
  última, sin duplicar posiciones.
- **Una imagen que no carga** en la tienda: el marco queda con el color de fondo, sin romper el
  carrusel.
- **Muchas categorías:** los estantes se piden al bajar; la portada no hace una consulta por
  categoría al abrir.

## Tests

- **Servidor:** las rutas de banners (crear, editar, ordenar, borrar con sus imágenes, los estados,
  el filtro público por fechas, activo, imagen y destino), los permisos, las imágenes por variante
  y el aviso en `GET`/`PATCH /store`.
- **App:**
  - el carrusel (avanza solo, se detiene, flechas, puntitos, un solo banner, sin banners → el de la
    marca, la imagen de teléfono y la de escritorio en el teléfono, el toque lleva a su destino);
  - los estantes (cada uno con su fuente, vacío o con error no ocupa lugar, los de categoría al
    bajar, "Ver todo");
  - las categorías en círculos; el porcentaje de descuento; el aviso;
  - el panel: la lista con sus estados y "Su destino ya no existe", el formulario con sus errores,
    subir y quitar las imágenes, ordenar;
  - modo oscuro, 320 px y texto al 130 %.
- **Capturas** de la portada (escritorio y teléfono, claro y oscuro, con y sin cuenta, con y sin
  banners) y de la pestaña Banners.

## Entrega

Dos PRs, en este orden:

1. **Los banners** (`feature/portada-banners`): el dominio del servidor, la pestaña del panel y el
   aviso de arriba (servidor, Tienda y la franja). La portada todavía no los muestra.
2. **La portada nueva** (`feature/portada-nueva`, cortada de la anterior): el carrusel, el banner
   intermedio, las categorías en círculos, los estantes y el porcentaje de descuento.

Cada uno actualiza `docs/ARQUITECTURA_Y_ROADMAP.md`, los README y `docs/DEMO.md`.

**El seed** no crea banners: sin banners, la portada muestra el de la marca. Para la demo,
`docs/DEMO.md` explica cómo subir uno desde el panel.

## Fuera de alcance

- Estantes armados a mano en el panel ("colecciones").
- "¡Pídelo de nuevo!" (repetir un pedido anterior).
- "¿Dónde quieres recibir tu pedido?" en la barra.
- Catálogos en PDF, "Conoce nuestras marcas" y la franja "Regístrate".
- Estadísticas de clics en los banners.

## Riesgos

- **Imágenes pesadas en teléfonos con mala señal:** se guardan procesadas y con tamaño máximo; el
  carrusel carga primero la que se ve.
- **Muchas categorías alargan la portada:** se piden al bajar; si llegan a ser demasiadas, el
  orden de las categorías decide cuáles quedan arriba.
- **Banners con texto ilegible en el teléfono** si no suben la imagen de teléfono: el panel lo
  advierte junto a la vista previa.
