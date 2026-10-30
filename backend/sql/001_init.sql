-- Sprout Plant Doctor schema for Supabase (Postgres)
-- Run in the SQL editor. Enable Row Level Security on every table.

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text,
  email text,
  created_at timestamptz not null default now()
);

create table if not exists public.species (
  id text primary key,
  common_name text not null,
  scientific_name text not null,
  source text
);

create table if not exists public.diseases (
  id text primary key,
  name text not null,
  severity text not null,
  summary text not null,
  source text
);

create table if not exists public.symptoms (
  id uuid primary key default gen_random_uuid(),
  disease_id text not null references public.diseases (id) on delete cascade,
  description text not null
);

create table if not exists public.treatments (
  id uuid primary key default gen_random_uuid(),
  disease_id text not null references public.diseases (id) on delete cascade,
  title text not null,
  detail text not null,
  step_order int not null
);

create table if not exists public.plants (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  species_id text references public.species (id),
  room text,
  created_at timestamptz not null default now()
);

create table if not exists public.scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  plant_id uuid references public.plants (id) on delete set null,
  image_path text,
  created_at timestamptz not null default now()
);

create table if not exists public.diagnoses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  scan_id uuid references public.scans (id) on delete set null,
  plant_name text not null,
  issue text not null,
  severity text not null,
  confidence float not null,
  summary text not null,
  status text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.recovery_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  diagnosis_id uuid not null references public.diagnoses (id) on delete cascade,
  plant_name text not null,
  issue text not null,
  current_day int not null default 1,
  total_days int not null default 14,
  status text not null default 'in_progress',
  created_at timestamptz not null default now()
);

create table if not exists public.recovery_tasks (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.recovery_plans (id) on delete cascade,
  title text not null,
  detail text not null,
  day_index int not null,
  due_date timestamptz not null,
  is_complete boolean not null default false
);

create table if not exists public.checkins (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.recovery_plans (id) on delete cascade,
  day_index int not null,
  status text not null,
  notes text,
  image_path text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.plants enable row level security;
alter table public.scans enable row level security;
alter table public.diagnoses enable row level security;
alter table public.recovery_plans enable row level security;
alter table public.recovery_tasks enable row level security;
alter table public.checkins enable row level security;
alter table public.species enable row level security;
alter table public.diseases enable row level security;
alter table public.symptoms enable row level security;
alter table public.treatments enable row level security;

create policy "own profiles" on public.profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);

create policy "own plants" on public.plants
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "own scans" on public.scans
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "own diagnoses" on public.diagnoses
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "own plans" on public.recovery_plans
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "own tasks" on public.recovery_tasks
  for all using (
    exists (
      select 1 from public.recovery_plans p
      where p.id = plan_id and p.user_id = auth.uid()
    )
  );

create policy "own checkins" on public.checkins
  for all using (
    exists (
      select 1 from public.recovery_plans p
      where p.id = plan_id and p.user_id = auth.uid()
    )
  );

create policy "read knowledge" on public.species for select using (true);
create policy "read diseases" on public.diseases for select using (true);
create policy "read symptoms" on public.symptoms for select using (true);
create policy "read treatments" on public.treatments for select using (true);
