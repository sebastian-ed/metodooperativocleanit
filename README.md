# Clean It · Wiki Operativa de Limpieza Institucional

App web estática, responsive y mobile first para capacitación operativa del método Clean It 360.

Incluye:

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
- Recuperación de contraseña.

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
    └── schema.sql
```

## Instalación rápida en GitHub Pages

1. Subí todos los archivos del proyecto a un repositorio de GitHub.
2. Entrá en **Settings > Pages**.
3. En **Build and deployment**, elegí:
   - Source: `Deploy from a branch`
   - Branch: `main`
   - Folder: `/root`
4. Guardá.
5. Abrí la URL publicada por GitHub Pages.

La app funciona en modo lectura incluso sin Supabase configurado, usando el contenido base de `js/manual-seed.js`. Para usar admin, login y edición, configurá Supabase.

## Configurar Supabase

### 1. Crear proyecto

Creá un proyecto nuevo en Supabase.

### 2. Ejecutar SQL

Entrá en **SQL Editor** y ejecutá completo:

```text
supabase/schema.sql
```

Importante: conviene correr el SQL antes de crear el primer usuario. El trigger incluido hace que el primer usuario registrado sea `super_admin` aprobado.

Si ya creaste usuarios antes de ejecutar el SQL, usá esta corrección manual:

```sql
update public.profiles
set role = 'super_admin', status = 'approved', approved = true
where email = 'tu-email@empresa.com';
```

### 3. Completar config.js

Abrí `js/config.js` y pegá los datos del proyecto:

```js
window.CLEANIT_SUPABASE_CONFIG = {
  url: "https://TU-PROYECTO.supabase.co",
  anonKey: "TU_SUPABASE_ANON_PUBLIC_KEY",
  resetRedirectUrl: ""
};
```

Si dejás `resetRedirectUrl` vacío, la app usa la URL actual.

### 4. Configurar URL de autenticación

En Supabase:

```text
Authentication > URL Configuration
```

Configurá:

- **Site URL**: la URL final de GitHub Pages.
- **Redirect URLs**: agregá la misma URL.

Esto es necesario para recuperación de contraseña.

### 5. Crear el primer usuario

1. Abrí la web.
2. Tocá **Admin**.
3. Entrá en **Registrarme**.
4. Creá tu usuario.

Ese primer usuario queda como `super_admin` si el SQL ya estaba ejecutado.

### 6. Cargar el manual base en Supabase

Una vez logueado como super admin:

1. Entrá a **Admin**.
2. Abrí **Carga inicial**.
3. Tocá **Cargar / sincronizar manual base**.

Desde ese momento el contenido se lee desde Supabase y se puede editar desde el panel.

## Flujo de usuarios admin

- Primer usuario: `super_admin`, aprobado automáticamente.
- Usuarios posteriores: quedan como `admin` pendiente.
- El super admin puede:
  - aprobar admins,
  - suspender admins,
  - convertir un admin en super admin.

## Recomendación operativa

No des acceso admin a todos los supervisores por defecto. La app está pensada para que muchos lean y pocos editen. Más usuarios editando contenido crítico suele terminar en “alguien tocó algo” y nadie sabe quién fue.

## Personalización

Podés editar:

- Colores y estilo en `css/styles.css`.
- Contenido base en `js/manual-seed.js`.
- Textos del panel en `index.html`.
- Reglas de seguridad en `supabase/schema.sql`.

## Deploy después de cambios

Cada cambio en archivos estáticos requiere hacer commit y push al repositorio. GitHub Pages redeploya automáticamente.
