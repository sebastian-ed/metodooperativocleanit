FIX V6 - Clean It Wiki Operativa

Cambio principal:
- Se corrigió definitivamente el comportamiento por el cual al crear una nueva sección el panel volvía automáticamente a "Objetivo y estándar Clean It".

Causa técnica:
- El panel admin tenía una autoselección agresiva: cuando no encontraba activeAdminSectionId, seleccionaba siempre la primera sección.
- Cada render o refresh de sesión volvía a cargar esa primera sección y pisaba el formulario nuevo.

Solución aplicada:
- Se agregó modo borrador para nueva sección.
- Mientras se carga una sección nueva, el panel NO autoselecciona la primera sección.
- Se agregó modo borrador para nuevo paso, para evitar que el formulario vuelva al primer paso existente.
- Los pasos quedan bloqueados hasta que la nueva sección se guarde en Supabase.
- Se actualizó cache busting a v=6.0.0.
- Se actualizó storageKey a cleanit_wiki_auth_v6.
- config.js ya está cargado con la URL y anon key indicadas.

SQL:
- Si ya ejecutaste el SQL de V5, este fix no requiere cambios obligatorios en Supabase.
- Se incluye supabase/update_v6_permisos.sql solo como respaldo por si necesitás reconstruir permisos/RLS.

Instalación:
1. Subir todos los archivos a GitHub reemplazando los anteriores.
2. No reemplazar config.js por uno viejo.
3. Abrir la app en pestaña incógnito o con Ctrl+F5.
4. Entrar al admin.
5. Crear nueva sección.
6. Guardar primero la sección.
7. Luego cargar sus pasos.
