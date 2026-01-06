-- ============================================================
-- PetAdopt - Políticas de Seguridad (RLS)
-- ============================================================
-- Este archivo SOLO define Row Level Security (RLS)
-- para las tablas utilizadas por PetAdopt.
-- Las definiciones de tablas están en schema_database.sql
-- ============================================================

---------------------------------------------------------------
-- RLS para profiles
---------------------------------------------------------------
alter table public.profiles enable row level security;

-- Cada usuario puede crear su propio perfil
create policy "Crear propio perfil"
  on public.profiles
  for insert
  with check (auth.uid() = id);

-- Cada usuario puede ver su propio perfil
create policy "Ver propio perfil"
  on public.profiles
  for select
  using (auth.uid() = id);

-- Cada usuario puede actualizar solo su propio perfil
create policy "Actualizar propio perfil"
  on public.profiles
  for update
  using (auth.uid() = id);

---------------------------------------------------------------
-- RLS para pets
---------------------------------------------------------------
alter table public.pets enable row level security;

-- Cualquier usuario autenticado puede ver mascotas disponibles
create policy "Ver mascotas disponibles"
  on public.pets
  for select
  using (
    status = 'available'
    or shelter_id = auth.uid() -- El refugio puede ver las suyas aunque estén ocultas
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
-- RLS para adoption_requests
---------------------------------------------------------------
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
-- RLS para devices
---------------------------------------------------------------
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
-- RLS para chat_messages
---------------------------------------------------------------
alter table public.chat_messages enable row level security;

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
