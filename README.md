# Clean It Wiki Operativa - FIX v5

Corrección puntual para:

- Sesión local que quedaba bloqueada en GitHub Pages / Chrome.
- `getSession()` tardando demasiado antes de guardar.
- Guardado de secciones y pasos sin respuesta visual.
- Cache busting a `v=5.0.0`.
- Configuración Supabase ya cargada en `js/config.js`.
- Permisos RLS robustos vía `supabase/update_v5_sesion_guardado.sql`.

## Instalación

1. Subir todos los archivos a GitHub reemplazando los anteriores.
2. Ejecutar en Supabase SQL Editor:

   `supabase/update_v5_sesion_guardado.sql`

3. Abrir la app, cerrar sesión e ingresar de nuevo.

No pisar `js/config.js` con versiones anteriores.
