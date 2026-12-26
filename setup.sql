-- СМАРТ БАЗА: Создание таблиц для облачной синхронизации
-- Вставьте этот код в Supabase -> SQL Editor -> New query и нажмите Run

create table if not exists sb_users (
  id text primary key,
  name text not null,
  service_name text not null,
  login text unique not null,
  password text not null,
  role text not null default 'master',
  status text not null default 'pending',
  ban jsonb,
  created_at bigint not null
);

create table if not exists sb_bikes (
  id text primary key,
  owner_id text not null,
  name text not null,
  serial text default '',
  status text not null default 'Свободен',
  has_tracker boolean not null default false,
  tracker_number text default '',
  notes text default '',
  created_at bigint not null
);

create table if not exists sb_batteries (
  id text primary key,
  owner_id text not null,
  name text not null,
  serial text default '',
  specs text default '',
  status text not null default 'Исправна',
  bike_id text default '',
  has_tracker boolean not null default false,
  tracker_number text default '',
  created_at bigint not null
);

create table if not exists sb_friend_requests (
  id text primary key,
  from_id text not null,
  to_id text not null,
  status text not null default 'pending',
  created_at bigint not null
);

create table if not exists sb_messages (
  id text primary key,
  chat_key text not null,
  sender_id text not null,
  text text default '',
  image text,
  created_at bigint not null
);

-- Отключаем RLS для работы с собственной системой входа приложения
alter table sb_users disable row level security;
alter table sb_bikes disable row level security;
alter table sb_batteries disable row level security;
alter table sb_friend_requests disable row level security;
alter table sb_messages disable row level security;

-- Включаем обновления в реальном времени (чат, заявки, баны)
do $$
begin
  alter publication supabase_realtime add table sb_users;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table sb_bikes;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table sb_batteries;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table sb_friend_requests;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table sb_messages;
exception when duplicate_object then null;
end $$;
