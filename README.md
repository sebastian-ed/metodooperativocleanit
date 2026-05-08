# Clean It · Wiki Operativa de Limpieza Institucional

App web estática, responsive y mobile first para capacitación operativa del método Clean It 360.

## Incluye

- Vista pública tipo wiki para operarios.
- Manual secuencial y didáctico con módulos por tipo de servicio.
- Buscador operativo.
- Progreso de lectura local por dispositivo.
- Selector de módulos aplicables por servicio.
- Panel admin con login Supabase.
- Registro de nuevos administradores.
- Primer usuario como super admin.
- Aprobación, suspensión y elevación de usuarios admin.
- Edición de secciones y pasos desde la web.
- Eliminación de secciones y pasos desde admin.
- Recuperación de contraseña.
- Manejo más robusto de sesión local para evitar tener que borrar datos de navegación.

## Correcciones de esta versión V3

1. Corrige el falso bloqueo **“No tenés permisos para editar”** cuando el usuario figura como `super_admin` y `approved`, pero el booleano interno `approved` quedó desincronizado.
2. Sincroniza `role`, `status` y `approved` desde SQL.
3. Actualiza las funciones RLS `is_approved_admin()` e `is_super_admin()` para validar permisos de forma más robusta.
4. Agrega limpieza local de sesión y nueva clave `cleanit_wiki_auth_v3` para evitar sesiones trabadas del navegador.
5. Mantiene guardado de secciones, pasos y eliminación desde admin.
6. Agrega cache busting en los scripts para que GitHub Pages no siga sirviendo el JavaScript anterior.

## Estructura

```text
cleanit_wiki_app/
├── index.html
├── css/
│   └── styles.css
├── js/
│   ├── app.js
│   ├── config.js
│   ├── config.example.js
│   └── manual-seed.js
├── assets/
│   └── cleanit-icon.svg
└── supabase/
    ├── schema.sql
    ├── update_v2_guardado_login_eliminar.sql
    └── update_v3_permisos_superadmin.sql
```

## Actualizar una app ya subida

1. Antes de pisar `js/config.js`, copiá tus credenciales actuales.
2. Subí los archivos nuevos al mismo repositorio.
3. Volvé a pegar tu URL y anon key en `js/config.js` si fueron reemplazadas.
4. En Supabase, entrá en **SQL Editor**.
5. Ejecutá completo:

```text
supabase/update_v3_permisos_superadmin.sql
```

6. Hacé commit y push.
7. Abrí la app en una pestaña nueva.
8. Cerrá sesión e ingresá nuevamente.
9. Probá guardar una sección simple.

## Configuración de Supabase

Abrí `js/config.js` y pegá los datos del proyecto:

```js
window.CLEANIT_SUPABASE_CONFIG = {
  url: "https://TU-PROYECTO.supabase.co",
  anonKey: "TU_SUPABASE_ANON_PUBLIC_KEY",
  resetRedirectUrl: "",
  storageKey: "cleanit_wiki_auth_v3"
};
```

Si dejás `resetRedirectUrl` vacío, la app usa la URL actual.

## URL de autenticación

En Supabase:

```text
Authentication > URL Configuration
```

Configurá:

- **Site URL**: la URL final de GitHub Pages.
- **Redirect URLs**: agregá la misma URL.

Esto es necesario para recuperación de contraseña.

## Instalación nueva

Para una instalación desde cero:

1. Creá un proyecto en Supabase.
2. Ejecutá completo `supabase/schema.sql`.
3. Pegá URL y anon key en `js/config.js`.
4. Subí la app a GitHub Pages.
5. Creá el primer usuario desde **Admin > Registrarme**.
6. Entrá como super admin.
7. Usá **Carga inicial** para cargar el manual base en Supabase.

## Flujo de usuarios admin

- Primer usuario: `super_admin`, aprobado automáticamente.
- Usuarios posteriores: quedan como `admin` pendiente.
- El super admin puede aprobar, suspender o elevar usuarios.

## Recomendación operativa

No des acceso admin a todos los supervisores por defecto. La app está pensada para que muchos lean y pocos editen. Más usuarios editando contenido crítico suele terminar en “alguien tocó algo” y nadie sabe quién fue.
