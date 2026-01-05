-- ============================================================
-- PetAdopt - Definición de Tablas (Database)
-- ============================================================
-- Este archivo SOLO crea tablas y tipos necesarios
-- para el funcionamiento de la app PetAdopt.
-- Las políticas de Row Level Security (RLS) están
-- separadas en schema_rls.sql
-- ============================================================

-- Extensión recomendada para gen_random_uuid()
create extension if not exists "pgcrypto";

---------------------------------------------------------------
-- 1. Perfiles de usuario (vinculados a auth.users)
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

  created_at timestamptz not null default now()
);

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
  -- Bucket configurado en Supabase: 'pets_images'
  image_url text,

  -- Estado de la publicación
  -- 'available' -> visible y disponible para adopción
  -- 'adopted'   -> ya adoptada
  -- 'hidden'    -> oculta (pausada o borrador)
  status text not null default 'available'
    check (status in ('available','adopted','hidden')),

  created_at timestamptz not null default now()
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
