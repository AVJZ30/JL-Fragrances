# JL Fragrances

Tienda adaptable con React + Vite + TypeScript, Tailwind CSS 4, Radix UI (componentes estilo shadcn/ui), Lucide y Framer Motion. El catálogo de producción conserva Netlify Functions y Netlify Blobs, el panel administrativo y pedidos al WhatsApp +593 99 325 9309.

## Desarrollo local

Requisitos: Node.js 22.12 o superior y npm.

```sh
npm install
npm run dev
```

Abre la URL mostrada por Vite (normalmente http://localhost:5173). La vista local utiliza doce perfumes ficticios de `src/data/products.ts`. Todos los productos, precios, ratings y testimonios de demostración se identifican como ficticios; el checkout de demo no realiza pedidos reales. Las fotografías ilustrativas están optimizadas en WebP y existe una foto de Unsplash de respaldo, además de la fotografía editorial generada.

```sh
npm run build
npm run preview
npm test
```

En modo preview o en producción, añade `?demo=1` a la URL para ver la demostración. La ruta normal muestra únicamente el catálogo real. Los datos reales y de demostración tienen carritos separados.

## Publicación en Netlify

1. Importa `AVJZ30/JL-Fragrances` a Netlify (o redespliega si ya lo importaste). `netlify.toml` ejecuta `npm run build` y publica `dist`.
2. Crea la variable de entorno **ADMIN_PASSWORD** en Netlify con una contraseña única de al menos 12 caracteres y acceso a Functions. No la subas a GitHub.
3. Abre `/admin/` para crear, editar o eliminar productos. Los datos anteriores conservan sus IDs y precios. Los nuevos campos para familia olfativa y notas de salida, corazón y fondo son opcionales. En productos anteriores, clasifícalos al editarlos para que aparezcan en los filtros.
4. Netlify Blobs mantiene el catálogo compartido. Revisa los límites del plan antes de publicar.

Para probar la integración de Functions localmente, configura ADMIN_PASSWORD y ejecuta `npm run netlify`; abre la tienda con `?live=1`. El modo Vite sin funciones solo ofrece demostración.

### Administrador y ventas
- Genéricos: 35, 50 y 100 ml; inspiración 1:1: presentación libre.
- Registra cada presentación con su propio precio; el frontend agrupa por nombre, marca, público y línea. Si las presentaciones tienen nombres distintos, aparecerán como productos separados.
- La imagen se convierte a WebP de hasta 1400 px. Los formatos no soportados por navegador/Sharp (p. ej., algunas variantes HEIC) pueden requerir una conversión previa.
- La tienda no anuncia perfumes originales, envío/muestras gratis, reseñas, cifras ni descuentos no comprobados. Los testimonios, valoraciones y descuento ilustrativos son solo demo. El formulario real de novedades abre WhatsApp para solicitar información; no gestiona una base de suscriptores ni hace envíos masivos.
- El checkout real abre WhatsApp; precio, inventario, entrega y pago deben confirmarse con el comercio.
- El panel utiliza autenticación en servidor, sesiones firmadas de ocho horas y limitación de intentos (mejor esfuerzo). Los productos y fotos no se guardan en el navegador.

## Estructura

```text
src/
  App.tsx
  main.tsx
  styles.css
  components/
    ui.tsx
    cart.tsx
    catalog.tsx
    sections.tsx
  data/products.ts
public/
  admin/index.html
  assets/
    admin.js
    admin.css
    style.css
    hero.webp
    demo/
netlify/
  functions/shop.mjs
  lib/shop.mjs
tests/shop.test.mjs
vite.config.ts
netlify.toml
```

Foto de Unsplash: https://images.unsplash.com/photo-1718466044521-d38654f3ba0a (referencia editorial; respaldo local si no carga). Los frascos de demostración son ilustraciones fotográficas originales generadas, no fotografías del inventario.
