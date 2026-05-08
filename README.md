# Clean It Wiki Operativa - FIX v4

Versión corregida para GitHub Pages + Supabase.

## Qué corrige esta versión

1. Elimina el falso bloqueo del navegador que mostraba **“No tenés permisos para editar”** aunque el usuario figurara como `super_admin`.
2. Mantiene Supabase/RLS como control real de seguridad.
3. Incluye botón para **eliminar secciones** y **eliminar pasos**.
4. Mejora persistencia de sesión con `storageKey` nuevo: `cleanit_wiki_auth_v4`.
5. Incluye cache busting `v=4.0.0` para que GitHub Pages no cargue JS viejo.
6. Incluye tu `config.js` ya configurado con la URL y publishable/anon key de Supabase.

## Pasos de actualización

1. Subir todos los archivos del ZIP al repositorio de GitHub Pages, reemplazando los anteriores.
2. En Supabase, ir a **SQL Editor > New query**.
3. Copiar y ejecutar completo:

```sql
supabase/update_v4_permisos_robustos.sql
```

4. Abrir la app en una pestaña nueva.
5. Cerrar sesión y volver a ingresar.
6. Probar guardar una sección.

## Archivo de configuración

El archivo `js/config.js` ya viene cargado con:

- Project URL
- publishable/anon key
- redirect URL de GitHub Pages
- storage key v4

## Nota operativa

Si después de ejecutar el SQL v4 Supabase devuelve un error de RLS, el frontend ahora va a mostrar el error real de Supabase. Eso permite detectar si el problema está en políticas, grants o perfil del usuario, en vez de bloquearse antes desde JavaScript.
