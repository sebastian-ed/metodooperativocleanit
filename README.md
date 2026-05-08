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

## Correcciones de esta versión

1. Guardado de nuevas secciones y pasos con retorno explícito de Supabase.
2. Mensajes más claros cuando el slug ya existe o falta información obligatoria.
3. Nueva clave de sesión `cleanit_wiki_auth_v2` para evitar bloqueos por sesiones anteriores corruptas.
4. Limpieza local de sesión cuando Supabase tarda demasiado o el token quedó trabado.
5. Botón **Eliminar sección** con borrado en cascada de sus pasos.
6. Botón **Eliminar paso**.
7. SQL de actualización para instalaciones ya publicadas: `supabase/update_v2_guardado_login_eliminar.sql`.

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
    └── update_v2_guardado_login_eliminar.sql
```

## Actualizar una app ya subida

1. Subí los archivos nuevos al mismo repositorio.
2. Antes de pisar `js/config.js`, copiá tus credenciales actuales o volvé a pegarlas después del deploy.
3. En Supabase, entrá en **SQL Editor**.
4. Ejecutá completo:

```text
supabase/update_v2_guardado_login_eliminar.sql
```

5. Hacé commit y push.
6. Abrí la app, ingresá nuevamente al panel admin y probá guardar una sección simple.

## Configuración de Supabase

Abrí `js/config.js` y pegá los datos del proyecto:

```js
window.CLEANIT_SUPABASE_CONFIG = {
  url: "https://TU-PROYECTO.supabase.co",
  anonKey: "TU_SUPABASE_ANON_PUBLIC_KEY",
  resetRedirectUrl: "",
  storageKey: "cleanit_wiki_auth_v2"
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
