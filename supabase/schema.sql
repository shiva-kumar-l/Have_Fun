-- Secret Task starter schema. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.game_rooms (
  id uuid primary key default gen_random_uuid(),
  room_code text unique not null,
  name text not null,
  host_participant_id uuid,
  phase text not null default 'lobby' check (phase in ('lobby','playing','reveal')),
  created_at timestamptz not null default now()
);
create table if not exists public.participants (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  display_name text not null,
  session_key text not null,
  joined_at timestamptz not null default now(),
  unique(room_id, display_name),
  unique(room_id, session_key)
);
alter table public.game_rooms add constraint game_rooms_host_fk foreign key (host_participant_id) references public.participants(id) deferrable initially deferred;
create table if not exists public.secret_assignments (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  giver_id uuid not null references public.participants(id) on delete cascade,
  receiver_id uuid not null references public.participants(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(room_id, giver_id),
  unique(room_id, receiver_id),
  check(giver_id <> receiver_id)
);
create table if not exists public.missions (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  sender_id uuid not null references public.participants(id),
  receiver_id uuid not null references public.participants(id),
  title text not null,
  description text not null,
  category text not null default 'Funny',
  status text not null default 'Sent' check(status in ('Sent','Accepted','Completed')),
  created_at timestamptz not null default now(),
  check(sender_id <> receiver_id)
);
create table if not exists public.group_messages (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  sender_id uuid not null references public.participants(id),
  body text not null check(length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index if not exists participants_room_idx on public.participants(room_id);
create index if not exists missions_room_idx on public.missions(room_id);
create index if not exists messages_room_created_idx on public.group_messages(room_id, created_at);
alter table public.game_rooms enable row level security;
alter table public.participants enable row level security;
alter table public.secret_assignments enable row level security;
alter table public.missions enable row level security;
alter table public.group_messages enable row level security;
-- IMPORTANT: Production RLS policies should be implemented with authenticated users
-- or a server-verified guest-session model. Do not enable broad public policies.
-- This intentionally ships with RLS enabled and no permissive policies.
-- Use Supabase Edge Functions / trusted server routes for secret assignment access.
