-- ============================================================
-- PetAdopt - Esquema de Base de Datos (Supabase / PostgreSQL)
-- ============================================================
-- Incluye:
-- - Perfiles de usuarios (adoptantes y refugios)
-- - Mascotas en adopción (CRUD por refugios)
-- - Solicitudes de adopción (adoptante <-> refugio)
-- - Dispositivos para notificaciones push
-- - Historial de chat con IA (opcional)
-- - Políticas de Row Level Security (RLS) básicas
-- ============================================================

---------------------------------------------------------------
-- 1. Perfiles de usuario 
---------------------------------------------------------------
create table if not exists public.profiles (
  -- Mismo ID que en auth.users
  id uuid primary key references auth.users(id) on delete cascade,

  -- Datos de contacto e identificación
  email text,
  name text,
  avatar_url text,

  -- Rol funcional dentro de la app:
  -- 'adopter'  -> Usuario que adopta
  -- 'shelter'  -> Refugio que publica mascotas
  role text check (role in ('adopter', 'shelter')),

  -- Ubicación aproximada del refugio / usuario (para mapa)
  lat double precision,
  lng double precision,

  -- Información adicional del perfil
  description text,
  phone text,

  created_at timestamptz not null default now()
);

-- RLS para profiles
alter table public.profiles enable row level security;

-- Cada usuario puede ver su propio perfil
create policy "Ver propio perfil"
  on public.profiles
  for select
  using (auth.uid() = id);

-- Cada usuario puede crear su propio perfil durante el registro
create policy "Crear propio perfil"
  on public.profiles
  for insert
  with check (auth.uid() = id);

-- Cada usuario puede actualizar solo su propio perfil
create policy "Actualizar propio perfil"
  on public.profiles
  for update
  using (auth.uid() = id);

-- Ver perfiles relacionados en solicitudes de adopción
-- Permite que adoptante y refugio vean el nombre del otro participante
create policy "Ver perfiles relacionados en solicitudes"
  on public.profiles
  for select
  using (
    auth.uid() = id
    or exists (
      select 1 from public.adoption_requests ar
      where
        (ar.adopter_id = auth.uid() and ar.shelter_id = id)
        or (ar.shelter_id = auth.uid() and ar.adopter_id = id)
    )
  );

---------------------------------------------------------------
-- Función y trigger para crear perfil automáticamente
---------------------------------------------------------------
-- Esta función se ejecuta cuando se crea un nuevo usuario en auth.users
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, name, avatar_url, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', new.email),
    new.raw_user_meta_data->>'avatar_url',
    -- No forzamos rol por defecto aquí; si no viene en metadata
    -- se quedará en NULL y la app pedirá al usuario elegirlo.
    new.raw_user_meta_data->>'role'
  );
  return new;
end;
$$;

-- Trigger que ejecuta la función después de insertar en auth.users
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

---------------------------------------------------------------
-- 2. Mascotas en adopción
---------------------------------------------------------------
create table if not exists public.pets (
  id uuid primary key default gen_random_uuid(),

  -- Refugio dueño de la mascota (profile con role='shelter')
  shelter_id uuid references public.profiles(id) on delete cascade,

  -- Datos básicos de la mascota
  name text not null,
  species text not null,
  breed text,
  age integer,
  description text,

  -- URL pública de la imagen almacenada en Supabase Storage
  image_url text,

  -- Estado de la publicación
  -- 'available' -> visible y disponible para adopción
  -- 'adopted'   -> ya adoptada
  -- 'hidden'    -> oculta (pausada o borrador)
  status text not null default 'available'
    check (status in ('available','adopted','hidden')),

  created_at timestamptz not null default now()
);

-- RLS para pets
alter table public.pets enable row level security;

-- Cualquier usuario autenticado puede ver mascotas disponibles
-- y además cualquier usuario que tenga una solicitud asociada
-- (adoptante o refugio) puede ver esa mascota aunque ya esté adoptada.
create policy "Ver mascotas disponibles o relacionadas"
  on public.pets
  for select
  using (
    -- Visibles para todos cuando están disponibles
    status = 'available'
    -- El refugio siempre ve sus propias mascotas
    or shelter_id = auth.uid()
    -- Adoptante o refugio pueden ver mascotas asociadas a sus solicitudes
    or exists (
      select 1 from public.adoption_requests ar
      where ar.pet_id = id
        and (
          ar.adopter_id = auth.uid()
          or ar.shelter_id = auth.uid()
        )
    )
  );

-- Solo refugios (dueños) pueden insertar mascotas a su nombre
create policy "Refugio crea sus mascotas"
  on public.pets
  for insert
  with check (
    shelter_id = auth.uid()
  );

-- Solo el refugio dueño puede actualizar/eliminar su mascota
create policy "Refugio gestiona sus mascotas"
  on public.pets
  for update
  using (shelter_id = auth.uid())
  with check (shelter_id = auth.uid());

create policy "Refugio elimina sus mascotas"
  on public.pets
  for delete
  using (shelter_id = auth.uid());

---------------------------------------------------------------
-- 2.b Imágenes adicionales de mascotas
---------------------------------------------------------------
create table if not exists public.pet_images (
  id uuid primary key default gen_random_uuid(),
  pet_id uuid references public.pets(id) on delete cascade,
  image_url text not null,
  created_at timestamptz not null default now()
);

alter table public.pet_images enable row level security;

-- Cualquier usuario autenticado puede ver imágenes de mascotas
-- que podría ver según las políticas de pets (disponibles,
-- propias como refugio o vinculadas por solicitudes).
create policy "Ver imagenes de mascotas"
  on public.pet_images
  for select
  using (
    exists (
      select 1 from public.pets p
      where p.id = pet_id
        and (
          p.status = 'available'
          or p.shelter_id = auth.uid()
          or exists (
            select 1 from public.adoption_requests ar
            where ar.pet_id = p.id
              and (
                ar.adopter_id = auth.uid()
                or ar.shelter_id = auth.uid()
              )
          )
        )
    )
  );

-- Solo el refugio dueño de la mascota puede gestionar sus imágenes
create policy "Refugio gestiona imagenes de mascotas"
  on public.pet_images
  for all
  using (
    exists (
      select 1 from public.pets p
      where p.id = pet_id and p.shelter_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.pets p
      where p.id = pet_id and p.shelter_id = auth.uid()
    )
  );

---------------------------------------------------------------
-- 3. Solicitudes de adopción
---------------------------------------------------------------
create table if not exists public.adoption_requests (
  id uuid primary key default gen_random_uuid(),

  -- Mascota a la que aplica la solicitud
  pet_id uuid references public.pets(id) on delete cascade,

  -- Adoptante que solicita
  adopter_id uuid references public.profiles(id) on delete cascade,

  -- Refugio dueño de la mascota (para facilitar queries)
  shelter_id uuid references public.profiles(id) on delete cascade,

  -- Estado del flujo de adopción
  -- 'pending'  -> en espera de respuesta
  -- 'approved' -> aprobada
  -- 'rejected' -> rechazada
  status text not null default 'pending'
    check (status in ('pending','approved','rejected')),

  created_at timestamptz not null default now()
);

-- RLS para adoption_requests
alter table public.adoption_requests enable row level security;

-- El adoptante y el refugio involucrados pueden ver la solicitud
create policy "Ver solicitudes donde participo"
  on public.adoption_requests
  for select
  using (
    auth.uid() = adopter_id
    or auth.uid() = shelter_id
  );

-- Un adoptante puede crear solicitudes para una mascota
create policy "Adoptante crea solicitudes"
  on public.adoption_requests
  for insert
  with check (auth.uid() = adopter_id);

-- El refugio puede actualizar el estado (aprobar / rechazar)
create policy "Refugio actualiza estado de solicitud"
  on public.adoption_requests
  for update
  using (auth.uid() = shelter_id)
  with check (auth.uid() = shelter_id);

---------------------------------------------------------------
-- 4. Dispositivos para notificaciones push (FCM)
---------------------------------------------------------------
create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),

  -- Usuario al que pertenece este dispositivo
  user_id uuid references public.profiles(id) on delete cascade,

  -- Token de Firebase Cloud Messaging (FCM)
  token text not null,

  created_at timestamptz not null default now()
);

-- RLS para devices
alter table public.devices enable row level security;

-- Cada usuario solo ve sus propios dispositivos
create policy "Ver propios dispositivos"
  on public.devices
  for select
  using (auth.uid() = user_id);

-- Cada usuario solo puede registrar/actualizar sus propios dispositivos
create policy "Gestionar propios dispositivos"
  on public.devices
  for insert
  with check (auth.uid() = user_id);

create policy "Actualizar propios dispositivos"
  on public.devices
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Eliminar propios dispositivos"
  on public.devices
  for delete
  using (auth.uid() = user_id);

---------------------------------------------------------------
-- 5. Historial de chat IA (opcional)
---------------------------------------------------------------
create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),

  -- Usuario dueño de esta conversación
  user_id uuid references public.profiles(id) on delete cascade,

  -- Quién envió el mensaje
  -- 'user'      -> mensaje escrito por el usuario
  -- 'assistant' -> respuesta generada por Gemini
  role text not null check (role in ('user', 'assistant')),

  -- Contenido en texto plano
  content text not null,

  created_at timestamptz not null default now()
);

-- RLS para chat_messages
alter table public.chat_messages enable row level security;

---------------------------------------------------------------
-- 6. Mascotas favoritas (adoptante)
---------------------------------------------------------------
create table if not exists public.favorites (
  user_id uuid references public.profiles(id) on delete cascade,
  pet_id uuid references public.pets(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, pet_id)
);

alter table public.favorites enable row level security;

-- Cada usuario gestiona solo sus favoritos
create policy "Ver favoritos propios"
  on public.favorites
  for select
  using (auth.uid() = user_id);

create policy "Agregar favoritos propios"
  on public.favorites
  for insert
  with check (auth.uid() = user_id);

create policy "Eliminar favoritos propios"
  on public.favorites
  for delete
  using (auth.uid() = user_id);

-- El usuario solo ve sus propios mensajes de chat
create policy "Ver propio historial de chat"
  on public.chat_messages
  for select
  using (auth.uid() = user_id);

-- El usuario solo puede insertar mensajes a su propio historial
create policy "Insertar en propio historial de chat"
  on public.chat_messages
  for insert
  with check (auth.uid() = user_id);

---------------------------------------------------------------
-- Notas de integración
---------------------------------------------------------------
-- 1) Auth:
--    - Los usuarios se crean en auth.users (Supabase Auth).
--    - Después de un login/registro (Google, email, etc.), la app
--      crea o actualiza el registro en public.profiles.
--
-- 2) Storage:
--    - Crear un bucket, por ejemplo 'pets_images'.
--    - La app sube las fotos ahí y guarda la URL pública en pets.image_url.
--    - Configurar las políticas del bucket para permitir lectura pública
--      (solo si deseas que cualquiera pueda ver las fotos), y escritura
--      solo a usuarios autenticados.
--
-- 3) Mapas:
--    - Para refugios, completar lat y lng en profiles.
--    - La app usa estos valores para mostrar marcadores en OpenStreetMap.
--
-- 4) Notificaciones:
--    - La app registra el token FCM del dispositivo en public.devices.
--    - Un backend (Edge Functions / servidor externo) puede leer estos
--      tokens para enviar push cuando una adoption_request cambie de estado.
