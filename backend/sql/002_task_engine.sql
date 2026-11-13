-- Plant Pot plant task engine. Run in the Supabase SQL editor after 001_init.sql.
-- Row Level Security is on every table. species_care_profile is readable by all.

do $$ begin
  create type public.water_style as enum (
    'when_top_soil_dry',
    'when_fully_dry',
    'keep_evenly_moist'
  );
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.light_need as enum (
    'low',
    'medium',
    'bright_indirect',
    'direct_sun'
  );
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.pot_size as enum ('small', 'medium', 'large');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.pot_material as enum ('plastic', 'terracotta', 'ceramic');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.plant_size as enum ('small', 'medium', 'large');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.plant_task_type as enum (
    'water',
    'move',
    'fertilise',
    'rotate'
  );
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.plant_task_status as enum (
    'pending',
    'done',
    'snoozed',
    'dismissed'
  );
exception when duplicate_object then null;
end $$;

create table if not exists public.species_care_profile (
  species_id text primary key,
  common_name text not null,
  scientific_name text not null,
  water_style public.water_style not null default 'when_top_soil_dry',
  water_interval_min_days int not null default 7,
  water_interval_max_days int not null default 14,
  light_need public.light_need not null default 'bright_indirect',
  min_light_lux int,
  max_light_lux int,
  min_temp_c numeric,
  max_temp_c numeric,
  winter_water_multiplier numeric not null default 1.25,
  summer_water_multiplier numeric not null default 0.85,
  humidity_preference text,
  fertilise_interval_days int not null default 30,
  leans_to_light boolean not null default false,
  source_name text,
  source_url text,
  scraped_at timestamptz,
  confidence numeric not null default 0.5
    check (confidence >= 0 and confidence <= 1),
  is_manual_override boolean not null default false,
  unique (scientific_name)
);

create table if not exists public.spaces (
  id uuid primary key default gen_random_uuid(),
  user_id text not null,
  name text not null,
  light_level public.light_need,
  has_direct_sun boolean not null default false,
  is_outdoor boolean not null default false,
  latitude numeric,
  longitude numeric,
  unique (user_id, name)
);

create table if not exists public.user_plants (
  id uuid primary key default gen_random_uuid(),
  user_id text not null,
  species_id text references public.species_care_profile (species_id),
  nickname text not null,
  space_id uuid references public.spaces (id) on delete set null,
  pot_size public.pot_size not null default 'medium',
  pot_material public.pot_material not null default 'plastic',
  plant_size public.plant_size not null default 'medium',
  last_watered_at timestamptz,
  next_water_at date,
  learned_interval_days numeric,
  created_at timestamptz not null default now()
);

create table if not exists public.plant_tasks (
  id uuid primary key default gen_random_uuid(),
  user_plant_id uuid not null references public.user_plants (id) on delete cascade,
  user_id text not null,
  type public.plant_task_type not null,
  status public.plant_task_status not null default 'pending',
  due_date date not null,
  reason_code text,
  reason_text text,
  suggested_space_id uuid references public.spaces (id) on delete set null,
  completed_at timestamptz,
  snoozed_until date
);

create unique index if not exists plant_tasks_pending_unique
  on public.plant_tasks (user_plant_id, type, due_date)
  where status in ('pending', 'snoozed');

create table if not exists public.care_log (
  id uuid primary key default gen_random_uuid(),
  user_plant_id uuid not null references public.user_plants (id) on delete cascade,
  action text not null,
  created_at timestamptz not null default now(),
  note text
);

create table if not exists public.streaks (
  user_id text primary key,
  current_streak int not null default 0,
  longest_streak int not null default 0,
  last_completed_date date
);

create table if not exists public.streak_days (
  user_id text not null,
  day date not null,
  complete boolean not null default true,
  primary key (user_id, day)
);

create table if not exists public.weather_snapshots (
  id uuid primary key default gen_random_uuid(),
  user_id text not null,
  space_id uuid references public.spaces (id) on delete cascade,
  latitude numeric not null,
  longitude numeric not null,
  timezone text,
  fetched_at timestamptz not null default now(),
  days jsonb not null default '[]'::jsonb
);

create index if not exists user_plants_user_idx on public.user_plants (user_id);
create index if not exists plant_tasks_user_due_idx
  on public.plant_tasks (user_id, due_date, status);
create index if not exists care_log_plant_idx
  on public.care_log (user_plant_id, created_at);
create index if not exists spaces_user_idx on public.spaces (user_id);

alter table public.species_care_profile enable row level security;
alter table public.spaces enable row level security;
alter table public.user_plants enable row level security;
alter table public.plant_tasks enable row level security;
alter table public.care_log enable row level security;
alter table public.streaks enable row level security;
alter table public.streak_days enable row level security;
alter table public.weather_snapshots enable row level security;

drop policy if exists "read species care" on public.species_care_profile;
create policy "read species care" on public.species_care_profile
  for select using (true);

drop policy if exists "own spaces" on public.spaces;
create policy "own spaces" on public.spaces
  for all using (auth.uid()::text = user_id)
  with check (auth.uid()::text = user_id);

drop policy if exists "own user plants" on public.user_plants;
create policy "own user plants" on public.user_plants
  for all using (auth.uid()::text = user_id)
  with check (auth.uid()::text = user_id);

drop policy if exists "own plant tasks" on public.plant_tasks;
create policy "own plant tasks" on public.plant_tasks
  for all using (auth.uid()::text = user_id)
  with check (auth.uid()::text = user_id);

drop policy if exists "own care log" on public.care_log;
create policy "own care log" on public.care_log
  for all using (
    exists (
      select 1 from public.user_plants p
      where p.id = user_plant_id and p.user_id = auth.uid()::text
    )
  )
  with check (
    exists (
      select 1 from public.user_plants p
      where p.id = user_plant_id and p.user_id = auth.uid()::text
    )
  );

drop policy if exists "own streaks" on public.streaks;
create policy "own streaks" on public.streaks
  for all using (auth.uid()::text = user_id)
  with check (auth.uid()::text = user_id);

drop policy if exists "own streak days" on public.streak_days;
create policy "own streak days" on public.streak_days
  for all using (auth.uid()::text = user_id)
  with check (auth.uid()::text = user_id);

drop policy if exists "own weather" on public.weather_snapshots;
create policy "own weather" on public.weather_snapshots
  for all using (auth.uid()::text = user_id)
  with check (auth.uid()::text = user_id);
