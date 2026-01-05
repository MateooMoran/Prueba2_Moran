# PetAdopt Auth Web

Sitio web auxiliar para confirmación de cuenta y reseteo de contraseña con Supabase.

## Uso

1. Edita `index.html` y coloca tus valores reales de `SUPABASE_URL` y `SUPABASE_ANON_KEY`.
2. Sube esta carpeta `auth_web` a un repo separado o despliega directamente en Vercel/Render/Railway como sitio estático.
3. En Supabase, configura las URL de redirección en **Authentication > URL configuration** apuntando a la URL de este sitio, por ejemplo:
   - `https://tu-dominio.vercel.app/index.html` para confirmación de correo (`type=signup`)
   - `https://tu-dominio.vercel.app/index.html` para recuperación (`type=recovery`)

Supabase añadirá automáticamente el parámetro `code` en la URL, que esta página intercambia por una sesión válida usando `exchangeCodeForSession`.
